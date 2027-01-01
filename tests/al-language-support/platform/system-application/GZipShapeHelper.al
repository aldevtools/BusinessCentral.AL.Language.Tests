// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit-system-data-compression-data-compression
// Scope: in-scope (System Application "Data Compression" GZipDecompress; helper of the GZip header-shapes probe, not a test codeunit)
// Fixtures used: Probe Observer (69160); GZip Wrap Helper (75308); own codeunit 75335
// Probe: measured first in a standalone extension (same helper and tests, own app) on local BC on Linux service tiers with the corpus CI
//   setup of each leg: 27.5, 28.5 and 29.0. Every literal asserted below is what BC produced; the three versions gave the same values.
//   The corpus CI matrix confirms it.
// Split: this probe is the helper GZipShapeHelper.al (75335, shape names and their streams), the Data Compression tests GZipHeaderShapes.al
//   (75336) and the DotNet tests GZipDotNetHeaderShapes.al (95302, tests/al-language-onprem-dotnet: GZipStream.CopyTo(OutStream, 4096)).
//   Both test codeunits run the same shape families. It reuses GZip Wrap Helper (75308). The facts below cover all three files.
// Shape: a byte stream built from a shape name (see GZipShapeHelper.al: hex bytes, a plain header, a..z text, gzip members with a chosen
//   method byte, flag byte and an optional header CRC: 00 00 or two given bytes), decompressed into the OutStream of a Temp Blob inside a TryFunction (one test
//   under asserterror); the Temp Blob is read afterwards. "error" below is "A call to System.IO.Compression.GZipStream.CopyTo failed with this
//   message: The archive entry was compressed using an unsupported compression method." (DotNetInvoke:InvalidData).
// Facts: Data Compression GZipDecompress and GZipStream.CopyTo(OutStream, 4096) give the same result for every shape; asserterror and a
//   TryFunction leave the same bytes. The bytes written are always the start of the plain data.
//   - First member: a header error or a bad first block raises with nothing written at any stream length: 200000 bytes of text (not gzip);
//     a plain header, then a block byte FF, FE or 06, then 200000 bytes of text; a valid member of 200038 bytes (stored blocks) or of 49
//     bytes with reserved flag 0x20, 0x40, 0x80 or 0xE0, or with FHCRC and a header CRC of 0.
//   - Header error in member 2 or 3 (flags 0x20, 0x40, 0x80, 0xE0, FHCRC with CRC 0, method 99, a bad first block): error, and every byte of
//     the members before it is written (13, 26, or all 200000 bytes of a 200038-byte first member, also with the 4096-byte buffer).
//   - Streams of 2 to 9 bytes that do not start 1F 8B (41 41, 1F 41, 8B 1F, 00 00, 41 x3..9, 01 02 03 04, 1F 41 41): error, nothing written.
//     1F 8B cut inside the header: ok and empty for method 08 with flags 00, 02, 04, 08 or 10 (lengths 4 to 9 as asserted) and for 1F 8B 41; a 4-byte
//     prefix with flags 0x20, 0x40 or 0x80, and 6-byte prefixes with flags 0x20 or method 99: error.
//     A plain header followed by one byte FE or 06 (BFINAL 0), with or without 100 more bytes, and FF or 07 before 100 bytes: error.
//   - Tail after a valid member: 1, 2 or 3 bytes (1F; 1F 41; 1F 8B; 1F 8B 08; 1F 8B 63) and text that does not start 1F 8B (5 and 10 bytes):
//     ok with the member's bytes. 4 to 9 bytes that start 1F 8B: ok when they are a valid header prefix (1F 8B 08 00 + zeros, 1F 8B 08 02),
//     error with the member's bytes when the method is 99 (1F 8B 63 00 ...), the flags are reserved (1F 8B 08 E0 ..., 0x20, 0x40, 0x80), or
//     1F 8B 63 is followed by 100 bytes.
//   - Neighbors (second round): every header the cells above do not cover raises the same error in the first call of its member, so the
//     bytes of the members before it are kept and nothing of the member itself:
//     - Flag bytes with two reserved bits (60, A0, C0) or a reserved bit with another flag (22, 42, 82 with FHCRC; 30; 24; A2; 22 with its
//       correct header CRC 81 1F): error with nothing written as member 1 (49 and 200038 bytes), error with 13 bytes after a 13-byte member,
//       all 200000 bytes after a 200038-byte member.
//     - FHCRC after flag byte 02: the correct header CRC (1D 26) decodes (100, 200000 bytes; as member 2: 13, 200000 bytes). Any other
//       value (12 34, FF FF, the swapped 26 1D, 1D 00) is an error with the bytes of the members before it (0, 13, 26, 200000).
//       FHCRC after FEXTRA, FNAME or FCOMMENT (flag bytes 06, 0A, 12, empty member): 00 00 is an error, the correct CRC decodes; the same as
//       member 2 after a 13-byte member (error with 13 bytes / ok with 13 bytes).
//     - Method bytes 00, 07, 09 and 63 (99) as member 1: error, nothing written (49 and 200038 bytes). Methods 00, 07, 09 in a later member:
//       error with the bytes before it (13, 26, 200000), also when that member has data.
//     - A 4 to 8 byte tail after a 13-byte member with method 00, 07 or 09 or flag byte 60, A0, C0 or 22: error with 13 bytes.
//     - Short streams: 00, 1F 8B 07, 1F 8B 00, 1F 8B 09: ok, empty. 1F 8B 41 00, 1F 8B 07 00, 1F 8B 00 00, 1F 8B 09 00, 1F 8B 08 60,
//       1F 8B 08 A0, 1F 8B 08 C0, 1F 8B 08 22: error, nothing written.
//     - Two faults: the first one decides. A flag 60, method 07 or wrong-CRC member 1 followed by a bad tail or a bad member: error with
//       nothing written; the same after a valid member: error with that member's bytes (13 or 200000). A member 1 with the correct CRC
//       decodes and a measured error in member 2 then keeps its 13 bytes.
// BC versions: 27.5, 28.5, 29.0

