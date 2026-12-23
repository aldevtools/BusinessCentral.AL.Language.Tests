// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit-system-data-compression-data-compression
// Scope: in-scope (OnPrem DotNet app: System.IO.Compression.GZipStream CopyTo and Read next to Data Compression)
// Fixtures used: Probe Observer (69160); GZip Wrap Helper (75308, tests/al-language); own dotnet aliases LtGzb*; own codeunit 95301
// Probe: measured first in a standalone extension (same helper and tests, own app) on local BC on Linux service tiers with the corpus CI
//   setup of each leg: 27.5, 28.5 and 29.0. Every literal asserted below is what BC produced; the three versions gave the same values.
//   The corpus CI matrix confirms it.
// Split: this probe is the helper GZipWrapHelper.al (75308), five test codeunits in this folder (75296 GZipWrapSmall.al, 75297 GZipWrapMid.al,
//   75298 GZipWrapLarge.al, 75299 GZipWrapZlib.al, 75309 GZipWrapStored.al) and the DotNet codeunit 95301 (tests/al-language-onprem-dotnet,
//   GZipDotNetBadTrailer.al). The facts below cover all of them.
// Shape: a gzip member written by hand (header 1F 8B 08 00 00 00 00 00 00 00, raw deflate data, then a trailer) and decompressed with
//   Data Compression GZipDecompress into the OutStream of a Temp Blob inside a TryFunction; the Temp Blob is read after the TryFunction
//   returned false. Trailer kinds: valid, crc0 (CRC32 0, right ISIZE), isize0 (right CRC32, ISIZE 0), both0 (8 zero bytes), bothflip (first
//   CRC32 and first ISIZE byte flipped), cut0 (no trailer), cut4zero (4 zero bytes). Plain data: N bytes of a..z text (as GZipTrailerMismatch.al).
// Facts: every wrong trailer raises "A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed
//   using an unsupported compression method." (DotNetInvoke:InvalidData) and the TryFunction returns false. A wrong CRC32, a wrong ISIZE, both, and
//   4 trailer bytes that do not match give the same result for every size. No trailer at all decodes every byte (ok). The bytes left in the Temp Blob
//   are always the start of the plain data; how many depends on the decoded size and on the deflate data, not on the trailer kind:
//   - deflate data GZipCompress writes (and zlib levels 1, 6, 9): none up to 131072 bytes (0, 100, 4096, 8192, 65536, 81919, 81920, 81921,
//     102400, 131072); 131072 for 131073 and 262144; 917504 for 1048576 (the largest multiple of 131072 below the size).
//   - stored blocks: 131052 for 131073 bytes in 65535-byte blocks, 131022 in 16384-byte blocks, 1048486 and 1048246 for 1 MB (each
//     equals the plain bytes inside the first 131072 or 1048576 bytes of the gzip stream).
//   - an empty member (deflate 03 00): the trailer of no bytes is 8 zero bytes, so crc0, isize0 and both0 are valid; bothflip raises; cut4zero is ok.
//     GZipCompress of an empty stream writes nothing.
//   DotNet GZipStream (95301): CopyTo(OutStream) and CopyTo(OutStream, 81920) leave what Data Compression leaves; CopyTo into a MemoryStream too.
//   CopyTo(OutStream, 4096) leaves more (77824 for 81920 bytes, 258048 for 262144, 1046752 for 1 MB). Read with an 81920 or 4096 byte buffer:
//   the Read that reaches the trailer raises "A call to System.IO.Compression.GZipStream.Read failed ..." and the Reads before it return full buffers
//   (stored blocks: at most 8192 per Read).
// Facts of the tests GZipDotNet_Read_*, GZipDotNet_InStream*, GZipDotNet_SecondGZipStream* and GZipDotNet_CopyToMemory_* (measured first on a local BC 28.5 on Linux):
//   - Read writes the decoded bytes into the caller's array at Offset and nothing else in it; a second variable on the same array sees them.
//     The Reads joined are the plain data. Count 0 gives 0 and takes nothing. Read at the end gives 0 each time and leaves the array.
//   - Offset -1, Count -1 and Offset + Count past the array raise ArgumentOutOfRange and take nothing from the stream.
//   - The Read that raises InvalidData has written its bytes into the array; the variable the result goes to keeps its value. The next Read and
//     CopyTo raise the same error.
//   - A raise inside a member (a broken second stored block) gives its bytes in the same way as one for a wrong trailer.
//   - A Read stops at the end of a member, the next one goes on with the next member. Bytes after a member that are no member are ignored.
//     A member cut inside its data gives the bytes before the cut, then 0. An empty stream gives 0. Text that is no gzip raises InvalidData.
//   - CopyTo after a Read copies the rest. Read after CopyTo gives 0. After Dispose both raise ObjectDisposed. On a compressing stream Read raises
//     InvalidOperation and CopyTo NotSupported.
//   - CopyTo(MemoryStream) writes at the target's position, over what is there, and leaves the position after the last byte, also when it raises.
//     A buffer size changes what is kept before a raise as it does for an OutStream. A closed target raises ObjectDisposed.
//   - The InStream the GZipStream was made on stays where it was for AL: Position, EOS, Length and the next Read are those before the call. A
//     stream made on an InStream that was read from decodes from that position on.
//     A second GZipStream made on the same InStream after a Read by the first one decodes from AL's position too, so from the start.
// Not covered: AL reading the InStream (or asking its EOS or Position) between two Reads; ReadByte; an array other than Byte[].
// BC versions: 27.5, 28.5, 29.0

