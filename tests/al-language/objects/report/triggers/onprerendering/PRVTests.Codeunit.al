// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PRVFixtures.al, "Probe Observer"
// Facts: which value per payload member BC accepts, and what a report rendered from inside OnPreReport or
// OnPreRendering of another report leaves behind.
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
}
