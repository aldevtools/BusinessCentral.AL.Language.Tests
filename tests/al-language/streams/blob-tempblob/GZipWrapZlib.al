// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit-system-data-compression-data-compression
// Scope: in-scope (System Application "Data Compression" GZipDecompress over a Temp Blob OutStream; raw deflate data written by zlib, in base64)
// Fixtures used: Probe Observer (69160); GZip Wrap Helper (75308); own codeunit 75299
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

codeunit 75299 "GZip Wrap Zlib"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Raw deflate data (no zlib header) that zlib 1.x at level 1 writes for 81921 pattern bytes, in base64.
    local procedure Zlib81921L1(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7dnHEcNQEMPQWr+z5RzkVL37wLyzbpqVSIBjsVytN9vdfjocT+fL9XZ/POfX+/P9DU+8A3fgW/A/8E+UC7JRP9CR9ERdGS8gI2QUISOUz3SwPYwX68d8sr8MuBXAEmINsohZBZERMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowl');
        Data.Append('Y8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8');
        Data.Append('ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkg');
        Data.Append('G2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYM');
        Data.Append('GSGjPhmNPw==');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 9 writes for 81921 pattern bytes, in base64.
    local procedure Zlib81921L9(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7de3EYAwAACxWU3G5GDS9MwBp1rddx+yvCirumlj1w/jNC/rtqfjvO4nEEIIIYQQQggh5CeiCCGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGE');
        Data.Append('EP9PCCGEEEIIIYQQ/08IIYQQQgghhBD/TwghhBBCCCGEEP9PCCGEEEIIIYQQ/08IIYQQQgghhBD/TwghhBBCCCGEEP9PCCGEEEIIIYQQ/08IIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYR85P9f');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 1 writes for 102400 pattern bytes, in base64.
    local procedure Zlib102400L1(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7dlJEoIAFAPRs+KIs6KCenrv0fXW7KgPSXeG1Xqz3e3Hw/F0vlxv98f0fL3n5fP9DZ54B+7At+B/4J8oF2SjfqAj6Ym6Ml5ARsgoQkYon+lgexgv1o/5ZH8ZcCuAJcQaZBGzCiIjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlL');
        Data.Append('xpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5');
        Data.Append('yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJB');
        Data.Append('NsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZ');
        Data.Append('MkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5/AE=');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 9 writes for 102400 pattern bytes, in base64.
    local procedure Zlib102400L9(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7de3EYAwAACxWU3G5GDS9BRswalW992HLC/Kqm7a2PXDOM3Luu3pOK/7CYQQQgghhBBCCPmJKEIIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYT4f0IIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYT4f0IIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEII');
        Data.Append('IcT/E0IIIYQQQgghxP8TQgghhBBCCCHE/xNCCCGEEEIIIcT/E0IIIYQQQgghxP8TQgghhBBCCCHE/xNCCCGEEEIIIcT/E0IIIYQQQgghxP8TQgghhBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQggh/p8QQgghhBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQggh/p8QQggh');
        Data.Append('hBBCCCH+nxBCCCGEEEIIIZ+8');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 1 writes for 131073 pattern bytes, in base64.
    local procedure Zlib131073L1(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7dnHEcNQEMPQWr+z5RzkVL37wLyzbpqVSIBjsVytN9vdfjocT+fL9XZ/POfX+/P9DU+8A3fgW/A/8E+UC7JRP9CR9ERdGS8gI2QUISOUz3SwPYwX68d8sr8MuBXAEmINsohZBZERMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowl');
        Data.Append('Y8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8');
        Data.Append('ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkg');
        Data.Append('G2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYM');
        Data.Append('GSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWy');
        Data.Append('QBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCNzqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhm5clfev3Jkg2yQDbJBNsgG2eh8Op/OZ/Ox+dh8ZIEskAWyQBbIApaMJWPJWDKWjCVjyZARMuqTkSt35f0rRzbIBtkgG2SDbJCN');
        Data.Append('zqfz6Xw2H5uPzUcWyAJZIAtkgSxgyVgylowlY8lYMpYMGSGjPhmNPw==');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 9 writes for 131073 pattern bytes, in base64.
    local procedure Zlib131073L9(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7de3EYAwAACxWU3G5GDS9KxAzalW992HLC/Kqm7a2PXDOM3Luu3pOK/7CYQQQgghhBBCCPmJKEIIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYT4f0IIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYT4f0IIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEII');
        Data.Append('IcT/E0IIIYQQQgghxP8TQgghhBBCCCHE/xNCCCGEEEIIIcT/E0IIIYQQQgghxP8TQgghhBBCCCHE/xNCCCGEEEIIIcT/E0IIIYQQQgghxP8TQgghhBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQggh/p8QQgghhBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQggh/p8QQggh');
        Data.Append('hBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgj5/P8v');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 1 writes for 1048576 pattern bytes, in base64.
    local procedure Zlib1MBL1(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7dlJEoIAFAPRs+KIs6KCenrv0fXW7KgPSXeG1Xqz3e3Hw/F0vlxv98f0fL3n5fP9DZ54B+7At+B/4J8oF2SjfqAj6Ym6Ml5ARsgoQkYon+lgexgv1o/5ZH8ZcCuAJcQaZBGzCiIjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlL');
        Data.Append('xpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5');
        Data.Append('yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJB');
        Data.Append('NsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZ');
        Data.Append('MkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtk');
        Data.Append('gSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAb');
        Data.Append('nU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy');
        Data.Append('5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZ');
        Data.Append('S8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/ls');
        Data.Append('PjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XI');
        Data.Append('BtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQs');
        Data.Append('GUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48s');
        Data.Append('kAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SD');
        Data.Append('bJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEj');
        Data.Append('ZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbI');
        Data.Append('AlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5');
        Data.Append('dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fu');
        Data.Append('yvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFk');
        Data.Append('LBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj');
        Data.Append('87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQ');
        Data.Append('DbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKx');
        Data.Append('ZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZ');
        Data.Append('IAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG');
        Data.Append('2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJG');
        Data.Append('fTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQ');
        Data.Append('BSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n');
        Data.Append('0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68');
        Data.Append('f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aS');
        Data.Append('sWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYf');
        Data.Append('m48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkg');
        Data.Append('G2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvG');
        Data.Append('kiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWy');
        Data.Append('QBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJAN');
        Data.Append('stH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQn');
        Data.Append('I1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnA');
        Data.Append('krFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6d');
        Data.Append('z+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtX');
        Data.Append('jmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlL');
        Data.Append('xpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5');
        Data.Append('yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJB');
        Data.Append('NsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZ');
        Data.Append('MkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtk');
        Data.Append('gSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAb');
        Data.Append('nU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy');
        Data.Append('5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZ');
        Data.Append('S8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/ls');
        Data.Append('PjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XIBtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTJy5a68f+XI');
        Data.Append('BtkgG2SDbJANstH5dD6dz+Zj87H5yAJZIAtkgSyQBSwZS8aSsWQsGUvGkiEjZNQnI1fuyvtXjmyQDbJBNsgG2SAbnU/n0/lsPjYfm48skAWyQBbIAlnAkrFkLBlLxpKxZCwZMkJGfTL6Aw==');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 6 writes for 1048576 pattern bytes, in base64.
    local procedure Zlib1MBL6(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7c63UQMAAEWxWU3OGJs8PUv84h2nWo0OF5dX1ze3d/cPj0/PL6/Ht9P5/ePz6/vn90AIIYQQQgghhJB/IrUPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7');
        Data.Append('EEIIIYQQQgghZC+1DyGEEEIIIYQQQvZS+xBCCCGEEEIIIWQvtQ8hhBBCCCGEEEL2UvsQQgghhBBCCCFkL7UPIYQQQgghhBBC9lL7EEIIIYQQQgghZC+1DyGEEEIIIYQQQvbyBw==');
        exit(Data.ToText());
    end;

    // Raw deflate data (no zlib header) that zlib 1.x at level 9 writes for 1048576 pattern bytes, in base64.
    local procedure Zlib1MBL9(): Text
    var
        Data: TextBuilder;
    begin
        Data.Append('7de3EYAwAACxWU3G5GDS9ExBw6lW992HLC/Kqm7a2PXDOM3Luu3pOK/7CYQQQgghhBBCCPmJKEIIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYT4f0IIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEIIIYT4f0IIIYQQQgghhPh/QgghhBBCCCGE+H9CCCGEEEII');
        Data.Append('IcT/E0IIIYQQQgghxP8TQgghhBBCCCHE/xNCCCGEEEIIIcT/E0IIIYQQQgghxP8TQgghhBBCCCHE/xNCCCGEEEIIIcT/E0IIIYQQQgghxP8TQgghhBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQggh/p8QQgghhBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQggh/p8QQggh');
        Data.Append('hBBCCCH+nxBCCCGEEEIIIf6fEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEKI/9eKEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+E');
        Data.Append('EEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCiP/XihBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQoj/14oQQgghhBBC');
        Data.Append('CPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEKI/9eKEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEII');
        Data.Append('IYQQQgjx/4QQQgghhBBCiP9XhBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQoj/V4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/');
        Data.Append('hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEKI/1eEEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCiP9XhBBCCCGEEEII8f+EEEIIIYQQ');
        Data.Append('Qgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQoj/V4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBC');
        Data.Append('CCGEEEKI/1eEEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCiP9XhBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx');
        Data.Append('/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQoj/V4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEIIUYQQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQ');
        Data.Append('Qgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQgjx/4QQQgghhBBCCPH/hBBCCCGEEEII8f+EEEIIIYQQQoj/J4QQQgghhBBCiP8nhBBCCCGEEEKI/yeEEEIIIYQQQoj/J4QQQgghhBBCiP8nhBBCCCGEEEKI/yeEEEIIIYQQQoj/J4QQQgghhBBCiP8nhBBC');
        Data.Append('CCGEEEL8PyGEEEIIIYQQQvw/IYQQQgghhBBC/D8hhBBCCCGEEEL8PyGEEEIIIYQQQvw/IYQQQgghhBBC/D8hhBBCCCGEEEL8PyGEEEIIIYQQQvw/IYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8J');
        Data.Append('IYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ/68VIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEP+vFSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGE');
        Data.Append('EOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBD/rxUhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ/68VIYQQ');
        Data.Append('QgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEP+vCCGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/');
        Data.Append('CSGEEEIIIYQQ4v8JIYQQQgghhBD/rwghhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ/68IIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQggh');
        Data.Append('hBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEP+vCCGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBD/rwghhBBCCCGEEOL/CSGE');
        Data.Append('EEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ/68IIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi');
        Data.Append('/wkhhBBCCCGEEP+vCCGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBD/rwghhBBCCCGEEOL/CSGEEEIIIYQQ4v8JIYQQQgghhBDi/wkhhBBCCCGEEOL/CSGEEEII');
        Data.Append('IYQQ8rW8');
        exit(Data.ToText());
    end;

    [Test]
    procedure GZipWrap_Zlib81921_TrailerKinds()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "GZip Wrap Helper";
    begin
        Helper.Base64Cells(81921, Zlib81921L1(), 'valid,crc0,both0,cut0', 'l1_', Observer);
        Helper.Base64Cells(81921, Zlib81921L9(), 'valid,crc0,both0,cut0', 'l9_', Observer);
        Observer.Expect('l1_deflate_len', '607');
        Observer.Expect('l1_valid', 'ok len=81921 prefix=Yes');
        Observer.Expect('l1_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l1_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l1_cut0', 'ok len=81921 prefix=Yes');
        Observer.Expect('l9_deflate_len', '264');
        Observer.Expect('l9_valid', 'ok len=81921 prefix=Yes');
        Observer.Expect('l9_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l9_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l9_cut0', 'ok len=81921 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipWrap_Zlib102400_TrailerKinds()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "GZip Wrap Helper";
    begin
        Helper.Base64Cells(102400, Zlib102400L1(), 'valid,crc0,both0,cut0', 'l1_', Observer);
        Helper.Base64Cells(102400, Zlib102400L9(), 'valid,crc0,both0,cut0', 'l9_', Observer);
        Observer.Expect('l1_deflate_len', '746');
        Observer.Expect('l1_valid', 'ok len=102400 prefix=Yes');
        Observer.Expect('l1_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l1_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l1_cut0', 'ok len=102400 prefix=Yes');
        Observer.Expect('l9_deflate_len', '318');
        Observer.Expect('l9_valid', 'ok len=102400 prefix=Yes');
        Observer.Expect('l9_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l9_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=0 prefix=Yes');
        Observer.Expect('l9_cut0', 'ok len=102400 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipWrap_Zlib131073_TrailerKinds()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "GZip Wrap Helper";
    begin
        Helper.Base64Cells(131073, Zlib131073L1(), 'valid,crc0,both0,cut0', 'l1_', Observer);
        Helper.Base64Cells(131073, Zlib131073L9(), 'valid,crc0,both0,cut0', 'l9_', Observer);
        Observer.Expect('l1_deflate_len', '940');
        Observer.Expect('l1_valid', 'ok len=131073 prefix=Yes');
        Observer.Expect('l1_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('l1_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('l1_cut0', 'ok len=131073 prefix=Yes');
        Observer.Expect('l9_deflate_len', '396');
        Observer.Expect('l9_valid', 'ok len=131073 prefix=Yes');
        Observer.Expect('l9_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('l9_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=131072 prefix=Yes');
        Observer.Expect('l9_cut0', 'ok len=131073 prefix=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GZipWrap_Zlib1MB_TrailerKinds()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "GZip Wrap Helper";
    begin
        Helper.Base64Cells(1048576, Zlib1MBL1(), 'valid,crc0,both0,cut0', 'l1_', Observer);
        Helper.Base64Cells(1048576, Zlib1MBL6(), 'valid,crc0,both0,cut0', 'l6_', Observer);
        Helper.Base64Cells(1048576, Zlib1MBL9(), 'valid,crc0,both0,cut0', 'l9_', Observer);
        Observer.Expect('l1_deflate_len', '7156');
        Observer.Expect('l1_valid', 'ok len=1048576 prefix=Yes');
        Observer.Expect('l1_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('l1_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('l1_cut0', 'ok len=1048576 prefix=Yes');
        Observer.Expect('l6_deflate_len', '3250');
        Observer.Expect('l6_valid', 'ok len=1048576 prefix=Yes');
        Observer.Expect('l6_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('l6_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('l6_cut0', 'ok len=1048576 prefix=Yes');
        Observer.Expect('l9_deflate_len', '2856');
        Observer.Expect('l9_valid', 'ok len=1048576 prefix=Yes');
        Observer.Expect('l9_crc0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('l9_both0', 'error:A call to System.IO.Compression.GZipStream.CopyTo failed with this message: The archive entry was compressed using an unsupported compression method.|DotNetInvoke:InvalidData len=917504 prefix=Yes');
        Observer.Expect('l9_cut0', 'ok len=1048576 prefix=Yes');
        Observer.Verify();
    end;
}
