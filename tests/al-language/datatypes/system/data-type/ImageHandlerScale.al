// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT IH Images" (72991); Base Application "Image Handler Management" (5080); System Application
// "Base64 Convert", "Temp Blob"
// Probe (al-runner issue 10021): ScaleDown, ScaleDownFromBlob and SetQuality, which call ImageHandler.ResizeImage. Object id 72993.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three), bc-linux image 64466f88 for the JPEG cells.
//   - An image that is not larger than the limit in both width and height is copied byte for byte (the input stream is then at the position after its last byte).
//   - Otherwise the image is resized to fit inside the limit, keeping the aspect ratio. A JPEG input is written as JPEG (Windows BC gives the
//     same); GIF, BMP and PNG with alpha are written as PNG. The input stream stays at position 1.
//   - TIFF and ICO are not larger than the limit as far as the handler can tell (1x1), so they are copied unchanged.
//   - A limit of 0 or less raises DotNetInvoke:ArgumentOutOfRange from ResizeImage ("Dimension may not be less than or equal to zero.").
//   - SetQuality(0) means the default (90), SetQuality(-1) and SetQuality(101) raise ArgumentOutOfRange ("Image quality must be an integer in
//     the range 1..100."); the quality does not change the PNG output.
//     How the quality changes the length of a JPEG output is not asserted: Windows BC has not been read for it.
//   - ScaleDownFromBlob on an empty blob gives false. On a blob that is within the limit the blob is twice as long afterwards, for PNG,
//     text and TIFF alike (the tests assert the lengths).

using System.Media;
using System.Text;
using System.Utilities;

