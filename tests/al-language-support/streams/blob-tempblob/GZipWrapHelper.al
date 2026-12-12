// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit-system-data-compression-data-compression
// Scope: in-scope (System Application "Data Compression" GZipDecompress; helper of the GZip bad-trailer probe, not a test codeunit)
// Fixtures used: Probe Observer (69160); own codeunit 75308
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

codeunit 75308 "GZip Wrap Helper"
{
    // Helper of the GZip bad-trailer probe (GZipWrap*.al, GZipDotNetBadTrailer.al): builds gzip members by hand from raw deflate data
    // and a chosen trailer, decompresses them with Data Compression inside a TryFunction and describes what reached the OutStream.

    // N bytes of ASCII text: the letters a..z repeated, restarting every 4096 bytes (the same data as GZipTrailerMismatch.al).
    procedure PatternBlob(N: Integer; var Blob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
        Chunk: TextBuilder;
        ChunkText: Text;
        Alphabet: Text;
        i: Integer;
    begin
        Alphabet := 'abcdefghijklmnopqrstuvwxyz';
        for i := 0 to 4095 do
            Chunk.Append(CopyStr(Alphabet, (i mod 26) + 1, 1));
        ChunkText := Chunk.ToText();
        Blob.CreateOutStream(OutS, TextEncoding::UTF8);
        for i := 1 to N div 4096 do
            OutS.WriteText(ChunkText);
        if N mod 4096 > 0 then
            OutS.WriteText(CopyStr(ChunkText, 1, N mod 4096));
    end;

    procedure Compress(Plain: Codeunit "Temp Blob"; var Packed: Codeunit "Temp Blob")
    var
        Compression: Codeunit "Data Compression";
        InS: InStream;
        OutS: OutStream;
    begin
        Plain.CreateInStream(InS);
        Packed.CreateOutStream(OutS);
        Compression.GZipCompress(InS, OutS);
    end;

    [TryFunction]
    procedure TryDecompress(Packed: Codeunit "Temp Blob"; var Plain: Codeunit "Temp Blob")
    var
        Compression: Codeunit "Data Compression";
        InS: InStream;
        OutS: OutStream;
    begin
        Packed.CreateInStream(InS);
        Plain.CreateOutStream(OutS);
        Compression.GZipDecompress(InS, OutS);
    end;

    // The 4th header byte (FLG) of a member GZipCompress wrote: 0 means a plain 10-byte header.
    procedure HeaderFlags(Packed: Codeunit "Temp Blob"): Integer
    var
        InS: InStream;
        B: Byte;
        i: Integer;
    begin
        Packed.CreateInStream(InS);
        for i := 1 to 4 do
            InS.Read(B);
        exit(B);
    end;

    // The raw deflate data of a member GZipCompress wrote (the bytes between the 10-byte header and the 8-byte trailer).
    procedure DeflateOf(Packed: Codeunit "Temp Blob"; var Deflate: Codeunit "Temp Blob")
    var
        InS: InStream;
        OutS: OutStream;
        B: Byte;
        i: Integer;
    begin
        Packed.CreateInStream(InS);
        Deflate.CreateOutStream(OutS);
        for i := 1 to 10 do
            InS.Read(B);
        CopyStream(OutS, InS, Packed.Length() - 18);
    end;

    // The 8 trailer bytes (CRC32, then ISIZE, both little endian) of a member GZipCompress wrote.
    procedure TrailerOf(Packed: Codeunit "Temp Blob"; var Trailer: List of [Integer])
    var
        Skipped: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        B: Byte;
        i: Integer;
    begin
        Clear(Trailer);
        Packed.CreateInStream(InS);
        Skipped.CreateOutStream(OutS);
        CopyStream(OutS, InS, Packed.Length() - 8);
        for i := 1 to 8 do begin
            InS.Read(B);
            Trailer.Add(B);
        end;
    end;

    local procedure PutByte(V: Integer; var OutS: OutStream)
    var
        B: Byte;
    begin
        B := V;
        OutS.Write(B);
    end;

    // A gzip member written by hand: the header 1F 8B 08 00 00 00 00 00 00 00, the raw deflate data, then the trailer Kind:
    // valid (the right CRC32 and ISIZE), crc0 (CRC32 0, right ISIZE), isize0 (right CRC32, ISIZE 0), both0 (8 zero bytes),
    // bothflip (first CRC32 byte and first ISIZE byte replaced by 255 minus them), cut0 (no trailer), cut4zero (4 zero bytes only).
    procedure Wrap(Deflate: Codeunit "Temp Blob"; Kind: Text; Trailer: List of [Integer]; var Wrapped: Codeunit "Temp Blob")
    var
        InS: InStream;
        OutS: OutStream;
        i: Integer;
    begin
        Wrapped.CreateOutStream(OutS);
        PutByte(31, OutS);
        PutByte(139, OutS);
        PutByte(8, OutS);
        for i := 1 to 7 do
            PutByte(0, OutS);
        Deflate.CreateInStream(InS);
        CopyStream(OutS, InS);
        case Kind of
            'valid':
                for i := 1 to 8 do
                    PutByte(Trailer.Get(i), OutS);
            'crc0':
                for i := 1 to 8 do
                    if i <= 4 then
                        PutByte(0, OutS)
                    else
                        PutByte(Trailer.Get(i), OutS);
            'isize0':
                for i := 1 to 8 do
                    if i <= 4 then
                        PutByte(Trailer.Get(i), OutS)
                    else
                        PutByte(0, OutS);
            'both0':
                for i := 1 to 8 do
                    PutByte(0, OutS);
            'bothflip':
                for i := 1 to 8 do
                    if (i = 1) or (i = 5) then
                        PutByte(255 - Trailer.Get(i), OutS)
                    else
                        PutByte(Trailer.Get(i), OutS);
            'cut0':
                ;
            'cut4zero':
                for i := 1 to 4 do
                    PutByte(0, OutS);
            else
                Error('unknown trailer kind %1', Kind);
        end;
    end;

    // Raw deflate data made of stored blocks (BTYPE 00) of at most BlockSize bytes each, the last one final.
    procedure StoredDeflate(Plain: Codeunit "Temp Blob"; BlockSize: Integer; var Deflate: Codeunit "Temp Blob")
    var
        InS: InStream;
        OutS: OutStream;
        Left: Integer;
        N: Integer;
    begin
        Left := Plain.Length();
        Plain.CreateInStream(InS);
        Deflate.CreateOutStream(OutS);
        repeat
            N := Left;
            if N > BlockSize then
                N := BlockSize;
            Left -= N;
            if Left = 0 then
                PutByte(1, OutS)
            else
                PutByte(0, OutS);
            PutByte(N mod 256, OutS);
            PutByte(N div 256, OutS);
            PutByte(255 - (N mod 256), OutS);
            PutByte(255 - (N div 256), OutS);
            if N > 0 then
                CopyStream(OutS, InS, N);
        until Left = 0;
    end;

    procedure Base64Deflate(Value: Text; var Deflate: Codeunit "Temp Blob")
    var
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
    begin
        Deflate.CreateOutStream(OutS);
        Base64.FromBase64(Value, OutS);
    end;

    local procedure Sha256(Blob: Codeunit "Temp Blob"): Text
    var
        Crypto: Codeunit "Cryptography Management";
        InS: InStream;
        HashAlgorithmType: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        Blob.CreateInStream(InS);
        exit(Crypto.GenerateHash(InS, HashAlgorithmType::SHA256));
    end;

    // Yes when Written holds exactly the first Written.Length() bytes of Plain (compared by SHA-256).
    procedure IsPrefix(Written: Codeunit "Temp Blob"; Plain: Codeunit "Temp Blob"): Boolean
    var
        Head: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
    begin
        if Written.Length() > Plain.Length() then
            exit(false);
        Plain.CreateInStream(InS);
        Head.CreateOutStream(OutS);
        if Written.Length() > 0 then
            CopyStream(OutS, InS, Written.Length());
        exit(Sha256(Head) = Sha256(Written));
    end;

    // ok and the length written, or the error text and code and the length written before the error; prefix: whether the written
    // bytes are the start of Plain (when not, the first 16 hex digits of their SHA-256).
    procedure Describe(Ok: Boolean; Written: Codeunit "Temp Blob"; Plain: Codeunit "Temp Blob"): Text
    var
        Result: Text;
    begin
        if Ok then
            Result := 'ok'
        else
            Result := 'error:' + CopyStr(GetLastErrorText(), 1, 250) + '|' + GetLastErrorCode();
        Result += ' len=' + Format(Written.Length()) + ' prefix=' + Format(IsPrefix(Written, Plain));
        if not IsPrefix(Written, Plain) then
            Result += ' sha=' + CopyStr(Sha256(Written), 1, 16);
        exit(Result);
    end;

    procedure Outcome(Packed: Codeunit "Temp Blob"; Plain: Codeunit "Temp Blob"): Text
    var
        Back: Codeunit "Temp Blob";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryDecompress(Packed, Back);
        exit(Describe(Ok, Back, Plain));
    end;

    // Every trailer kind over the deflate data GZipCompress wrote for N pattern bytes.
    procedure Cells(N: Integer; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Plain: Codeunit "Temp Blob";
        Packed: Codeunit "Temp Blob";
        Deflate: Codeunit "Temp Blob";
    begin
        PatternBlob(N, Plain);
        Compress(Plain, Packed);
        DeflateOf(Packed, Deflate);
        Observer.Observe(Prefix + 'plain_len', Format(Plain.Length()));
        Observer.Observe(Prefix + 'flags', Format(HeaderFlags(Packed)));
        KindCells(Deflate, Plain, Packed, 'valid,crc0,isize0,both0,bothflip,cut0,cut4zero', Prefix, Observer);
    end;

    // The trailer kinds listed in Kinds over Deflate; Packed is the member GZipCompress wrote for Plain (its trailer is the right one).
    procedure KindCells(Deflate: Codeunit "Temp Blob"; Plain: Codeunit "Temp Blob"; Packed: Codeunit "Temp Blob"; Kinds: Text; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Trailer: List of [Integer];
    begin
        TrailerOf(Packed, Trailer);
        TrailerKindCells(Deflate, Plain, Trailer, Kinds, Prefix, Observer);
    end;

    // The trailer kinds listed in Kinds over Deflate; Trailer is the right trailer of Plain.
    procedure TrailerKindCells(Deflate: Codeunit "Temp Blob"; Plain: Codeunit "Temp Blob"; Trailer: List of [Integer]; Kinds: Text; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Wrapped: Codeunit "Temp Blob";
        Kind: Text;
    begin
        foreach Kind in Kinds.Split(',') do begin
            Clear(Wrapped);
            Wrap(Deflate, Kind, Trailer, Wrapped);
            Observer.Observe(Prefix + Kind, Outcome(Wrapped, Plain));
        end;
    end;

    // An empty member: what GZipCompress writes for no bytes, then every trailer kind over the deflate data 03 00 (an empty final
    // block with fixed Huffman codes); the right trailer of no bytes is 8 zero bytes.
    procedure EmptyCells(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Plain: Codeunit "Temp Blob";
        Packed: Codeunit "Temp Blob";
        Deflate: Codeunit "Temp Blob";
        Trailer: List of [Integer];
        i: Integer;
    begin
        PatternBlob(0, Plain);
        Compress(Plain, Packed);
        Observer.Observe(Prefix + 'gzipcompress_len', Format(Packed.Length()));
        Base64Deflate('AwA=', Deflate);
        for i := 1 to 8 do
            Trailer.Add(0);
        TrailerKindCells(Deflate, Plain, Trailer, 'valid,crc0,isize0,both0,bothflip,cut0,cut4zero', Prefix, Observer);
    end;

    // Kinds over stored-block deflate data of N pattern bytes.
    procedure StoredCells(N: Integer; BlockSize: Integer; Kinds: Text; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Plain: Codeunit "Temp Blob";
        Packed: Codeunit "Temp Blob";
        Deflate: Codeunit "Temp Blob";
    begin
        PatternBlob(N, Plain);
        Compress(Plain, Packed);
        StoredDeflate(Plain, BlockSize, Deflate);
        Observer.Observe(Prefix + 'deflate_len', Format(Deflate.Length()));
        KindCells(Deflate, Plain, Packed, Kinds, Prefix, Observer);
    end;

    // Kinds over raw deflate data given in base64 (written by another encoder) for N pattern bytes.
    procedure Base64Cells(N: Integer; Data: Text; Kinds: Text; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Plain: Codeunit "Temp Blob";
        Packed: Codeunit "Temp Blob";
        Deflate: Codeunit "Temp Blob";
    begin
        PatternBlob(N, Plain);
        Compress(Plain, Packed);
        Base64Deflate(Data, Deflate);
        Observer.Observe(Prefix + 'deflate_len', Format(Deflate.Length()));
        KindCells(Deflate, Plain, Packed, Kinds, Prefix, Observer);
    end;
}
