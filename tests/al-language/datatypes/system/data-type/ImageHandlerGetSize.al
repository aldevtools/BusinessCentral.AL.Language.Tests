// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT IH Images" (72991); Base Application "Image Handler Management" (5080)
// Probe (al-runner issue 10021): "Image Handler Management".GetImageSize and GetImageSizeBlob, which construct the server class
// Microsoft.Dynamics.Nav.ImageProcessing.ImageHandler. Object id 72990. Measured on BC 27.5, 28.5 and 29.0 (the same on all three).
//   - PNG (one pixel, 8x4, 4x8, with alpha), JPEG, GIF and BMP return the width and height of the image.
//   - TIFF, ICO and WebP are not an error: the call returns true with width 1 and height 1.
//   - Plain text and zero bytes are not an error either: true with 1x1. Both are TryFunctions that report true here.
//   - GetImageSize leaves the stream position at 1 and not at the end; a second call on the same stream gives the same size, and a stream
//     that was read for 8 bytes first gives the size too.
//   - GetImageSizeBlob on an empty Temp Blob exits at once: true, Width and Height untouched, no error text.
//   - An InStream variable that was never initialized: false, Width and Height untouched, error code NotInitialized.

using System.Media;
using System.Utilities;

codeunit 72990 "LT IH GetSize"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Probe(var Observer: Codeunit "Probe Observer"; Tag: Text; ImageName: Text)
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

    [Test]
    procedure GetImageSize_Png_OnePixel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png1x1', 'png1x1');
        Observer.Expect('png1x1 ok', 'Yes');
        Observer.Expect('png1x1 size', '1x1');
        Observer.Expect('png1x1 length', '69');
        Observer.Expect('png1x1 position', '1');
        Observer.Expect('png1x1 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Png_Wide()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png8x4', 'png8x4');
        Observer.Expect('png8x4 ok', 'Yes');
        Observer.Expect('png8x4 size', '8x4');
        Observer.Expect('png8x4 length', '95');
        Observer.Expect('png8x4 position', '1');
        Observer.Expect('png8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Png_Tall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png4x8', 'png4x8');
        Observer.Expect('png4x8 ok', 'Yes');
        Observer.Expect('png4x8 size', '4x8');
        Observer.Expect('png4x8 length', '102');
        Observer.Expect('png4x8 position', '1');
        Observer.Expect('png4x8 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Png_Alpha()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'pngAlpha8x4', 'pngAlpha8x4');
        Observer.Expect('pngAlpha8x4 ok', 'Yes');
        Observer.Expect('pngAlpha8x4 size', '8x4');
        Observer.Expect('pngAlpha8x4 length', '100');
        Observer.Expect('pngAlpha8x4 position', '1');
        Observer.Expect('pngAlpha8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Jpeg()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'jpeg8x4', 'jpeg8x4');
        Observer.Expect('jpeg8x4 ok', 'Yes');
        Observer.Expect('jpeg8x4 size', '8x4');
        Observer.Expect('jpeg8x4 length', '661');
        Observer.Expect('jpeg8x4 position', '1');
        Observer.Expect('jpeg8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Gif()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'gif8x4', 'gif8x4');
        Observer.Expect('gif8x4 ok', 'Yes');
        Observer.Expect('gif8x4 size', '8x4');
        Observer.Expect('gif8x4 length', '162');
        Observer.Expect('gif8x4 position', '1');
        Observer.Expect('gif8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Bmp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'bmp8x4', 'bmp8x4');
        Probe(Observer, 'bmp1x1', 'bmp1x1');
        Observer.Expect('bmp8x4 ok', 'Yes');
        Observer.Expect('bmp8x4 size', '8x4');
        Observer.Expect('bmp8x4 length', '150');
        Observer.Expect('bmp8x4 position', '1');
        Observer.Expect('bmp8x4 eos', 'No');
        Observer.Expect('bmp1x1 ok', 'Yes');
        Observer.Expect('bmp1x1 size', '1x1');
        Observer.Expect('bmp1x1 length', '58');
        Observer.Expect('bmp1x1 position', '1');
        Observer.Expect('bmp1x1 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Tiff()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'tiff8x4', 'tiff8x4');
        Observer.Expect('tiff8x4 ok', 'Yes');
        Observer.Expect('tiff8x4 size', '1x1');
        Observer.Expect('tiff8x4 length', '236');
        Observer.Expect('tiff8x4 position', '1');
        Observer.Expect('tiff8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Icon()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'ico16x16', 'ico16x16');
        Observer.Expect('ico16x16 ok', 'Yes');
        Observer.Expect('ico16x16 size', '1x1');
        Observer.Expect('ico16x16 length', '161');
        Observer.Expect('ico16x16 position', '1');
        Observer.Expect('ico16x16 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_WebP()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'webp8x4', 'webp8x4');
        Observer.Expect('webp8x4 ok', 'Yes');
        Observer.Expect('webp8x4 size', '1x1');
        Observer.Expect('webp8x4 length', '60');
        Observer.Expect('webp8x4 position', '1');
        Observer.Expect('webp8x4 eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Png_ReadSecondTime()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load('png8x4', TempBlob);
        TempBlob.CreateInStream(InStr);
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe('first ok', Format(Ok));
        Observer.Observe('first size', Format(Width) + 'x' + Format(Height));
        Width := -1;
        Height := -1;
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe('second ok', Format(Ok));
        Observer.Observe('second size', Format(Width) + 'x' + Format(Height));
        if not Ok then
            Observer.ObserveError('second error');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first size', '8x4');
        Observer.Expect('second ok', 'Yes');
        Observer.Expect('second size', '8x4');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_Png_StreamNotAtStart()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Skipped: Text[8];
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load('png8x4', TempBlob);
        TempBlob.CreateInStream(InStr);
        InStr.Read(Skipped, 8);
        Width := -1;
        Height := -1;
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe('after 8 bytes ok', Format(Ok));
        Observer.Observe('after 8 bytes size', Format(Width) + 'x' + Format(Height));
        if not Ok then
            Observer.ObserveError('after 8 bytes error');
        InStr.ResetPosition();
        Width := -1;
        Height := -1;
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe('after reset ok', Format(Ok));
        Observer.Observe('after reset size', Format(Width) + 'x' + Format(Height));
        Observer.Expect('after 8 bytes ok', 'Yes');
        Observer.Expect('after 8 bytes size', '8x4');
        Observer.Expect('after reset ok', 'Yes');
        Observer.Expect('after reset size', '8x4');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_PresetValuesStay_WhenFails()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load('text', TempBlob);
        TempBlob.CreateInStream(InStr);
        Width := 7;
        Height := 9;
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('size', Format(Width) + 'x' + Format(Height));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('size', '1x1');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSizeBlob_Png_And_Jpeg()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load('png4x8', TempBlob);
        Ok := Mgt.GetImageSizeBlob(TempBlob, Width, Height);
        Observer.Observe('png ok', Format(Ok));
        Observer.Observe('png size', Format(Width) + 'x' + Format(Height));
        Images.Load('jpeg8x4', TempBlob);
        Ok := Mgt.GetImageSizeBlob(TempBlob, Width, Height);
        Observer.Observe('jpeg ok', Format(Ok));
        Observer.Observe('jpeg size', Format(Width) + 'x' + Format(Height));
        Observer.Expect('png ok', 'Yes');
        Observer.Expect('png size', '4x8');
        Observer.Expect('jpeg ok', 'Yes');
        Observer.Expect('jpeg size', '8x4');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSizeBlob_EmptyBlob()
    var
        Observer: Codeunit "Probe Observer";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Width := 7;
        Height := 9;
        ClearLastError();
        Ok := Mgt.GetImageSizeBlob(TempBlob, Width, Height);
        Observer.Observe('has value', Format(TempBlob.HasValue()));
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('size', Format(Width) + 'x' + Format(Height));
        Observer.Observe('error text', GetLastErrorText());
        Observer.Expect('has value', 'No');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('size', '7x9');
        Observer.Expect('error text', '');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSizeBlob_InvalidBytes()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        TempBlob: Codeunit "Temp Blob";
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Images.Load('text', TempBlob);
        Width := 7;
        Height := 9;
        Ok := Mgt.GetImageSizeBlob(TempBlob, Width, Height);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('size', Format(Width) + 'x' + Format(Height));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('size', '1x1');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_UninitializedStream()
    var
        Observer: Codeunit "Probe Observer";
        Mgt: Codeunit "Image Handler Management";
        InStr: InStream;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Width := 7;
        Height := 9;
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('size', Format(Width) + 'x' + Format(Height));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'No');
        Observer.Expect('size', '7x9');
        Observer.Expect('error|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Verify();
    end;
}
