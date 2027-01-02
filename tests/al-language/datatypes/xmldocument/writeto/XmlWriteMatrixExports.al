// Scope: in-scope
// Fixtures used: XmlWriteMatrixObjects.al (rules and notation in its header).
// Probe (al-runner issue 10603): every second writer behind a query, a report, Media.ExportStream (they leave the position where
//   it was) and the three XMLport formats (they leave it at the end of the content). Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 66974 "XWM Export Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Writers: Codeunit "XWM Writers";

    [Test]
    procedure BehindQueryXml_EverySecondWriter()
    begin
        Writers.BlobRow('Q');
    end;

    [Test]
    procedure BehindQueryCsv_EverySecondWriter()
    begin
        Writers.BlobRow('QC');
    end;

    [Test]
    procedure BehindReportXml_EverySecondWriter()
    begin
        Writers.BlobRow('R');
    end;

    [Test]
    procedure BehindMediaExportStream_EverySecondWriter()
    begin
        Writers.BlobRow('M');
    end;

    [Test]
    procedure BehindXmlPortXml_EverySecondWriter()
    begin
        Writers.BlobRow('P');
    end;

    [Test]
    procedure BehindXmlPortVariableText_EverySecondWriter()
    begin
        Writers.BlobRow('CSV');
    end;

    [Test]
    procedure BehindXmlPortFixedText_EverySecondWriter()
    begin
        Writers.BlobRow('FIX');
    end;

    [Test]
    procedure Pairs_CsvBehindTwoWriters()
    // [SCENARIO] SaveAsCsv behind any two writers writes where the position stands, and leaves it there.
    begin
        Writers.BlobCsvBehindPairs();
    end;
}
