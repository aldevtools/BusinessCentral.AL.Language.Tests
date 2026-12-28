// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT IH More Images" (74950); Base Application "Image Handler Management" (5080)
// Probe (al-runner issue 10021, round 1 of the runner review): GetImageSize and ScaleDown (4x2 limit) on more inputs than
// ImageHandlerGetSize.al: TIFF (little-endian, big-endian, LZW, header only, cut, garbage after the signature), ICO (BMP entry, PNG entry,
// header only, no entries, cut), WebP (lossy, lossy with alpha, lossless, header only, cut), JPEG (baseline, progressive, cut after the
// start marker, the first segment, the start of the frame header, the frame header, before the scan and in the scan), BMP (header only,
// file header only, cut body, top-down, OS/2 core header), GIF (89a, a screen size that differs from the image size, cut after the
// signature, the screen descriptor, the color table and the image descriptor), a single-line SVG, an SVG with an XML prolog, plain PBM
// text on one line and on several, PGM text and binary PBM. Object id 74951.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three). GetImageSize returns true and leaves Position at 1 for every input.
//   - TIFF (also a valid little-endian, big-endian or LZW file), ICO (BMP or PNG entry), WebP (lossy, alpha, lossless), a single-line SVG,
//     an SVG with a prolog, plain PBM, PGM and binary PBM all give 1x1, and so do the same files cut short. ScaleDown writes an output as long
//     as the input.
//   - JPEG: baseline and progressive give 16x8. A file cut after its start marker, after the first segment or inside the frame header gives
//     1x1; a file cut after the frame header, before the scan or inside the scan gives 8x4. ScaleDown writes an output
//     as long as the input for the 1x1 ones and resizes the others; a resized JPEG is a JPEG, as on Windows BC 28.4 (Windows nightly of 2026-12-22,
//     LT IH Scale). Its length is not asserted: the bc-linux image writes 759 bytes with its own encoder, Windows BC has not been read for it.
//   - BMP: the 54-byte header alone, a cut body and a top-down bitmap (negative height) give 8x4; the 14-byte file header alone gives 1x1.
//     A bitmap with the 12-byte OS/2 core header gives 262152x1572865, the header read as if it were the 40-byte one.
//   - GIF: the size is the screen size of the screen descriptor (20x10 for a file whose image is 8x4), not the size of the image
//     descriptor; the signature alone gives 1x1, the signature with the screen descriptor and every longer cut give 8x4.

using System.Media;
using System.Text;
using System.Utilities;

