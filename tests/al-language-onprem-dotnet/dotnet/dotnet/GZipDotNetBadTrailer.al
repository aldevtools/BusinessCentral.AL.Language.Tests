// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit-system-data-compression-data-compression
// Scope: in-scope (OnPrem DotNet app: System.IO.Compression.GZipStream CopyTo and Read next to Data Compression)
// Fixtures used: Probe Observer (69160); GZip Wrap Helper (75308, tests/al-language); ALT Blob; own dotnet aliases LtGzb*; own codeunit 95301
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
// Facts of the tests from GZipDotNet_AnotherGZipStreamAfterCopyToOutStream on (measured first on a local BC 28.5 on Linux):
//   - The InStream has one position for .NET next to AL's own. Read and CopyTo move only the .NET one. Making a GZipStream on the InStream and any use
//     of it by AL (also EOS, Length and Position) set the .NET one back to AL's. So after CopyTo or Dispose AL still stands at the start, a new
//     GZipStream or GZipDecompress decodes everything again, and a second CopyTo of the same GZipStream gives nothing unless AL used the InStream
//     in between. Of two GZipStreams made one after the other the second finds what the first left. Position := n sets the .NET one
//     to where AL stood before it, and AL's next use (EOS) to n.
//   - BC keeps the .NET position with the Blob: a read by another InStream on the same Blob moves it to where
//     that InStream stands after it, and the next call on the first one moves it back. ResetPosition works as Position := 1. A write to the Blob puts it
//     at the end of the written bytes: CopyTo then gives nothing, or raises when older bytes follow. CreateOutStream alone, Modify and CalcFields leave it.
//     A CopyTo that raises has read whole buffers of 131072 bytes up to the one it raised in; a second GZipStream goes on after them.
//   - CreateInStream into the same variable, on the same or another Blob, does not change what the GZipStream reads.
//   - CopyTo(OutStream) writes at the OutStream's position, over what is there, and leaves that position: the next copy or WriteText on the same
//     OutStream goes over the copied bytes. Also when it raises.
//     .NET code that gets this OutStream as an argument or in a Stream variable writes there too, and AL's position stays again.
//   - After a raise of Read or CopyTo every later Read and CopyTo raises too and writes nothing. Read with Count 0 gives 0 on every open decompressing
//     stream, also one that is no gzip and one that raised; after Dispose it raises ObjectDisposed, on a compressing stream InvalidOperation.
//   - The Read that raises leaves the bytes of its call in the array for a wrong CRC32, ISIZE or both and for corrupt data, in a first and in a second
//     member; a header error leaves nothing.
// Not covered: AL using the InStream between two Reads; writing the Blob between two Reads; ReadByte; an array other than Byte[].
// BC versions: 27.5, 28.5, 29.0