dotnet
{
    assembly("mscorlib")
    {
        type("System.IO.MemoryStream"; LtGzbMemoryStream) { }
        type("System.Text.Encoding"; LtGzbEncoding) { }
        type("System.Byte[]"; LtGzbBytes) { }
    }
    assembly("System")
    {
        type("System.IO.Compression.GZipStream"; LtGzbGZipStream) { }
        type("System.IO.Compression.CompressionMode"; LtGzbCompressionMode) { }
    }
}

codeunit 95301 "GZip DotNet Bad Trailer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCopyTo(Packed: Codeunit "Temp Blob"; var Back: Codeunit "Temp Blob"; BufferSize: Integer)
    var
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
    begin
        Packed.CreateInStream(InS);
        Back.CreateOutStream(OutS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        if BufferSize = 0 then
            Unzip.CopyTo(OutS)
        else
            Unzip.CopyTo(OutS, BufferSize);
    end;

    [TryFunction]
    local procedure TryCopyToMemory(Packed: Codeunit "Temp Blob"; var Memory: DotNet LtGzbMemoryStream)
    var
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
    begin
        Packed.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Unzip.CopyTo(Memory);
    end;

    // Reads with a BufferSize-byte buffer until Read returns 0; Sizes lists what the Reads returned, a run of equal values as
    // value x count.
    [TryFunction]
    local procedure TryReads(Packed: Codeunit "Temp Blob"; BufferSize: Integer; var Sizes: Text; var Last: Integer; var Run: Integer)
    var
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Encoding: DotNet LtGzbEncoding;
        Buffer: DotNet LtGzbBytes;
        InS: InStream;
        N: Integer;
    begin
        Packed.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Buffer := Encoding.ASCII.GetBytes(PadStr('', BufferSize, 'x'));
        repeat
            N := Unzip.Read(Buffer, 0, BufferSize);
            if N = Last then
                Run += 1
            else begin
                Sizes += RunText(Last, Run);
                Last := N;
                Run := 1;
            end;
        until N = 0;
    end;

    local procedure RunText(Value: Integer; Run: Integer): Text
    begin
        if Run = 0 then
            exit('');
        if Run = 1 then
            exit(Format(Value) + ',');
        exit(Format(Value) + 'x' + Format(Run) + ',');
    end;

    local procedure Errored(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit('error:' + CopyStr(GetLastErrorText(), 1, 250) + '|' + GetLastErrorCode());
    end;

    // The member for N pattern bytes, rewrapped by hand with trailer Kind (see "GZip Wrap Helper".Wrap). Source gz: the deflate data
    // GZipCompress writes; stored16384: stored blocks of 16384 bytes.
    local procedure Member(N: Integer; Source: Text; Kind: Text; var Plain: Codeunit "Temp Blob"; var Wrapped: Codeunit "Temp Blob")
    var
        Helper: Codeunit "GZip Wrap Helper";
        Packed: Codeunit "Temp Blob";
        Deflate: Codeunit "Temp Blob";
        Trailer: List of [Integer];
    begin
        Helper.PatternBlob(N, Plain);
        Helper.Compress(Plain, Packed);
        if Source = 'stored16384' then
            Helper.StoredDeflate(Plain, 16384, Deflate)
        else
            Helper.DeflateOf(Packed, Deflate);
        Helper.TrailerOf(Packed, Trailer);
        Helper.Wrap(Deflate, Kind, Trailer, Wrapped);
    end;

    local procedure CopyToCell(Wrapped: Codeunit "Temp Blob"; Plain: Codeunit "Temp Blob"; BufferSize: Integer): Text
    var
        Helper: Codeunit "GZip Wrap Helper";
        Back: Codeunit "Temp Blob";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryCopyTo(Wrapped, Back, BufferSize);
        exit(Helper.Describe(Ok, Back, Plain));
    end;

    local procedure ReadsCell(Wrapped: Codeunit "Temp Blob"; BufferSize: Integer): Text
    var
        Sizes: Text;
        Last: Integer;
        Run: Integer;
        Ok: Boolean;
    begin
        ClearLastError();
        Last := -1;
        Ok := TryReads(Wrapped, BufferSize, Sizes, Last, Run);
        exit(Errored(Ok) + ' sizes=' + Sizes + RunText(Last, Run));
    end;

    local procedure DotNetCells(N: Integer; Source: Text; Kind: Text; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Helper: Codeunit "GZip Wrap Helper";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Memory: DotNet LtGzbMemoryStream;
        Ok: Boolean;
    begin
        Member(N, Source, Kind, Plain, Wrapped);
        Observer.Observe(Prefix + 'datacompression', Helper.Outcome(Wrapped, Plain));
        Observer.Observe(Prefix + 'copyto', CopyToCell(Wrapped, Plain, 0));
        Observer.Observe(Prefix + 'copyto81920', CopyToCell(Wrapped, Plain, 81920));
        Observer.Observe(Prefix + 'copyto4096', CopyToCell(Wrapped, Plain, 4096));
        ClearLastError();
        Memory := Memory.MemoryStream();
        Ok := TryCopyToMemory(Wrapped, Memory);
        Observer.Observe(Prefix + 'memorystream', Errored(Ok) + ' len=' + Format(Memory.Length));
        Observer.Observe(Prefix + 'reads81920', ReadsCell(Wrapped, 81920));
        Observer.Observe(Prefix + 'reads4096', ReadsCell(Wrapped, 4096));
    end;

    [Test]
    procedure GZipDotNet_Size100_Crc0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(100, 'gz', 'crc0', '', Observer);
        Observer.Expect('datacompression', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('copyto81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('copyto4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('memorystream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0');
        Observer.Expect('reads81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=');
        Observer.Expect('reads4096', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size81920_Crc0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(81920, 'gz', 'crc0', '', Observer);
        Observer.Expect('datacompression', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('copyto81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('copyto4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=77824 prefix=Yes');
        Observer.Expect('memorystream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0');
        Observer.Expect('reads81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=');
        Observer.Expect('reads4096', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=4096x19,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size131073_Crc0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(131073, 'gz', 'crc0', '', Observer);
        Observer.Expect('datacompression', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('copyto81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('copyto4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('memorystream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072');
        Observer.Expect('reads81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=81920,');
        Observer.Expect('reads4096', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=4096x32,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size131073_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(131073, 'gz', 'valid', '', Observer);
        Observer.Expect('datacompression', 'ok len=131073 prefix=Yes');
        Observer.Expect('copyto', 'ok len=131073 prefix=Yes');
        Observer.Expect('copyto81920', 'ok len=131073 prefix=Yes');
        Observer.Expect('copyto4096', 'ok len=131073 prefix=Yes');
        Observer.Expect('memorystream', 'ok len=131073');
        Observer.Expect('reads81920', 'ok sizes=81920,49153,0,');
        Observer.Expect('reads4096', 'ok sizes=4096x32,1,0,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size262144_Crc0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(262144, 'gz', 'crc0', '', Observer);
        Observer.Expect('datacompression', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('copyto81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('copyto4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=258048 prefix=Yes');
        Observer.Expect('memorystream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072');
        Observer.Expect('reads81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=81920x3,');
        Observer.Expect('reads4096', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=4096x63,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size1MB_Crc0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(1048576, 'gz', 'crc0', '', Observer);
        Observer.Expect('datacompression', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('copyto81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('copyto4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=1046752 prefix=Yes');
        Observer.Expect('memorystream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504');
        Observer.Expect('reads81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=81920x12,');
        Observer.Expect('reads4096', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=4096x255,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size1MB_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(1048576, 'gz', 'valid', '', Observer);
        Observer.Expect('datacompression', 'ok len=1048576 prefix=Yes');
        Observer.Expect('copyto', 'ok len=1048576 prefix=Yes');
        Observer.Expect('copyto81920', 'ok len=1048576 prefix=Yes');
        Observer.Expect('copyto4096', 'ok len=1048576 prefix=Yes');
        Observer.Expect('memorystream', 'ok len=1048576');
        Observer.Expect('reads81920', 'ok sizes=81920x12,65536,0,');
        Observer.Expect('reads4096', 'ok sizes=4096x256,0,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Size1MB_NoTrailer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(1048576, 'gz', 'cut0', '', Observer);
        Observer.Expect('datacompression', 'ok len=1048576 prefix=Yes');
        Observer.Expect('copyto', 'ok len=1048576 prefix=Yes');
        Observer.Expect('copyto81920', 'ok len=1048576 prefix=Yes');
        Observer.Expect('copyto4096', 'ok len=1048576 prefix=Yes');
        Observer.Expect('memorystream', 'ok len=1048576');
        Observer.Expect('reads81920', 'ok sizes=81920x12,65536,0,');
        Observer.Expect('reads4096', 'ok sizes=4096x256,0,');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Stored131073_Crc0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DotNetCells(131073, 'stored16384', 'crc0', '', Observer);
        Observer.Expect('datacompression', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131022 prefix=Yes');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131022 prefix=Yes');
        Observer.Expect('copyto81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131022 prefix=Yes');
        Observer.Expect('copyto4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131022 prefix=Yes');
        Observer.Expect('memorystream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131022');
        Observer.Expect('reads81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=8177,8192,8187,8192,8187,8192,8187,8192,8187,8192,8187,8192,8187,8192,8187,8192,');
        Observer.Expect('reads4096', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=4096,4081,4096x3,4091,4096x3,4091,4096x3,4091,4096x3,4091,4096x3,4091,4096x3,4091,4096x3,4091,4096x2,');
        Observer.Verify();
    end;

    // The tests from here on: what the bytes of Read and CopyTo(MemoryStream) are and what the calls leave behind.
    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    local procedure Append(From: Codeunit "Temp Blob"; Count: Integer; var OutS: OutStream)
    var
        InS: InStream;
    begin
        From.CreateInStream(InS);
        if Count = 0 then
            CopyStream(OutS, InS)
        else
            CopyStream(OutS, InS, Count);
    end;

    local procedure NewArray(Length: Integer; var Buffer: DotNet LtGzbBytes)
    var
        Encoding: DotNet LtGzbEncoding;
    begin
        Buffer := Encoding.ASCII.GetBytes(PadStr('', Length, '-'));
    end;

    local procedure Show(Buffer: DotNet LtGzbBytes): Text
    var
        Encoding: DotNet LtGzbEncoding;
    begin
        exit(Encoding.ASCII.GetString(Buffer));
    end;

    local procedure ShowMemory(Memory: DotNet LtGzbMemoryStream; Plain: Codeunit "Temp Blob"): Text
    var
        Helper: Codeunit "GZip Wrap Helper";
        Copied: Codeunit "Temp Blob";
        OutS: OutStream;
        PositionBefore: BigInteger;
    begin
        PositionBefore := Memory.Position;
        Copied.CreateOutStream(OutS);
        if Memory.Length > 0 then
            CopyStream(OutS, Memory);
        exit('len=' + Format(Memory.Length) + ' position=' + Format(PositionBefore) + ' prefix=' + Format(Helper.IsPrefix(Copied, Plain)));
    end;

    // Without carriage returns: a .NET text of two lines ends the first one with the line break of the host's system.
    local procedure ErroredLines(Ok: Boolean): Text
    var
        Cr: Text[1];
    begin
        if Ok then
            exit('ok');
        Cr[1] := 13;
        exit('error:' + CopyStr(GetLastErrorText(), 1, 400).Replace(Cr, '') + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryRead(var Unzip: DotNet LtGzbGZipStream; var Buffer: DotNet LtGzbBytes; Offset: Integer; Count: Integer; var N: Integer)
    begin
        N := -1;
        N := Unzip.Read(Buffer, Offset, Count);
    end;

    [TryFunction]
    local procedure TryCopyOut(var Unzip: DotNet LtGzbGZipStream; var OutS: OutStream)
    begin
        Unzip.CopyTo(OutS);
    end;

    [TryFunction]
    local procedure TryCopyMemory(var Unzip: DotNet LtGzbGZipStream; var Memory: DotNet LtGzbMemoryStream; BufferSize: Integer)
    begin
        if BufferSize = 0 then
            Unzip.CopyTo(Memory)
        else
            Unzip.CopyTo(Memory, BufferSize);
    end;

    local procedure ReadCell(var Unzip: DotNet LtGzbGZipStream; var Buffer: DotNet LtGzbBytes; Offset: Integer; Count: Integer): Text
    var
        N: Integer;
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRead(Unzip, Buffer, Offset, Count, N);
        exit(ErroredLines(Ok) + ' n=' + Format(N));
    end;

    local procedure Sizes(Wrapped: Codeunit "Temp Blob"; BufferSize: Integer; var Back: Codeunit "Temp Blob"): Text
    var
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        Memory: DotNet LtGzbMemoryStream;
        InS: InStream;
        OutS: OutStream;
        N: Integer;
        Ok: Boolean;
        Result: Text;
    begin
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        NewArray(BufferSize, Buffer);
        Memory := Memory.MemoryStream();
        repeat
            ClearLastError();
            Ok := TryRead(Unzip, Buffer, 0, BufferSize, N);
            Result += Format(N) + ',';
            if Ok then
                Memory.Write(Buffer, 0, N);
        until (N <= 0) or not Ok;
        Back.CreateOutStream(OutS);
        if Memory.Length > 0 then
            CopyStream(OutS, Memory);
        exit(ErroredLines(Ok) + ' sizes=' + Result);
    end;

    // The bytes the Reads put into the array, joined, are the plain data.
    local procedure ContentCell(N: Integer; Source: Text; Kind: Text; BufferSize: Integer): Text
    var
        Helper: Codeunit "GZip Wrap Helper";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Result: Text;
    begin
        Member(N, Source, Kind, Plain, Wrapped);
        Result := Sizes(Wrapped, BufferSize, Back);
        exit(CopyStr(Result, 1, 230) + ' len=' + Format(Back.Length()) + ' prefix=' + Format(Helper.IsPrefix(Back, Plain)));
    end;

    [Test]
    procedure GZipDotNet_Read_JoinedBytesAreThePlainData()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('100 buffer 81920', ContentCell(100, 'gz', 'valid', 81920));
        Observer.Observe('100 buffer 7', ContentCell(100, 'gz', 'valid', 7));
        Observer.Observe('131073 buffer 81920', ContentCell(131073, 'gz', 'valid', 81920));
        Observer.Observe('131073 buffer 200000', ContentCell(131073, 'gz', 'valid', 200000));
        Observer.Observe('stored 131073 buffer 81920', ContentCell(131073, 'stored16384', 'valid', 81920));
        Observer.Observe('stored 131073 crc0 buffer 81920', ContentCell(131073, 'stored16384', 'crc0', 81920));
        Observer.Observe('262144 crc0 buffer 81920', ContentCell(262144, 'gz', 'crc0', 81920));
        Observer.Expect('100 buffer 81920', 'ok sizes=100,0, len=100 prefix=Yes');
        Observer.Expect('100 buffer 7', 'ok sizes=7,7,7,7,7,7,7,7,7,7,7,7,7,7,2,0, len=100 prefix=Yes');
        Observer.Expect('131073 buffer 81920', 'ok sizes=81920,49153,0, len=131073 prefix=Yes');
        Observer.Expect('131073 buffer 200000', 'ok sizes=131073,0, len=131073 prefix=Yes');
        Observer.Expect('stored 131073 buffer 81920', 'ok sizes=8177,8192,8187,8192,8187,8192,8187,8192,8187,8192,8187,8192,8187,8192,8187,8192,51,0, len=131073 prefix=Yes');
        Observer.Expect('stored 131073 crc0 buffer 81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=8177,8192,8187,8192,8187,8192,8187,8192,8187, len=131022 prefix=Yes');
        Observer.Expect('262144 crc0 buffer 81920', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=81920,81920,81920,-1, len=245760 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Read_OffsetAndCount()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        Same: DotNet LtGzbBytes;
        InS: InStream;
    begin
        Initialize();
        Member(40, 'gz', 'valid', Plain, Wrapped);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        NewArray(20, Buffer);
        Same := Buffer;
        Observer.Observe('count 0', ReadCell(Unzip, Buffer, 0, 0));
        Observer.Observe('count 0 array', Show(Buffer));
        Observer.Observe('offset 5 count 10', ReadCell(Unzip, Buffer, 5, 10));
        Observer.Observe('offset 5 count 10 array', Show(Buffer));
        Observer.Observe('second variable', Show(Same));
        Observer.Observe('offset 0 count 3', ReadCell(Unzip, Buffer, 0, 3));
        Observer.Observe('offset 0 count 3 array', Show(Buffer));
        Observer.Observe('offset 5 count 20', ReadCell(Unzip, Buffer, 5, 20));
        Observer.Observe('offset 5 count 20 array', Show(Buffer));
        Observer.Observe('offset 21 count 0', ReadCell(Unzip, Buffer, 21, 0));
        Observer.Observe('offset 20 count 0', ReadCell(Unzip, Buffer, 20, 0));
        Observer.Observe('offset -1', ReadCell(Unzip, Buffer, -1, 5));
        Observer.Observe('count -1', ReadCell(Unzip, Buffer, 0, -1));
        Observer.Observe('after the errors', ReadCell(Unzip, Buffer, 0, 20));
        Observer.Observe('after the errors array', Show(Buffer));
        Observer.Observe('last', ReadCell(Unzip, Buffer, 0, 20));
        Observer.Observe('last array', Show(Buffer));
        Observer.Observe('at the end', ReadCell(Unzip, Buffer, 0, 20));
        Observer.Observe('at the end again', ReadCell(Unzip, Buffer, 0, 20));
        Observer.Observe('at the end array', Show(Buffer));
        Observer.Expect('count 0', 'ok n=0');
        Observer.Expect('count 0 array', '--------------------');
        Observer.Expect('offset 5 count 10', 'ok n=10');
        Observer.Expect('offset 5 count 10 array', '-----abcdefghij-----');
        Observer.Expect('second variable', '-----abcdefghij-----');
        Observer.Expect('offset 0 count 3', 'ok n=3');
        Observer.Expect('offset 0 count 3 array', 'klm--abcdefghij-----');
        Observer.Expect('offset 5 count 20', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Offset and length were out of bounds for the array or count is greater than the number of elements from index to the end of the source collection. (Parameter ''count'')|DotNetInvoke:ArgumentOutOfRange n=-1');
        Observer.Expect('offset 5 count 20 array', 'klm--abcdefghij-----');
        Observer.Expect('offset 21 count 0', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Offset and length were out of bounds for the array or count is greater than the number of elements from index to the end of the source collection. (Parameter ''count'')|DotNetInvoke:ArgumentOutOfRange n=-1');
        Observer.Expect('offset 20 count 0', 'ok n=0');
        Observer.Expect('offset -1', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Non-negative number required. (Parameter ''offset'')|DotNetInvoke:ArgumentOutOfRange n=-1');
        Observer.Expect('count -1', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Offset and length were out of bounds for the array or count is greater than the number of elements from index to the end of the source collection. (Parameter ''count'')|DotNetInvoke:ArgumentOutOfRange n=-1');
        Observer.Expect('after the errors', 'ok n=20');
        Observer.Expect('after the errors array', 'nopqrstuvwxyzabcdefg');
        Observer.Expect('last', 'ok n=7');
        Observer.Expect('last array', 'hijklmnuvwxyzabcdefg');
        Observer.Expect('at the end', 'ok n=0');
        Observer.Expect('at the end again', 'ok n=0');
        Observer.Expect('at the end array', 'hijklmnuvwxyzabcdefg');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Read_WrongTrailer_ArrayAndNextRead()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        InS: InStream;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();
        Member(30, 'gz', 'crc0', Plain, Wrapped);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        NewArray(40, Buffer);
        Observer.Observe('first', ReadCell(Unzip, Buffer, 0, 40));
        Observer.Observe('first array', Show(Buffer));
        Observer.Observe('second', ReadCell(Unzip, Buffer, 0, 40));
        Observer.Observe('second array', Show(Buffer));
        Back.CreateOutStream(OutS);
        ClearLastError();
        Ok := TryCopyOut(Unzip, OutS);
        Observer.Observe('copyto', ErroredLines(Ok) + ' len=' + Format(Back.Length()));
        Observer.Expect('first', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData n=-1');
        Observer.Expect('first array', 'abcdefghijklmnopqrstuvwxyzabcd----------');
        Observer.Expect('second', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData n=-1');
        Observer.Expect('second array', 'abcdefghijklmnopqrstuvwxyzabcd----------');
        Observer.Expect('copyto', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Read_StreamShapes()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        First: Codeunit "Temp Blob";
        Bad: Codeunit "Temp Blob";
        Joined: Codeunit "Temp Blob";
        JoinedBad: Codeunit "Temp Blob";
        Tail: Codeunit "Temp Blob";
        Cut: Codeunit "Temp Blob";
        NoGzip: Codeunit "Temp Blob";
        Empty: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();
        Member(100, 'gz', 'valid', Plain, First);
        Member(100, 'gz', 'crc0', Plain, Bad);
        Clear(Back);
        Observer.Observe('empty', Sizes(Empty, 4096, Back));
        NoGzip.CreateOutStream(OutS);
        OutS.WriteText('This is not a gzip stream at all.');
        Observer.Observe('not gzip', Sizes(NoGzip, 4096, Back));
        Joined.CreateOutStream(OutS);
        Append(First, 0, OutS);
        Append(First, 0, OutS);
        Clear(Back);
        Observer.Observe('two members', Sizes(Joined, 4096, Back) + ' len=' + Format(Back.Length()));
        JoinedBad.CreateOutStream(OutS);
        Append(First, 0, OutS);
        Append(Bad, 0, OutS);
        Clear(Back);
        Observer.Observe('second member crc0', Sizes(JoinedBad, 4096, Back) + ' len=' + Format(Back.Length()));
        Tail.CreateOutStream(OutS);
        Append(First, 0, OutS);
        OutS.WriteText('tail after the member');
        Clear(Back);
        Observer.Observe('tail', Sizes(Tail, 4096, Back) + ' len=' + Format(Back.Length()));
        Cut.CreateOutStream(OutS);
        Append(First, First.Length() - 20, OutS);
        Clear(Back);
        Observer.Observe('cut', Sizes(Cut, 4096, Back) + ' len=' + Format(Back.Length()) + ' of ' + Format(First.Length()));
        Observer.Expect('empty', 'ok sizes=0,');
        Observer.Expect('not gzip', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=-1,');
        Observer.Expect('two members', 'ok sizes=100,100,0, len=200');
        Observer.Expect('second member crc0', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData sizes=100,-1, len=100');
        Observer.Expect('tail', 'ok sizes=100,0, len=100');
        Observer.Expect('cut', 'ok sizes=18,0, len=18 of 49');
        Observer.Verify();
    end;

    // The InStream behind the GZipStream after Use, seen once by Look, so no look comes between two .NET reads.
    local procedure InStreamCell(Use: Text; Look: Text; Skip: Integer): Text
    var
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Shifted: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        Memory: DotNet LtGzbMemoryStream;
        InS: InStream;
        OutS: OutStream;
        OutS2: OutStream;
        B: Byte;
        N: Integer;
        Total: Integer;
        i: Integer;
        Result: Text;
    begin
        Member(20000, 'stored16384', 'valid', Plain, Wrapped);
        Shifted.CreateOutStream(OutS);
        OutS.WriteText(CopyStr('abc', 1, Skip));
        Append(Wrapped, 0, OutS);
        Shifted.CreateInStream(InS);
        for i := 1 to Skip do
            InS.Read(B);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        NewArray(4096, Buffer);
        Memory := Memory.MemoryStream();
        case Use of
            'one read':
                Result := ReadCell(Unzip, Buffer, 0, 4096);
            'all reads':
                begin
                    repeat
                        N := Unzip.Read(Buffer, 0, 4096);
                        Total += N;
                    until N = 0;
                    Result := 'read ' + Format(Total);
                end;
            'copyto memory':
                begin
                    Unzip.CopyTo(Memory);
                    Result := 'copied ' + Format(Memory.Length);
                end;
            'copyto outstream':
                begin
                    Back.CreateOutStream(OutS2);
                    Unzip.CopyTo(OutS2);
                    Result := 'copied ' + Format(Back.Length());
                end;
        end;
        case Look of
            'position':
                Result += ' position=' + Format(InS.Position);
            'eos':
                Result += ' eos=' + Format(InS.EOS);
            'byte':
                begin
                    N := InS.Read(B);
                    Result += ' read=' + Format(N) + ' byte=' + Format(B);
                end;
            'length':
                Result += ' length=' + Format(InS.Length);
        end;
        exit(Result);
    end;

    local procedure InStreamCells(Use: Text; Skip: Integer; var Observer: Codeunit "Probe Observer")
    var
        Look: Text;
    begin
        foreach Look in 'position,eos,byte,length'.Split(',') do
            Observer.Observe(Use + ' ' + Look, InStreamCell(Use, Look, Skip));
    end;

    [Test]
    procedure GZipDotNet_InStreamAfterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        InStreamCells('created', 0, Observer);
        InStreamCells('one read', 0, Observer);
        InStreamCells('all reads', 0, Observer);
        Observer.Expect('created position', ' position=1');
        Observer.Expect('created eos', ' eos=No');
        Observer.Expect('created byte', ' read=1 byte=\u001F');
        Observer.Expect('created length', ' length=20028');
        Observer.Expect('one read position', 'ok n=4096 position=1');
        Observer.Expect('one read eos', 'ok n=4096 eos=No');
        Observer.Expect('one read byte', 'ok n=4096 read=1 byte=\u001F');
        Observer.Expect('one read length', 'ok n=4096 length=20028');
        Observer.Expect('all reads position', 'read 20000 position=1');
        Observer.Expect('all reads eos', 'read 20000 eos=No');
        Observer.Expect('all reads byte', 'read 20000 read=1 byte=\u001F');
        Observer.Expect('all reads length', 'read 20000 length=20028');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_InStreamAfterCopyToMemory()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        InStreamCells('copyto memory', 0, Observer);
        Observer.Expect('copyto memory position', 'copied 20000 position=1');
        Observer.Expect('copyto memory eos', 'copied 20000 eos=No');
        Observer.Expect('copyto memory byte', 'copied 20000 read=1 byte=\u001F');
        Observer.Expect('copyto memory length', 'copied 20000 length=20028');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_InStreamAfterCopyToOutStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        InStreamCells('copyto outstream', 0, Observer);
        Observer.Expect('copyto outstream position', 'copied 20000 position=1');
        Observer.Expect('copyto outstream eos', 'copied 20000 eos=No');
        Observer.Expect('copyto outstream byte', 'copied 20000 read=1 byte=\u001F');
        Observer.Expect('copyto outstream length', 'copied 20000 length=20028');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_InStreamNotAtItsStart()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        InStreamCells('created', 3, Observer);
        InStreamCells('one read', 3, Observer);
        InStreamCells('all reads', 3, Observer);
        InStreamCells('copyto memory', 3, Observer);
        Observer.Expect('created position', ' position=4');
        Observer.Expect('created eos', ' eos=No');
        Observer.Expect('created byte', ' read=1 byte=\u001F');
        Observer.Expect('created length', ' length=20031');
        Observer.Expect('one read position', 'ok n=4096 position=4');
        Observer.Expect('one read eos', 'ok n=4096 eos=No');
        Observer.Expect('one read byte', 'ok n=4096 read=1 byte=\u001F');
        Observer.Expect('one read length', 'ok n=4096 length=20031');
        Observer.Expect('all reads position', 'read 20000 position=4');
        Observer.Expect('all reads eos', 'read 20000 eos=No');
        Observer.Expect('all reads byte', 'read 20000 read=1 byte=\u001F');
        Observer.Expect('all reads length', 'read 20000 length=20031');
        Observer.Expect('copyto memory position', 'copied 20000 position=4');
        Observer.Expect('copyto memory eos', 'copied 20000 eos=No');
        Observer.Expect('copyto memory byte', 'copied 20000 read=1 byte=\u001F');
        Observer.Expect('copyto memory length', 'copied 20000 length=20031');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Read_BrokenSecondBlock()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Broken: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        Memory: DotNet LtGzbMemoryStream;
        InS: InStream;
        OutS: OutStream;
        i: Integer;
        Ok: Boolean;
    begin
        Initialize();
        // The stored length of the second block (byte 16400 of the stream on) does not match its complement.
        Member(20000, 'stored16384', 'valid', Plain, Wrapped);
        Broken.CreateOutStream(OutS);
        Append(Wrapped, 16400, OutS);
        OutS.WriteText('this is no stored block');
        Broken.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        NewArray(8192, Buffer);
        for i := 1 to 2 do
            Observer.Observe('read ' + Format(i), ReadCell(Unzip, Buffer, 0, 8192));
        NewArray(40, Buffer);
        Observer.Observe('read 3', ReadCell(Unzip, Buffer, 0, 40));
        Observer.Observe('read 3 array', Show(Buffer));
        Observer.Observe('read 4', ReadCell(Unzip, Buffer, 0, 40));
        Broken.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Memory := Memory.MemoryStream();
        ClearLastError();
        Ok := TryCopyMemory(Unzip, Memory, 4096);
        Observer.Observe('copyto 4096', ErroredLines(Ok) + ' ' + ShowMemory(Memory, Plain));
        Observer.Expect('read 1', 'ok n=8177');
        Observer.Expect('read 2', 'ok n=8192');
        Observer.Expect('read 3', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData n=-1');
        Observer.Expect('read 3 array', 'zabcdefghijklmn-------------------------');
        Observer.Expect('read 4', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData n=-1');
        Observer.Expect('copyto 4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=16369 position=16369 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_SecondGZipStreamOnTheSameInStream()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Unzip2: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        Memory: DotNet LtGzbMemoryStream;
        InS: InStream;
    begin
        Initialize();
        Member(40, 'gz', 'valid', Plain, Wrapped);
        NewArray(20, Buffer);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Observer.Observe('first', ReadCell(Unzip, Buffer, 0, 20));
        Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
        Observer.Observe('second', ReadCell(Unzip2, Buffer, 0, 20));
        Observer.Observe('second array', Show(Buffer));
        Memory := Memory.MemoryStream();
        Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
        Unzip2.CopyTo(Memory);
        Observer.Observe('third copied', Format(Memory.Length));
        Observer.Expect('first', 'ok n=20');
        Observer.Expect('second', 'ok n=20');
        Observer.Expect('second array', 'abcdefghijklmnopqrst');
        Observer.Expect('third copied', '40');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Read_NextToCopyToAndDispose()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        Memory: DotNet LtGzbMemoryStream;
        InS: InStream;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();
        Member(40, 'gz', 'valid', Plain, Wrapped);
        NewArray(15, Buffer);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Observer.Observe('read 15', ReadCell(Unzip, Buffer, 0, 15));
        Back.CreateOutStream(OutS);
        ClearLastError();
        Ok := TryCopyOut(Unzip, OutS);
        Observer.Observe('then copyto', ErroredLines(Ok) + ' ' + BlobText(Back));
        Observer.Observe('then read', ReadCell(Unzip, Buffer, 0, 15));
        Unzip.Dispose();
        Observer.Observe('read after dispose', ReadCell(Unzip, Buffer, 0, 15));
        ClearLastError();
        Memory := Memory.MemoryStream();
        Ok := TryCopyMemory(Unzip, Memory, 0);
        Observer.Observe('copyto after dispose', ErroredLines(Ok));
        Observer.Observe('array', Show(Buffer));
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        Unzip := Unzip.GZipStream(OutS, Mode.Compress);
        Observer.Observe('read of a compressing stream', ReadCell(Unzip, Buffer, 0, 15));
        ClearLastError();
        Ok := TryCopyMemory(Unzip, Memory, 0);
        Observer.Observe('copyto of a compressing stream', ErroredLines(Ok));
        Observer.Expect('read 15', 'ok n=15');
        Observer.Expect('then copyto', 'ok pqrstuvwxyzabcdefghijklmn');
        Observer.Expect('then read', 'ok n=0');
        Observer.Expect('read after dispose', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed n=-1');
        Observer.Expect('copyto after dispose', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed');
        Observer.Expect('array', 'abcdefghijklmno');
        Observer.Expect('read of a compressing stream', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Reading from the compression stream is not supported.|DotNetInvoke:InvalidOperation n=-1');
        Observer.Expect('copyto of a compressing stream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Specified method is not supported.|DotNetInvoke:NotSupported');
        Observer.Verify();
    end;

    local procedure BlobText(Blob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Value: Text;
    begin
        Blob.CreateInStream(InS);
        InS.ReadText(Value);
        exit(Value);
    end;

    local procedure MemoryCell(N: Integer; Source: Text; Kind: Text; BufferSize: Integer): Text
    var
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Memory: DotNet LtGzbMemoryStream;
        InS: InStream;
        Ok: Boolean;
        Result: Text;
    begin
        Member(N, Source, Kind, Plain, Wrapped);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Memory := Memory.MemoryStream();
        ClearLastError();
        Ok := TryCopyMemory(Unzip, Memory, BufferSize);
        Result := ErroredLines(Ok);
        Result += ' ' + ShowMemory(Memory, Plain);
        exit(Result);
    end;

    [Test]
    procedure GZipDotNet_CopyToMemory_ContentAndPosition()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('100', MemoryCell(100, 'gz', 'valid', 0));
        Observer.Observe('262144 crc0', MemoryCell(262144, 'gz', 'crc0', 0));
        Observer.Observe('stored 131073 crc0', MemoryCell(131073, 'stored16384', 'crc0', 0));
        Observer.Observe('262144 crc0 buffer 4096', MemoryCell(262144, 'gz', 'crc0', 4096));
        Observer.Observe('262144 crc0 buffer 81920', MemoryCell(262144, 'gz', 'crc0', 81920));
        Observer.Observe('262144 valid buffer 4096', MemoryCell(262144, 'gz', 'valid', 4096));
        Observer.Expect('100', 'ok len=100 position=100 prefix=Yes');
        Observer.Expect('262144 crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 position=131072 prefix=Yes');
        Observer.Expect('stored 131073 crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131022 position=131022 prefix=Yes');
        Observer.Expect('262144 crc0 buffer 4096', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=258048 position=258048 prefix=Yes');
        Observer.Expect('262144 crc0 buffer 81920', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 position=131072 prefix=Yes');
        Observer.Expect('262144 valid buffer 4096', 'ok len=262144 position=262144 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToMemory_TargetWithBytes()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Memory: DotNet LtGzbMemoryStream;
        Buffer: DotNet LtGzbBytes;
        InS: InStream;
        Ok: Boolean;
        At: Integer;
    begin
        Initialize();
        Member(10, 'gz', 'valid', Plain, Wrapped);
        NewArray(20, Buffer);
        foreach At in Positions() do begin
            Wrapped.CreateInStream(InS);
            Unzip := Unzip.GZipStream(InS, Mode.Decompress);
            Memory := Memory.MemoryStream();
            Memory.Write(Buffer, 0, 20);
            Memory.Position := At;
            ClearLastError();
            Ok := TryCopyMemory(Unzip, Memory, 0);
            Observer.Observe('at ' + Format(At), ErroredLines(Ok) + ' position=' + Format(Memory.Position) + ' ' + Show(Memory.ToArray()));
        end;
        Memory.Close();
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        ClearLastError();
        Ok := TryCopyMemory(Unzip, Memory, 0);
        Observer.Observe('closed target', ErroredLines(Ok));
        Observer.Expect('at 20', 'ok position=30 --------------------abcdefghij');
        Observer.Expect('at 0', 'ok position=10 abcdefghij----------');
        Observer.Expect('at 15', 'ok position=25 ---------------abcdefghij');
        Observer.Expect('closed target', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Cannot access a closed Stream.\nObject name: ''MemoryStream''.|DotNetInvoke:ObjectDisposed');
        Observer.Verify();
    end;

    local procedure Positions() Result: List of [Integer]
    begin
        Result.Add(20);
        Result.Add(0);
        Result.Add(15);
    end;

    [Test]
    procedure GZipDotNet_ReadAndCopyToMemory_OutsideATryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Memory: DotNet LtGzbMemoryStream;
        Buffer: DotNet LtGzbBytes;
        InS: InStream;
        N: Integer;
    begin
        Initialize();
        Member(30, 'gz', 'crc0', Plain, Wrapped);
        NewArray(40, Buffer);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        N := 7;
        asserterror N := Unzip.Read(Buffer, 0, 40);
        Observer.ObserveError('read');
        Observer.Observe('n', Format(N));
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Memory := Memory.MemoryStream();
        asserterror Unzip.CopyTo(Memory);
        Observer.ObserveError('copyto');
        Observer.Observe('memory', Format(Memory.Length));
        Observer.Expect('read|text', 'A call to System.IO.Compression.GZipStream.Read failed with this message: The archive entry was compressed using an unsupported compression method.');
        Observer.Expect('read|code', 'DotNetInvoke:InvalidData');
        Observer.Expect('n', '7');
        Observer.Expect('copyto|text', 'A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.');
        Observer.Expect('copyto|code', 'DotNetInvoke:InvalidData');
        Observer.Expect('memory', '0');
        Observer.Verify();
    end;
}