codeunit 74951 "LT IH Inputs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Probe(var Observer: Codeunit "Probe Observer"; Tag: Text)
    var
        Images: Codeunit "LT IH More Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load(Tag, TempBlob);
        TempBlob.CreateInStream(InStr);
        Width := -1;
        Height := -1;
        ClearLastError();
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe(Tag + ' ok', Format(Ok));
        Observer.Observe(Tag + ' size', Format(Width) + 'x' + Format(Height));
        Observer.Observe(Tag + ' length', Format(TempBlob.Length()));
        Observer.Observe(Tag + ' position', Format(InStr.Position));
        Observer.Observe(Tag + ' eos', Format(InStr.EOS));
        if not Ok then
            Observer.ObserveError(Tag + ' error');
    end;

    local procedure ScaleProbe(var Observer: Codeunit "Probe Observer"; Tag: Text)
    var
        Target: Codeunit "Temp Blob";
    begin
        ScaleTo(Observer, Tag, Target);
    end;

    /// A JPEG that is resized: the format of the output is observed; its length depends on the JPEG encoder of the server's platform.
    local procedure JpegScaleProbe(var Observer: Codeunit "Probe Observer"; Tag: Text)
    var
        Target: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        InStr: InStream;
    begin
        ScaleTo(Observer, Tag, Target);
        Target.CreateInStream(InStr);
        Observer.Observe(Tag + ' ScaleDown output starts with', CopyStr(Base64Convert.ToBase64(InStr), 1, 8));
        Observer.Ignore(Tag + ' ScaleDown output length');
    end;

    local procedure ScaleTo(var Observer: Codeunit "Probe Observer"; Tag: Text; var Target: Codeunit "Temp Blob")
    var
        Images: Codeunit "LT IH More Images";
        Mgt: Codeunit "Image Handler Management";
        Source: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        Ok: Boolean;
    begin
        Images.Load(Tag, Source);
        Source.CreateInStream(InStr);
        Target.CreateOutStream(OutStr);
        ClearLastError();
        Ok := Mgt.ScaleDown(InStr, OutStr, 4, 2);
        Observer.Observe(Tag + ' ScaleDown ok', Format(Ok));
        Observer.Observe(Tag + ' ScaleDown output length', Format(Target.Length()));
        if not Ok then
            Observer.ObserveError(Tag + ' ScaleDown error');
    end;

    [Test]
    procedure GetImageSize_Tiff_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'tiffLe16x8');
        Probe(Observer, 'tiffBe8x4');
        Probe(Observer, 'tiffLzw16x8');
        Probe(Observer, 'tiffHeaderOnly');
        Observer.Expect('tiffLe16x8 ok', 'Yes');
        Observer.Expect('tiffLe16x8 size', '1x1');
        Observer.Expect('tiffLe16x8 length', '524');
        Observer.Expect('tiffLe16x8 position', '1');
        Observer.Expect('tiffLe16x8 eos', 'No');
        Observer.Expect('tiffBe8x4 ok', 'Yes');
        Observer.Expect('tiffBe8x4 size', '1x1');
        Observer.Expect('tiffBe8x4 length', '236');
        Observer.Expect('tiffBe8x4 position', '1');
        Observer.Expect('tiffBe8x4 eos', 'No');
        Observer.Expect('tiffLzw16x8 ok', 'Yes');
        Observer.Expect('tiffLzw16x8 size', '1x1');
        Observer.Expect('tiffLzw16x8 length', '536');
        Observer.Expect('tiffLzw16x8 position', '1');
        Observer.Expect('tiffLzw16x8 eos', 'No');
        Observer.Expect('tiffHeaderOnly ok', 'Yes');
        Observer.Expect('tiffHeaderOnly size', '1x1');
        Observer.Expect('tiffHeaderOnly length', '8');
        Observer.Expect('tiffHeaderOnly position', '1');
        Observer.Expect('tiffHeaderOnly eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Tiff_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'tiffLe16x8');
        ScaleProbe(Observer, 'tiffBe8x4');
        ScaleProbe(Observer, 'tiffLzw16x8');
        ScaleProbe(Observer, 'tiffHeaderOnly');
        Observer.Expect('tiffLe16x8 ScaleDown ok', 'Yes');
        Observer.Expect('tiffLe16x8 ScaleDown output length', '524');
        Observer.Expect('tiffBe8x4 ScaleDown ok', 'Yes');
        Observer.Expect('tiffBe8x4 ScaleDown output length', '236');
        Observer.Expect('tiffLzw16x8 ScaleDown ok', 'Yes');
        Observer.Expect('tiffLzw16x8 ScaleDown output length', '536');
        Observer.Expect('tiffHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('tiffHeaderOnly ScaleDown output length', '8');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Tiff_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'tiffSigOnly');
        Probe(Observer, 'tiffCut20');
        Probe(Observer, 'tiffGarbage');
        Observer.Expect('tiffSigOnly ok', 'Yes');
        Observer.Expect('tiffSigOnly size', '1x1');
        Observer.Expect('tiffSigOnly length', '4');
        Observer.Expect('tiffSigOnly position', '1');
        Observer.Expect('tiffSigOnly eos', 'No');
        Observer.Expect('tiffCut20 ok', 'Yes');
        Observer.Expect('tiffCut20 size', '1x1');
        Observer.Expect('tiffCut20 length', '20');
        Observer.Expect('tiffCut20 position', '1');
        Observer.Expect('tiffCut20 eos', 'No');
        Observer.Expect('tiffGarbage ok', 'Yes');
        Observer.Expect('tiffGarbage size', '1x1');
        Observer.Expect('tiffGarbage length', '64');
        Observer.Expect('tiffGarbage position', '1');
        Observer.Expect('tiffGarbage eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Tiff_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'tiffSigOnly');
        ScaleProbe(Observer, 'tiffCut20');
        ScaleProbe(Observer, 'tiffGarbage');
        Observer.Expect('tiffSigOnly ScaleDown ok', 'Yes');
        Observer.Expect('tiffSigOnly ScaleDown output length', '4');
        Observer.Expect('tiffCut20 ScaleDown ok', 'Yes');
        Observer.Expect('tiffCut20 ScaleDown output length', '20');
        Observer.Expect('tiffGarbage ScaleDown ok', 'Yes');
        Observer.Expect('tiffGarbage ScaleDown output length', '64');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Ico_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'icoBmp16x16');
        Probe(Observer, 'icoBmp32x16');
        Probe(Observer, 'icoPng32x32');
        Probe(Observer, 'icoHeaderOnly');
        Observer.Expect('icoBmp16x16 ok', 'Yes');
        Observer.Expect('icoBmp16x16 size', '1x1');
        Observer.Expect('icoBmp16x16 length', '1150');
        Observer.Expect('icoBmp16x16 position', '1');
        Observer.Expect('icoBmp16x16 eos', 'No');
        Observer.Expect('icoBmp32x16 ok', 'Yes');
        Observer.Expect('icoBmp32x16 size', '1x1');
        Observer.Expect('icoBmp32x16 length', '2174');
        Observer.Expect('icoBmp32x16 position', '1');
        Observer.Expect('icoBmp32x16 eos', 'No');
        Observer.Expect('icoPng32x32 ok', 'Yes');
        Observer.Expect('icoPng32x32 size', '1x1');
        Observer.Expect('icoPng32x32 length', '126');
        Observer.Expect('icoPng32x32 position', '1');
        Observer.Expect('icoPng32x32 eos', 'No');
        Observer.Expect('icoHeaderOnly ok', 'Yes');
        Observer.Expect('icoHeaderOnly size', '1x1');
        Observer.Expect('icoHeaderOnly length', '6');
        Observer.Expect('icoHeaderOnly position', '1');
        Observer.Expect('icoHeaderOnly eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Ico_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'icoBmp16x16');
        ScaleProbe(Observer, 'icoBmp32x16');
        ScaleProbe(Observer, 'icoPng32x32');
        ScaleProbe(Observer, 'icoHeaderOnly');
        Observer.Expect('icoBmp16x16 ScaleDown ok', 'Yes');
        Observer.Expect('icoBmp16x16 ScaleDown output length', '1150');
        Observer.Expect('icoBmp32x16 ScaleDown ok', 'Yes');
        Observer.Expect('icoBmp32x16 ScaleDown output length', '2174');
        Observer.Expect('icoPng32x32 ScaleDown ok', 'Yes');
        Observer.Expect('icoPng32x32 ScaleDown output length', '126');
        Observer.Expect('icoHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('icoHeaderOnly ScaleDown output length', '6');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Ico_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'icoSigOnly');
        Probe(Observer, 'icoZeroEntries');
        Probe(Observer, 'icoCut30');
        Observer.Expect('icoSigOnly ok', 'Yes');
        Observer.Expect('icoSigOnly size', '1x1');
        Observer.Expect('icoSigOnly length', '4');
        Observer.Expect('icoSigOnly position', '1');
        Observer.Expect('icoSigOnly eos', 'No');
        Observer.Expect('icoZeroEntries ok', 'Yes');
        Observer.Expect('icoZeroEntries size', '1x1');
        Observer.Expect('icoZeroEntries length', '6');
        Observer.Expect('icoZeroEntries position', '1');
        Observer.Expect('icoZeroEntries eos', 'No');
        Observer.Expect('icoCut30 ok', 'Yes');
        Observer.Expect('icoCut30 size', '1x1');
        Observer.Expect('icoCut30 length', '30');
        Observer.Expect('icoCut30 position', '1');
        Observer.Expect('icoCut30 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Ico_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'icoSigOnly');
        ScaleProbe(Observer, 'icoZeroEntries');
        ScaleProbe(Observer, 'icoCut30');
        Observer.Expect('icoSigOnly ScaleDown ok', 'Yes');
        Observer.Expect('icoSigOnly ScaleDown output length', '4');
        Observer.Expect('icoZeroEntries ScaleDown ok', 'Yes');
        Observer.Expect('icoZeroEntries ScaleDown output length', '6');
        Observer.Expect('icoCut30 ScaleDown ok', 'Yes');
        Observer.Expect('icoCut30 ScaleDown output length', '30');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_WebP_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'webpLossy16x8');
        Probe(Observer, 'webpLossyAlpha16x8');
        Probe(Observer, 'webpLossless16x8');
        Probe(Observer, 'webpHeaderOnly');
        Observer.Expect('webpLossy16x8 ok', 'Yes');
        Observer.Expect('webpLossy16x8 size', '1x1');
        Observer.Expect('webpLossy16x8 length', '90');
        Observer.Expect('webpLossy16x8 position', '1');
        Observer.Expect('webpLossy16x8 eos', 'No');
        Observer.Expect('webpLossyAlpha16x8 ok', 'Yes');
        Observer.Expect('webpLossyAlpha16x8 size', '1x1');
        Observer.Expect('webpLossyAlpha16x8 length', '126');
        Observer.Expect('webpLossyAlpha16x8 position', '1');
        Observer.Expect('webpLossyAlpha16x8 eos', 'No');
        Observer.Expect('webpLossless16x8 ok', 'Yes');
        Observer.Expect('webpLossless16x8 size', '1x1');
        Observer.Expect('webpLossless16x8 length', '54');
        Observer.Expect('webpLossless16x8 position', '1');
        Observer.Expect('webpLossless16x8 eos', 'No');
        Observer.Expect('webpHeaderOnly ok', 'Yes');
        Observer.Expect('webpHeaderOnly size', '1x1');
        Observer.Expect('webpHeaderOnly length', '12');
        Observer.Expect('webpHeaderOnly position', '1');
        Observer.Expect('webpHeaderOnly eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_WebP_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'webpLossy16x8');
        ScaleProbe(Observer, 'webpLossyAlpha16x8');
        ScaleProbe(Observer, 'webpLossless16x8');
        ScaleProbe(Observer, 'webpHeaderOnly');
        Observer.Expect('webpLossy16x8 ScaleDown ok', 'Yes');
        Observer.Expect('webpLossy16x8 ScaleDown output length', '90');
        Observer.Expect('webpLossyAlpha16x8 ScaleDown ok', 'Yes');
        Observer.Expect('webpLossyAlpha16x8 ScaleDown output length', '126');
        Observer.Expect('webpLossless16x8 ScaleDown ok', 'Yes');
        Observer.Expect('webpLossless16x8 ScaleDown output length', '54');
        Observer.Expect('webpHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('webpHeaderOnly ScaleDown output length', '12');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_WebP_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'webpCut20');
        Observer.Expect('webpCut20 ok', 'Yes');
        Observer.Expect('webpCut20 size', '1x1');
        Observer.Expect('webpCut20 length', '20');
        Observer.Expect('webpCut20 position', '1');
        Observer.Expect('webpCut20 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_WebP_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'webpCut20');
        Observer.Expect('webpCut20 ScaleDown ok', 'Yes');
        Observer.Expect('webpCut20 ScaleDown output length', '20');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Jpeg_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'jpegBaseline16x8');
        Probe(Observer, 'jpegProgressive16x8');
        Probe(Observer, 'jpegSoiOnly');
        Probe(Observer, 'jpegCutAfterApp0');
        Observer.Expect('jpegBaseline16x8 ok', 'Yes');
        Observer.Expect('jpegBaseline16x8 size', '16x8');
        Observer.Expect('jpegBaseline16x8 length', '656');
        Observer.Expect('jpegBaseline16x8 position', '1');
        Observer.Expect('jpegBaseline16x8 eos', 'No');
        Observer.Expect('jpegProgressive16x8 ok', 'Yes');
        Observer.Expect('jpegProgressive16x8 size', '16x8');
        Observer.Expect('jpegProgressive16x8 length', '542');
        Observer.Expect('jpegProgressive16x8 position', '1');
        Observer.Expect('jpegProgressive16x8 eos', 'No');
        Observer.Expect('jpegSoiOnly ok', 'Yes');
        Observer.Expect('jpegSoiOnly size', '1x1');
        Observer.Expect('jpegSoiOnly length', '2');
        Observer.Expect('jpegSoiOnly position', '1');
        Observer.Expect('jpegSoiOnly eos', 'No');
        Observer.Expect('jpegCutAfterApp0 ok', 'Yes');
        Observer.Expect('jpegCutAfterApp0 size', '1x1');
        Observer.Expect('jpegCutAfterApp0 length', '20');
        Observer.Expect('jpegCutAfterApp0 position', '1');
        Observer.Expect('jpegCutAfterApp0 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Jpeg_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        JpegScaleProbe(Observer, 'jpegBaseline16x8');
        JpegScaleProbe(Observer, 'jpegProgressive16x8');
        ScaleProbe(Observer, 'jpegSoiOnly');
        ScaleProbe(Observer, 'jpegCutAfterApp0');
        Observer.Expect('jpegBaseline16x8 ScaleDown ok', 'Yes');
        Observer.Expect('jpegBaseline16x8 ScaleDown output starts with', '/9j/4AAQ');
        Observer.Expect('jpegProgressive16x8 ScaleDown ok', 'Yes');
        Observer.Expect('jpegProgressive16x8 ScaleDown output starts with', '/9j/4AAQ');
        Observer.Expect('jpegSoiOnly ScaleDown ok', 'Yes');
        Observer.Expect('jpegSoiOnly ScaleDown output length', '2');
        Observer.Expect('jpegCutAfterApp0 ScaleDown ok', 'Yes');
        Observer.Expect('jpegCutAfterApp0 ScaleDown output length', '20');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Jpeg_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'jpegCutInSof0');
        Probe(Observer, 'jpegCutAfterSof0');
        Probe(Observer, 'jpegCutBeforeScan');
        Probe(Observer, 'jpegCutInScan');
        Observer.Expect('jpegCutInSof0 ok', 'Yes');
        Observer.Expect('jpegCutInSof0 size', '1x1');
        Observer.Expect('jpegCutInSof0 length', '164');
        Observer.Expect('jpegCutInSof0 position', '1');
        Observer.Expect('jpegCutInSof0 eos', 'No');
        Observer.Expect('jpegCutAfterSof0 ok', 'Yes');
        Observer.Expect('jpegCutAfterSof0 size', '8x4');
        Observer.Expect('jpegCutAfterSof0 length', '177');
        Observer.Expect('jpegCutAfterSof0 position', '1');
        Observer.Expect('jpegCutAfterSof0 eos', 'No');
        Observer.Expect('jpegCutBeforeScan ok', 'Yes');
        Observer.Expect('jpegCutBeforeScan size', '8x4');
        Observer.Expect('jpegCutBeforeScan length', '609');
        Observer.Expect('jpegCutBeforeScan position', '1');
        Observer.Expect('jpegCutBeforeScan eos', 'No');
        Observer.Expect('jpegCutInScan ok', 'Yes');
        Observer.Expect('jpegCutInScan size', '8x4');
        Observer.Expect('jpegCutInScan length', '629');
        Observer.Expect('jpegCutInScan position', '1');
        Observer.Expect('jpegCutInScan eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Jpeg_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'jpegCutInSof0');
        JpegScaleProbe(Observer, 'jpegCutAfterSof0');
        JpegScaleProbe(Observer, 'jpegCutBeforeScan');
        JpegScaleProbe(Observer, 'jpegCutInScan');
        Observer.Expect('jpegCutInSof0 ScaleDown ok', 'Yes');
        Observer.Expect('jpegCutInSof0 ScaleDown output length', '164');
        Observer.Expect('jpegCutAfterSof0 ScaleDown ok', 'Yes');
        Observer.Expect('jpegCutAfterSof0 ScaleDown output starts with', '/9j/4AAQ');
        Observer.Expect('jpegCutBeforeScan ScaleDown ok', 'Yes');
        Observer.Expect('jpegCutBeforeScan ScaleDown output starts with', '/9j/4AAQ');
        Observer.Expect('jpegCutInScan ScaleDown ok', 'Yes');
        Observer.Expect('jpegCutInScan ScaleDown output starts with', '/9j/4AAQ');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Bmp_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'bmpHeaderOnly');
        Probe(Observer, 'bmpFileHeaderOnly');
        Probe(Observer, 'bmpCutBody');
        Probe(Observer, 'bmpTopDown8x4');
        Observer.Expect('bmpHeaderOnly ok', 'Yes');
        Observer.Expect('bmpHeaderOnly size', '8x4');
        Observer.Expect('bmpHeaderOnly length', '54');
        Observer.Expect('bmpHeaderOnly position', '1');
        Observer.Expect('bmpHeaderOnly eos', 'No');
        Observer.Expect('bmpFileHeaderOnly ok', 'Yes');
        Observer.Expect('bmpFileHeaderOnly size', '1x1');
        Observer.Expect('bmpFileHeaderOnly length', '14');
        Observer.Expect('bmpFileHeaderOnly position', '1');
        Observer.Expect('bmpFileHeaderOnly eos', 'No');
        Observer.Expect('bmpCutBody ok', 'Yes');
        Observer.Expect('bmpCutBody size', '8x4');
        Observer.Expect('bmpCutBody length', '64');
        Observer.Expect('bmpCutBody position', '1');
        Observer.Expect('bmpCutBody eos', 'No');
        Observer.Expect('bmpTopDown8x4 ok', 'Yes');
        Observer.Expect('bmpTopDown8x4 size', '8x4');
        Observer.Expect('bmpTopDown8x4 length', '150');
        Observer.Expect('bmpTopDown8x4 position', '1');
        Observer.Expect('bmpTopDown8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Bmp_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'bmpHeaderOnly');
        ScaleProbe(Observer, 'bmpFileHeaderOnly');
        ScaleProbe(Observer, 'bmpCutBody');
        ScaleProbe(Observer, 'bmpTopDown8x4');
        Observer.Expect('bmpHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('bmpHeaderOnly ScaleDown output length', '70');
        Observer.Expect('bmpFileHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('bmpFileHeaderOnly ScaleDown output length', '14');
        Observer.Expect('bmpCutBody ScaleDown ok', 'Yes');
        Observer.Expect('bmpCutBody ScaleDown output length', '70');
        Observer.Expect('bmpTopDown8x4 ScaleDown ok', 'Yes');
        Observer.Expect('bmpTopDown8x4 ScaleDown output length', '70');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Bmp_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'bmpTopDownHeaderOnly');
        Probe(Observer, 'bmpOs2Core8x4');
        Observer.Expect('bmpTopDownHeaderOnly ok', 'Yes');
        Observer.Expect('bmpTopDownHeaderOnly size', '8x4');
        Observer.Expect('bmpTopDownHeaderOnly length', '54');
        Observer.Expect('bmpTopDownHeaderOnly position', '1');
        Observer.Expect('bmpTopDownHeaderOnly eos', 'No');
        Observer.Expect('bmpOs2Core8x4 ok', 'Yes');
        Observer.Expect('bmpOs2Core8x4 size', '262152x1572865');
        Observer.Expect('bmpOs2Core8x4 length', '122');
        Observer.Expect('bmpOs2Core8x4 position', '1');
        Observer.Expect('bmpOs2Core8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Bmp_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'bmpTopDownHeaderOnly');
        ScaleProbe(Observer, 'bmpOs2Core8x4');
        Observer.Expect('bmpTopDownHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('bmpTopDownHeaderOnly ScaleDown output length', '70');
        Observer.Expect('bmpOs2Core8x4 ScaleDown ok', 'Yes');
        Observer.Expect('bmpOs2Core8x4 ScaleDown output length', '71');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Gif_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'gif89a8x4');
        Probe(Observer, 'gifScreen20x10');
        Probe(Observer, 'gifSigOnly');
        Probe(Observer, 'gifHeaderOnly');
        Observer.Expect('gif89a8x4 ok', 'Yes');
        Observer.Expect('gif89a8x4 size', '8x4');
        Observer.Expect('gif89a8x4 length', '162');
        Observer.Expect('gif89a8x4 position', '1');
        Observer.Expect('gif89a8x4 eos', 'No');
        Observer.Expect('gifScreen20x10 ok', 'Yes');
        Observer.Expect('gifScreen20x10 size', '20x10');
        Observer.Expect('gifScreen20x10 length', '162');
        Observer.Expect('gifScreen20x10 position', '1');
        Observer.Expect('gifScreen20x10 eos', 'No');
        Observer.Expect('gifSigOnly ok', 'Yes');
        Observer.Expect('gifSigOnly size', '1x1');
        Observer.Expect('gifSigOnly length', '6');
        Observer.Expect('gifSigOnly position', '1');
        Observer.Expect('gifSigOnly eos', 'No');
        Observer.Expect('gifHeaderOnly ok', 'Yes');
        Observer.Expect('gifHeaderOnly size', '8x4');
        Observer.Expect('gifHeaderOnly length', '13');
        Observer.Expect('gifHeaderOnly position', '1');
        Observer.Expect('gifHeaderOnly eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Gif_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'gif89a8x4');
        ScaleProbe(Observer, 'gifScreen20x10');
        ScaleProbe(Observer, 'gifSigOnly');
        ScaleProbe(Observer, 'gifHeaderOnly');
        Observer.Expect('gif89a8x4 ScaleDown ok', 'Yes');
        Observer.Expect('gif89a8x4 ScaleDown output length', '70');
        Observer.Expect('gifScreen20x10 ScaleDown ok', 'Yes');
        Observer.Expect('gifScreen20x10 ScaleDown output length', '70');
        Observer.Expect('gifSigOnly ScaleDown ok', 'Yes');
        Observer.Expect('gifSigOnly ScaleDown output length', '6');
        Observer.Expect('gifHeaderOnly ScaleDown ok', 'Yes');
        Observer.Expect('gifHeaderOnly ScaleDown output length', '70');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Gif_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'gifCutBeforeDescriptor');
        Probe(Observer, 'gifCutAfterDescriptor');
        Observer.Expect('gifCutBeforeDescriptor ok', 'Yes');
        Observer.Expect('gifCutBeforeDescriptor size', '8x4');
        Observer.Expect('gifCutBeforeDescriptor length', '109');
        Observer.Expect('gifCutBeforeDescriptor position', '1');
        Observer.Expect('gifCutBeforeDescriptor eos', 'No');
        Observer.Expect('gifCutAfterDescriptor ok', 'Yes');
        Observer.Expect('gifCutAfterDescriptor size', '8x4');
        Observer.Expect('gifCutAfterDescriptor length', '119');
        Observer.Expect('gifCutAfterDescriptor position', '1');
        Observer.Expect('gifCutAfterDescriptor eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Gif_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'gifCutBeforeDescriptor');
        ScaleProbe(Observer, 'gifCutAfterDescriptor');
        Observer.Expect('gifCutBeforeDescriptor ScaleDown ok', 'Yes');
        Observer.Expect('gifCutBeforeDescriptor ScaleDown output length', '70');
        Observer.Expect('gifCutAfterDescriptor ScaleDown ok', 'Yes');
        Observer.Expect('gifCutAfterDescriptor ScaleDown output length', '70');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Text_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'svgOneLine');
        Probe(Observer, 'svgProlog');
        Probe(Observer, 'pbmOneLine');
        Probe(Observer, 'pbmLines');
        Observer.Expect('svgOneLine ok', 'Yes');
        Observer.Expect('svgOneLine size', '1x1');
        Observer.Expect('svgOneLine length', '67');
        Observer.Expect('svgOneLine position', '1');
        Observer.Expect('svgOneLine eos', 'No');
        Observer.Expect('svgProlog ok', 'Yes');
        Observer.Expect('svgProlog size', '1x1');
        Observer.Expect('svgProlog length', '120');
        Observer.Expect('svgProlog position', '1');
        Observer.Expect('svgProlog eos', 'No');
        Observer.Expect('pbmOneLine ok', 'Yes');
        Observer.Expect('pbmOneLine size', '1x1');
        Observer.Expect('pbmOneLine length', '14');
        Observer.Expect('pbmOneLine position', '1');
        Observer.Expect('pbmOneLine eos', 'No');
        Observer.Expect('pbmLines ok', 'Yes');
        Observer.Expect('pbmLines size', '1x1');
        Observer.Expect('pbmLines length', '23');
        Observer.Expect('pbmLines position', '1');
        Observer.Expect('pbmLines eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Text_Part1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'svgOneLine');
        ScaleProbe(Observer, 'svgProlog');
        ScaleProbe(Observer, 'pbmOneLine');
        ScaleProbe(Observer, 'pbmLines');
        Observer.Expect('svgOneLine ScaleDown ok', 'Yes');
        Observer.Expect('svgOneLine ScaleDown output length', '67');
        Observer.Expect('svgProlog ScaleDown ok', 'Yes');
        Observer.Expect('svgProlog ScaleDown output length', '120');
        Observer.Expect('pbmOneLine ScaleDown ok', 'Yes');
        Observer.Expect('pbmOneLine ScaleDown output length', '14');
        Observer.Expect('pbmLines ScaleDown ok', 'Yes');
        Observer.Expect('pbmLines ScaleDown output length', '23');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Text_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'pgmAscii');
        Probe(Observer, 'pbmBinary4x2');
        Observer.Expect('pgmAscii ok', 'Yes');
        Observer.Expect('pgmAscii size', '1x1');
        Observer.Expect('pgmAscii length', '31');
        Observer.Expect('pgmAscii position', '1');
        Observer.Expect('pgmAscii eos', 'No');
        Observer.Expect('pbmBinary4x2 ok', 'Yes');
        Observer.Expect('pbmBinary4x2 size', '1x1');
        Observer.Expect('pbmBinary4x2 length', '9');
        Observer.Expect('pbmBinary4x2 position', '1');
        Observer.Expect('pbmBinary4x2 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Text_Part2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ScaleProbe(Observer, 'pgmAscii');
        ScaleProbe(Observer, 'pbmBinary4x2');
        Observer.Expect('pgmAscii ScaleDown ok', 'Yes');
        Observer.Expect('pgmAscii ScaleDown output length', '31');
        Observer.Expect('pbmBinary4x2 ScaleDown ok', 'Yes');
        Observer.Expect('pbmBinary4x2 ScaleDown output length', '9');
        Observer.Verify();
    end;
}
