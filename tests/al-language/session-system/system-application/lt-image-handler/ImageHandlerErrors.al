// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT IH Images" (72991); Base Application "Image Handler Management" (5080)
// Probe (al-runner issue 10021): damaged and empty sources for GetImageSize and ScaleDown (4x2 limit). Object id 72992.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three). Nothing raises: GetImageSize is true with 1x1 for an empty stream, text and zero
// bytes; a PNG with only signature and header, a PNG missing its end and a PNG with a wrong header checksum all give 8x4. ScaleDown then
// copies the empty stream, the text and the zero bytes unchanged (they count as 1x1, inside the limit) and re-encodes the three PNGs.

using System.Media;
using System.Utilities;

codeunit 72992 "LT IH Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Probe(var Observer: Codeunit "Probe Observer"; ImageName: Text)
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load(ImageName, TempBlob);
        TempBlob.CreateInStream(InStr);
        Width := -1;
        Height := -1;
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe(ImageName + ' GetImageSize ok', Format(Ok));
        Observer.Observe(ImageName + ' GetImageSize size', Format(Width) + 'x' + Format(Height));
        if not Ok then
            Observer.ObserveError(ImageName + ' GetImageSize error');
    end;

    local procedure ScaleProbe(var Observer: Codeunit "Probe Observer"; ImageName: Text)
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Source: Codeunit "Temp Blob";
        Target: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        Ok: Boolean;
    begin
        Images.Load(ImageName, Source);
        Source.CreateInStream(InStr);
        Target.CreateOutStream(OutStr);
        Ok := Mgt.ScaleDown(InStr, OutStr, 4, 2);
        Observer.Observe(ImageName + ' ScaleDown ok', Format(Ok));
        Observer.Observe(ImageName + ' ScaleDown output length', Format(Target.Length()));
        if not Ok then
            Observer.ObserveError(ImageName + ' ScaleDown error');
    end;

    [Test]
    procedure Invalid_EmptyStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'empty');
        ScaleProbe(Observer, 'empty');
        Observer.Expect('empty GetImageSize ok', 'Yes');
        Observer.Expect('empty GetImageSize size', '1x1');
        Observer.Expect('empty ScaleDown ok', 'Yes');
        Observer.Expect('empty ScaleDown output length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Invalid_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'text');
        ScaleProbe(Observer, 'text');
        Observer.Expect('text GetImageSize ok', 'Yes');
        Observer.Expect('text GetImageSize size', '1x1');
        Observer.Expect('text ScaleDown ok', 'Yes');
        Observer.Expect('text ScaleDown output length', '20');
        Observer.Verify();
    end;

    [Test]
    procedure Invalid_ZeroBytes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'zeros16');
        ScaleProbe(Observer, 'zeros16');
        Observer.Expect('zeros16 GetImageSize ok', 'Yes');
        Observer.Expect('zeros16 GetImageSize size', '1x1');
        Observer.Expect('zeros16 ScaleDown ok', 'Yes');
        Observer.Expect('zeros16 ScaleDown output length', '16');
        Observer.Verify();
    end;

    [Test]
    procedure Invalid_PngSignatureAndHeaderOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'pngTruncatedHeader');
        ScaleProbe(Observer, 'pngTruncatedHeader');
        Observer.Expect('pngTruncatedHeader GetImageSize ok', 'Yes');
        Observer.Expect('pngTruncatedHeader GetImageSize size', '8x4');
        Observer.Expect('pngTruncatedHeader ScaleDown ok', 'Yes');
        Observer.Expect('pngTruncatedHeader ScaleDown output length', '70');
        Observer.Verify();
    end;

    [Test]
    procedure Invalid_PngMissingEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'pngTruncatedBody');
        ScaleProbe(Observer, 'pngTruncatedBody');
        Observer.Expect('pngTruncatedBody GetImageSize ok', 'Yes');
        Observer.Expect('pngTruncatedBody GetImageSize size', '8x4');
        Observer.Expect('pngTruncatedBody ScaleDown ok', 'Yes');
        Observer.Expect('pngTruncatedBody ScaleDown output length', '70');
        Observer.Verify();
    end;

    [Test]
    procedure Invalid_PngBadHeaderChecksum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'pngBadHeaderCrc');
        ScaleProbe(Observer, 'pngBadHeaderCrc');
        Observer.Expect('pngBadHeaderCrc GetImageSize ok', 'Yes');
        Observer.Expect('pngBadHeaderCrc GetImageSize size', '8x4');
        Observer.Expect('pngBadHeaderCrc ScaleDown ok', 'Yes');
        Observer.Expect('pngBadHeaderCrc ScaleDown output length', '70');
        Observer.Verify();
    end;
}
