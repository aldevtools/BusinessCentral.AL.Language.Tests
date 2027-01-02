// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-exportstream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Media (60980)
// Probe: al-runner issue 10009. Media.ImportStream (with 'image/png') then Media.ExportStream of PNG shapes: 8-bit gray with alpha,
//   8-bit RGB, 8-bit RGBA of 3x2 pixels, and two 1x1 shapes with a partly transparent pixel: gray 128 with alpha 64, and
//   RGBA 200,100,50 with alpha 64. One 8-bit gray PNG is pinned in Y44MediaExportStream.al.
// Facts: ExportStream answers true and writes a new 8-bit RGBA PNG (sRGB and gAMA chunks) of the same width and height, not the imported bytes.
// Not asserted: palette and 16-bit gray sources, which gave other results on 29.0 than on 27.5 and 28.5 and need a Windows measurement.
// The exact bytes come from Linux containers (BC 28.5 probe; corpus CI on 27.5, 28.5 and 29.0), not from Windows. The Windows
//   nightly run confirms or corrects them after the merge.
// BC versions: 27, 28, 29 (Linux containers)

codeunit 71516 "OC Media Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Export(Payload: Text)
    var
        Row: Record "ALT Media";
        Source: Codeunit "Temp Blob";
        Exported: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        InS: InStream;
        OutS: OutStream;
        B64: Text;
    begin
        Row.DeleteAll();
        Source.CreateOutStream(OutS);
        Base64.FromBase64(Payload, OutS);
        Source.CreateInStream(InS);
        Row.Code := 'PNGSHAPE';
        Row.Picture.ImportStream(InS, 'sample.png', 'image/png');
        Row.Insert();
        Row.Get('PNGSHAPE');
        Exported.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Row.Picture.ExportStream(OutS)));
        Observer.Observe('source length', Format(Source.Length()));
        Observer.Observe('length', Format(Exported.Length()));
        Exported.CreateInStream(InS);
        B64 := Base64.ToBase64(InS);
        // bytes 0-29: signature, IHDR length and type, width, height, bit depth, colour type, compression, filter, interlace
        Observer.Observe('header', CopyStr(B64, 1, 40));
        Observer.Observe('bytes', B64);
    end;

    [Test]
    procedure Png_grayalpha()
    begin
        Export('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('source length', '68');
        Observer.Expect('length', '99');
        Observer.Expect('header', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAf');
        Observer.Expect('bytes', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAANSURBVBhXY2BgYGAAAAAFAAGKM+MAAAAAAElFTkSuQmCC');
        Observer.Verify();
    end;

    [Test]
    procedure Png_rgb()
    begin
        Export('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('source length', '69');
        Observer.Expect('length', '99');
        Observer.Expect('header', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAf');
        Observer.Expect('bytes', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAANSURBVBhXY/jPwPAfAAUAAf+mXJtdAAAAAElFTkSuQmCC');
        Observer.Verify();
    end;

    [Test]
    procedure Png_rgba3x2()
    begin
        Export('iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR4nGMQUDD4D8MMyBwAYnUIO+N1X2oAAAAASUVORK5CYII=');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('source length', '74');
        Observer.Expect('length', '105');
        Observer.Expect('header', 'iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACd');
        Observer.Expect('bytes', 'iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAATSURBVBhXYxRQMPjPAAVMDEgAAB8YAWOZ5Lj5AAAAAElFTkSuQmCC');
        Observer.Verify();
    end;

    [Test]
    procedure Png_grayalpha_partial()
    begin
        Export('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNocAAAAUMAwcxw4uoAAAAASUVORK5CYII=');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('source length', '68');
        Observer.Expect('length', '99');
        Observer.Expect('header', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAf');
        Observer.Expect('bytes', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAANSURBVBhXY2hoaHAAAATFAcEKtXRxAAAAAElFTkSuQmCC');
        Observer.Verify();
    end;

    [Test]
    procedure Png_rgba_partial()
    begin
        Export('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mM4kWLkAAAE9QGfW5DkLAAAAABJRU5ErkJggg==');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('source length', '70');
        Observer.Expect('length', '99');
        Observer.Expect('header', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAf');
        Observer.Expect('bytes', 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAANSURBVBhXYziRYuQAAAT1AZ+rC1B8AAAAAElFTkSuQmCC');
        Observer.Verify();
    end;
}