codeunit 72993 "LT IH Scale"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Probe(var Observer: Codeunit "Probe Observer"; Tag: Text; ImageName: Text; NewWidth: Integer; NewHeight: Integer)
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Base64Convert: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Target: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        ResultIn: InStream;
        Result: Text;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load(ImageName, Source);
        Source.CreateInStream(InStr);
        Target.CreateOutStream(OutStr);
        ClearLastError();
        Ok := Mgt.ScaleDown(InStr, OutStr, NewWidth, NewHeight);
        Observer.Observe(Tag + ' ok', Format(Ok));
        Observer.Observe(Tag + ' input position', Format(InStr.Position));
        Observer.Observe(Tag + ' output has value', Format(Target.HasValue()));
        if not Ok then begin
            Observer.ObserveError(Tag + ' error');
            exit;
        end;
        Target.CreateInStream(ResultIn);
        Result := Base64Convert.ToBase64(ResultIn);
        Observer.Observe(Tag + ' same bytes as input', Format(Result = Images.Encoded(ImageName)));
        Observer.Observe(Tag + ' output starts with', CopyStr(Result, 1, 8));
        Width := -1;
        Height := -1;
        Ok := Mgt.GetImageSizeBlob(Target, Width, Height);
        Observer.Observe(Tag + ' output size ok', Format(Ok));
        Observer.Observe(Tag + ' output size', Format(Width) + 'x' + Format(Height));
    end;

    [Test]
    procedure ScaleDown_Png_BothSidesAboveLimit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png 40x20 to 20x10', 'png40x20', 20, 10);
        Probe(Observer, 'png 40x20 to 10x10', 'png40x20', 10, 10);
        Probe(Observer, 'png 40x20 to 1x1', 'png40x20', 1, 1);
        Observer.Expect('png 40x20 to 20x10 ok', 'Yes');
        Observer.Expect('png 40x20 to 20x10 input position', '1');
        Observer.Expect('png 40x20 to 20x10 output has value', 'Yes');
        Observer.Expect('png 40x20 to 20x10 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 20x10 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 20x10 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 20x10 output size', '20x10');
        Observer.Expect('png 40x20 to 10x10 ok', 'Yes');
        Observer.Expect('png 40x20 to 10x10 input position', '1');
        Observer.Expect('png 40x20 to 10x10 output has value', 'Yes');
        Observer.Expect('png 40x20 to 10x10 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 10x10 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 10x10 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 10x10 output size', '10x5');
        Observer.Expect('png 40x20 to 1x1 ok', 'Yes');
        Observer.Expect('png 40x20 to 1x1 input position', '1');
        Observer.Expect('png 40x20 to 1x1 output has value', 'Yes');
        Observer.Expect('png 40x20 to 1x1 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 1x1 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 1x1 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 1x1 output size', '1x1');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Png_OneSideAboveLimit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png 40x20 to 20x100', 'png40x20', 20, 100);
        Probe(Observer, 'png 40x20 to 100x10', 'png40x20', 100, 10);
        Probe(Observer, 'png 40x20 to 39x20', 'png40x20', 39, 20);
        Probe(Observer, 'png 40x20 to 40x19', 'png40x20', 40, 19);
        Observer.Expect('png 40x20 to 20x100 ok', 'Yes');
        Observer.Expect('png 40x20 to 20x100 input position', '1');
        Observer.Expect('png 40x20 to 20x100 output has value', 'Yes');
        Observer.Expect('png 40x20 to 20x100 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 20x100 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 20x100 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 20x100 output size', '20x10');
        Observer.Expect('png 40x20 to 100x10 ok', 'Yes');
        Observer.Expect('png 40x20 to 100x10 input position', '1');
        Observer.Expect('png 40x20 to 100x10 output has value', 'Yes');
        Observer.Expect('png 40x20 to 100x10 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 100x10 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 100x10 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 100x10 output size', '20x10');
        Observer.Expect('png 40x20 to 39x20 ok', 'Yes');
        Observer.Expect('png 40x20 to 39x20 input position', '1');
        Observer.Expect('png 40x20 to 39x20 output has value', 'Yes');
        Observer.Expect('png 40x20 to 39x20 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 39x20 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 39x20 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 39x20 output size', '39x20');
        Observer.Expect('png 40x20 to 40x19 ok', 'Yes');
        Observer.Expect('png 40x20 to 40x19 input position', '1');
        Observer.Expect('png 40x20 to 40x19 output has value', 'Yes');
        Observer.Expect('png 40x20 to 40x19 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 40x19 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 40x19 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 40x19 output size', '38x19');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Png_WithinLimit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png 40x20 to 40x20', 'png40x20', 40, 20);
        Probe(Observer, 'png 40x20 to 100x100', 'png40x20', 100, 100);
        Probe(Observer, 'png 1x1 to 1x1', 'png1x1', 1, 1);
        Observer.Expect('png 40x20 to 40x20 ok', 'Yes');
        Observer.Expect('png 40x20 to 40x20 input position', '252');
        Observer.Expect('png 40x20 to 40x20 output has value', 'Yes');
        Observer.Expect('png 40x20 to 40x20 same bytes as input', 'Yes');
        Observer.Expect('png 40x20 to 40x20 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 40x20 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 40x20 output size', '40x20');
        Observer.Expect('png 40x20 to 100x100 ok', 'Yes');
        Observer.Expect('png 40x20 to 100x100 input position', '252');
        Observer.Expect('png 40x20 to 100x100 output has value', 'Yes');
        Observer.Expect('png 40x20 to 100x100 same bytes as input', 'Yes');
        Observer.Expect('png 40x20 to 100x100 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 100x100 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 100x100 output size', '40x20');
        Observer.Expect('png 1x1 to 1x1 ok', 'Yes');
        Observer.Expect('png 1x1 to 1x1 input position', '70');
        Observer.Expect('png 1x1 to 1x1 output has value', 'Yes');
        Observer.Expect('png 1x1 to 1x1 same bytes as input', 'Yes');
        Observer.Expect('png 1x1 to 1x1 output starts with', 'iVBORw0K');
        Observer.Expect('png 1x1 to 1x1 output size ok', 'Yes');
        Observer.Expect('png 1x1 to 1x1 output size', '1x1');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Png_RoundingOfTheOtherSide()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png 40x20 to 15x15', 'png40x20', 15, 15);
        Probe(Observer, 'png 40x20 to 7x7', 'png40x20', 7, 7);
        Probe(Observer, 'png 400x1 to 100x100', 'png400x1', 100, 100);
        Probe(Observer, 'png 1x400 to 100x100', 'png1x400', 100, 100);
        Probe(Observer, 'png 400x300 to 246x80', 'png400x300', 246, 80);
        Observer.Expect('png 40x20 to 15x15 ok', 'Yes');
        Observer.Expect('png 40x20 to 15x15 input position', '1');
        Observer.Expect('png 40x20 to 15x15 output has value', 'Yes');
        Observer.Expect('png 40x20 to 15x15 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 15x15 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 15x15 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 15x15 output size', '15x8');
        Observer.Expect('png 40x20 to 7x7 ok', 'Yes');
        Observer.Expect('png 40x20 to 7x7 input position', '1');
        Observer.Expect('png 40x20 to 7x7 output has value', 'Yes');
        Observer.Expect('png 40x20 to 7x7 same bytes as input', 'No');
        Observer.Expect('png 40x20 to 7x7 output starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 7x7 output size ok', 'Yes');
        Observer.Expect('png 40x20 to 7x7 output size', '7x4');
        Observer.Expect('png 400x1 to 100x100 ok', 'Yes');
        Observer.Expect('png 400x1 to 100x100 input position', '1');
        Observer.Expect('png 400x1 to 100x100 output has value', 'Yes');
        Observer.Expect('png 400x1 to 100x100 same bytes as input', 'No');
        Observer.Expect('png 400x1 to 100x100 output starts with', 'iVBORw0K');
        Observer.Expect('png 400x1 to 100x100 output size ok', 'Yes');
        Observer.Expect('png 400x1 to 100x100 output size', '100x1');
        Observer.Expect('png 1x400 to 100x100 ok', 'Yes');
        Observer.Expect('png 1x400 to 100x100 input position', '1');
        Observer.Expect('png 1x400 to 100x100 output has value', 'Yes');
        Observer.Expect('png 1x400 to 100x100 same bytes as input', 'No');
        Observer.Expect('png 1x400 to 100x100 output starts with', 'iVBORw0K');
        Observer.Expect('png 1x400 to 100x100 output size ok', 'Yes');
        Observer.Expect('png 1x400 to 100x100 output size', '1x100');
        Observer.Expect('png 400x300 to 246x80 ok', 'Yes');
        Observer.Expect('png 400x300 to 246x80 input position', '1');
        Observer.Expect('png 400x300 to 246x80 output has value', 'Yes');
        Observer.Expect('png 400x300 to 246x80 same bytes as input', 'No');
        Observer.Expect('png 400x300 to 246x80 output starts with', 'iVBORw0K');
        Observer.Expect('png 400x300 to 246x80 output size ok', 'Yes');
        Observer.Expect('png 400x300 to 246x80 output size', '107x80');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Invalid_BelowOneByOne()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'text to 0x0', 'text', 0, 0);
        Probe(Observer, 'tiff 8x4 to 0x0', 'tiff8x4', 0, 0);
        Probe(Observer, 'text to 1x1', 'text', 1, 1);
        Observer.Expect('text to 0x0 ok', 'No');
        Observer.Expect('text to 0x0 input position', '1');
        Observer.Expect('text to 0x0 output has value', 'No');
        Observer.Expect('text to 0x0 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Dimension may not be less than or equal to zero. (Parameter ''width'')\nActual value was 0.');
        Observer.Expect('text to 0x0 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('tiff 8x4 to 0x0 ok', 'No');
        Observer.Expect('tiff 8x4 to 0x0 input position', '1');
        Observer.Expect('tiff 8x4 to 0x0 output has value', 'No');
        Observer.Expect('tiff 8x4 to 0x0 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Dimension may not be less than or equal to zero. (Parameter ''width'')\nActual value was 0.');
        Observer.Expect('tiff 8x4 to 0x0 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('text to 1x1 ok', 'Yes');
        Observer.Expect('text to 1x1 input position', '21');
        Observer.Expect('text to 1x1 output has value', 'Yes');
        Observer.Expect('text to 1x1 same bytes as input', 'Yes');
        Observer.Expect('text to 1x1 output starts with', 'dGhpcyBp');
        Observer.Expect('text to 1x1 output size ok', 'Yes');
        Observer.Expect('text to 1x1 output size', '1x1');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_Png_ZeroAndNegativeLimits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png 40x20 to 0x0', 'png40x20', 0, 0);
        Probe(Observer, 'png 40x20 to 0x10', 'png40x20', 0, 10);
        Probe(Observer, 'png 40x20 to 20x0', 'png40x20', 20, 0);
        Probe(Observer, 'png 40x20 to -5x-5', 'png40x20', -5, -5);
        Observer.Expect('png 40x20 to 0x0 ok', 'No');
        Observer.Expect('png 40x20 to 0x0 input position', '1');
        Observer.Expect('png 40x20 to 0x0 output has value', 'No');
        Observer.Expect('png 40x20 to 0x0 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Dimension may not be less than or equal to zero. (Parameter ''width'')\nActual value was 0.');
        Observer.Expect('png 40x20 to 0x0 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('png 40x20 to 0x10 ok', 'No');
        Observer.Expect('png 40x20 to 0x10 input position', '1');
        Observer.Expect('png 40x20 to 0x10 output has value', 'No');
        Observer.Expect('png 40x20 to 0x10 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Dimension may not be less than or equal to zero. (Parameter ''width'')\nActual value was 0.');
        Observer.Expect('png 40x20 to 0x10 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('png 40x20 to 20x0 ok', 'No');
        Observer.Expect('png 40x20 to 20x0 input position', '1');
        Observer.Expect('png 40x20 to 20x0 output has value', 'No');
        Observer.Expect('png 40x20 to 20x0 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Dimension may not be less than or equal to zero. (Parameter ''height'')\nActual value was 0.');
        Observer.Expect('png 40x20 to 20x0 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('png 40x20 to -5x-5 ok', 'No');
        Observer.Expect('png 40x20 to -5x-5 input position', '1');
        Observer.Expect('png 40x20 to -5x-5 output has value', 'No');
        Observer.Expect('png 40x20 to -5x-5 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Dimension may not be less than or equal to zero. (Parameter ''width'')\nActual value was -5.');
        Observer.Expect('png 40x20 to -5x-5 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDown_OtherFormats()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'jpeg 40x20 to 20x10', 'jpeg40x20', 20, 10);
        Probe(Observer, 'gif 40x20 to 20x10', 'gif40x20', 20, 10);
        Probe(Observer, 'bmp 8x4 to 4x2', 'bmp8x4', 4, 2);
        Probe(Observer, 'tiff 8x4 to 4x2', 'tiff8x4', 4, 2);
        Probe(Observer, 'ico 16x16 to 8x8', 'ico16x16', 8, 8);
        Probe(Observer, 'png alpha 8x4 to 4x2', 'pngAlpha8x4', 4, 2);
        Observer.Expect('jpeg 40x20 to 20x10 ok', 'Yes');
        Observer.Expect('jpeg 40x20 to 20x10 input position', '1');
        Observer.Expect('jpeg 40x20 to 20x10 output has value', 'Yes');
        Observer.Expect('jpeg 40x20 to 20x10 same bytes as input', 'No');
        Observer.Expect('jpeg 40x20 to 20x10 output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg 40x20 to 20x10 output size ok', 'Yes');
        Observer.Expect('jpeg 40x20 to 20x10 output size', '20x10');
        Observer.Expect('gif 40x20 to 20x10 ok', 'Yes');
        Observer.Expect('gif 40x20 to 20x10 input position', '1');
        Observer.Expect('gif 40x20 to 20x10 output has value', 'Yes');
        Observer.Expect('gif 40x20 to 20x10 same bytes as input', 'No');
        Observer.Expect('gif 40x20 to 20x10 output starts with', 'iVBORw0K');
        Observer.Expect('gif 40x20 to 20x10 output size ok', 'Yes');
        Observer.Expect('gif 40x20 to 20x10 output size', '20x10');
        Observer.Expect('bmp 8x4 to 4x2 ok', 'Yes');
        Observer.Expect('bmp 8x4 to 4x2 input position', '1');
        Observer.Expect('bmp 8x4 to 4x2 output has value', 'Yes');
        Observer.Expect('bmp 8x4 to 4x2 same bytes as input', 'No');
        Observer.Expect('bmp 8x4 to 4x2 output starts with', 'iVBORw0K');
        Observer.Expect('bmp 8x4 to 4x2 output size ok', 'Yes');
        Observer.Expect('bmp 8x4 to 4x2 output size', '4x2');
        Observer.Expect('tiff 8x4 to 4x2 ok', 'Yes');
        Observer.Expect('tiff 8x4 to 4x2 input position', '237');
        Observer.Expect('tiff 8x4 to 4x2 output has value', 'Yes');
        Observer.Expect('tiff 8x4 to 4x2 same bytes as input', 'Yes');
        Observer.Expect('tiff 8x4 to 4x2 output starts with', 'SUkqAAgA');
        Observer.Expect('tiff 8x4 to 4x2 output size ok', 'Yes');
        Observer.Expect('tiff 8x4 to 4x2 output size', '1x1');
        Observer.Expect('ico 16x16 to 8x8 ok', 'Yes');
        Observer.Expect('ico 16x16 to 8x8 input position', '162');
        Observer.Expect('ico 16x16 to 8x8 output has value', 'Yes');
        Observer.Expect('ico 16x16 to 8x8 same bytes as input', 'Yes');
        Observer.Expect('ico 16x16 to 8x8 output starts with', 'AAABAAEA');
        Observer.Expect('ico 16x16 to 8x8 output size ok', 'Yes');
        Observer.Expect('ico 16x16 to 8x8 output size', '1x1');
        Observer.Expect('png alpha 8x4 to 4x2 ok', 'Yes');
        Observer.Expect('png alpha 8x4 to 4x2 input position', '1');
        Observer.Expect('png alpha 8x4 to 4x2 output has value', 'Yes');
        Observer.Expect('png alpha 8x4 to 4x2 same bytes as input', 'No');
        Observer.Expect('png alpha 8x4 to 4x2 output starts with', 'iVBORw0K');
        Observer.Expect('png alpha 8x4 to 4x2 output size ok', 'Yes');
        Observer.Expect('png alpha 8x4 to 4x2 output size', '4x2');
        Observer.Verify();
    end;

    local procedure Quality(var Observer: Codeunit "Probe Observer"; Tag: Text; ImageName: Text; Quality: Integer; SetIt: Boolean) Length: Integer
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Base64Convert: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Target: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        ResultIn: InStream;
        Result: Text;
        Ok: Boolean;
    begin
        Images.Load(ImageName, Source);
        Source.CreateInStream(InStr);
        Target.CreateOutStream(OutStr);
        if SetIt then
            Mgt.SetQuality(Quality);
        ClearLastError();
        Ok := Mgt.ScaleDown(InStr, OutStr, 20, 10);
        Observer.Observe(Tag + ' ok', Format(Ok));
        if not Ok then begin
            Observer.ObserveError(Tag + ' error');
            exit(-1);
        end;
        Target.CreateInStream(ResultIn);
        Result := Base64Convert.ToBase64(ResultIn);
        Observer.Observe(Tag + ' output starts with', CopyStr(Result, 1, 8));
        exit(Target.Length());
    end;

    [Test]
    procedure SetQuality_Values_Jpeg()
    var
        Observer: Codeunit "Probe Observer";
        Default: Integer;
        Q1: Integer;
        Q50: Integer;
        Q90: Integer;
        Q100: Integer;
        Q0: Integer;
        QNeg: Integer;
        Q101: Integer;
    begin
        Default := Quality(Observer, 'jpeg default', 'jpeg40x20', 0, false);
        Q1 := Quality(Observer, 'jpeg quality 1', 'jpeg40x20', 1, true);
        Q50 := Quality(Observer, 'jpeg quality 50', 'jpeg40x20', 50, true);
        Q90 := Quality(Observer, 'jpeg quality 90', 'jpeg40x20', 90, true);
        Q100 := Quality(Observer, 'jpeg quality 100', 'jpeg40x20', 100, true);
        Q0 := Quality(Observer, 'jpeg quality 0', 'jpeg40x20', 0, true);
        QNeg := Quality(Observer, 'jpeg quality -1', 'jpeg40x20', -1, true);
        Q101 := Quality(Observer, 'jpeg quality 101', 'jpeg40x20', 101, true);
        Observer.Observe('default equals 90', Format(Default = Q90));
        Observer.Observe('default equals 0', Format(Default = Q0));
        Observer.Observe('1 smaller than 50', Format(Q1 < Q50));
        Observer.Observe('50 smaller than 100', Format(Q50 < Q100));
        Observer.Observe('90 smaller than 100', Format(Q90 < Q100));
        Observer.Observe('-1 equals 90', Format(QNeg = Q90));
        Observer.Observe('101 equals 100', Format(Q101 = Q100));
        // The lengths of JPEG outputs on the bc-linux image do not depend on the quality; real BC is not known here, so they are not asserted.
        Observer.Ignore('1 smaller than 50');
        Observer.Ignore('50 smaller than 100');
        Observer.Ignore('90 smaller than 100');
        Observer.Expect('jpeg default ok', 'Yes');
        Observer.Expect('jpeg default output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg quality 1 ok', 'Yes');
        Observer.Expect('jpeg quality 1 output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg quality 50 ok', 'Yes');
        Observer.Expect('jpeg quality 50 output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg quality 90 ok', 'Yes');
        Observer.Expect('jpeg quality 90 output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg quality 100 ok', 'Yes');
        Observer.Expect('jpeg quality 100 output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg quality 0 ok', 'Yes');
        Observer.Expect('jpeg quality 0 output starts with', '/9j/4AAQ');
        Observer.Expect('jpeg quality -1 ok', 'No');
        Observer.Expect('jpeg quality -1 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Image quality must be an integer in the range 1..100. (Parameter ''imageQuality'')\nActual value was -1.');
        Observer.Expect('jpeg quality -1 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('jpeg quality 101 ok', 'No');
        Observer.Expect('jpeg quality 101 error|text', 'A call to Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler.ResizeImage failed with this message: Image quality must be an integer in the range 1..100. (Parameter ''imageQuality'')\nActual value was 101.');
        Observer.Expect('jpeg quality 101 error|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('default equals 90', 'Yes');
        Observer.Expect('default equals 0', 'Yes');
        Observer.Expect('-1 equals 90', 'No');
        Observer.Expect('101 equals 100', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SetQuality_Values_Png()
    var
        Observer: Codeunit "Probe Observer";
        Default: Integer;
        Q1: Integer;
        Q100: Integer;
    begin
        Default := Quality(Observer, 'png default', 'png40x20', 0, false);
        Q1 := Quality(Observer, 'png quality 1', 'png40x20', 1, true);
        Q100 := Quality(Observer, 'png quality 100', 'png40x20', 100, true);
        Observer.Observe('default equals 1', Format(Default = Q1));
        Observer.Observe('1 equals 100', Format(Q1 = Q100));
        Observer.Expect('png default ok', 'Yes');
        Observer.Expect('png default output starts with', 'iVBORw0K');
        Observer.Expect('png quality 1 ok', 'Yes');
        Observer.Expect('png quality 1 output starts with', 'iVBORw0K');
        Observer.Expect('png quality 100 ok', 'Yes');
        Observer.Expect('png quality 100 output starts with', 'iVBORw0K');
        Observer.Expect('default equals 1', 'Yes');
        Observer.Expect('1 equals 100', 'Yes');
        Observer.Verify();
    end;

    local procedure BlobProbe(var Observer: Codeunit "Probe Observer"; Tag: Text; ImageName: Text; NewWidth: Integer; NewHeight: Integer)
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Base64Convert: Codeunit "Base64 Convert";
        Blob: Codeunit "Temp Blob";
        ResultIn: InStream;
        Result: Text;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load(ImageName, Blob);
        ClearLastError();
        Ok := Mgt.ScaleDownFromBlob(Blob, NewWidth, NewHeight);
        Observer.Observe(Tag + ' ok', Format(Ok));
        Observer.Observe(Tag + ' blob has value', Format(Blob.HasValue()));
        if not Ok then
            Observer.ObserveError(Tag + ' error');
        if Blob.HasValue() then begin
            Blob.CreateInStream(ResultIn);
            Result := Base64Convert.ToBase64(ResultIn);
            Observer.Observe(Tag + ' blob same bytes as input', Format(Result = Images.Encoded(ImageName)));
            Observer.Observe(Tag + ' blob starts with', CopyStr(Result, 1, 8));
            Width := -1;
            Height := -1;
            Ok := Mgt.GetImageSizeBlob(Blob, Width, Height);
            Observer.Observe(Tag + ' blob size ok', Format(Ok));
            Observer.Observe(Tag + ' blob size', Format(Width) + 'x' + Format(Height));
        end;
    end;

    [Test]
    procedure ScaleDownFromBlob_Png()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BlobProbe(Observer, 'png 40x20 to 20x10', 'png40x20', 20, 10);
        BlobProbe(Observer, 'png 40x20 to 40x20', 'png40x20', 40, 20);
        BlobProbe(Observer, 'png 40x20 to 100x10', 'png40x20', 100, 10);
        BlobProbe(Observer, 'jpeg 40x20 to 20x10', 'jpeg40x20', 20, 10);
        Observer.Expect('png 40x20 to 20x10 ok', 'Yes');
        Observer.Expect('png 40x20 to 20x10 blob has value', 'Yes');
        Observer.Expect('png 40x20 to 20x10 blob same bytes as input', 'No');
        Observer.Expect('png 40x20 to 20x10 blob starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 20x10 blob size ok', 'Yes');
        Observer.Expect('png 40x20 to 20x10 blob size', '20x10');
        Observer.Expect('png 40x20 to 40x20 ok', 'Yes');
        Observer.Expect('png 40x20 to 40x20 blob has value', 'Yes');
        Observer.Expect('png 40x20 to 40x20 blob same bytes as input', 'No');
        Observer.Expect('png 40x20 to 40x20 blob starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 40x20 blob size ok', 'Yes');
        Observer.Expect('png 40x20 to 40x20 blob size', '40x20');
        Observer.Expect('png 40x20 to 100x10 ok', 'Yes');
        Observer.Expect('png 40x20 to 100x10 blob has value', 'Yes');
        Observer.Expect('png 40x20 to 100x10 blob same bytes as input', 'No');
        Observer.Expect('png 40x20 to 100x10 blob starts with', 'iVBORw0K');
        Observer.Expect('png 40x20 to 100x10 blob size ok', 'Yes');
        Observer.Expect('png 40x20 to 100x10 blob size', '20x10');
        Observer.Expect('jpeg 40x20 to 20x10 ok', 'Yes');
        Observer.Expect('jpeg 40x20 to 20x10 blob has value', 'Yes');
        Observer.Expect('jpeg 40x20 to 20x10 blob same bytes as input', 'No');
        Observer.Expect('jpeg 40x20 to 20x10 blob starts with', '/9j/4AAQ');
        Observer.Expect('jpeg 40x20 to 20x10 blob size ok', 'Yes');
        Observer.Expect('jpeg 40x20 to 20x10 blob size', '20x10');
        Observer.Verify();
    end;

    [Test]
    procedure ScaleDownFromBlob_EmptyAndInvalid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BlobProbe(Observer, 'empty', 'empty', 20, 10);
        BlobProbe(Observer, 'text', 'text', 20, 10);
        BlobProbe(Observer, 'truncated png', 'pngTruncatedBody', 4, 2);
        Observer.Expect('empty ok', 'No');
        Observer.Expect('empty blob has value', 'No');
        Observer.Expect('empty error|text', '');
        Observer.Expect('empty error|code', '');
        Observer.Expect('text ok', 'Yes');
        Observer.Expect('text blob has value', 'Yes');
        Observer.Expect('text blob same bytes as input', 'No');
        Observer.Expect('text blob starts with', 'dGhpcyBp');
        Observer.Expect('text blob size ok', 'Yes');
        Observer.Expect('text blob size', '1x1');
        Observer.Expect('truncated png ok', 'Yes');
        Observer.Expect('truncated png blob has value', 'Yes');
        Observer.Expect('truncated png blob same bytes as input', 'No');
        Observer.Expect('truncated png blob starts with', 'iVBORw0K');
        Observer.Expect('truncated png blob size ok', 'Yes');
        Observer.Expect('truncated png blob size', '4x2');
        Observer.Verify();
    end;

    local procedure CopyCase(var Observer: Codeunit "Probe Observer"; ImageName: Text; NewWidth: Integer; NewHeight: Integer)
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Blob: Codeunit "Temp Blob";
        Original: Codeunit "Temp Blob";
        Ok: Boolean;
    begin
        Images.Load(ImageName, Blob);
        Images.Load(ImageName, Original);
        Ok := Mgt.ScaleDownFromBlob(Blob, NewWidth, NewHeight);
        Observer.Observe(ImageName + ' ok', Format(Ok));
        Observer.Observe(ImageName + ' input length', Format(Original.Length()));
        Observer.Observe(ImageName + ' blob length', Format(Blob.Length()));
    end;

    [Test]
    procedure ScaleDownFromBlob_WithinLimit_BlobLength()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyCase(Observer, 'png1x1', 5, 5);
        CopyCase(Observer, 'png40x20', 40, 20);
        CopyCase(Observer, 'text', 5, 5);
        CopyCase(Observer, 'tiff8x4', 5, 5);
        Observer.Expect('png1x1 ok', 'Yes');
        Observer.Expect('png1x1 input length', '69');
        Observer.Expect('png1x1 blob length', '138');
        Observer.Expect('png40x20 ok', 'Yes');
        Observer.Expect('png40x20 input length', '251');
        Observer.Expect('png40x20 blob length', '502');
        Observer.Expect('text ok', 'Yes');
        Observer.Expect('text input length', '20');
        Observer.Expect('text blob length', '40');
        Observer.Expect('tiff8x4 ok', 'Yes');
        Observer.Expect('tiff8x4 input length', '236');
        Observer.Expect('tiff8x4 blob length', '472');
        Observer.Verify();
    end;
}
