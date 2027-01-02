// Scope: in-scope
// Fixtures used: XmlWriteMatrixObjects.al (rules and notation in its header).
// Probe (al-runner issue 10603): every second writer behind the WriteTo of an XML node, which leaves the position where it was.
//   Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 66973 "XWM Node Matrix Tests"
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

    [Test]
    procedure Node_ThroughXmlNode()
    // [SCENARIO] XmlNode.WriteTo behind every first writer leaves the position as the node's own type does.
    begin
        Writers.BlobNodes('n');
    end;

    [Test]
    procedure Node_WithOptions()
    // [SCENARIO] WriteTo with XmlWriteOptions on the node's own type does the same.
    begin
        Writers.BlobNodes('o');
    end;

    [Test]
    procedure Node_ThroughXmlNodeWithOptions()
    // [SCENARIO] XmlNode.WriteTo with XmlWriteOptions does the same.
    begin
        Writers.BlobNodes('x');
    end;
}
