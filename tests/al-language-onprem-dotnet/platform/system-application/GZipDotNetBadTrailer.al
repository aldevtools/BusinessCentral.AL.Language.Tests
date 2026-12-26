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
}
