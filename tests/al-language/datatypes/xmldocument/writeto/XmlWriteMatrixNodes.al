// Scope: in-scope
// Fixtures used: XmlWriteMatrixObjects.al (rules and notation in its header).
// Probe (al-runner issue 10603): every second writer behind the WriteTo of an XML node, which leaves the position where it was.
//   Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 97653 "XWM Node Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Writers: Codeunit "XWM Writers";

    [Test]
    procedure BehindXmlElement_EverySecondWriter()
    begin
        Writers.BlobRow('E');
    end;

    [Test]
    procedure BehindXmlComment_EverySecondWriter()
    begin
        Writers.BlobRow('Co');
    end;

    [Test]
    procedure BehindXmlText_EverySecondWriter()
    begin
        Writers.BlobRow('Tx');
    end;

    [Test]
    procedure BehindXmlCData_EverySecondWriter()
    begin
        Writers.BlobRow('Cd');
    end;

    [Test]
    procedure BehindXmlProcessingInstruction_EverySecondWriter()
    begin
        Writers.BlobRow('Pi');
    end;
}