dotnet
{
    assembly("mscorlib")
    {
        type("System.IO.MemoryStream"; LtGzbMemoryStream) { }
        type("System.IO.Stream"; LtGzbStream) { }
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

    local procedure Opened(N: Integer; Kind: Text; var Wrapped: Codeunit "Temp Blob"; var InS: InStream; var Unzip: DotNet LtGzbGZipStream)
    var
        Plain: Codeunit "Temp Blob";
        Mode: DotNet LtGzbCompressionMode;
    begin
        Clear(Wrapped);
        Member(N, 'gz', Kind, Plain, Wrapped);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
    end;

    // The error of a call; an InvalidData error by its code alone (its text is asserted above).
    local procedure ShortError(Ok: Boolean): Text
    begin
        if not Ok then
            if GetLastErrorCode() = 'DotNetInvoke:InvalidData' then
                exit('InvalidData');
        exit(ErroredLines(Ok));
    end;

    // One call on a GZipStream: 'read N' (into an array of 40), 'memory' or 'outstream' (CopyTo).
    local procedure Call(var Unzip: DotNet LtGzbGZipStream; What: Text): Text
    var
        Buffer: DotNet LtGzbBytes;
        Memory: DotNet LtGzbMemoryStream;
        Encoding: DotNet LtGzbEncoding;
        Back: Codeunit "Temp Blob";
        OutS: OutStream;
        Count: Integer;
        N: Integer;
        Ok: Boolean;
        Result: Text;
    begin
        ClearLastError();
        case What of
            'memory':
                begin
                    Memory := Memory.MemoryStream();
                    Ok := TryCopyMemory(Unzip, Memory, 0);
                    exit(ShortError(Ok) + ' [' + Encoding.ASCII.GetString(Memory.ToArray()) + ']');
                end;
            'outstream':
                begin
                    Back.CreateOutStream(OutS);
                    Ok := TryCopyOut(Unzip, OutS);
                    Result := ShortError(Ok);
                    if Back.HasValue() then
                        exit(Result + ' [' + BlobText(Back) + ']');
                    exit(Result + ' []');
                end;
        end;
        Evaluate(Count, CopyStr(What, 6));
        if Count > 40 then
            NewArray(Count, Buffer)
        else
            NewArray(40, Buffer);
        Ok := TryRead(Unzip, Buffer, 0, Count, N);
        exit(ShortError(Ok) + ' n=' + Format(N) + ' [' + Show(Buffer) + ']');
    end;

    [Test]
    procedure GZipDotNet_AnotherGZipStreamAfterCopyToOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Compression: Codeunit "Data Compression";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Unzip2: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
        What: Text;
    begin
        Initialize();
        foreach What in 'read 10,memory,outstream'.Split(',') do begin
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Observer.Observe(What + ' first', Call(Unzip, 'outstream'));
            Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
            Observer.Observe(What + ' second', Call(Unzip2, What));
        end;
        Opened(30, 'crc0', Wrapped, InS, Unzip);
        Observer.Observe('raised first', Call(Unzip, 'outstream'));
        Observer.Observe('raised position', Format(InS.Position));
        Opened(30, 'valid', Wrapped, InS, Unzip);
        Back.CreateOutStream(OutS);
        Compression.GZipDecompress(InS, OutS);
        Observer.Observe('data compression position', Format(InS.Position) + ' ' + Format(InS.EOS));
        Observer.Expect('read 10 first', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('read 10 second', 'ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('memory first', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('memory second', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('outstream first', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('outstream second', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised first', 'InvalidData []');
        Observer.Expect('raised position', '1');
        Observer.Expect('data compression position', '1 No');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryDecompress(var InS: InStream; var OutS: OutStream)
    var
        Compression: Codeunit "Data Compression";
    begin
        Compression.GZipDecompress(InS, OutS);
    end;

    [TryFunction]
    local procedure TryReadByte(var InS: InStream; var B: Byte; var Read: Integer)
    begin
        Read := InS.Read(B);
    end;

    [TryFunction]
    local procedure TryState(var InS: InStream; var State: Text)
    begin
        State := Format(InS.Position) + ' ' + Format(InS.EOS) + ' ' + Format(InS.Length > 20);
    end;

    [Test]
    procedure GZipDotNet_TwoGZipStreamsTakingTurns()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Unzip2: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        Kind: Text;
        What: Text;
    begin
        Initialize();
        foreach Kind in 'valid,crc0'.Split(',') do begin
            foreach What in 'outstream,memory,read 10'.Split(',') do begin
                // Both made before either is used.
                Opened(30, Kind, Wrapped, InS, Unzip);
                Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
                Observer.Observe(Kind + ' ' + What + ' made first: one', Call(Unzip, What));
                Observer.Observe(Kind + ' ' + What + ' made first: two', Call(Unzip2, What));
                Observer.Observe(Kind + ' ' + What + ' made first: one again', Call(Unzip, What));
            end;
            // The second one made after the first copied.
            Opened(30, Kind, Wrapped, InS, Unzip);
            Call(Unzip, 'outstream');
            Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
            Observer.Observe(Kind + ' one again after two was made', Call(Unzip, 'outstream'));
            Observer.Observe(Kind + ' two after that', Call(Unzip2, 'outstream'));
            Opened(30, Kind, Wrapped, InS, Unzip);
            Call(Unzip, 'outstream');
            Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
            Call(Unzip2, 'outstream');
            Observer.Observe(Kind + ' one again after two copied', Call(Unzip, 'outstream'));
        end;
        Observer.Expect('valid outstream made first: one', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('valid outstream made first: two', 'ok []');
        Observer.Expect('valid outstream made first: one again', 'ok []');
        Observer.Expect('valid memory made first: one', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('valid memory made first: two', 'ok []');
        Observer.Expect('valid memory made first: one again', 'ok []');
        Observer.Expect('valid read 10 made first: one', 'ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('valid read 10 made first: two', 'ok n=0 [----------------------------------------]');
        Observer.Expect('valid read 10 made first: one again', 'ok n=10 [klmnopqrst------------------------------]');
        Observer.Expect('valid one again after two was made', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('valid two after that', 'ok []');
        Observer.Expect('valid one again after two copied', 'ok []');
        Observer.Expect('crc0 outstream made first: one', 'InvalidData []');
        Observer.Expect('crc0 outstream made first: two', 'ok []');
        Observer.Expect('crc0 outstream made first: one again', 'InvalidData []');
        Observer.Expect('crc0 memory made first: one', 'InvalidData []');
        Observer.Expect('crc0 memory made first: two', 'ok []');
        Observer.Expect('crc0 memory made first: one again', 'InvalidData []');
        Observer.Expect('crc0 read 10 made first: one', 'ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('crc0 read 10 made first: two', 'ok n=0 [----------------------------------------]');
        Observer.Expect('crc0 read 10 made first: one again', 'ok n=10 [klmnopqrst------------------------------]');
        Observer.Expect('crc0 one again after two was made', 'InvalidData []');
        Observer.Expect('crc0 two after that', 'InvalidData []');
        Observer.Expect('crc0 one again after two copied', 'InvalidData []');
        Observer.Verify();
    end;

    // What a use of the InStream gives after a GZipStream on it was used: a new GZipStream, GZipDecompress, or AL's own read.
    local procedure Next(var InS: InStream; What: Text): Text
    var
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        OutS: OutStream;
        B: Byte;
        Read: Integer;
        Ok: Boolean;
        State: Text;
    begin
        ClearLastError();
        Ok := TryState(InS, State);
        State += ' ' + ShortError(Ok) + ' | ';
        case What of
            'decompress':
                begin
                    Back.CreateOutStream(OutS);
                    State += ShortError(TryDecompress(InS, OutS));
                    if Back.HasValue() then
                        exit(State + ' [' + BlobText(Back) + ']');
                    exit(State + ' []');
                end;
            'byte':
                begin
                    State += ShortError(TryReadByte(InS, B, Read));
                    exit(State + ' ' + Format(Read) + ' ' + Format(B));
                end;
            'reset':
                begin
                    InS.ResetPosition();
                    exit(State + Next(InS, 'decompress'));
                end;
        end;
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        exit(State + Call(Unzip, What));
    end;

    [Test]
    procedure GZipDotNet_InStreamAfterDispose()
    var
        Observer: Codeunit "Probe Observer";
        Compression: Codeunit "Data Compression";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        OutS: OutStream;
        First: Text;
        What: Text;
    begin
        Initialize();
        foreach First in 'decompress,outstream'.Split(',') do
            foreach What in 'decompress,outstream,memory,read 10,byte,reset'.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                case First of
                    'decompress':
                        begin
                            Clear(Back);
                            Back.CreateOutStream(OutS);
                            Compression.GZipDecompress(InS, OutS);
                        end;
                    'nothing':
                        Unzip.Dispose();
                    else begin
                        Call(Unzip, First);
                        Unzip.Dispose();
                    end;
                end;
                Observer.Observe(First + ' then ' + What, Next(InS, What));
            end;
        Observer.Expect('decompress then decompress', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('decompress then outstream', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('decompress then memory', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('decompress then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('decompress then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('decompress then reset', '1 No Yes ok | 1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('outstream then decompress', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('outstream then outstream', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('outstream then memory', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('outstream then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('outstream then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('outstream then reset', '1 No Yes ok | 1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_InStreamAfterReadAndDispose()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        First: Text;
        What: Text;
    begin
        Initialize();
        foreach First in 'read 10,memory,nothing'.Split(',') do
            foreach What in 'decompress,outstream,memory,read 10,byte,reset'.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                case First of
                    'nothing':
                        Unzip.Dispose();
                    else begin
                        Call(Unzip, First);
                        Unzip.Dispose();
                    end;
                end;
                Observer.Observe(First + ' then ' + What, Next(InS, What));
            end;
        Observer.Expect('read 10 then decompress', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('read 10 then outstream', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('read 10 then memory', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('read 10 then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('read 10 then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('read 10 then reset', '1 No Yes ok | 1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('memory then decompress', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('memory then outstream', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('memory then memory', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('memory then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('memory then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('memory then reset', '1 No Yes ok | 1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('nothing then decompress', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('nothing then outstream', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('nothing then memory', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('nothing then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('nothing then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('nothing then reset', '1 No Yes ok | 1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_InStreamAfterCopyToWithoutDispose()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        What: Text;
    begin
        Initialize();
        foreach What in 'decompress,outstream,memory,read 10,byte,reset'.Split(',') do begin
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Call(Unzip, 'outstream');
            Observer.Observe('no dispose then ' + What, Next(InS, What));
            Opened(30, 'crc0', Wrapped, InS, Unzip);
            Call(Unzip, 'outstream');
            Observer.Observe('raised then ' + What, Next(InS, What));
        end;
        Observer.Expect('no dispose then decompress', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised then decompress', '1 No Yes ok | InvalidData []');
        Observer.Expect('no dispose then outstream', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised then outstream', '1 No Yes ok | InvalidData []');
        Observer.Expect('no dispose then memory', '1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised then memory', '1 No Yes ok | InvalidData []');
        Observer.Expect('no dispose then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('raised then read 10', '1 No Yes ok | ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('no dispose then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('raised then byte', '1 No Yes ok | ok 1 \u001F');
        Observer.Expect('no dispose then reset', '1 No Yes ok | 1 No Yes ok | ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised then reset', '1 No Yes ok | 1 No Yes ok | InvalidData []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_TargetInUse()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        OutS: OutStream;
        First: Integer;
        Second: Integer;
        Way: Text;
    begin
        Initialize();
        foreach Way in 'copyto,decompress'.Split(',') do begin
            Clear(Back);
            Back.CreateOutStream(OutS);
            OutS.WriteText('<<');
            Opened(12, 'valid', Wrapped, InS, Unzip);
            Fill(Way, Unzip, InS, OutS);
            Observer.Observe(Way + ' after a write', BlobText(Back));
            OutS.WriteText('>');
            Observer.Observe(Way + ' then a write', BlobText(Back));
            for First := 1 to 2 do
                for Second := 1 to 2 do begin
                    Clear(Back);
                    Back.CreateOutStream(OutS);
                    Opened(First * 10, 'valid', Wrapped, InS, Unzip);
                    Fill(Way, Unzip, InS, OutS);
                    Opened(Second * 10 + 1, 'valid', Wrapped, InS, Unzip);
                    Fill(Way, Unzip, InS, OutS);
                    Observer.Observe(Way + ' twice ' + Format(First * 10) + ' ' + Format(Second * 10 + 1), BlobText(Back));
                    OutS.WriteText('>');
                    Observer.Observe(Way + ' twice then a write ' + Format(First * 10) + ' ' + Format(Second * 10 + 1), BlobText(Back));
                end;
            Clear(Back);
            Back.CreateOutStream(OutS);
            Opened(10, 'valid', Wrapped, InS, Unzip);
            Fill(Way, Unzip, InS, OutS);
            Back.CreateOutStream(OutS);
            Opened(3, 'valid', Wrapped, InS, Unzip);
            Fill(Way, Unzip, InS, OutS);
            Observer.Observe(Way + ' into a new OutStream on the same blob', BlobText(Back));
            Clear(Back);
            Back.CreateOutStream(OutS);
            Opened(262144, 'crc0', Wrapped, InS, Unzip);
            Observer.Observe(Way + ' raised', ShortError(TryFill(Way, Unzip, InS, OutS)));
            OutS.WriteText('>');
            Observer.Observe(Way + ' raised then a write', Format(Back.Length()) + ' ' + CopyStr(BlobText(Back), 1, 10));
        end;
        Observer.Expect('copyto after a write', '<<abcdefghijkl');
        Observer.Expect('copyto then a write', '<<>bcdefghijkl');
        Observer.Expect('copyto twice 10 11', 'abcdefghijk');
        Observer.Expect('copyto twice then a write 10 11', '>bcdefghijk');
        Observer.Expect('copyto twice 10 21', 'abcdefghijklmnopqrstu');
        Observer.Expect('copyto twice then a write 10 21', '>bcdefghijklmnopqrstu');
        Observer.Expect('copyto twice 20 11', 'abcdefghijklmnopqrst');
        Observer.Expect('copyto twice then a write 20 11', '>bcdefghijklmnopqrst');
        Observer.Expect('copyto twice 20 21', 'abcdefghijklmnopqrstu');
        Observer.Expect('copyto twice then a write 20 21', '>bcdefghijklmnopqrstu');
        Observer.Expect('copyto into a new OutStream on the same blob', 'abcdefghij');
        Observer.Expect('copyto raised', 'InvalidData');
        Observer.Expect('copyto raised then a write', '131072 >bcdefghij');
        Observer.Expect('decompress after a write', '<<abcdefghijkl');
        Observer.Expect('decompress then a write', '<<>bcdefghijkl');
        Observer.Expect('decompress twice 10 11', 'abcdefghijk');
        Observer.Expect('decompress twice then a write 10 11', '>bcdefghijk');
        Observer.Expect('decompress twice 10 21', 'abcdefghijklmnopqrstu');
        Observer.Expect('decompress twice then a write 10 21', '>bcdefghijklmnopqrstu');
        Observer.Expect('decompress twice 20 11', 'abcdefghijklmnopqrst');
        Observer.Expect('decompress twice then a write 20 11', '>bcdefghijklmnopqrst');
        Observer.Expect('decompress twice 20 21', 'abcdefghijklmnopqrstu');
        Observer.Expect('decompress twice then a write 20 21', '>bcdefghijklmnopqrstu');
        Observer.Expect('decompress into a new OutStream on the same blob', 'abcdefghij');
        Observer.Expect('decompress raised', 'InvalidData');
        Observer.Expect('decompress raised then a write', '131072 >bcdefghij');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryFill(Way: Text; var Unzip: DotNet LtGzbGZipStream; var InS: InStream; var OutS: OutStream)
    begin
        Fill(Way, Unzip, InS, OutS);
    end;

    local procedure Fill(Way: Text; var Unzip: DotNet LtGzbGZipStream; var InS: InStream; var OutS: OutStream)
    var
        Compression: Codeunit "Data Compression";
    begin
        if Way = 'copyto' then
            Unzip.CopyTo(OutS)
        else
            Compression.GZipDecompress(InS, OutS);
    end;

    [Test]
    procedure GZipDotNet_SecondCallAfterCopyTo()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        First: Text;
        Second: Text;
    begin
        Initialize();
        foreach First in 'outstream,memory'.Split(',') do
            foreach Second in 'read 40,read 0,outstream,memory'.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                Call(Unzip, First);
                Observer.Observe(First + ' then ' + Second, Call(Unzip, Second));
                Opened(30, 'crc0', Wrapped, InS, Unzip);
                Call(Unzip, First);
                Observer.Observe('raised ' + First + ' then ' + Second, Call(Unzip, Second));
            end;
        Observer.Expect('outstream then read 40', 'ok n=0 [----------------------------------------]');
        Observer.Expect('raised outstream then read 40', 'InvalidData n=-1 [----------------------------------------]');
        Observer.Expect('outstream then read 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('raised outstream then read 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('outstream then outstream', 'ok []');
        Observer.Expect('raised outstream then outstream', 'InvalidData []');
        Observer.Expect('outstream then memory', 'ok []');
        Observer.Expect('raised outstream then memory', 'InvalidData []');
        Observer.Expect('memory then read 40', 'ok n=0 [----------------------------------------]');
        Observer.Expect('raised memory then read 40', 'InvalidData n=-1 [----------------------------------------]');
        Observer.Expect('memory then read 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('raised memory then read 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('memory then outstream', 'ok []');
        Observer.Expect('raised memory then outstream', 'InvalidData []');
        Observer.Expect('memory then memory', 'ok []');
        Observer.Expect('raised memory then memory', 'InvalidData []');
        Observer.Verify();
    end;

    // One use of the InStream by AL.
    local procedure Touch(var InS: InStream; var Wrapped: Codeunit "Temp Blob"; What: Text)
    var
        B: Byte;
        N: Integer;
    begin
        case What of
            'eos':
                if InS.EOS then;
            'length':
                N := InS.Length;
            'position':
                N := InS.Position;
            'byte':
                InS.Read(B);
            'end':
                while not InS.EOS do
                    InS.Read(B);
            'reset':
                InS.ResetPosition();
            'position 1':
                InS.Position := 1;
            'position 8':
                InS.Position := 8;
            'create':
                Wrapped.CreateInStream(InS);
        end;
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AfterALUsedTheInStream()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Member30: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
        What: Text;
    begin
        Initialize();
        Member(30, 'gz', 'valid', Plain, Member30);
        foreach What in 'eos,length,position,byte,end,reset,position 1,position 8,create'.Split(',') do begin
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Touch(InS, Wrapped, What);
            Observer.Observe('new, then ' + What, Call(Unzip, 'outstream'));
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Call(Unzip, 'outstream');
            Touch(InS, Wrapped, What);
            Observer.Observe('copied, then ' + What, Call(Unzip, 'outstream'));
            Opened(30, 'crc0', Wrapped, InS, Unzip);
            Call(Unzip, 'outstream');
            Touch(InS, Wrapped, What);
            Observer.Observe('raised, then ' + What, Call(Unzip, 'outstream'));
        end;
        // One byte before the member: AL reads it after the GZipStream was made.
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        WriteHex('41', OutS);
        Append(Member30, 0, OutS);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Touch(InS, Wrapped, 'byte');
        Observer.Observe('byte before the member', Call(Unzip, 'outstream'));
        Observer.Observe('byte before the member, again', Call(Unzip, 'outstream'));
        Observer.Expect('new, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised, then eos', 'InvalidData []');
        Observer.Expect('new, then length', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then length', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised, then length', 'InvalidData []');
        Observer.Expect('new, then position', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then position', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised, then position', 'InvalidData []');
        Observer.Expect('new, then byte', 'InvalidData []');
        Observer.Expect('copied, then byte', 'ok []');
        Observer.Expect('raised, then byte', 'InvalidData []');
        Observer.Expect('new, then end', 'ok []');
        Observer.Expect('copied, then end', 'ok []');
        Observer.Expect('raised, then end', 'InvalidData []');
        Observer.Expect('new, then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised, then reset', 'InvalidData []');
        Observer.Expect('new, then position 1', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then position 1', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised, then position 1', 'InvalidData []');
        Observer.Expect('new, then position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('raised, then position 8', 'InvalidData []');
        Observer.Expect('new, then create', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('copied, then create', 'ok []');
        Observer.Expect('raised, then create', 'InvalidData []');
        Observer.Expect('byte before the member', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('byte before the member, again', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AfterDispose()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        First: Text;
    begin
        Initialize();
        foreach First in 'nothing,read 10,memory,outstream'.Split(',') do begin
            Opened(30, 'valid', Wrapped, InS, Unzip);
            if First <> 'nothing' then
                Call(Unzip, First);
            Unzip.Dispose();
            Observer.Observe(First, Call(Unzip, 'outstream'));
        end;
        Observer.Expect('nothing', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed []');
        Observer.Expect('read 10', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed []');
        Observer.Expect('memory', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed []');
        Observer.Expect('outstream', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CallsAfterARaisedRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CallsAfterARaise('read 700', Observer);
        Observer.Expect('data member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('data member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('crc member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('crc member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('name member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('name member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('method member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('method member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('flags member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('flags member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('block member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('block member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('text member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('text member 2', 'ok n=0 []; ok n=0 []; ok []; ok []; ');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CallsAfterARaisedCopyToOutStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CallsAfterARaise('outstream', Observer);
        Observer.Expect('data member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('data member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('crc member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('crc member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('name member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('name member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('method member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('method member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('flags member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('flags member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('block member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('block member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('text member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('text member 2', 'ok n=0 []; ok n=0 []; ok []; ok []; ');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CallsAfterARaisedCopyToMemory()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CallsAfterARaise('memory', Observer);
        Observer.Expect('data member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('data member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('crc member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('crc member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('name member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('name member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('method member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('method member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('flags member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('flags member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('block member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('block member 2', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('text member 1', 'InvalidData n=-1 []; ok n=0 []; InvalidData []; InvalidData []; ');
        Observer.Expect('text member 2', 'ok n=0 []; ok n=0 []; ok []; ok []; ');
        Observer.Verify();
    end;

    // Read, Read with Count 0 and both CopyTo after First raised, each on a new GZipStream; 'text' after a member is a tail and raises nothing.
    local procedure CallsAfterARaise(First: Text; var Observer: Codeunit "Probe Observer")
    var
        Plain: Codeunit "Temp Blob";
        Good: Codeunit "Temp Blob";
        Bad: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
        Cell: Text;
        Second: Text;
        Result: Text;
        Members: Integer;
    begin
        Member(12, 'gz', 'valid', Plain, Good);
        foreach Cell in 'data 1F8B0800000000000000|crc 1F8B0800000000000000|name 1F8B080800000000000041424300|method 1F8B6300000000000000|flags 1F8B0820000000000000|block 1F8B0800000000000000FF|text 41414141414141414141'.Split('|') do
            for Members := 1 to 2 do begin
                HexMember(Cell.Split(' ').Get(2), Cell.StartsWith('data'), Bad);
                Clear(Wrapped);
                Wrapped.CreateOutStream(OutS);
                if Members = 2 then
                    Append(Good, 0, OutS);
                Append(Bad, 0, OutS);
                Result := '';
                foreach Second in 'read 40,read 0,outstream,memory'.Split(',') do begin
                    Wrapped.CreateInStream(InS);
                    Unzip := Unzip.GZipStream(InS, Mode.Decompress);
                    if Members = 2 then
                        if First = 'read 700' then
                            Call(Unzip, First);
                    Call(Unzip, First);
                    Result += Call(Unzip, Second).Replace('--', '') + '; ';
                end;
                Observer.Observe(Cell.Split(' ').Get(1) + ' member ' + Format(Members), Result);
            end;
    end;

    [Test]
    procedure GZipDotNet_Read_CountZeroOnABadStream()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
        What: Text;
    begin
        Initialize();
        foreach What in 'This is not a gzip stream at all.,A,12345'.Split(',') do begin
            Clear(Wrapped);
            Wrapped.CreateOutStream(OutS);
            OutS.WriteText(What);
            Wrapped.CreateInStream(InS);
            Unzip := Unzip.GZipStream(InS, Mode.Decompress);
            Observer.Observe(What + ' count 0', Call(Unzip, 'read 0'));
            Observer.Observe(What + ' count 40', Call(Unzip, 'read 40'));
            Observer.Observe(What + ' count 0 again', Call(Unzip, 'read 0'));
        end;
        HexBlob('1F8B0804', Wrapped);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Observer.Observe('1F8B0804 count 0', Call(Unzip, 'read 0'));
        Observer.Observe('1F8B0804 count 40', Call(Unzip, 'read 40'));
        Opened(30, 'crc0', Wrapped, InS, Unzip);
        Observer.Observe('crc0 count 0', Call(Unzip, 'read 0'));
        Observer.Observe('crc0 count 40', Call(Unzip, 'read 40'));
        Observer.Observe('crc0 count 0 again', Call(Unzip, 'read 0'));
        Observer.Observe('crc0 count 40 again', Call(Unzip, 'read 40'));
        Opened(30, 'valid', Wrapped, InS, Unzip);
        Unzip.Dispose();
        Observer.Observe('disposed count 0', Call(Unzip, 'read 0'));
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        Unzip := Unzip.GZipStream(OutS, Mode.Compress);
        Observer.Observe('compressing count 0', Call(Unzip, 'read 0'));
        Observer.Expect('This is not a gzip stream at all. count 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('This is not a gzip stream at all. count 40', 'InvalidData n=-1 [----------------------------------------]');
        Observer.Expect('This is not a gzip stream at all. count 0 again', 'ok n=0 [----------------------------------------]');
        Observer.Expect('A count 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('A count 40', 'ok n=0 [----------------------------------------]');
        Observer.Expect('A count 0 again', 'ok n=0 [----------------------------------------]');
        Observer.Expect('12345 count 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('12345 count 40', 'InvalidData n=-1 [----------------------------------------]');
        Observer.Expect('12345 count 0 again', 'ok n=0 [----------------------------------------]');
        Observer.Expect('1F8B0804 count 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('1F8B0804 count 40', 'ok n=0 [----------------------------------------]');
        Observer.Expect('crc0 count 0', 'ok n=0 [----------------------------------------]');
        Observer.Expect('crc0 count 40', 'InvalidData n=-1 [abcdefghijklmnopqrstuvwxyzabcd----------]');
        Observer.Expect('crc0 count 0 again', 'ok n=0 [----------------------------------------]');
        Observer.Expect('crc0 count 40 again', 'InvalidData n=-1 [----------------------------------------]');
        Observer.Expect('disposed count 0', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Cannot access a disposed object.\nObject name: ''System.IO.Compression.GZipStream''.|DotNetInvoke:ObjectDisposed n=-1 [----------------------------------------]');
        Observer.Expect('compressing count 0', 'error:A call to System.IO.Compression.GZipStream.Read failed with this message: Reading from the compression stream is not supported.|DotNetInvoke:InvalidOperation n=-1 [----------------------------------------]');
        Observer.Verify();
    end;

    // The Reads until one gives nothing or raises, and what the last one left in the array.
    local procedure LastRead(Wrapped: Codeunit "Temp Blob"; Length: Integer): Text
    var
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        Buffer: DotNet LtGzbBytes;
        InS: InStream;
        Result: Text;
        Left: Text;
        N: Integer;
        Ok: Boolean;
    begin
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        repeat
            NewArray(Length, Buffer);
            ClearLastError();
            Ok := TryRead(Unzip, Buffer, 0, Length, N);
            Result += Format(N) + ',';
        until (N <= 0) or not Ok;
        if StrLen(Result) > 100 then
            Result := CopyStr(Result, 1, 40) + '..' + CopyStr(Result, StrLen(Result) - 19) + ' reads=' + Format(Result.Split(',').Count() - 1);
        Left := Show(Buffer).TrimEnd('-');
        if StrLen(Left) > 40 then
            Left := CopyStr(Left, 1, 20) + '..' + CopyStr(Left, StrLen(Left) - 19);
        exit(ShortError(Ok) + ' ' + Result + ' left=' + Format(StrLen(Show(Buffer).TrimEnd('-'))) + ' [' + Left + ']');
    end;

    [Test]
    procedure GZipDotNet_Read_RaiseArray_Trailer()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Good: Codeunit "Temp Blob";
        Bad: Codeunit "Temp Blob";
        Joined: Codeunit "Temp Blob";
        OutS: OutStream;
        Kind: Text;
    begin
        Initialize();
        Member(12, 'gz', 'valid', Plain, Good);
        foreach Kind in 'crc0,isize0,both0,bothflip'.Split(',') do begin
            Clear(Bad);
            Clear(Joined);
            Member(30, 'gz', Kind, Plain, Bad);
            Joined.CreateOutStream(OutS);
            Append(Good, 0, OutS);
            Append(Bad, 0, OutS);
            Observer.Observe(Kind + ' first member', LastRead(Bad, 40));
            Observer.Observe(Kind + ' first member array 10', LastRead(Bad, 10));
            Observer.Observe(Kind + ' second member', LastRead(Joined, 40));
            Observer.Observe(Kind + ' second member array 10', LastRead(Joined, 10));
        end;
        Clear(Bad);
        Member(262144, 'gz', 'crc0', Plain, Bad);
        Observer.Observe('262144 crc0', LastRead(Bad, 81920));
        Clear(Bad);
        Member(20000, 'stored16384', 'crc0', Plain, Bad);
        Observer.Observe('stored 20000 crc0', LastRead(Bad, 4096));
        Clear(Joined);
        Joined.CreateOutStream(OutS);
        Append(Good, 0, OutS);
        Append(Bad, 0, OutS);
        Observer.Observe('second member stored 20000 crc0', LastRead(Joined, 4096));
        Observer.Expect('crc0 first member', 'InvalidData -1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('crc0 first member array 10', 'InvalidData 10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('crc0 second member', 'InvalidData 12,-1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('crc0 second member array 10', 'InvalidData 10,2,10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('isize0 first member', 'InvalidData -1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('isize0 first member array 10', 'InvalidData 10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('isize0 second member', 'InvalidData 12,-1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('isize0 second member array 10', 'InvalidData 10,2,10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('both0 first member', 'InvalidData -1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('both0 first member array 10', 'InvalidData 10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('both0 second member', 'InvalidData 12,-1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('both0 second member array 10', 'InvalidData 10,2,10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('bothflip first member', 'InvalidData -1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('bothflip first member array 10', 'InvalidData 10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('bothflip second member', 'InvalidData 12,-1, left=30 [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('bothflip second member array 10', 'InvalidData 10,2,10,10,-1, left=10 [uvwxyzabcd]');
        Observer.Expect('262144 crc0', 'InvalidData 81920,81920,81920,-1, left=16384 [abcdefghijklmnopqrst..uvwxyzabcdefghijklmn]');
        Observer.Expect('stored 20000 crc0', 'InvalidData 4096,4081,4096,4096,4096,4091,4096,4096,..6,4091,4096,4096,-1, reads=65 left=90 [cdefghijklmnopqrstuv..uvwxyzabcdefghijklmn]');
        Observer.Expect('second member stored 20000 crc0', 'InvalidData 12,4096,4049,4096,4096,4096,4091,4096,40..6,4091,4096,4096,-1, reads=66 left=122 [wxyzabcdefghijklmnop..uvwxyzabcdefghijklmn]');
        Observer.Verify();
    end;

    local procedure HexBlob(Hex: Text; var Wrapped: Codeunit "Temp Blob")
    var
        OutS: OutStream;
    begin
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        WriteHex(Hex, OutS);
    end;

    local procedure WriteHex(Hex: Text; var OutS: OutStream)
    var
        B: Byte;
        i: Integer;
    begin
        for i := 1 to StrLen(Hex) div 2 do begin
            B := StrPos('0123456789ABCDEF', CopyStr(Hex, i * 2 - 1, 1)) * 16 - 16 + StrPos('0123456789ABCDEF', CopyStr(Hex, i * 2, 1)) - 1;
            OutS.Write(B);
        end;
    end;

    // A member with Head as its header (hex), the deflate data of a 700 byte text (BadData: one byte of it changed) and a trailer of zeros.
    local procedure HexMember(Head: Text; BadData: Boolean; var Wrapped: Codeunit "Temp Blob")
    var
        Helper: Codeunit "GZip Wrap Helper";
        Deflate: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        WriteHex(Head, OutS);
        if BadData then
            Helper.Base64Deflate(BadDeflate(), Deflate)
        else
            Helper.Base64Deflate(GoodDeflate(), Deflate);
        Append(Deflate, 0, OutS);
        WriteHex('0000000000000000', OutS);
    end;

    [Test]
    procedure GZipDotNet_Read_RaiseArray_Data()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Good: Codeunit "Temp Blob";
        Bad: Codeunit "Temp Blob";
        Joined: Codeunit "Temp Blob";
        OutS: OutStream;
        Cell: Text;
        Head: Text;
    begin
        Initialize();
        Member(12, 'gz', 'valid', Plain, Good);
        foreach Cell in 'data 1F8B0800000000000000|crc 1F8B0800000000000000|name 1F8B080800000000000041424300'.Split('|') do begin
            Head := Cell.Split(' ').Get(2);
            HexMember(Head, Cell.StartsWith('data'), Bad);
            Cell := Cell.Split(' ').Get(1);
            Clear(Joined);
            Joined.CreateOutStream(OutS);
            Append(Good, 0, OutS);
            Append(Bad, 0, OutS);
            Observer.Observe(Cell + ' first member', LastRead(Bad, 4096));
            Observer.Observe(Cell + ' first member array 100', LastRead(Bad, 100));
            Observer.Observe(Cell + ' second member', LastRead(Joined, 4096));
            Observer.Observe(Cell + ' second member array 100', LastRead(Joined, 100));
        end;
        Observer.Expect('data first member', 'InvalidData -1, left=245 [query19 stream83 rea..mber7 member26 arrr ]');
        Observer.Expect('data first member array 100', 'InvalidData 100,100,-1, left=45 [1 page47 blob70 coun..mber7 member26 arrr ]');
        Observer.Expect('data second member', 'InvalidData 12,-1, left=245 [query19 stream83 rea..mber7 member26 arrr ]');
        Observer.Expect('data second member array 100', 'InvalidData 12,100,100,-1, left=45 [1 page47 blob70 coun..mber7 member26 arrr ]');
        Observer.Expect('crc first member', 'InvalidData -1, left=700 [query19 stream83 rea.. member23 table36 re]');
        Observer.Expect('crc first member array 100', 'InvalidData 100,100,100,100,100,100,-1, left=100 [ table17 stream70 ta.. member23 table36 re]');
        Observer.Expect('crc second member', 'InvalidData 12,-1, left=700 [query19 stream83 rea.. member23 table36 re]');
        Observer.Expect('crc second member array 100', 'InvalidData 12,100,100,100,100,100,100,-1, left=100 [ table17 stream70 ta.. member23 table36 re]');
        Observer.Expect('name first member', 'InvalidData -1, left=700 [query19 stream83 rea.. member23 table36 re]');
        Observer.Expect('name first member array 100', 'InvalidData 100,100,100,100,100,100,-1, left=100 [ table17 stream70 ta.. member23 table36 re]');
        Observer.Expect('name second member', 'InvalidData 12,-1, left=700 [query19 stream83 rea.. member23 table36 re]');
        Observer.Expect('name second member array 100', 'InvalidData 12,100,100,100,100,100,100,-1, left=100 [ table17 stream70 ta.. member23 table36 re]');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_Read_RaiseArray_Header()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Good: Codeunit "Temp Blob";
        Bad: Codeunit "Temp Blob";
        Joined: Codeunit "Temp Blob";
        OutS: OutStream;
        Cell: Text;
        Head: Text;
    begin
        Initialize();
        Member(12, 'gz', 'valid', Plain, Good);
        foreach Cell in 'method 1F8B6300000000000000|flags 1F8B0820000000000000|headercrc 1F8B08020000000000000000|block 1F8B0800000000000000FF'.Split('|') do begin
            Head := Cell.Split(' ').Get(2);
            HexMember(Head, false, Bad);
            Cell := Cell.Split(' ').Get(1);
            Clear(Joined);
            Joined.CreateOutStream(OutS);
            Append(Good, 0, OutS);
            Append(Bad, 0, OutS);
            Observer.Observe(Cell + ' first member', LastRead(Bad, 4096));
            Observer.Observe(Cell + ' first member array 100', LastRead(Bad, 100));
            Observer.Observe(Cell + ' second member', LastRead(Joined, 4096));
            Observer.Observe(Cell + ' second member array 100', LastRead(Joined, 100));
        end;
        Observer.Expect('method first member', 'InvalidData -1, left=0 []');
        Observer.Expect('method first member array 100', 'InvalidData -1, left=0 []');
        Observer.Expect('method second member', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('method second member array 100', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('flags first member', 'InvalidData -1, left=0 []');
        Observer.Expect('flags first member array 100', 'InvalidData -1, left=0 []');
        Observer.Expect('flags second member', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('flags second member array 100', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('headercrc first member', 'InvalidData -1, left=0 []');
        Observer.Expect('headercrc first member array 100', 'InvalidData -1, left=0 []');
        Observer.Expect('headercrc second member', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('headercrc second member array 100', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('block first member', 'InvalidData -1, left=0 []');
        Observer.Expect('block first member array 100', 'InvalidData -1, left=0 []');
        Observer.Expect('block second member', 'InvalidData 12,-1, left=0 []');
        Observer.Expect('block second member array 100', 'InvalidData 12,-1, left=0 []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_InStreamCreatedAgain()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Other: Codeunit "Temp Blob";
        Plain: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        What: Text;
    begin
        Initialize();
        Member(7, 'gz', 'valid', Plain, Other);
        foreach What in 'read 10,memory,outstream'.Split(',') do begin
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Wrapped.CreateInStream(InS);
            Observer.Observe('same blob ' + What, Call(Unzip, What));
            Observer.Observe('same blob ' + What + ' position', Format(InS.Position));
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Call(Unzip, 'read 10');
            Wrapped.CreateInStream(InS);
            Observer.Observe('same blob after a read ' + What, Call(Unzip, What));
            Opened(30, 'valid', Wrapped, InS, Unzip);
            Other.CreateInStream(InS);
            Observer.Observe('other blob ' + What, Call(Unzip, What));
        end;
        Observer.Expect('same blob read 10', 'ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('same blob read 10 position', '1');
        Observer.Expect('same blob after a read read 10', 'ok n=10 [klmnopqrst------------------------------]');
        Observer.Expect('other blob read 10', 'ok n=10 [abcdefghij------------------------------]');
        Observer.Expect('same blob memory', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('same blob memory position', '1');
        Observer.Expect('same blob after a read memory', 'ok [klmnopqrstuvwxyzabcd]');
        Observer.Expect('other blob memory', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('same blob outstream', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('same blob outstream position', '1');
        Observer.Expect('same blob after a read outstream', 'ok [klmnopqrstuvwxyzabcd]');
        Observer.Expect('other blob outstream', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Verify();
    end;

    local procedure GoodDeflate(): Text
    begin
        exit('XVJbksIwDLuKj9A8HR+n3U2ZnYEthPaDPT3GD3aGr4IjyZKS29HHIxDc99HnS0vAn2+C5VjXPkKE2+scs4xrhut86hmW87aU4hwZhmCcoliMgooNtnW9971NcOmXpQ/0bzZ+FX7xlQj7vJx7SXD6+7lWEhlMOsVgcjHpPJtaC2oNdTzB13b87u1jZ6wwjzE/Gv6blYCFDFGaDpKm4jUiRKQhPQQfq0BNiqekyqkaQn1XLykGxXHTgitadCsCI/eDJpdtb/Z8vOdt8MXguqWQ6klVCO0f6WmLXg++7akuWY9Zb4vzy162qYSQlYCSm5rqBaOnYLHKpDAu5nVbBW3OF6CEzwFNNsjFHdj70cJiFKHo/viHvDwPEu0hcJDRnw==');
    end;

    local procedure BadDeflate(): Text
    begin
        exit('XVJbksIwDLuKj9A8HR+n3U2ZnYEthPaDPT3GD3aGr4IjyZKS29HHIxDc99HnS0vAn2+C5VjXPkKE2+scs4xrhut86hmW87aU4hwZhmCcoliMgooNtnW9971NcOmXpQ/0bzZ+FX7xlQj7vJx7SXD6+7lWEhlMOsVgcjHpPJtaC2oNdTzB13b87u1jZ6wwjzHAGv6blYCFDFGaDpKm4jUiRKQhPQQfq0BNiqekyqkaQn1XLykGxXHTgitadCsCI/eDJpdtb/Z8vOdt8MXguqWQ6klVCO0f6WmLXg++7akuWY9Zb4vzy162qYSQlYCSm5rqBaOnYLHKpDAu5nVbBW3OF6CEzwFNNsjFHdj70cJiFKHo/viHvDwPEu0hcJDRnw==');
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AfterPositionSet()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        Position: Integer;
        Again: Boolean;
        B: Byte;
    begin
        Initialize();
        foreach Again in FalseTrue() do
            foreach Position in PositionsToSet() do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                if Again then
                    Call(Unzip, 'outstream');
                InS.Position := Position;
                Observer.Observe(Format(Again) + ' ' + Format(Position), Call(Unzip, 'outstream'));
                Observer.Observe(Format(Again) + ' ' + Format(Position) + ' position after', Format(InS.Position));
                Opened(30, 'valid', Wrapped, InS, Unzip);
                if Again then
                    Call(Unzip, 'outstream');
                InS.Position := Position;
                if InS.EOS then;
                Observer.Observe(Format(Again) + ' ' + Format(Position) + ' then eos', Call(Unzip, 'outstream'));
                Opened(30, 'valid', Wrapped, InS, Unzip);
                InS.Read(B);
                InS.Read(B);
                if Again then
                    Call(Unzip, 'outstream');
                InS.Position := Position;
                Observer.Observe(Format(Again) + ' ' + Format(Position) + ' after two bytes', Call(Unzip, 'outstream'));
            end;
        Observer.Expect('No 1', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No 1 position after', '1');
        Observer.Expect('No 1 then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No 1 after two bytes', 'InvalidData []');
        Observer.Expect('No 2', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No 2 position after', '2');
        Observer.Expect('No 2 then eos', 'InvalidData []');
        Observer.Expect('No 2 after two bytes', 'InvalidData []');
        Observer.Expect('No 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No 8 position after', '8');
        Observer.Expect('No 8 then eos', 'InvalidData []');
        Observer.Expect('No 8 after two bytes', 'InvalidData []');
        Observer.Expect('No 25', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No 25 position after', '25');
        Observer.Expect('No 25 then eos', 'InvalidData []');
        Observer.Expect('No 25 after two bytes', 'InvalidData []');
        Observer.Expect('Yes 1', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes 1 position after', '1');
        Observer.Expect('Yes 1 then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes 1 after two bytes', 'InvalidData []');
        Observer.Expect('Yes 2', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes 2 position after', '2');
        Observer.Expect('Yes 2 then eos', 'ok []');
        Observer.Expect('Yes 2 after two bytes', 'InvalidData []');
        Observer.Expect('Yes 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes 8 position after', '8');
        Observer.Expect('Yes 8 then eos', 'ok []');
        Observer.Expect('Yes 8 after two bytes', 'InvalidData []');
        Observer.Expect('Yes 25', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes 25 position after', '25');
        Observer.Expect('Yes 25 then eos', 'ok []');
        Observer.Expect('Yes 25 after two bytes', 'InvalidData []');
        Observer.Verify();
    end;

    local procedure FalseTrue() Result: List of [Boolean]
    begin
        Result.Add(false);
        Result.Add(true);
    end;

    local procedure PositionsToSet() Result: List of [Integer]
    begin
        Result.Add(1);
        Result.Add(2);
        Result.Add(8);
        Result.Add(25);
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AnotherInStreamOnTheBlob()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Other: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        InS2: InStream;
        Target: Text;
        When: Text;
        B: Byte;
    begin
        Initialize();
        Member(7, 'gz', 'valid', Plain, Other);
        foreach Target in 'kept,same,other'.Split(',') do
            foreach When in 'before,after,another stream before,another stream after'.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                if When = 'before' then
                    InS.Read(B);
                if When = 'another stream before' then begin
                    Wrapped.CreateInStream(InS2);
                    InS2.Read(B);
                end;
                case Target of
                    'same':
                        Wrapped.CreateInStream(InS);
                    'other':
                        Other.CreateInStream(InS);
                end;
                if When = 'after' then
                    InS.Read(B);
                if When = 'another stream after' then begin
                    Wrapped.CreateInStream(InS2);
                    InS2.Read(B);
                end;
                Observer.Observe(Target + ' ' + When, Call(Unzip, 'outstream'));
                Observer.Observe(Target + ' ' + When + ' position after', Format(InS.Position));
            end;
        Observer.Expect('kept before', 'InvalidData []');
        Observer.Expect('kept before position after', '2');
        Observer.Expect('kept after', 'InvalidData []');
        Observer.Expect('kept after position after', '2');
        Observer.Expect('kept another stream before', 'InvalidData []');
        Observer.Expect('kept another stream before position after', '1');
        Observer.Expect('kept another stream after', 'InvalidData []');
        Observer.Expect('kept another stream after position after', '1');
        Observer.Expect('same before', 'InvalidData []');
        Observer.Expect('same before position after', '1');
        Observer.Expect('same after', 'InvalidData []');
        Observer.Expect('same after position after', '2');
        Observer.Expect('same another stream before', 'InvalidData []');
        Observer.Expect('same another stream before position after', '1');
        Observer.Expect('same another stream after', 'InvalidData []');
        Observer.Expect('same another stream after position after', '1');
        Observer.Expect('other before', 'InvalidData []');
        Observer.Expect('other before position after', '1');
        Observer.Expect('other after', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('other after position after', '2');
        Observer.Expect('other another stream before', 'InvalidData []');
        Observer.Expect('other another stream before position after', '1');
        Observer.Expect('other another stream after', 'InvalidData []');
        Observer.Expect('other another stream after position after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_BlobWrittenBetween()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Good: Codeunit "Temp Blob";
        Long: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        OutS: OutStream;
        Copied: Boolean;
    begin
        Initialize();
        Member(40, 'stored16384', 'valid', Plain, Long);
        foreach Copied in FalseTrue() do begin
            // Another member over the start of the Blob.
            Opened(30, 'valid', Wrapped, InS, Unzip);
            if Copied then
                Call(Unzip, 'outstream');
            Wrapped.CreateOutStream(OutS);
            Append(Long, 0, OutS);
            Observer.Observe(Format(Copied) + ' start written', Call(Unzip, 'outstream'));
            // A member after the end.
            Opened(30, 'valid', Wrapped, InS, Unzip);
            if Copied then
                Call(Unzip, 'outstream');
            Clear(Good);
            Member(30, 'gz', 'valid', Plain, Good);
            Wrapped.CreateOutStream(OutS);
            Append(Good, 0, OutS);
            Append(Long, 0, OutS);
            Observer.Observe(Format(Copied) + ' member appended', Call(Unzip, 'outstream'));
            Observer.Observe(Format(Copied) + ' member appended, again', Call(Unzip, 'outstream'));
        end;
        Observer.Expect('No start written', 'ok []');
        Observer.Expect('No member appended', 'ok []');
        Observer.Expect('No member appended, again', 'ok []');
        Observer.Expect('Yes start written', 'ok []');
        Observer.Expect('Yes member appended', 'ok []');
        Observer.Expect('Yes member appended, again', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AfterAnotherRaisedPartWay()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Plain: Codeunit "Temp Blob";
        Good: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Unzip2: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
        Ok: Boolean;
        N: Integer;
    begin
        Initialize();
        for N := 1 to 3 do begin
            Opened(N * 131072, 'crc0', Wrapped, InS, Unzip);
            Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
            Clear(Back);
            Back.CreateOutStream(OutS);
            Ok := TryCopyOut(Unzip, OutS);
            Observer.Observe('one ' + Format(N), ShortError(Ok) + ' ' + Format(Back.Length()));
            Clear(Back);
            Back.CreateOutStream(OutS);
            ClearLastError();
            Ok := TryCopyOut(Unzip2, OutS);
            Observer.Observe('two ' + Format(N), ShortError(Ok) + ' ' + Format(Back.Length()));
        end;
        BigStored(Wrapped);
        Observer.Observe('stored length above the buffer', Format(Wrapped.Length() > 131072));
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
        Clear(Back);
        Back.CreateOutStream(OutS);
        ClearLastError();
        Ok := TryCopyOut(Unzip, OutS);
        Observer.Observe('stored one', ShortError(Ok) + ' ' + Format(Back.Length()));
        Clear(Back);
        Back.CreateOutStream(OutS);
        ClearLastError();
        Ok := TryCopyOut(Unzip2, OutS);
        Observer.Observe('stored two', ShortError(Ok) + ' ' + Format(Back.Length()));
        // The first chunk raises and more than one chunk follows.
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        for N := 1 to 20000 do
            OutS.WriteText('no gzip at all');
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
        Observer.Observe('text one', Call(Unzip, 'outstream'));
        Observer.Observe('text two', Call(Unzip2, 'outstream'));
        // One buffer of text, then a member.
        Clear(Wrapped);
        Wrapped.CreateOutStream(OutS);
        for N := 1 to 16384 do
            OutS.WriteText('no gzip!');
        Member(30, 'gz', 'valid', Plain, Good);
        Append(Good, 0, OutS);
        Wrapped.CreateInStream(InS);
        Unzip := Unzip.GZipStream(InS, Mode.Decompress);
        Unzip2 := Unzip2.GZipStream(InS, Mode.Decompress);
        Observer.Observe('text then a member one', Call(Unzip, 'outstream'));
        Observer.Observe('text then a member two', Call(Unzip2, 'outstream'));
        Observer.Observe('text then a member one again', Call(Unzip, 'outstream'));
        Observer.Expect('one 1', 'InvalidData 0');
        Observer.Expect('two 1', 'ok 0');
        Observer.Expect('one 2', 'InvalidData 131072');
        Observer.Expect('two 2', 'ok 0');
        Observer.Expect('one 3', 'InvalidData 262144');
        Observer.Expect('two 3', 'ok 0');
        Observer.Expect('stored length above the buffer', 'Yes');
        Observer.Expect('stored one', 'InvalidData 262054');
        Observer.Expect('stored two', 'ok 0');
        Observer.Expect('text one', 'InvalidData []');
        Observer.Expect('text two', 'InvalidData []');
        Observer.Expect('text then a member one', 'InvalidData []');
        Observer.Expect('text then a member two', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('text then a member one again', 'InvalidData []');
        Observer.Verify();
    end;

    // A member of stored blocks with a wrong CRC32, longer than the copy buffer.
    local procedure BigStored(var Wrapped: Codeunit "Temp Blob")
    var
        Plain: Codeunit "Temp Blob";
    begin
        Clear(Wrapped);
        Member(262144, 'stored16384', 'crc0', Plain, Wrapped);
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_ThenDotNetWrites()
    var
        Observer: Codeunit "Probe Observer";
        Wrapped: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Memory: DotNet LtGzbMemoryStream;
        Stream: DotNet LtGzbStream;
        Encoding: DotNet LtGzbEncoding;
        InS: InStream;
        OutS: OutStream;
        Before: Text;
        After: Text;
    begin
        Initialize();
        foreach Before in ',<<'.Split(',') do
            foreach After in ',>,>>>>>>>>>>>>'.Split(',') do begin
                Clear(Back);
                Back.CreateOutStream(OutS);
                if Before <> '' then
                    OutS.WriteText(Before);
                Opened(12, 'valid', Wrapped, InS, Unzip);
                Unzip.CopyTo(OutS);
                if After <> '' then
                    OutS.WriteText(After);
                Memory := Memory.MemoryStream(Encoding.ASCII.GetBytes('XYZ'));
                Memory.CopyTo(OutS);
                Observer.Observe('argument [' + Before + '] [' + After + ']', BlobText(Back));
                OutS.WriteText('!');
                Observer.Observe('argument [' + Before + '] [' + After + '] then a write', BlobText(Back));
                Clear(Back);
                Back.CreateOutStream(OutS);
                if Before <> '' then
                    OutS.WriteText(Before);
                Opened(12, 'valid', Wrapped, InS, Unzip);
                Unzip.CopyTo(OutS);
                if After <> '' then
                    OutS.WriteText(After);
                Stream := OutS;
                Stream.Write(Encoding.ASCII.GetBytes('XYZ'), 0, 3);
                Observer.Observe('variable [' + Before + '] [' + After + ']', BlobText(Back));
                OutS.WriteText('!');
                Observer.Observe('variable [' + Before + '] [' + After + '] then a write', BlobText(Back));
            end;
        Observer.Expect('argument [] []', 'XYZdefghijkl');
        Observer.Expect('argument [] [] then a write', '!YZdefghijkl');
        Observer.Expect('variable [] []', 'XYZdefghijkl');
        Observer.Expect('variable [] [] then a write', '!YZdefghijkl');
        Observer.Expect('argument [] [>]', '>XYZefghijkl');
        Observer.Expect('argument [] [>] then a write', '>!YZefghijkl');
        Observer.Expect('variable [] [>]', '>XYZefghijkl');
        Observer.Expect('variable [] [>] then a write', '>!YZefghijkl');
        Observer.Expect('argument [] [>>>>>>>>>>>>]', '>>>>>>>>>>>>XYZ');
        Observer.Expect('argument [] [>>>>>>>>>>>>] then a write', '>>>>>>>>>>>>!YZ');
        Observer.Expect('variable [] [>>>>>>>>>>>>]', '>>>>>>>>>>>>XYZ');
        Observer.Expect('variable [] [>>>>>>>>>>>>] then a write', '>>>>>>>>>>>>!YZ');
        Observer.Expect('argument [<<] []', '<<XYZdefghijkl');
        Observer.Expect('argument [<<] [] then a write', '<<!YZdefghijkl');
        Observer.Expect('variable [<<] []', '<<XYZdefghijkl');
        Observer.Expect('variable [<<] [] then a write', '<<!YZdefghijkl');
        Observer.Expect('argument [<<] [>]', '<<>XYZefghijkl');
        Observer.Expect('argument [<<] [>] then a write', '<<>!YZefghijkl');
        Observer.Expect('variable [<<] [>]', '<<>XYZefghijkl');
        Observer.Expect('variable [<<] [>] then a write', '<<>!YZefghijkl');
        Observer.Expect('argument [<<] [>>>>>>>>>>>>]', '<<>>>>>>>>>>>>XYZ');
        Observer.Expect('argument [<<] [>>>>>>>>>>>>] then a write', '<<>>>>>>>>>>>>!YZ');
        Observer.Expect('variable [<<] [>>>>>>>>>>>>]', '<<>>>>>>>>>>>>XYZ');
        Observer.Expect('variable [<<] [>>>>>>>>>>>>] then a write', '<<>>>>>>>>>>>>!YZ');
        Observer.Verify();
    end;

    // 'other ...' is a call on another InStream of the Blob, made in the call unless it goes on with the one of the call before.
    local procedure Touch2(var InS: InStream; var InS2: InStream; var Wrapped: Codeunit "Temp Blob"; What: Text)
    var
        Encoding: DotNet LtGzbEncoding;
        Memory: DotNet LtGzbMemoryStream;
        Value: Text;
        Step: Text;
    begin
        foreach Step in What.Split(' then ') do
            case true of
                Step = 'text':
                    InS.ReadText(Value);
                Step = 'to memory':
                    begin
                        Memory := Memory.MemoryStream();
                        CopyStream(Memory, InS);
                    end;
                Step.StartsWith('other '):
                    begin
                        Wrapped.CreateInStream(InS2);
                        if Step <> 'other create' then
                            Touch2(InS2, InS2, Wrapped, CopyStr(Step, 7));
                    end;
                Step.StartsWith('same other '):
                    Touch2(InS2, InS2, Wrapped, CopyStr(Step, 12));
                else
                    Touch(InS, Wrapped, Step);
            end;
    end;

    // CopyTo(OutStream) as the first call and after another one, with calls on the InStreams of the Blob before it.
    local procedure Calls(var Observer: Codeunit "Probe Observer"; Whats: Text)
    var
        Wrapped: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        InS2: InStream;
        Copied: Boolean;
        What: Text;
    begin
        foreach Copied in FalseTrue() do
            foreach What in Whats.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                if Copied then
                    Call(Unzip, 'outstream');
                Touch2(InS, InS2, Wrapped, What);
                Observer.Observe(Format(Copied) + ' ' + What, Call(Unzip, 'outstream'));
                Observer.Observe(Format(Copied) + ' ' + What + ', again', Call(Unzip, 'outstream'));
            end;
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AfterResetPosition()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Calls(Observer, 'byte then byte then reset,byte then byte then reset then eos,byte then byte then reset then reset,byte then byte then position 1 then reset,position 8 then reset,position 8 then position 1,position 8 then position 8,end then reset');
        Observer.Expect('No byte then byte then reset', 'InvalidData []');
        Observer.Expect('No byte then byte then reset, again', 'InvalidData []');
        Observer.Expect('No byte then byte then reset then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No byte then byte then reset then eos, again', 'ok []');
        Observer.Expect('No byte then byte then reset then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No byte then byte then reset then reset, again', 'ok []');
        Observer.Expect('No byte then byte then position 1 then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No byte then byte then position 1 then reset, again', 'ok []');
        Observer.Expect('No position 8 then reset', 'InvalidData []');
        Observer.Expect('No position 8 then reset, again', 'InvalidData []');
        Observer.Expect('No position 8 then position 1', 'InvalidData []');
        Observer.Expect('No position 8 then position 1, again', 'InvalidData []');
        Observer.Expect('No position 8 then position 8', 'InvalidData []');
        Observer.Expect('No position 8 then position 8, again', 'InvalidData []');
        Observer.Expect('No end then reset', 'ok []');
        Observer.Expect('No end then reset, again', 'ok []');
        Observer.Expect('Yes byte then byte then reset', 'ok []');
        Observer.Expect('Yes byte then byte then reset, again', 'ok []');
        Observer.Expect('Yes byte then byte then reset then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes byte then byte then reset then eos, again', 'ok []');
        Observer.Expect('Yes byte then byte then reset then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes byte then byte then reset then reset, again', 'ok []');
        Observer.Expect('Yes byte then byte then position 1 then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes byte then byte then position 1 then reset, again', 'ok []');
        Observer.Expect('Yes position 8 then reset', 'ok []');
        Observer.Expect('Yes position 8 then reset, again', 'ok []');
        Observer.Expect('Yes position 8 then position 1', 'ok []');
        Observer.Expect('Yes position 8 then position 1, again', 'ok []');
        Observer.Expect('Yes position 8 then position 8', 'ok []');
        Observer.Expect('Yes position 8 then position 8, again', 'ok []');
        Observer.Expect('Yes end then reset', 'ok []');
        Observer.Expect('Yes end then reset, again', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AnotherInStreamUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Calls(Observer, 'other create,other eos,other length,other position,other reset,other position 1,other position 8,other byte,other end,other text,other to memory');
        Observer.Expect('No other create', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other create, again', 'ok []');
        Observer.Expect('No other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other eos, again', 'ok []');
        Observer.Expect('No other length', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other length, again', 'ok []');
        Observer.Expect('No other position', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other position, again', 'ok []');
        Observer.Expect('No other reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other reset, again', 'ok []');
        Observer.Expect('No other position 1', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other position 1, again', 'ok []');
        Observer.Expect('No other position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other position 8, again', 'ok []');
        Observer.Expect('No other byte', 'InvalidData []');
        Observer.Expect('No other byte, again', 'InvalidData []');
        Observer.Expect('No other end', 'ok []');
        Observer.Expect('No other end, again', 'ok []');
        Observer.Expect('No other text', 'InvalidData []');
        Observer.Expect('No other text, again', 'InvalidData []');
        Observer.Expect('No other to memory', 'ok []');
        Observer.Expect('No other to memory, again', 'ok []');
        Observer.Expect('Yes other create', 'ok []');
        Observer.Expect('Yes other create, again', 'ok []');
        Observer.Expect('Yes other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other eos, again', 'ok []');
        Observer.Expect('Yes other length', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other length, again', 'ok []');
        Observer.Expect('Yes other position', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other position, again', 'ok []');
        Observer.Expect('Yes other reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other reset, again', 'ok []');
        Observer.Expect('Yes other position 1', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other position 1, again', 'ok []');
        Observer.Expect('Yes other position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other position 8, again', 'ok []');
        Observer.Expect('Yes other byte', 'ok []');
        Observer.Expect('Yes other byte, again', 'ok []');
        Observer.Expect('Yes other end', 'ok []');
        Observer.Expect('Yes other end, again', 'ok []');
        Observer.Expect('Yes other text', 'ok []');
        Observer.Expect('Yes other text, again', 'ok []');
        Observer.Expect('Yes other to memory', 'ok []');
        Observer.Expect('Yes other to memory, again', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AnotherInStreamUsedTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Calls(Observer, 'other position 8 then same other eos,other byte then same other reset,other byte then same other reset then same other eos,other byte then other eos');
        Observer.Expect('No other position 8 then same other eos', 'InvalidData []');
        Observer.Expect('No other position 8 then same other eos, again', 'InvalidData []');
        Observer.Expect('No other byte then same other reset', 'InvalidData []');
        Observer.Expect('No other byte then same other reset, again', 'InvalidData []');
        Observer.Expect('No other byte then same other reset then same other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then same other reset then same other eos, again', 'ok []');
        Observer.Expect('No other byte then other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then other eos, again', 'ok []');
        Observer.Expect('Yes other position 8 then same other eos', 'ok []');
        Observer.Expect('Yes other position 8 then same other eos, again', 'ok []');
        Observer.Expect('Yes other byte then same other reset', 'ok []');
        Observer.Expect('Yes other byte then same other reset, again', 'ok []');
        Observer.Expect('Yes other byte then same other reset then same other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then same other reset then same other eos, again', 'ok []');
        Observer.Expect('Yes other byte then other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then other eos, again', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AnotherInStreamThenTheFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Calls(Observer, 'other byte then eos,other byte then length,other byte then position,other byte then position 8,other byte then reset,other byte then byte,byte then other eos,byte then other byte then eos');
        Observer.Expect('No other byte then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then eos, again', 'ok []');
        Observer.Expect('No other byte then length', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then length, again', 'ok []');
        Observer.Expect('No other byte then position', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then position, again', 'ok []');
        Observer.Expect('No other byte then position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then position 8, again', 'ok []');
        Observer.Expect('No other byte then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No other byte then reset, again', 'ok []');
        Observer.Expect('No other byte then byte', 'InvalidData []');
        Observer.Expect('No other byte then byte, again', 'InvalidData []');
        Observer.Expect('No byte then other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No byte then other eos, again', 'ok []');
        Observer.Expect('No byte then other byte then eos', 'InvalidData []');
        Observer.Expect('No byte then other byte then eos, again', 'InvalidData []');
        Observer.Expect('Yes other byte then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then eos, again', 'ok []');
        Observer.Expect('Yes other byte then length', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then length, again', 'ok []');
        Observer.Expect('Yes other byte then position', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then position, again', 'ok []');
        Observer.Expect('Yes other byte then position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then position 8, again', 'ok []');
        Observer.Expect('Yes other byte then reset', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes other byte then reset, again', 'ok []');
        Observer.Expect('Yes other byte then byte', 'ok []');
        Observer.Expect('Yes other byte then byte, again', 'ok []');
        Observer.Expect('Yes byte then other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes byte then other eos, again', 'ok []');
        Observer.Expect('Yes byte then other byte then eos', 'ok []');
        Observer.Expect('Yes byte then other byte then eos, again', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_BlobWrittenThenAUse()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Long: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        InS2: InStream;
        OutS: OutStream;
        Copied: Boolean;
        What: Text;
    begin
        Initialize();
        Member(40, 'stored16384', 'valid', Plain, Long);
        foreach Copied in FalseTrue() do begin
            foreach What in ',eos,length,position,byte,reset,position 1,position 8,position 1 then eos,create,create then eos,other create,other eos,other byte,other byte then eos'.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                if Copied then
                    Call(Unzip, 'outstream');
                Wrapped.CreateOutStream(OutS);
                Append(Long, 0, OutS);
                if What <> '' then
                    Touch2(InS, InS2, Wrapped, What);
                Observer.Observe(Format(Copied) + ' ' + What, Call(Unzip, 'outstream'));
            end;
        end;
        Observer.Expect('No ', 'ok []');
        Observer.Expect('No eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No length', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No position', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No byte', 'InvalidData []');
        Observer.Expect('No reset', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No position 1', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No position 1 then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No create', 'ok []');
        Observer.Expect('No create then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No other create', 'ok []');
        Observer.Expect('No other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No other byte', 'InvalidData []');
        Observer.Expect('No other byte then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes ', 'ok []');
        Observer.Expect('Yes eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes length', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes position', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes byte', 'ok []');
        Observer.Expect('Yes reset', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes position 1', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes position 8', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes position 1 then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes create', 'ok []');
        Observer.Expect('Yes create then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes other create', 'ok []');
        Observer.Expect('Yes other eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes other byte', 'ok []');
        Observer.Expect('Yes other byte then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_AUseThenBlobWritten()
    var
        Observer: Codeunit "Probe Observer";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Long: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        InS: InStream;
        InS2: InStream;
        OutS: OutStream;
        Copied: Boolean;
        What: Text;
    begin
        Initialize();
        Member(40, 'stored16384', 'valid', Plain, Long);
        foreach Copied in FalseTrue() do begin
            foreach What in 'eos,byte,position 8,other eos,other byte'.Split(',') do begin
                Opened(30, 'valid', Wrapped, InS, Unzip);
                if Copied then
                    Call(Unzip, 'outstream');
                Touch2(InS, InS2, Wrapped, What);
                Wrapped.CreateOutStream(OutS);
                Append(Long, 0, OutS);
                Observer.Observe(Format(Copied) + ' ' + What + ' before the write', Call(Unzip, 'outstream'));
                if InS.EOS then;
                Observer.Observe(Format(Copied) + ' ' + What + ' before the write, eos after', Call(Unzip, 'outstream'));
            end;
            Opened(30, 'valid', Wrapped, InS, Unzip);
            if Copied then
                Call(Unzip, 'outstream');
            Wrapped.CreateOutStream(OutS);
            Observer.Observe(Format(Copied) + ' only created', Call(Unzip, 'outstream'));
            Opened(30, 'valid', Wrapped, InS, Unzip);
            if Copied then
                Call(Unzip, 'outstream');
            Wrapped.CreateOutStream(OutS);
            OutS.WriteText('no');
            Observer.Observe(Format(Copied) + ' a text written', Call(Unzip, 'outstream'));
        end;
        Observer.Expect('No eos before the write', 'ok []');
        Observer.Expect('No eos before the write, eos after', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No byte before the write', 'ok []');
        Observer.Expect('No byte before the write, eos after', 'InvalidData []');
        Observer.Expect('No position 8 before the write', 'ok []');
        Observer.Expect('No position 8 before the write, eos after', 'InvalidData []');
        Observer.Expect('No other eos before the write', 'ok []');
        Observer.Expect('No other eos before the write, eos after', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No other byte before the write', 'ok []');
        Observer.Expect('No other byte before the write, eos after', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No only created', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No a text written', 'InvalidData []');
        Observer.Expect('Yes eos before the write', 'ok []');
        Observer.Expect('Yes eos before the write, eos after', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes byte before the write', 'ok []');
        Observer.Expect('Yes byte before the write, eos after', 'ok []');
        Observer.Expect('Yes position 8 before the write', 'ok []');
        Observer.Expect('Yes position 8 before the write, eos after', 'ok []');
        Observer.Expect('Yes other eos before the write', 'ok []');
        Observer.Expect('Yes other eos before the write, eos after', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes other byte before the write', 'ok []');
        Observer.Expect('Yes other byte before the write, eos after', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes only created', 'ok []');
        Observer.Expect('Yes a text written', 'ok []');
        Observer.Verify();
    end;

    [Test]
    procedure GZipDotNet_CopyToOutStream_BlobFieldStoredAndLoaded()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Blob";
        Plain: Codeunit "Temp Blob";
        Wrapped: Codeunit "Temp Blob";
        Long: Codeunit "Temp Blob";
        Unzip: DotNet LtGzbGZipStream;
        Mode: DotNet LtGzbCompressionMode;
        InS: InStream;
        OutS: OutStream;
        Copied: Boolean;
        What: Text;
        N: Integer;
    begin
        Initialize();
        Member(40, 'stored16384', 'valid', Plain, Long);
        foreach Copied in FalseTrue() do
            foreach What in 'modify,calcfields,modify then calcfields,get then calcfields,write,write then modify,write then modify then calcfields,write then calcfields'.Split(',') do begin
                N += 1;
                Clear(Row);
                Row.Code := Format(N);
                Clear(Plain);
                Clear(Wrapped);
                Member(30, 'gz', 'valid', Plain, Wrapped);
                Row.Data.CreateOutStream(OutS);
                Append(Wrapped, 0, OutS);
                Row.Insert(false);
                Row.Data.CreateInStream(InS);
                Unzip := Unzip.GZipStream(InS, Mode.Decompress);
                if Copied then
                    Call(Unzip, 'outstream');
                RowSteps(Row, Long, What);
                Observer.Observe(Format(Copied) + ' ' + What, Call(Unzip, 'outstream'));
                if InS.EOS then;
                Observer.Observe(Format(Copied) + ' ' + What + ', then eos', Call(Unzip, 'outstream'));
            end;
        Observer.Expect('No modify', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No modify, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No calcfields', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No modify then calcfields', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No modify then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No get then calcfields', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No get then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('No write', 'ok []');
        Observer.Expect('No write, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No write then modify', 'ok []');
        Observer.Expect('No write then modify, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No write then modify then calcfields', 'ok []');
        Observer.Expect('No write then modify then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('No write then calcfields', 'ok []');
        Observer.Expect('No write then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes modify', 'ok []');
        Observer.Expect('Yes modify, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes calcfields', 'ok []');
        Observer.Expect('Yes calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes modify then calcfields', 'ok []');
        Observer.Expect('Yes modify then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes get then calcfields', 'ok []');
        Observer.Expect('Yes get then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Expect('Yes write', 'ok []');
        Observer.Expect('Yes write, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes write then modify', 'ok []');
        Observer.Expect('Yes write then modify, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes write then modify then calcfields', 'ok []');
        Observer.Expect('Yes write then modify then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcdefghijklmn]');
        Observer.Expect('Yes write then calcfields', 'ok []');
        Observer.Expect('Yes write then calcfields, then eos', 'ok [abcdefghijklmnopqrstuvwxyzabcd]');
        Observer.Verify();
    end;

    local procedure RowSteps(var Row: Record "ALT Blob"; Long: Codeunit "Temp Blob"; What: Text)
    var
        OutS: OutStream;
        Step: Text;
    begin
        foreach Step in What.Split(' then ') do
            case Step of
                'modify':
                    Row.Modify(false);
                'calcfields':
                    Row.CalcFields(Data);
                'get':
                    Row.Get(Row.Code);
                'write':
                    begin
                        Row.Data.CreateOutStream(OutS);
                        Append(Long, 0, OutS);
                    end;
            end;
    end;

}