codeunit 75335 "GZip Shape Helper"
{
    // Builds a byte stream from a shape name and decompresses it with Data Compression GZipDecompress inside a TryFunction.
    // A shape name is a list of parts joined by '+', written one after the other:
    //   hex:<bytes>   the bytes given in hex, e.g. hex:1F8B0800
    //   hdr           a plain 10-byte gzip header: 1F 8B 08 00 00 00 00 00 00 00
    //   pat<N>        N bytes of a..z text (GZip Wrap Helper.PatternBlob); they count as plain data
    //   <src>         a gzip member with a plain header (method 08, flags 00) and the right trailer
    //   g<MM><FF>[h[<CCCC>]]:<src>  the same member with method byte MM and flag byte FF (hex); h adds a header CRC after the header:
    //                 00 00, or the two bytes CCCC (hex, in stream order) when given
    // <src>: empty (deflate 03 00, trailer 8 zero bytes), v<N> (the deflate data GZipCompress writes for N pattern bytes), big (200000
    // pattern bytes in stored blocks of 65535 bytes, so the member is longer than 131072 bytes). The plain data of v<N> and big count as
    // plain data; Plain is the plain data of all parts in order.

    var
        Wrap: Codeunit "GZip Wrap Helper";

    local procedure PutByte(V: Integer; var OutS: OutStream)
    var
        B: Byte;
    begin
        B := V;
        OutS.Write(B);
    end;

    local procedure HexValue(Hex: Text): Integer
    var
        i: Integer;
        Result: Integer;
    begin
        for i := 1 to StrLen(Hex) do
            Result := Result * 16 + StrPos('0123456789ABCDEF', UpperCase(CopyStr(Hex, i, 1))) - 1;
        exit(Result);
    end;

    local procedure PutHex(Hex: Text; var OutS: OutStream)
    var
        i: Integer;
    begin
        for i := 1 to StrLen(Hex) div 2 do
            PutByte(HexValue(CopyStr(Hex, 2 * i - 1, 2)), OutS);
    end;

    local procedure CopyAll(Source: Codeunit "Temp Blob"; var OutS: OutStream)
    var
        InS: InStream;
    begin
        if Source.Length() = 0 then
            exit;
        Source.CreateInStream(InS);
        CopyStream(OutS, InS);
    end;

    local procedure Member(Method: Integer; Flags: Integer; HeaderCrc: Text; Src: Text; var OutS: OutStream; var PlainOut: OutStream)
    var
        Plain: Codeunit "Temp Blob";
        Packed: Codeunit "Temp Blob";
        Deflate: Codeunit "Temp Blob";
        Trailer: List of [Integer];
        N: Integer;
        i: Integer;
    begin
        case true of
            Src = 'empty':
                begin
                    Wrap.Base64Deflate('AwA=', Deflate);
                    for i := 1 to 8 do
                        Trailer.Add(0);
                end;
            Src = 'big':
                begin
                    Wrap.PatternBlob(200000, Plain);
                    Wrap.Compress(Plain, Packed);
                    Wrap.TrailerOf(Packed, Trailer);
                    Wrap.StoredDeflate(Plain, 65535, Deflate);
                end;
            Src.StartsWith('v'):
                begin
                    Evaluate(N, CopyStr(Src, 2));
                    Wrap.PatternBlob(N, Plain);
                    Wrap.Compress(Plain, Packed);
                    Wrap.TrailerOf(Packed, Trailer);
                    Wrap.DeflateOf(Packed, Deflate);
                end;
            else
                Error('unknown member source %1', Src);
        end;
        PutByte(31, OutS);
        PutByte(139, OutS);
        PutByte(Method, OutS);
        PutByte(Flags, OutS);
        for i := 1 to 6 do
            PutByte(0, OutS);
        if HeaderCrc <> '' then
            PutHex(HeaderCrc, OutS);
        CopyAll(Deflate, OutS);
        for i := 1 to 8 do
            PutByte(Trailer.Get(i), OutS);
        CopyAll(Plain, PlainOut);
    end;

    procedure Build(Name: Text; var Packed: Codeunit "Temp Blob"; var Plain: Codeunit "Temp Blob")
    var
        Pattern: Codeunit "Temp Blob";
        OutS: OutStream;
        PlainOut: OutStream;
        Part: Text;
        Head: Text;
        HeaderCrc: Text;
        N: Integer;
    begin
        Clear(Packed);
        Clear(Plain);
        Packed.CreateOutStream(OutS);
        Plain.CreateOutStream(PlainOut);
        foreach Part in Name.Split('+') do
            case true of
                Part.StartsWith('hex:'):
                    PutHex(CopyStr(Part, 5), OutS);
                Part = 'hdr':
                    PutHex('1F8B0800000000000000', OutS);
                Part.StartsWith('pat'):
                    begin
                        Evaluate(N, CopyStr(Part, 4));
                        Clear(Pattern);
                        Wrap.PatternBlob(N, Pattern);
                        CopyAll(Pattern, OutS);
                        CopyAll(Pattern, PlainOut);
                    end;
                Part.StartsWith('g') and (StrPos(Part, ':') > 0):
                    begin
                        Head := CopyStr(Part, 2, StrPos(Part, ':') - 2);
                        HeaderCrc := '';
                        if StrLen(Head) = 5 then
                            HeaderCrc := '0000';
                        if StrLen(Head) = 9 then
                            HeaderCrc := CopyStr(Head, 6, 4);
                        Member(HexValue(CopyStr(Head, 1, 2)), HexValue(CopyStr(Head, 3, 2)), HeaderCrc, CopyStr(Part, StrPos(Part, ':') + 1), OutS, PlainOut);
                    end;
                else
                    Member(8, 0, '', Part, OutS, PlainOut);
            end;
    end;

    // Decompresses the shape without a TryFunction (for asserterror); Back gets what reached the OutStream.
    procedure Decompress(Packed: Codeunit "Temp Blob"; var Back: Codeunit "Temp Blob")
    var
        Compression: Codeunit "Data Compression";
        InS: InStream;
        OutS: OutStream;
    begin
        Packed.CreateInStream(InS);
        Back.CreateOutStream(OutS);
        Compression.GZipDecompress(InS, OutS);
    end;

    // ok or the error text and code, the length written and whether it is the start of the plain data (Wrap.Describe).
    procedure Outcome(Name: Text): Text
    var
        Packed: Codeunit "Temp Blob";
        Plain: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Ok: Boolean;
    begin
        Build(Name, Packed, Plain);
        ClearLastError();
        Ok := Wrap.TryDecompress(Packed, Back);
        exit(Wrap.Describe(Ok, Back, Plain));
    end;

    // The stream length, then the outcome of every shape in Names (comma separated), each under its own name.
    procedure Cells(Names: Text; var Observer: Codeunit "Probe Observer")
    var
        Name: Text;
    begin
        foreach Name in Names.Split(',') do
            Observer.Observe(Name, Outcome(Name));
    end;

    procedure PackedLength(Name: Text): Integer
    var
        Packed: Codeunit "Temp Blob";
        Plain: Codeunit "Temp Blob";
    begin
        Build(Name, Packed, Plain);
        exit(Packed.Length());
    end;

    // The shape names of one cell family (comma separated); the Data Compression and the DotNet tests run the same families.
    procedure Family(Name: Text): Text
    begin
        case Name of
            'FirstNotGzip':
                exit('pat200000,hdr+hex:FF+pat200000,hdr+hex:FE+pat200000,hdr+hex:06+pat200000');
            'FirstBigFlags':
                exit('big,g0820:big,g0840:big,g0880:big,g08E0:big,g0802h:big');
            'FirstSmallFlags':
                exit('v100,g0820:v100,g0840:v100,g0880:v100,g08E0:v100,g0802h:v100');
            'FourByteFlags':
                exit('hex:1F8B0820,hex:1F8B0840,hex:1F8B0880,hex:1F8B0802,hex:1F8B0804,hex:1F8B0810');
            'BlockTypeBytes':
                exit('hdr+hex:FE,hdr+hex:06,hdr+hex:FE+pat100,hdr+hex:06+pat100,hdr+hex:FF+pat100,hdr+hex:07+pat100');
            'ShortNotGzip':
                exit('hex:4141,hex:1F41,hex:8B1F,hex:0000,hex:414141,hex:01020304,hex:41414141');
            'ShortNotGzipLonger':
                exit('hex:4141414141,hex:414141414141,hex:41414141414141,hex:4141414141414141,hex:414141414141414141,hex:1F4141');
            'ShortHeaderPrefix':
                exit('hex:1F8B08000000,hex:1F8B0800000000,hex:1F8B080000000000,hex:1F8B080800,hex:1F8B080800000000,hex:1F8B08080000000000');
            'ShortHeaderOther':
                exit('hex:1F8B41,hex:1F8B08040000,hex:1F8B080200000000,hex:1F8B081000000000,hex:1F8B08200000,hex:1F8B63000000');
            'TailMethod99':
                exit('v13+hex:1F8B6300,v13+hex:1F8B630000,v13+hex:1F8B63000000,v13+hex:1F8B6300000000,v13+hex:1F8B630000000000,v13+hex:1F8B63000000000000');
            'TailReservedFlags':
                exit('v13+hex:1F8B08E0,v13+hex:1F8B08E000,v13+hex:1F8B08E00000,v13+hex:1F8B08E0000000,v13+hex:1F8B08E000000000,v13+hex:1F8B08E00000000000');
            'TailOtherFlags':
                exit('v13+hex:1F8B,v13+hex:1F8B08,v13+hex:1F8B0820,v13+hex:1F8B0840,v13+hex:1F8B0880,v13+hex:1F8B0802');
            'TailHeaderPrefix':
                exit('v13+hex:1F8B0800,v13+hex:1F8B080000,v13+hex:1F8B08000000,v13+hex:1F8B0800000000,v13+hex:1F8B080000000000,v13+hex:1F8B08000000000000');
            'TailNotGzip':
                exit('v13+hex:1F,v13+hex:1F41,v13+hex:1F8B63,v13+hex:4141414141,v13+hex:41414141414141414141,v13+hex:1F8B63+pat100');
            'Member2Header':
                exit('v13+empty,v13+g08E0:empty,v13+g0820:empty,v13+g0840:empty,v13+g0880:empty,v13+g0802h:empty,v13+g6300:empty');
            'Member3Header':
                exit('v13+v13,v13+v13+g08E0:empty,v13+v13+g0802h:empty,v13+v13+g6300:empty,v13+g08E0:empty+v13,v13+hdr+hex:FF');
            'BigThenMember2':
                exit('big+empty,big+g08E0:empty,big+g0802h:empty,big+hdr+hex:FF,big+hex:1F8B6300,big+hex:1F8B08E0,big+hex:1F8B0800');
            'FirstTwoReserved':
                exit('g0860:v100,g08A0:v100,g08C0:v100,g0860:big,g08A0:big,g08C0:big');
            'FirstReservedPlus':
                exit('g0822h:v100,g0842h:v100,g0882h:v100,g0830:v100,g0824:v100,g08A2h:v100');
            'FirstReservedPlusMore':
                exit('g0822h811F:v100,g0822h:big,g0830:big');
            'Member2TwoReserved':
                exit('v13+g0860:empty,v13+g08A0:empty,v13+g08C0:empty,v13+g0822h:empty,v13+g0842h:empty,v13+g0882h:empty');
            'Member2ReservedPlus':
                exit('v13+g0830:empty,v13+g0824:empty,v13+g08A2h:empty,big+g0860:empty,big+g0822h:empty');
            'HeaderCrcValue':
                exit('g0802h1D26:v100,g0802h1234:v100,g0802hFFFF:v100,g0802h261D:v100,g0802h1D00:v100,g0802h1D26:big,g0802h1234:big');
            'HeaderCrcMember2':
                exit('v13+g0802h1D26:empty,v13+g0802h1234:empty,v13+g0802h261D:empty,big+g0802h1D26:empty,big+g0802h1234:empty,v13+v13+g0802h1234:empty');
            'HeaderCrcOtherFlags':
                exit('hex:1F8B08060000000000000200414200000300000000000000000000,hex:1F8B08060000000000000200414227410300000000000000000000,hex:1F8B080A00000000000041000000030000000000000000000000,hex:1F8B080A000000000000410017B2030000000000000000000000,hex:1F8B081200000000000041000000030000000000000000000000,hex:1F8B081200000000000041007E52030000000000000000000000');
            'HeaderCrcOtherFlagsTail':
                exit('v13+hex:1F8B08060000000000000200414200000300000000000000000000,v13+hex:1F8B08060000000000000200414227410300000000000000000000,v13+hex:1F8B080A00000000000041000000030000000000000000000000,v13+hex:1F8B080A000000000000410017B2030000000000000000000000,v13+hex:1F8B081200000000000041000000030000000000000000000000,v13+hex:1F8B081200000000000041007E52030000000000000000000000');
            'FirstMethod':
                exit('g0000:v100,g0700:v100,g0900:v100,g6300:v100,g0000:big,g0700:big,g0900:big');
            'TailMethod':
                exit('v13+g0000:empty,v13+g0700:empty,v13+g0900:empty,big+g0700:empty,v13+v13+g0900:empty,v13+g0000:v13,v13+g0700:v13');
            'TailShortMethod':
                exit('v13+hex:1F8B0000,v13+hex:1F8B0700,v13+hex:1F8B0900,v13+hex:1F8B07000000');
            'TailShortFlags':
                exit('v13+hex:1F8B0860,v13+hex:1F8B08A0,v13+hex:1F8B08C0,v13+hex:1F8B0822,v13+hex:1F8B086000000000');
            'ShortOtherMethod':
                exit('hex:00,hex:1F8B07,hex:1F8B00,hex:1F8B09,hex:1F8B4100,hex:1F8B0700');
            'ShortOtherFlags':
                exit('hex:1F8B0000,hex:1F8B0900,hex:1F8B0860,hex:1F8B08A0,hex:1F8B08C0,hex:1F8B0822');
            'DoubleFaultFirst':
                exit('g0860:empty+hex:1F8B6300,g0860:empty+g0820:empty,g0860:v13+hex:1F8B63+pat100,g0700:empty+hex:1F8B6300,g0802h1234:empty+g08E0:empty');
            'DoubleFaultLater':
                exit('v13+g0860:empty+hex:1F8B6300,v13+g0700:empty+g0820:empty,v13+g0802h1234:empty+hdr+hex:FF,big+g0860:empty+hex:1F8B6300');
            'LaterAfterUnmeasured':
                exit('g0860:v13+g0820:empty,g0700:v13+g08E0:empty,g0802h1D26:v13+g0820:empty,g0802h1D26:v13+hex:1F8B6300,g0822h:v13+g6300:empty,v13+g0860:empty+v13+g0820:empty,v13+g0802h1D26:v13+g0802h:empty,v13+g0802h1D26:v13');
        end;
        Error('unknown family %1', Name);
    end;
}
