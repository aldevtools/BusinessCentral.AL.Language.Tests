// Scope: in-scope
// Fixtures used: XmlWriteMatrixObjects.al (rules and notation in its header).
// Probe (al-runner issue 10603): every second writer behind an XmlDocument. The document leaves the position in front of its root
//   element. Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 97652 "XWM Document Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Writers: Codeunit "XWM Writers";

    [Test]
    procedure BehindUtf8Document_EverySecondWriter()
    begin
        Writers.BlobRow('D8');
    end;

    [Test]
    procedure BehindWindows1252Document_EverySecondWriter()
    begin
        Writers.BlobRow('Dw');
    end;

    [Test]
    procedure BehindUtf16Document_EverySecondWriter()
    begin
        Writers.BlobRow('D16');
    end;

    [Test]
    procedure BehindDocumentWithWriteOptions_EverySecondWriter()
    begin
        Writers.BlobRow('Do');
    end;
}
