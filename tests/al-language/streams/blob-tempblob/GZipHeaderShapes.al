// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit-system-data-compression-data-compression
// Scope: in-scope (System Application "Data Compression" GZipDecompress over a Temp Blob OutStream)
// Fixtures used: Probe Observer (69160); GZip Wrap Helper (75308); GZip Shape Helper (75335); own codeunit 75336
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

codeunit 75336 "GZip Header Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure GZipShape_FirstNotGzip()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstNotGzip'), Observer);
        Observer.Expect('pat200000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:FF+pat200000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:FE+pat200000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:06+pat200000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FirstBigFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstBigFlags'), Observer);
        Observer.Expect('big', 'ok len=200000 prefix=Yes');
        Observer.Expect('g0820:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0840:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0880:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08E0:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FirstSmallFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstSmallFlags'), Observer);
        Observer.Expect('v100', 'ok len=100 prefix=Yes');
        Observer.Expect('g0820:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0840:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0880:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08E0:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FourByteFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FourByteFlags'), Observer);
        Observer.Expect('hex:1F8B0820', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0840', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0880', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0802', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0804', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0810', 'ok len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_BlockTypeBytes()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('BlockTypeBytes'), Observer);
        Observer.Expect('hdr+hex:FE', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:06', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:FE+pat100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:06+pat100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:FF+pat100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hdr+hex:07+pat100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_ShortNotGzip()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('ShortNotGzip'), Observer);
        Observer.Expect('hex:4141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F41', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:8B1F', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:0000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:01020304', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:41414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_ShortNotGzipLonger()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('ShortNotGzipLonger'), Observer);
        Observer.Expect('hex:4141414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:414141414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:41414141414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:4141414141414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:414141414141414141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F4141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_ShortHeaderPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('ShortHeaderPrefix'), Observer);
        Observer.Expect('hex:1F8B08000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0800000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B080000000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B080800', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B080800000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B08080000000000', 'ok len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_ShortHeaderOther()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('ShortHeaderOther'), Observer);
        Observer.Expect('hex:1F8B41', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B08040000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B080200000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B081000000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B08200000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B63000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailMethod99()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailMethod99'), Observer);
        Observer.Expect('v13+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B630000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B63000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B6300000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B630000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B63000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailReservedFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailReservedFlags'), Observer);
        Observer.Expect('v13+hex:1F8B08E0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08E000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08E00000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08E0000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08E000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08E00000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailOtherFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailOtherFlags'), Observer);
        Observer.Expect('v13+hex:1F8B', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0820', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0840', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0880', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0802', 'ok len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailHeaderPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailHeaderPrefix'), Observer);
        Observer.Expect('v13+hex:1F8B0800', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B080000', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08000000', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0800000000', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B080000000000', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08000000000000', 'ok len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_Member2Header()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('Member2Header'), Observer);
        Observer.Expect('v13+empty', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+g08E0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0820:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0840:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0880:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0802h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g6300:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_Member3Header()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('Member3Header'), Observer);
        Observer.Expect('v13+v13', 'ok len=26 prefix=Yes');
        Observer.Expect('v13+v13+g08E0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=26 prefix=Yes');
        Observer.Expect('v13+v13+g0802h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=26 prefix=Yes');
        Observer.Expect('v13+v13+g6300:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=26 prefix=Yes');
        Observer.Expect('v13+g08E0:empty+v13', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hdr+hex:FF', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_BigThenMember2()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('BigThenMember2'), Observer);
        Observer.Expect('big+empty', 'ok len=200000 prefix=Yes');
        Observer.Expect('big+g08E0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('big+g0802h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('big+hdr+hex:FF', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('big+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('big+hex:1F8B08E0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('big+hex:1F8B0800', 'ok len=200000 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailNotGzip()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailNotGzip'), Observer);
        Observer.Expect('v13+hex:1F', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F41', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B63', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:4141414141', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:41414141414141414141', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B63+pat100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    // The same shapes under asserterror instead of a TryFunction: the error and what reached the Temp Blob.
    [Test]
    procedure GZipShape_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
        Wrap: Codeunit "GZip Wrap Helper";
        Packed: Codeunit "Temp Blob";
        Plain: Codeunit "Temp Blob";
        Back: Codeunit "Temp Blob";
        Name: Text;
    begin
        foreach Name in 'pat200000,g0820:big,v13+g08E0:empty,big+g0802h:empty,v13+hex:1F8B6300,hex:4141'.Split(',') do begin
            Shapes.Build(Name, Packed, Plain);
            Clear(Back);
            asserterror Shapes.Decompress(Packed, Back);
            Observer.Observe(Name, Wrap.Describe(false, Back, Plain));
        end;
        Observer.Expect('pat200000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0820:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('v13+g08E0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('big+g0802h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('v13+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('hex:4141', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_PackedLengths()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Observer.Observe('big', Format(Shapes.PackedLength('big')));
        Observer.Observe('v13', Format(Shapes.PackedLength('v13')));
        Observer.Observe('v100', Format(Shapes.PackedLength('v100')));
        Observer.Observe('g0802h:v100', Format(Shapes.PackedLength('g0802h:v100')));
        Observer.Expect('big', '200038');
        Observer.Expect('v13', '33');
        Observer.Expect('v100', '49');
        Observer.Expect('g0802h:v100', '51');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FirstTwoReserved()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstTwoReserved'), Observer);
        Observer.Expect('g0860:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08A0:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08C0:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0860:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08A0:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08C0:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FirstReservedPlus()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstReservedPlus'), Observer);
        Observer.Expect('g0822h:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0842h:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0882h:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0830:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0824:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g08A2h:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FirstReservedPlusMore()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstReservedPlusMore'), Observer);
        Observer.Expect('g0822h811F:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0822h:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0830:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_Member2TwoReserved()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('Member2TwoReserved'), Observer);
        Observer.Expect('v13+g0860:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g08A0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g08C0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0822h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0842h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0882h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_Member2ReservedPlus()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('Member2ReservedPlus'), Observer);
        Observer.Expect('v13+g0830:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0824:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g08A2h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('big+g0860:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('big+g0822h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_HeaderCrcValue()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('HeaderCrcValue'), Observer);
        Observer.Expect('g0802h1D26:v100', 'ok len=100 prefix=Yes');
        Observer.Expect('g0802h1234:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802hFFFF:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h261D:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h1D00:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h1D26:big', 'ok len=200000 prefix=Yes');
        Observer.Expect('g0802h1234:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_HeaderCrcMember2()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('HeaderCrcMember2'), Observer);
        Observer.Expect('v13+g0802h1D26:empty', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+g0802h1234:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0802h261D:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('big+g0802h1D26:empty', 'ok len=200000 prefix=Yes');
        Observer.Expect('big+g0802h1234:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('v13+v13+g0802h1234:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=26 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_HeaderCrcOtherFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('HeaderCrcOtherFlags'), Observer);
        Observer.Expect('hex:1F8B08060000000000000200414200000300000000000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B08060000000000000200414227410300000000000000000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B080A00000000000041000000030000000000000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B080A000000000000410017B2030000000000000000000000', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B081200000000000041000000030000000000000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B081200000000000041007E52030000000000000000000000', 'ok len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_HeaderCrcOtherFlagsTail()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('HeaderCrcOtherFlagsTail'), Observer);
        Observer.Expect('v13+hex:1F8B08060000000000000200414200000300000000000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08060000000000000200414227410300000000000000000000', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B080A00000000000041000000030000000000000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B080A000000000000410017B2030000000000000000000000', 'ok len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B081200000000000041000000030000000000000000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B081200000000000041007E52030000000000000000000000', 'ok len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_FirstMethod()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('FirstMethod'), Observer);
        Observer.Expect('g0000:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0700:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0900:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g6300:v100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0000:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0700:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0900:big', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailMethod()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailMethod'), Observer);
        Observer.Expect('v13+g0000:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0700:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0900:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('big+g0700:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Expect('v13+v13+g0900:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=26 prefix=Yes');
        Observer.Expect('v13+g0000:v13', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0700:v13', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailShortMethod()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailShortMethod'), Observer);
        Observer.Expect('v13+hex:1F8B0000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0700', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0900', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B07000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_TailShortFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('TailShortFlags'), Observer);
        Observer.Expect('v13+hex:1F8B0860', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08A0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B08C0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B0822', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+hex:1F8B086000000000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_ShortOtherMethod()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('ShortOtherMethod'), Observer);
        Observer.Expect('hex:00', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B07', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B00', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B09', 'ok len=0 prefix=Yes');
        Observer.Expect('hex:1F8B4100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0700', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_ShortOtherFlags()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('ShortOtherFlags'), Observer);
        Observer.Expect('hex:1F8B0000', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0900', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0860', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B08A0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B08C0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('hex:1F8B0822', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_DoubleFaultFirst()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('DoubleFaultFirst'), Observer);
        Observer.Expect('g0860:empty+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0860:empty+g0820:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0860:v13+hex:1F8B63+pat100', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0700:empty+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h1234:empty+g08E0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_DoubleFaultLater()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('DoubleFaultLater'), Observer);
        Observer.Expect('v13+g0860:empty+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0700:empty+g0820:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0802h1234:empty+hdr+hex:FF', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('big+g0860:empty+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=200000 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipShape_LaterAfterUnmeasured()
    var
        Observer: Codeunit "Probe Observer";
        Shapes: Codeunit "GZip Shape Helper";
    begin
        Shapes.Cells(Shapes.Family('LaterAfterUnmeasured'), Observer);
        Observer.Expect('g0860:v13+g0820:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0700:v13+g08E0:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('g0802h1D26:v13+g0820:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('g0802h1D26:v13+hex:1F8B6300', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('g0822h:v13+g6300:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('v13+g0860:empty+v13+g0820:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=13 prefix=Yes');
        Observer.Expect('v13+g0802h1D26:v13+g0802h:empty', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=26 prefix=Yes');
        Observer.Expect('v13+g0802h1D26:v13', 'ok len=26 prefix=Yes');
        Observer.Verify();
    end;
}
