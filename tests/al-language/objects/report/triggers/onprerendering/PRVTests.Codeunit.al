// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PRVFixtures.al, "Probe Observer"
// Facts: which value per payload member BC accepts, and what a report rendered from inside OnPreReport or
// OnPreRendering of another report leaves behind.
// Facts: every member of the rendering payload, its attachment objects, protection values and document items with each JSON
// value kind, in SaveAs(Xml); CurrReport.PrintOnlyIfDetail read in OnPreRendering.
// Every expected value was observed on a local BC 28.5 service tier with a standalone app.
codeunit 69604 "PRV Value Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PRV Log";

    [Test]
    procedure Value_VersionEmpty()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"version":""}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"version":""}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"version":""}');
        RunCell('{"version":""}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_VersionAbc()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"version":"abc"}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"version":"abc"}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"version":"abc"}');
        RunCell('{"version":"abc"}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_VersionNines()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"version":"9.9.9.9"}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"version":"9.9.9.9"}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"version":"9.9.9.9"}');
        RunCell('{"version":"9.9.9.9"}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_VersionNull()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"version":null}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"version":null}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"version":null}');
        RunCell('{"version":null}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Format0()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":0}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":0}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":0}');
        RunCell('{"saveformat":0}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_FormatMinus1()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":-1}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":-1}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":-1}');
        RunCell('{"saveformat":-1}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Format1()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":1}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":1}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":1}');
        RunCell('{"saveformat":1}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Format2()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":2}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":2}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":2}');
        RunCell('{"saveformat":2}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Format3()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":3}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":3}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":3}');
        RunCell('{"saveformat":3}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Format4()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":4}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":4}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":4}');
        RunCell('{"saveformat":4}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Format999()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":999}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":999}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":999}');
        RunCell('{"saveformat":999}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_FormatNull()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"saveformat":null}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"saveformat":null}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"saveformat":null}');
        RunCell('{"saveformat":null}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_PrimaryEmpty()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"primaryDocument":""}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"primaryDocument":""}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"primaryDocument":""}');
        RunCell('{"primaryDocument":""}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_PrimaryNotB64()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"primaryDocument":"!! not base64"}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"primaryDocument":"!! not base64"}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"primaryDocument":"!! not base64"}');
        RunCell('{"primaryDocument":"!! not base64"}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_PrimaryB64()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"primaryDocument":"aGVsbG8="}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"primaryDocument":"aGVsbG8="}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"primaryDocument":"aGVsbG8="}');
        RunCell('{"primaryDocument":"aGVsbG8="}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_PrimaryNull()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"primaryDocument":null}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"primaryDocument":null}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"primaryDocument":null}');
        RunCell('{"primaryDocument":null}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Docs0()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[]}');
        RunCell('{"additionalDocuments":[]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Docs1()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":["aGVsbG8="]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8="]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8="]}');
        RunCell('{"additionalDocuments":["aGVsbG8="]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Docs2()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":["aGVsbG8=","d29ybGQ="]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=","d29ybGQ="]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=","d29ybGQ="]}');
        RunCell('{"additionalDocuments":["aGVsbG8=","d29ybGQ="]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Docs10()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":["aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8="]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8="]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8="]}');
        RunCell('{"additionalDocuments":["aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8=","aGVsbG8="]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsEmptyItem()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[""]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[""]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[""]}');
        RunCell('{"additionalDocuments":[""]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsNotB64()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":["!! not base64"]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["!! not base64"]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["!! not base64"]}');
        RunCell('{"additionalDocuments":["!! not base64"]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsB64ThenNot()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":["aGVsbG8=","!!"]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=","!!"]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=","!!"]}');
        RunCell('{"additionalDocuments":["aGVsbG8=","!!"]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsInt1()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[1]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[1]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[1]}');
        RunCell('{"additionalDocuments":[1]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsInt2()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[1,2]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[1,2]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[1,2]}');
        RunCell('{"additionalDocuments":[1,2]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsInt10()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[0,1,2,3,4,5,6,7,8,9]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[0,1,2,3,4,5,6,7,8,9]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[0,1,2,3,4,5,6,7,8,9]}');
        RunCell('{"additionalDocuments":[0,1,2,3,4,5,6,7,8,9]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsMixed()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":["aGVsbG8=",1]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=",1]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":["aGVsbG8=",1]}');
        RunCell('{"additionalDocuments":["aGVsbG8=",1]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsNullItem()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[null]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[null]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[null]}');
        RunCell('{"additionalDocuments":[null]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_DocsObject()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"additionalDocuments":[{}]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[{}]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"additionalDocuments":[{}]}');
        RunCell('{"additionalDocuments":[{}]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_AttachInt()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"attachments":[1,2]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"attachments":[1,2]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"attachments":[1,2]}');
        RunCell('{"attachments":[1,2]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_AttachTexts()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"attachments":["x","y"]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"attachments":["x","y"]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"attachments":["x","y"]}');
        RunCell('{"attachments":["x","y"]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_AttachEmptyObject()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"attachments":[{}]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"attachments":[{}]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"attachments":[{}]}');
        RunCell('{"attachments":[{}]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Object reference not set to an instance of an object. code=ReportSaveAs log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_AttachObject()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"attachments":[{"name":"a.xml","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"attachments":[{"name":"a.xml","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"attachments":[{"name":"a.xml","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        RunCell('{"attachments":[{"name":"a.xml","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Could not find file ''<server path>a.xml''. code=ReportSaveAs log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtEmptyObject()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{}}');
        RunCell('{"protection":{}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtUser()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"user":"a"}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"user":"a"}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"user":"a"}}');
        RunCell('{"protection":{"user":"a"}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtAdmin()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"admin":"b"}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"admin":"b"}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"admin":"b"}}');
        RunCell('{"protection":{"admin":"b"}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtBoth()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"user":"a","admin":"b"}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"user":"a","admin":"b"}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"user":"a","admin":"b"}}');
        RunCell('{"protection":{"user":"a","admin":"b"}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtThird()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"user":"a","admin":"b","x":"c"}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"user":"a","admin":"b","x":"c"}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"user":"a","admin":"b","x":"c"}}');
        RunCell('{"protection":{"user":"a","admin":"b","x":"c"}}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtOnlyThird()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"x":"c"}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"x":"c"}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"x":"c"}}');
        RunCell('{"protection":{"x":"c"}}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtEmptyTexts()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"user":"","admin":""}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"user":"","admin":""}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"user":"","admin":""}}');
        RunCell('{"protection":{"user":"","admin":""}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtUserInt()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"user":5,"admin":"b"}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"user":5,"admin":"b"}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"user":5,"admin":"b"}}');
        RunCell('{"protection":{"user":5,"admin":"b"}}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'raised text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtUserNull()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":{"user":null}}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":{"user":null}}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":{"user":null}}');
        RunCell('{"protection":{"user":null}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Value_ProtNull()
    begin
        ClearLastError();
        Save('xml', 69613, ReportFormat::Xml, false, 1, '{"protection":null}');
        Save('pdf rdlc', 69612, ReportFormat::Pdf, false, 1, '{"protection":null}');
        Save('pdf none', 69613, ReportFormat::Pdf, false, 1, '{"protection":null}');
        RunCell('{"protection":null}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('pdf none', 'raised data=false text=Report 69613 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('run', 'done text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_VersionAbc()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"version":"abc"}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"version":"abc"}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_Format999()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"saveformat":999}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"saveformat":999}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_PrimaryNotB64()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"primaryDocument":"!! not base64"}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"primaryDocument":"!! not base64"}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_DocsNotB64()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"additionalDocuments":["!! not base64"]}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"additionalDocuments":["!! not base64"]}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_DocsInt2()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"additionalDocuments":[1,2]}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"additionalDocuments":[1,2]}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_ProtUser()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"protection":{"user":"a"}}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"protection":{"user":"a"}}');
        Observer.Expect('xml', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('pdf rdlc', 'done data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseValue_ProtThird()
    begin
        ClearLastError();
        Save('xml', 69611, ReportFormat::Xml, false, 0, '{"protection":{"user":"a","admin":"b","x":"c"}}');
        Save('pdf rdlc', 69610, ReportFormat::Pdf, false, 0, '{"protection":{"user":"a","admin":"b","x":"c"}}');
        Observer.Expect('xml', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('pdf rdlc', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNone_PreReport_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69615, ReportFormat::Xml, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69615, ReportFormat::Xml, false, 101, '');
        Nested('in stmt out used bad', 69615, ReportFormat::Xml, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69615, ReportFormat::Xml, true, 101, '');
        Nested('in used out stmt bad', 69615, ReportFormat::Xml, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69615, ReportFormat::Xml, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNone_PreReport_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69615, ReportFormat::Pdf, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69615, ReportFormat::Pdf, false, 101, '');
        Nested('in stmt out used bad', 69615, ReportFormat::Pdf, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69615, ReportFormat::Pdf, true, 101, '');
        Nested('in used out stmt bad', 69615, ReportFormat::Pdf, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69615, ReportFormat::Pdf, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out stmt none', 'raised data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used none', 'returned false data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out stmt bad', 'raised data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out used bad', 'returned false data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNone_PreRendering_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69615, ReportFormat::Xml, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69615, ReportFormat::Xml, false, 201, '');
        Nested('in stmt out used bad', 69615, ReportFormat::Xml, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69615, ReportFormat::Xml, true, 201, '');
        Nested('in used out stmt bad', 69615, ReportFormat::Xml, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69615, ReportFormat::Xml, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNone_PreRendering_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69615, ReportFormat::Pdf, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69615, ReportFormat::Pdf, false, 201, '');
        Nested('in stmt out used bad', 69615, ReportFormat::Pdf, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69615, ReportFormat::Pdf, true, 201, '');
        Nested('in used out stmt bad', 69615, ReportFormat::Pdf, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69615, ReportFormat::Pdf, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out stmt none', 'raised data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used none', 'returned false data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out stmt bad', 'raised data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out used bad', 'returned false data=false text=Report 69615 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure NestedRdlc_PreReport_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69616, ReportFormat::Xml, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69616, ReportFormat::Xml, false, 101, '');
        Nested('in stmt out used bad', 69616, ReportFormat::Xml, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69616, ReportFormat::Xml, true, 101, '');
        Nested('in used out stmt bad', 69616, ReportFormat::Xml, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69616, ReportFormat::Xml, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedRdlc_PreReport_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69616, ReportFormat::Pdf, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69616, ReportFormat::Pdf, false, 101, '');
        Nested('in stmt out used bad', 69616, ReportFormat::Pdf, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69616, ReportFormat::Pdf, true, 101, '');
        Nested('in used out stmt bad', 69616, ReportFormat::Pdf, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69616, ReportFormat::Pdf, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedRdlc_PreRendering_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69616, ReportFormat::Xml, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69616, ReportFormat::Xml, false, 201, '');
        Nested('in stmt out used bad', 69616, ReportFormat::Xml, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69616, ReportFormat::Xml, true, 201, '');
        Nested('in used out stmt bad', 69616, ReportFormat::Xml, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69616, ReportFormat::Xml, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedRdlc_PreRendering_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69616, ReportFormat::Pdf, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69616, ReportFormat::Pdf, false, 201, '');
        Nested('in stmt out used bad', 69616, ReportFormat::Pdf, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69616, ReportFormat::Pdf, true, 201, '');
        Nested('in used out stmt bad', 69616, ReportFormat::Pdf, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69616, ReportFormat::Pdf, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedWord_PreReport_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69617, ReportFormat::Xml, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69617, ReportFormat::Xml, false, 101, '');
        Nested('in stmt out used bad', 69617, ReportFormat::Xml, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69617, ReportFormat::Xml, true, 101, '');
        Nested('in used out stmt bad', 69617, ReportFormat::Xml, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69617, ReportFormat::Xml, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedWord_PreReport_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69617, ReportFormat::Pdf, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69617, ReportFormat::Pdf, false, 101, '');
        Nested('in stmt out used bad', 69617, ReportFormat::Pdf, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69617, ReportFormat::Pdf, true, 101, '');
        Nested('in used out stmt bad', 69617, ReportFormat::Pdf, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69617, ReportFormat::Pdf, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedWord_PreRendering_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69617, ReportFormat::Xml, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69617, ReportFormat::Xml, false, 201, '');
        Nested('in stmt out used bad', 69617, ReportFormat::Xml, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69617, ReportFormat::Xml, true, 201, '');
        Nested('in used out stmt bad', 69617, ReportFormat::Xml, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69617, ReportFormat::Xml, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedWord_PreRendering_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69617, ReportFormat::Pdf, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69617, ReportFormat::Pdf, false, 201, '');
        Nested('in stmt out used bad', 69617, ReportFormat::Pdf, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69617, ReportFormat::Pdf, true, 201, '');
        Nested('in used out stmt bad', 69617, ReportFormat::Pdf, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69617, ReportFormat::Pdf, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNoneX_PreReport_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69618, ReportFormat::Xml, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69618, ReportFormat::Xml, false, 101, '');
        Nested('in stmt out used bad', 69618, ReportFormat::Xml, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69618, ReportFormat::Xml, true, 101, '');
        Nested('in used out stmt bad', 69618, ReportFormat::Xml, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69618, ReportFormat::Xml, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;r5;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;inner call;pre;r0;r1;post;after inner;r0;r5;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;r5;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r0;r5;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNoneX_PreReport_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69618, ReportFormat::Pdf, false, 101, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69618, ReportFormat::Pdf, false, 101, '');
        Nested('in stmt out used bad', 69618, ReportFormat::Pdf, true, 101, '{"Foo":"x"}');
        Nested('in stmt out used none', 69618, ReportFormat::Pdf, true, 101, '');
        Nested('in used out stmt bad', 69618, ReportFormat::Pdf, false, 102, '{"Foo":"x"}');
        Nested('in used out used bad', 69618, ReportFormat::Pdf, true, 102, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out stmt none', 'raised data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used none', 'returned false data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out stmt bad', 'raised data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out used bad', 'returned false data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNoneX_PreRendering_Xml()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69618, ReportFormat::Xml, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69618, ReportFormat::Xml, false, 201, '');
        Nested('in stmt out used bad', 69618, ReportFormat::Xml, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69618, ReportFormat::Xml, true, 201, '');
        Nested('in used out stmt bad', 69618, ReportFormat::Xml, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69618, ReportFormat::Xml, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out stmt none', 'done data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;r5;post;');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;');
        Observer.Expect('in stmt out used none', 'returned true data=true text= code= log=pre;r0;inner call;pre;r0;r1;post;after inner;r5;post;');
        Observer.Expect('in used out stmt bad', 'done data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r5;post;');
        Observer.Expect('in used out used bad', 'returned true data=true text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;inner call;pre;r0;r1;inner returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json;after inner;r5;post;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedNoneX_PreRendering_Pdf()
    begin
        ClearLastError();
        Nested('in stmt out stmt bad', 69618, ReportFormat::Pdf, false, 201, '{"Foo":"x"}');
        Nested('in stmt out stmt none', 69618, ReportFormat::Pdf, false, 201, '');
        Nested('in stmt out used bad', 69618, ReportFormat::Pdf, true, 201, '{"Foo":"x"}');
        Nested('in stmt out used none', 69618, ReportFormat::Pdf, true, 201, '');
        Nested('in used out stmt bad', 69618, ReportFormat::Pdf, false, 202, '{"Foo":"x"}');
        Nested('in used out used bad', 69618, ReportFormat::Pdf, true, 202, '{"Foo":"x"}');
        Observer.Expect('in stmt out stmt bad', 'raised data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out stmt none', 'raised data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used bad', 'returned false data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in stmt out used none', 'returned false data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out stmt bad', 'raised data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('in used out used bad', 'returned false data=false text=Report 69618 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    local procedure Save(Name: Text; ReportId: Integer; Fmt: ReportFormat; Used: Boolean; Writer: Integer; Json: Text)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetPayload(Writer, Json);
        Answer := Invoke(ReportId, Fmt, Used);
        Observer.Observe(Name, Answer + ' log=' + Log.Take());
    end;

    local procedure Invoke(ReportId: Integer; Fmt: ReportFormat; Used: Boolean): Text
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Answer: Text;
        Returned: Boolean;
    begin
        ClearLastError();
        Commit();
        Blob.CreateOutStream(Out);
        if Used then begin
            if TryUsed(ReportId, Fmt, Out, Returned) then
                Answer := 'returned ' + Format(Returned, 0, 9)
            else
                Answer := 'raised';
        end else
            if TryStatement(ReportId, Fmt, Out) then
                Answer := 'done'
            else
                Answer := 'raised';
        Answer += ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + WithoutServerPath(GetLastErrorText()) + ' code=' + GetLastErrorCode();
        ClearLastError();
        exit(Answer);
    end;

    // The folder in this one text differs per server: only the file name of the payload is compared.
    local procedure WithoutServerPath(ErrorText: Text): Text
    var
        FileStart: Label 'Could not find file ''', Locked = true;
        LastSlash: Integer;
        Position: Integer;
    begin
        if not ErrorText.StartsWith(FileStart) then
            exit(ErrorText);
        for Position := StrLen(FileStart) + 1 to StrLen(ErrorText) do
            if ErrorText[Position] in ['/', '\'] then
                LastSlash := Position;
        if LastSlash = 0 then
            exit(ErrorText);
        exit(FileStart + '<server path>' + CopyStr(ErrorText, LastSlash + 1));
    end;

    [TryFunction]
    local procedure TryStatement(ReportId: Integer; Fmt: ReportFormat; var Out: OutStream)
    begin
        Report.SaveAs(ReportId, '', Fmt, Out);
    end;

    [TryFunction]
    local procedure TryUsed(ReportId: Integer; Fmt: ReportFormat; var Out: OutStream; var Returned: Boolean)
    begin
        Returned := Report.SaveAs(ReportId, '', Fmt, Out);
    end;

    local procedure RunCell(Json: Text)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetPayload(1, Json);
        ClearLastError();
        Commit();
        if TryRun() then
            Answer := 'done'
        else
            Answer := 'raised';
        Observer.Observe('run', Answer + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' log=' + Log.Take());
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(69614);
    end;

    local procedure Nested(Name: Text; ReportId: Integer; Fmt: ReportFormat; Used: Boolean; Nest: Integer; Json: Text)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetPayload(1, Json);
        Log.SetNest(Nest);
        Answer := Invoke(ReportId, Fmt, Used);
        Observer.Observe(Name, Answer + ' log=' + Log.Take());
    end;

    [Test]
    procedure Matrix_M_version()
    begin
        Cell('text', '{"version":"abc"}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"version":""}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"version":"1"}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"version":"true"}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"version":null}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"version":true}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"version":1}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"version":-1}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"version":4294967296}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"version":1.5}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"version":[]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"version":["abc"]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"version":[""]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"version":[null]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"version":[true]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"version":[1]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"version":[-1]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"version":[4294967296]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"version":[1.5]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"version":[[]]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"version":[{}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"version":[["abc"]]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"version":["abc",true]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"version":{}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"version":{"x":"y"}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_M_saveformat()
    begin
        Cell('text', '{"saveformat":"abc"}');
        Observer.Expect('text', 'Unable to deserialize report rendering payload.');
        Cell('etext', '{"saveformat":""}');
        Observer.Expect('etext', 'Unable to deserialize report rendering payload.');
        Cell('numtext', '{"saveformat":"1"}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"saveformat":"true"}');
        Observer.Expect('booltext', 'Unable to deserialize report rendering payload.');
        Cell('null', '{"saveformat":null}');
        Observer.Expect('null', 'Unable to deserialize report rendering payload.');
        Cell('bool', '{"saveformat":true}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"saveformat":1}');
        Observer.Expect('int', 'ok');
        Cell('neg', '{"saveformat":-1}');
        Observer.Expect('neg', 'ok');
        Cell('big', '{"saveformat":4294967296}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"saveformat":1.5}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"saveformat":[]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"saveformat":["abc"]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"saveformat":[""]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"saveformat":[null]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"saveformat":[true]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"saveformat":[1]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"saveformat":[-1]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"saveformat":[4294967296]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"saveformat":[1.5]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"saveformat":[[]]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"saveformat":[{}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"saveformat":[["abc"]]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"saveformat":["abc",true]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"saveformat":{}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"saveformat":{"x":"y"}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_M_primaryDocument()
    begin
        Cell('text', '{"primaryDocument":"abc"}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"primaryDocument":""}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"primaryDocument":"1"}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"primaryDocument":"true"}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"primaryDocument":null}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"primaryDocument":true}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"primaryDocument":1}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"primaryDocument":-1}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"primaryDocument":4294967296}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"primaryDocument":1.5}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"primaryDocument":[]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"primaryDocument":["abc"]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"primaryDocument":[""]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"primaryDocument":[null]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"primaryDocument":[true]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"primaryDocument":[1]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"primaryDocument":[-1]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"primaryDocument":[4294967296]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"primaryDocument":[1.5]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"primaryDocument":[[]]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"primaryDocument":[{}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"primaryDocument":[["abc"]]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"primaryDocument":["abc",true]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"primaryDocument":{}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"primaryDocument":{"x":"y"}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_M_attachments()
    begin
        Cell('text', '{"attachments":"abc"}');
        Observer.Expect('text', 'Unable to deserialize report rendering payload.');
        Cell('etext', '{"attachments":""}');
        Observer.Expect('etext', 'Unable to deserialize report rendering payload.');
        Cell('numtext', '{"attachments":"1"}');
        Observer.Expect('numtext', 'Unable to deserialize report rendering payload.');
        Cell('booltext', '{"attachments":"true"}');
        Observer.Expect('booltext', 'Unable to deserialize report rendering payload.');
        Cell('null', '{"attachments":null}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"attachments":true}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"attachments":1}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"attachments":-1}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"attachments":4294967296}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"attachments":1.5}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"attachments":[]}');
        Observer.Expect('a0', 'ok');
        Cell('atext', '{"attachments":["abc"]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"attachments":[""]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"attachments":[true]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"attachments":[1]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"attachments":[-1]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"attachments":[4294967296]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"attachments":[1.5]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"attachments":[[]]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"attachments":[{}]}');
        Observer.Expect('aobj', 'ok');
        Cell('anest', '{"attachments":[["abc"]]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"attachments":["abc",true]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"attachments":{}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"attachments":{"x":"y"}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_M_additionalDocuments()
    begin
        Cell('text', '{"additionalDocuments":"abc"}');
        Observer.Expect('text', 'Unable to deserialize report rendering payload.');
        Cell('etext', '{"additionalDocuments":""}');
        Observer.Expect('etext', 'Unable to deserialize report rendering payload.');
        Cell('numtext', '{"additionalDocuments":"1"}');
        Observer.Expect('numtext', 'Unable to deserialize report rendering payload.');
        Cell('booltext', '{"additionalDocuments":"true"}');
        Observer.Expect('booltext', 'Unable to deserialize report rendering payload.');
        Cell('null', '{"additionalDocuments":null}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"additionalDocuments":true}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"additionalDocuments":1}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"additionalDocuments":-1}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"additionalDocuments":4294967296}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"additionalDocuments":1.5}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"additionalDocuments":[]}');
        Observer.Expect('a0', 'ok');
        Cell('atext', '{"additionalDocuments":["abc"]}');
        Observer.Expect('atext', 'ok');
        Cell('aetext', '{"additionalDocuments":[""]}');
        Observer.Expect('aetext', 'ok');
        Cell('anull', '{"additionalDocuments":[null]}');
        Observer.Expect('anull', 'ok');
        Cell('abool', '{"additionalDocuments":[true]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"additionalDocuments":[1]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"additionalDocuments":[-1]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"additionalDocuments":[4294967296]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"additionalDocuments":[1.5]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"additionalDocuments":[[]]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"additionalDocuments":[{}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"additionalDocuments":[["abc"]]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"additionalDocuments":["abc",true]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"additionalDocuments":{}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"additionalDocuments":{"x":"y"}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_M_protection()
    begin
        Cell('text', '{"protection":"abc"}');
        Observer.Expect('text', 'Unable to deserialize report rendering payload.');
        Cell('etext', '{"protection":""}');
        Observer.Expect('etext', 'Unable to deserialize report rendering payload.');
        Cell('numtext', '{"protection":"1"}');
        Observer.Expect('numtext', 'Unable to deserialize report rendering payload.');
        Cell('booltext', '{"protection":"true"}');
        Observer.Expect('booltext', 'Unable to deserialize report rendering payload.');
        Cell('null', '{"protection":null}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"protection":true}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"protection":1}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"protection":-1}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"protection":4294967296}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"protection":1.5}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"protection":[]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"protection":["abc"]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"protection":[""]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"protection":[null]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"protection":[true]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"protection":[1]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"protection":[-1]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"protection":[4294967296]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"protection":[1.5]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"protection":[[]]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"protection":[{}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"protection":[["abc"]]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"protection":["abc",true]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"protection":{}}');
        Observer.Expect('o0', 'ok');
        Cell('ounk', '{"protection":{"x":"y"}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_P_user()
    begin
        Cell('text', '{"protection":{"user":"abc"}}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"protection":{"user":""}}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"protection":{"user":"1"}}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"protection":{"user":"true"}}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"protection":{"user":null}}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"protection":{"user":true}}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"protection":{"user":1}}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"protection":{"user":-1}}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"protection":{"user":4294967296}}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"protection":{"user":1.5}}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"protection":{"user":[]}}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"protection":{"user":["abc"]}}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"protection":{"user":[""]}}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"protection":{"user":[null]}}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"protection":{"user":[true]}}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"protection":{"user":[1]}}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"protection":{"user":[-1]}}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"protection":{"user":[4294967296]}}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"protection":{"user":[1.5]}}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"protection":{"user":[[]]}}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"protection":{"user":[{}]}}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"protection":{"user":[["abc"]]}}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"protection":{"user":["abc",true]}}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"protection":{"user":{}}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"protection":{"user":{"x":"y"}}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_P_admin()
    begin
        Cell('text', '{"protection":{"admin":"abc"}}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"protection":{"admin":""}}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"protection":{"admin":"1"}}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"protection":{"admin":"true"}}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"protection":{"admin":null}}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"protection":{"admin":true}}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"protection":{"admin":1}}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"protection":{"admin":-1}}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"protection":{"admin":4294967296}}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"protection":{"admin":1.5}}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"protection":{"admin":[]}}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"protection":{"admin":["abc"]}}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"protection":{"admin":[""]}}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"protection":{"admin":[null]}}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"protection":{"admin":[true]}}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"protection":{"admin":[1]}}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"protection":{"admin":[-1]}}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"protection":{"admin":[4294967296]}}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"protection":{"admin":[1.5]}}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"protection":{"admin":[[]]}}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"protection":{"admin":[{}]}}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"protection":{"admin":[["abc"]]}}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"protection":{"admin":["abc",true]}}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"protection":{"admin":{}}}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"protection":{"admin":{"x":"y"}}}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_A_name()
    begin
        Cell('text', '{"attachments":[{"name":"abc"}]}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"attachments":[{"name":""}]}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"attachments":[{"name":"1"}]}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"attachments":[{"name":"true"}]}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"attachments":[{"name":null}]}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"attachments":[{"name":true}]}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"attachments":[{"name":1}]}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"attachments":[{"name":-1}]}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"attachments":[{"name":4294967296}]}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"attachments":[{"name":1.5}]}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"attachments":[{"name":[]}]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"attachments":[{"name":["abc"]}]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"attachments":[{"name":[""]}]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"attachments":[{"name":[null]}]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"attachments":[{"name":[true]}]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"attachments":[{"name":[1]}]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"attachments":[{"name":[-1]}]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"attachments":[{"name":[4294967296]}]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"attachments":[{"name":[1.5]}]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"attachments":[{"name":[[]]}]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"attachments":[{"name":[{}]}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"attachments":[{"name":[["abc"]]}]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"attachments":[{"name":["abc",true]}]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"attachments":[{"name":{}}]}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"attachments":[{"name":{"x":"y"}}]}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_A_description()
    begin
        Cell('text', '{"attachments":[{"description":"abc"}]}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"attachments":[{"description":""}]}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"attachments":[{"description":"1"}]}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"attachments":[{"description":"true"}]}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"attachments":[{"description":null}]}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"attachments":[{"description":true}]}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"attachments":[{"description":1}]}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"attachments":[{"description":-1}]}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"attachments":[{"description":4294967296}]}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"attachments":[{"description":1.5}]}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"attachments":[{"description":[]}]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"attachments":[{"description":["abc"]}]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"attachments":[{"description":[""]}]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"attachments":[{"description":[null]}]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"attachments":[{"description":[true]}]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"attachments":[{"description":[1]}]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"attachments":[{"description":[-1]}]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"attachments":[{"description":[4294967296]}]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"attachments":[{"description":[1.5]}]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"attachments":[{"description":[[]]}]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"attachments":[{"description":[{}]}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"attachments":[{"description":[["abc"]]}]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"attachments":[{"description":["abc",true]}]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"attachments":[{"description":{}}]}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"attachments":[{"description":{"x":"y"}}]}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_A_relationship()
    begin
        Cell('text', '{"attachments":[{"relationship":"abc"}]}');
        Observer.Expect('text', 'Unable to deserialize report rendering payload.');
        Cell('etext', '{"attachments":[{"relationship":""}]}');
        Observer.Expect('etext', 'Unable to deserialize report rendering payload.');
        Cell('numtext', '{"attachments":[{"relationship":"1"}]}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"attachments":[{"relationship":"true"}]}');
        Observer.Expect('booltext', 'Unable to deserialize report rendering payload.');
        Cell('null', '{"attachments":[{"relationship":null}]}');
        Observer.Expect('null', 'Unable to deserialize report rendering payload.');
        Cell('bool', '{"attachments":[{"relationship":true}]}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"attachments":[{"relationship":1}]}');
        Observer.Expect('int', 'ok');
        Cell('neg', '{"attachments":[{"relationship":-1}]}');
        Observer.Expect('neg', 'ok');
        Cell('big', '{"attachments":[{"relationship":4294967296}]}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"attachments":[{"relationship":1.5}]}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"attachments":[{"relationship":[]}]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"attachments":[{"relationship":["abc"]}]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"attachments":[{"relationship":[""]}]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"attachments":[{"relationship":[null]}]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"attachments":[{"relationship":[true]}]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"attachments":[{"relationship":[1]}]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"attachments":[{"relationship":[-1]}]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"attachments":[{"relationship":[4294967296]}]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"attachments":[{"relationship":[1.5]}]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"attachments":[{"relationship":[[]]}]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"attachments":[{"relationship":[{}]}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"attachments":[{"relationship":[["abc"]]}]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"attachments":[{"relationship":["abc",true]}]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"attachments":[{"relationship":{}}]}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"attachments":[{"relationship":{"x":"y"}}]}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_A_mimetype()
    begin
        Cell('text', '{"attachments":[{"mimetype":"abc"}]}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"attachments":[{"mimetype":""}]}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"attachments":[{"mimetype":"1"}]}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"attachments":[{"mimetype":"true"}]}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"attachments":[{"mimetype":null}]}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"attachments":[{"mimetype":true}]}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"attachments":[{"mimetype":1}]}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"attachments":[{"mimetype":-1}]}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"attachments":[{"mimetype":4294967296}]}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"attachments":[{"mimetype":1.5}]}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"attachments":[{"mimetype":[]}]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"attachments":[{"mimetype":["abc"]}]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"attachments":[{"mimetype":[""]}]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"attachments":[{"mimetype":[null]}]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"attachments":[{"mimetype":[true]}]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"attachments":[{"mimetype":[1]}]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"attachments":[{"mimetype":[-1]}]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"attachments":[{"mimetype":[4294967296]}]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"attachments":[{"mimetype":[1.5]}]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"attachments":[{"mimetype":[[]]}]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"attachments":[{"mimetype":[{}]}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"attachments":[{"mimetype":[["abc"]]}]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"attachments":[{"mimetype":["abc",true]}]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"attachments":[{"mimetype":{}}]}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"attachments":[{"mimetype":{"x":"y"}}]}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_A_filename()
    begin
        Cell('text', '{"attachments":[{"filename":"abc"}]}');
        Observer.Expect('text', 'ok');
        Cell('etext', '{"attachments":[{"filename":""}]}');
        Observer.Expect('etext', 'ok');
        Cell('numtext', '{"attachments":[{"filename":"1"}]}');
        Observer.Expect('numtext', 'ok');
        Cell('booltext', '{"attachments":[{"filename":"true"}]}');
        Observer.Expect('booltext', 'ok');
        Cell('null', '{"attachments":[{"filename":null}]}');
        Observer.Expect('null', 'ok');
        Cell('bool', '{"attachments":[{"filename":true}]}');
        Observer.Expect('bool', 'Unable to deserialize report rendering payload.');
        Cell('int', '{"attachments":[{"filename":1}]}');
        Observer.Expect('int', 'Unable to deserialize report rendering payload.');
        Cell('neg', '{"attachments":[{"filename":-1}]}');
        Observer.Expect('neg', 'Unable to deserialize report rendering payload.');
        Cell('big', '{"attachments":[{"filename":4294967296}]}');
        Observer.Expect('big', 'Unable to deserialize report rendering payload.');
        Cell('dec', '{"attachments":[{"filename":1.5}]}');
        Observer.Expect('dec', 'Unable to deserialize report rendering payload.');
        Cell('a0', '{"attachments":[{"filename":[]}]}');
        Observer.Expect('a0', 'Unable to deserialize report rendering payload.');
        Cell('atext', '{"attachments":[{"filename":["abc"]}]}');
        Observer.Expect('atext', 'Unable to deserialize report rendering payload.');
        Cell('aetext', '{"attachments":[{"filename":[""]}]}');
        Observer.Expect('aetext', 'Unable to deserialize report rendering payload.');
        Cell('anull', '{"attachments":[{"filename":[null]}]}');
        Observer.Expect('anull', 'Unable to deserialize report rendering payload.');
        Cell('abool', '{"attachments":[{"filename":[true]}]}');
        Observer.Expect('abool', 'Unable to deserialize report rendering payload.');
        Cell('aint', '{"attachments":[{"filename":[1]}]}');
        Observer.Expect('aint', 'Unable to deserialize report rendering payload.');
        Cell('aneg', '{"attachments":[{"filename":[-1]}]}');
        Observer.Expect('aneg', 'Unable to deserialize report rendering payload.');
        Cell('abig', '{"attachments":[{"filename":[4294967296]}]}');
        Observer.Expect('abig', 'Unable to deserialize report rendering payload.');
        Cell('adec', '{"attachments":[{"filename":[1.5]}]}');
        Observer.Expect('adec', 'Unable to deserialize report rendering payload.');
        Cell('aarr', '{"attachments":[{"filename":[[]]}]}');
        Observer.Expect('aarr', 'Unable to deserialize report rendering payload.');
        Cell('aobj', '{"attachments":[{"filename":[{}]}]}');
        Observer.Expect('aobj', 'Unable to deserialize report rendering payload.');
        Cell('anest', '{"attachments":[{"filename":[["abc"]]}]}');
        Observer.Expect('anest', 'Unable to deserialize report rendering payload.');
        Cell('amix', '{"attachments":[{"filename":["abc",true]}]}');
        Observer.Expect('amix', 'Unable to deserialize report rendering payload.');
        Cell('o0', '{"attachments":[{"filename":{}}]}');
        Observer.Expect('o0', 'Unable to deserialize report rendering payload.');
        Cell('ounk', '{"attachments":[{"filename":{"x":"y"}}]}');
        Observer.Expect('ounk', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_X_att()
    begin
        Cell('unk', '{"attachments":[{"x":"y"}]}');
        Observer.Expect('unk', 'Unable to deserialize report rendering payload.');
        Cell('unkFull', '{"attachments":[{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml","x":"y"}]}');
        Observer.Expect('unkFull', 'Unable to deserialize report rendering payload.');
        Cell('case', '{"attachments":[{"Name":"a"}]}');
        Observer.Expect('case', 'Unable to deserialize report rendering payload.');
        Cell('full1', '{"attachments":[{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        Observer.Expect('full1', 'ok');
        Cell('full2', '{"attachments":[{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        Observer.Expect('full2', 'ok');
        Cell('full10', '{"attachments":[{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"}]}');
        Observer.Expect('full10', 'ok');
        Cell('second', '{"attachments":[{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},{"x":"y"}]}');
        Observer.Expect('second', 'Unable to deserialize report rendering payload.');
        Cell('secondText', '{"attachments":[{"name":"a.xml","description":"d","relationship":"Data","mimetype":"text/xml","filename":"a.xml"},"a"]}');
        Observer.Expect('secondText', 'Unable to deserialize report rendering payload.');
        Cell('pcase', '{"protection":{"User":"a"}}');
        Observer.Expect('pcase', 'Unable to deserialize report rendering payload.');
        Cell('pmix', '{"protection":{"user":"a","admin":1}}');
        Observer.Expect('pmix', 'Unable to deserialize report rendering payload.');
        Cell('emptyObj', '{"attachments":[{}]}');
        Observer.Expect('emptyObj', 'ok');
        Cell('twoEmpty', '{"attachments":[{},{}]}');
        Observer.Expect('twoEmpty', 'ok');
        Cell('rel_Data', '{"attachments":[{"relationship":"Data"}]}');
        Observer.Expect('rel_Data', 'ok');
        Cell('rel_data', '{"attachments":[{"relationship":"data"}]}');
        Observer.Expect('rel_data', 'ok');
        Cell('rel_Source', '{"attachments":[{"relationship":"Source"}]}');
        Observer.Expect('rel_Source', 'ok');
        Cell('rel_Alternative', '{"attachments":[{"relationship":"Alternative"}]}');
        Observer.Expect('rel_Alternative', 'ok');
        Cell('rel_Supplement', '{"attachments":[{"relationship":"Supplement"}]}');
        Observer.Expect('rel_Supplement', 'ok');
        Cell('rel_Unspecified', '{"attachments":[{"relationship":"Unspecified"}]}');
        Observer.Expect('rel_Unspecified', 'ok');
        Cell('rel_zzz', '{"attachments":[{"relationship":"zzz"}]}');
        Observer.Expect('rel_zzz', 'Unable to deserialize report rendering payload.');
        Cell('rel_Einvoice', '{"attachments":[{"relationship":"Einvoice"}]}');
        Observer.Expect('rel_Einvoice', 'Unable to deserialize report rendering payload.');
        Cell('rel_Default', '{"attachments":[{"relationship":"Default"}]}');
        Observer.Expect('rel_Default', 'Unable to deserialize report rendering payload.');
        Cell('rel_Data,Source', '{"attachments":[{"relationship":"Data,Source"}]}');
        Observer.Expect('rel_Data,Source', 'ok');
        Cell('rel_Data, Source', '{"attachments":[{"relationship":"Data, Source"}]}');
        Observer.Expect('rel_Data, Source', 'ok');
        Cell('rel_Data,zzz', '{"attachments":[{"relationship":"Data,zzz"}]}');
        Observer.Expect('rel_Data,zzz', 'Unable to deserialize report rendering payload.');
        Cell('rel_0', '{"attachments":[{"relationship":"0"}]}');
        Observer.Expect('rel_0', 'ok');
        Cell('rel_2', '{"attachments":[{"relationship":"2"}]}');
        Observer.Expect('rel_2', 'ok');
        Cell('rel_99', '{"attachments":[{"relationship":"99"}]}');
        Observer.Expect('rel_99', 'ok');
        Cell('rel_-1', '{"attachments":[{"relationship":"-1"}]}');
        Observer.Expect('rel_-1', 'ok');
        Cell('rel_+1', '{"attachments":[{"relationship":"+1"}]}');
        Observer.Expect('rel_+1', 'ok');
        Cell('rel_ 1 ', '{"attachments":[{"relationship":" 1 "}]}');
        Observer.Expect('rel_ 1 ', 'ok');
        Cell('rel_00001', '{"attachments":[{"relationship":"00001"}]}');
        Observer.Expect('rel_00001', 'ok');
        Cell('rel_1,000', '{"attachments":[{"relationship":"1,000"}]}');
        Observer.Expect('rel_1,000', 'Unable to deserialize report rendering payload.');
        Cell('rel_0x1', '{"attachments":[{"relationship":"0x1"}]}');
        Observer.Expect('rel_0x1', 'Unable to deserialize report rendering payload.');
        Cell('rel_ Data ', '{"attachments":[{"relationship":" Data "}]}');
        Observer.Expect('rel_ Data ', 'ok');
        Cell('rel_', '{"attachments":[{"relationship":""}]}');
        Observer.Expect('rel_', 'Unable to deserialize report rendering payload.');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_X_format()
    begin
        Cell('t_Einvoice', '{"saveformat":"Einvoice"}');
        Observer.Expect('t_Einvoice', 'ok');
        Cell('t_Default', '{"saveformat":"Default"}');
        Observer.Expect('t_Default', 'ok');
        Cell('t_einvoice', '{"saveformat":"einvoice"}');
        Observer.Expect('t_einvoice', 'ok');
        Cell('t_0', '{"saveformat":"0"}');
        Observer.Expect('t_0', 'ok');
        Cell('t_2', '{"saveformat":"2"}');
        Observer.Expect('t_2', 'ok');
        Cell('t_99', '{"saveformat":"99"}');
        Observer.Expect('t_99', 'ok');
        Cell('t_-1', '{"saveformat":"-1"}');
        Observer.Expect('t_-1', 'ok');
        Cell('t_ 1', '{"saveformat":" 1"}');
        Observer.Expect('t_ 1', 'ok');
        Cell('t_1.5', '{"saveformat":"1.5"}');
        Observer.Expect('t_1.5', 'Unable to deserialize report rendering payload.');
        Cell('t_4294967296', '{"saveformat":"4294967296"}');
        Observer.Expect('t_4294967296', 'Unable to deserialize report rendering payload.');
        Cell('i_0', '{"saveformat":0}');
        Observer.Expect('i_0', 'ok');
        Cell('i_2147483647', '{"saveformat":2147483647}');
        Observer.Expect('i_2147483647', 'ok');
        Cell('i_2147483648', '{"saveformat":2147483648}');
        Observer.Expect('i_2147483648', 'Unable to deserialize report rendering payload.');
        Cell('i_-2147483648', '{"saveformat":-2147483648}');
        Observer.Expect('i_-2147483648', 'ok');
        Cell('i_-2147483649', '{"saveformat":-2147483649}');
        Observer.Expect('i_-2147483649', 'Unable to deserialize report rendering payload.');
        Cell('dec0', '{"saveformat":1.0}');
        Observer.Expect('dec0', 'Unable to deserialize report rendering payload.');
        Cell('exp', '{"saveformat":1e2}');
        Observer.Expect('exp', 'Unable to deserialize report rendering payload.');
        Cell('t_PdfA3B', '{"saveformat":"PdfA3B"}');
        Observer.Expect('t_PdfA3B', 'ok');
        Cell('t_pdfa3b', '{"saveformat":"pdfa3b"}');
        Observer.Expect('t_pdfa3b', 'ok');
        Cell('t_DEFAULT', '{"saveformat":"DEFAULT"}');
        Observer.Expect('t_DEFAULT', 'ok');
        Cell('t_ Einvoice ', '{"saveformat":" Einvoice "}');
        Observer.Expect('t_ Einvoice ', 'ok');
        Cell('t_Default,Einvoice', '{"saveformat":"Default,Einvoice"}');
        Observer.Expect('t_Default,Einvoice', 'ok');
        Cell('t_Default, PdfA3B', '{"saveformat":"Default, PdfA3B"}');
        Observer.Expect('t_Default, PdfA3B', 'ok');
        Cell('t_Default,zzz', '{"saveformat":"Default,zzz"}');
        Observer.Expect('t_Default,zzz', 'Unable to deserialize report rendering payload.');
        Cell('t_Data', '{"saveformat":"Data"}');
        Observer.Expect('t_Data', 'Unable to deserialize report rendering payload.');
        Cell('t_+1', '{"saveformat":"+1"}');
        Observer.Expect('t_+1', 'ok');
        Cell('t_-0', '{"saveformat":"-0"}');
        Observer.Expect('t_-0', 'ok');
        Cell('t_ -1 ', '{"saveformat":" -1 "}');
        Observer.Expect('t_ -1 ', 'ok');
        Cell('t_1 ', '{"saveformat":"1 "}');
        Observer.Expect('t_1 ', 'ok');
        Cell('t_00001', '{"saveformat":"00001"}');
        Observer.Expect('t_00001', 'ok');
        Cell('t_1,000', '{"saveformat":"1,000"}');
        Observer.Expect('t_1,000', 'Unable to deserialize report rendering payload.');
        Cell('t_0x1', '{"saveformat":"0x1"}');
        Observer.Expect('t_0x1', 'Unable to deserialize report rendering payload.');
        Cell('t_   ', '{"saveformat":"   "}');
        Observer.Expect('t_   ', 'Unable to deserialize report rendering payload.');
        Cell('t_2147483647', '{"saveformat":"2147483647"}');
        Observer.Expect('t_2147483647', 'ok');
        Cell('t_-2147483648', '{"saveformat":"-2147483648"}');
        Observer.Expect('t_-2147483648', 'ok');
        Cell('t_2147483648', '{"saveformat":"2147483648"}');
        Observer.Expect('t_2147483648', 'Unable to deserialize report rendering payload.');
        Cell('t_Einvoice,', '{"saveformat":"Einvoice,"}');
        Observer.Expect('t_Einvoice,', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Numbers_Own_Format()
    begin
        CellBy(0, 'n_-1', '{"saveformat":-1}');
        Observer.Expect('n_-1', 'ok');
        CellBy(0, 't_-1', '{"saveformat":"-1"}');
        Observer.Expect('t_-1', 'ok');
        CellBy(0, 'n_-2147483648', '{"saveformat":-2147483648}');
        Observer.Expect('n_-2147483648', 'ok');
        CellBy(0, 't_-2147483648', '{"saveformat":"-2147483648"}');
        Observer.Expect('t_-2147483648', 'ok');
        CellBy(0, 'n_-2147483649', '{"saveformat":-2147483649}');
        Observer.Expect('n_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_-2147483649', '{"saveformat":"-2147483649"}');
        Observer.Expect('t_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'n_2147483647', '{"saveformat":2147483647}');
        Observer.Expect('n_2147483647', 'ok');
        CellBy(0, 't_2147483647', '{"saveformat":"2147483647"}');
        Observer.Expect('t_2147483647', 'ok');
        CellBy(0, 'n_2147483648', '{"saveformat":2147483648}');
        Observer.Expect('n_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_2147483648', '{"saveformat":"2147483648"}');
        Observer.Expect('t_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'r_1.0', '{"saveformat":1.0}');
        Observer.Expect('r_1.0', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'r_1e2', '{"saveformat":1e2}');
        Observer.Expect('r_1e2', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'r_t1.0', '{"saveformat":"1.0"}');
        Observer.Expect('r_t1.0', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_1,', '{"saveformat":"1,"}');
        Observer.Expect('t_1,', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_Default,1', '{"saveformat":"Default,1"}');
        Observer.Expect('t_Default,1', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_1,Default', '{"saveformat":"1,Default"}');
        Observer.Expect('t_1,Default', 'Unable to deserialize report rendering payload.');
        AddedCell(0, 'al_dec1', 'saveformat', true);
        Observer.Expect('al_dec1', 'Unable to deserialize report rendering payload.');
        AddedCell(0, 'al_int1', 'saveformat', false);
        Observer.Expect('al_int1', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Numbers_Own_Relationship()
    begin
        CellBy(0, 'n_-1', '{"attachments":[{"relationship":-1}]}');
        Observer.Expect('n_-1', 'ok');
        CellBy(0, 't_-1', '{"attachments":[{"relationship":"-1"}]}');
        Observer.Expect('t_-1', 'ok');
        CellBy(0, 'n_-2147483648', '{"attachments":[{"relationship":-2147483648}]}');
        Observer.Expect('n_-2147483648', 'ok');
        CellBy(0, 't_-2147483648', '{"attachments":[{"relationship":"-2147483648"}]}');
        Observer.Expect('t_-2147483648', 'ok');
        CellBy(0, 'n_-2147483649', '{"attachments":[{"relationship":-2147483649}]}');
        Observer.Expect('n_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_-2147483649', '{"attachments":[{"relationship":"-2147483649"}]}');
        Observer.Expect('t_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'n_2147483647', '{"attachments":[{"relationship":2147483647}]}');
        Observer.Expect('n_2147483647', 'ok');
        CellBy(0, 't_2147483647', '{"attachments":[{"relationship":"2147483647"}]}');
        Observer.Expect('t_2147483647', 'ok');
        CellBy(0, 'n_2147483648', '{"attachments":[{"relationship":2147483648}]}');
        Observer.Expect('n_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_2147483648', '{"attachments":[{"relationship":"2147483648"}]}');
        Observer.Expect('t_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'r_1.0', '{"attachments":[{"relationship":1.0}]}');
        Observer.Expect('r_1.0', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'r_1e2', '{"attachments":[{"relationship":1e2}]}');
        Observer.Expect('r_1e2', 'Unable to deserialize report rendering payload.');
        CellBy(0, 'r_t1.0', '{"attachments":[{"relationship":"1.0"}]}');
        Observer.Expect('r_t1.0', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_1,', '{"attachments":[{"relationship":"1,"}]}');
        Observer.Expect('t_1,', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_Default,1', '{"attachments":[{"relationship":"Default,1"}]}');
        Observer.Expect('t_Default,1', 'Unable to deserialize report rendering payload.');
        CellBy(0, 't_1,Default', '{"attachments":[{"relationship":"1,Default"}]}');
        Observer.Expect('t_1,Default', 'Unable to deserialize report rendering payload.');
        AddedCell(0, 'al_dec1', 'relationship', true);
        Observer.Expect('al_dec1', 'Unable to deserialize report rendering payload.');
        AddedCell(0, 'al_int1', 'relationship', false);
        Observer.Expect('al_int1', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Numbers_Ext_Format()
    begin
        CellBy(1, 'n_-1', '{"saveformat":-1}');
        Observer.Expect('n_-1', 'ok');
        CellBy(1, 't_-1', '{"saveformat":"-1"}');
        Observer.Expect('t_-1', 'ok');
        CellBy(1, 'n_-2147483648', '{"saveformat":-2147483648}');
        Observer.Expect('n_-2147483648', 'ok');
        CellBy(1, 't_-2147483648', '{"saveformat":"-2147483648"}');
        Observer.Expect('t_-2147483648', 'ok');
        CellBy(1, 'n_-2147483649', '{"saveformat":-2147483649}');
        Observer.Expect('n_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_-2147483649', '{"saveformat":"-2147483649"}');
        Observer.Expect('t_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'n_2147483647', '{"saveformat":2147483647}');
        Observer.Expect('n_2147483647', 'ok');
        CellBy(1, 't_2147483647', '{"saveformat":"2147483647"}');
        Observer.Expect('t_2147483647', 'ok');
        CellBy(1, 'n_2147483648', '{"saveformat":2147483648}');
        Observer.Expect('n_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_2147483648', '{"saveformat":"2147483648"}');
        Observer.Expect('t_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'r_1.0', '{"saveformat":1.0}');
        Observer.Expect('r_1.0', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'r_1e2', '{"saveformat":1e2}');
        Observer.Expect('r_1e2', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'r_t1.0', '{"saveformat":"1.0"}');
        Observer.Expect('r_t1.0', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_1,', '{"saveformat":"1,"}');
        Observer.Expect('t_1,', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_Default,1', '{"saveformat":"Default,1"}');
        Observer.Expect('t_Default,1', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_1,Default', '{"saveformat":"1,Default"}');
        Observer.Expect('t_1,Default', 'Unable to deserialize report rendering payload.');
        AddedCell(1, 'al_dec1', 'saveformat', true);
        Observer.Expect('al_dec1', 'Unable to deserialize report rendering payload.');
        AddedCell(1, 'al_int1', 'saveformat', false);
        Observer.Expect('al_int1', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Numbers_Ext_Relationship()
    begin
        CellBy(1, 'n_-1', '{"attachments":[{"relationship":-1}]}');
        Observer.Expect('n_-1', 'ok');
        CellBy(1, 't_-1', '{"attachments":[{"relationship":"-1"}]}');
        Observer.Expect('t_-1', 'ok');
        CellBy(1, 'n_-2147483648', '{"attachments":[{"relationship":-2147483648}]}');
        Observer.Expect('n_-2147483648', 'ok');
        CellBy(1, 't_-2147483648', '{"attachments":[{"relationship":"-2147483648"}]}');
        Observer.Expect('t_-2147483648', 'ok');
        CellBy(1, 'n_-2147483649', '{"attachments":[{"relationship":-2147483649}]}');
        Observer.Expect('n_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_-2147483649', '{"attachments":[{"relationship":"-2147483649"}]}');
        Observer.Expect('t_-2147483649', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'n_2147483647', '{"attachments":[{"relationship":2147483647}]}');
        Observer.Expect('n_2147483647', 'ok');
        CellBy(1, 't_2147483647', '{"attachments":[{"relationship":"2147483647"}]}');
        Observer.Expect('t_2147483647', 'ok');
        CellBy(1, 'n_2147483648', '{"attachments":[{"relationship":2147483648}]}');
        Observer.Expect('n_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_2147483648', '{"attachments":[{"relationship":"2147483648"}]}');
        Observer.Expect('t_2147483648', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'r_1.0', '{"attachments":[{"relationship":1.0}]}');
        Observer.Expect('r_1.0', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'r_1e2', '{"attachments":[{"relationship":1e2}]}');
        Observer.Expect('r_1e2', 'Unable to deserialize report rendering payload.');
        CellBy(1, 'r_t1.0', '{"attachments":[{"relationship":"1.0"}]}');
        Observer.Expect('r_t1.0', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_1,', '{"attachments":[{"relationship":"1,"}]}');
        Observer.Expect('t_1,', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_Default,1', '{"attachments":[{"relationship":"Default,1"}]}');
        Observer.Expect('t_Default,1', 'Unable to deserialize report rendering payload.');
        CellBy(1, 't_1,Default', '{"attachments":[{"relationship":"1,Default"}]}');
        Observer.Expect('t_1,Default', 'Unable to deserialize report rendering payload.');
        AddedCell(1, 'al_dec1', 'relationship', true);
        Observer.Expect('al_dec1', 'Unable to deserialize report rendering payload.');
        AddedCell(1, 'al_int1', 'relationship', false);
        Observer.Expect('al_int1', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure PrintOnlyIfDetail_Set()
    begin
        Log.Init();
        Report.Run(Report::"PRM Only If Detail", false);
        Observer.Observe('run', Log.Take());
        Observer.Expect('run', 'true;');
        Observer.Verify();
    end;

    local procedure Cell(K: Text; Json: Text)
    begin
        CellBy(1, K, Json);
    end;

    // Writer 0 is the report's own trigger, 1 the reportextension's.
    local procedure CellBy(Writer: Integer; K: Text; Json: Text)
    begin
        Log.Init();
        Log.SetPayload(Writer, Json);
        ObserveXml(K);
    end;

    local procedure AddedCell(Writer: Integer; K: Text; Member: Text; AsDecimal: Boolean)
    begin
        Log.Init();
        Log.SetAdded(Writer, Member, AsDecimal);
        ObserveXml(K);
    end;

    local procedure ObserveXml(K: Text)
    begin
        ClearLastError();
        Commit();
        if TryXml() then
            Observer.Observe(K, 'ok')
        else
            Observer.Observe(K, GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryXml()
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
    begin
        Blob.CreateOutStream(Out);
        Report.SaveAs(Report::"PRV Val", '', ReportFormat::Xml, Out);
    end;
}
