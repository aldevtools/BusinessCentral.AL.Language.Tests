// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PRIFixtures.al, "Probe Observer"
// Facts: Report.SaveAsExcel, SaveAsHtml and SaveAsWord with a payload BC cannot read.
// Every expected value was observed on a local BC 28.5 service tier with a standalone app.
codeunit 61242 "PRI File Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PRI Log";

    [Test]
    procedure FileRdlc_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61240, 1, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61240, 1, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61240, 1, false, 0, '');
        FileCell('none used', 61240, 1, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileRdlc_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61240, 2, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61240, 2, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61240, 2, false, 0, '');
        FileCell('none used', 61240, 2, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileRdlc_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61240, 3, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61240, 3, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61240, 3, false, 0, '');
        FileCell('none used', 61240, 3, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileRdlcExt_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61245, 1, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61245, 1, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61245, 1, false, 1, '');
        FileCell('none used', 61245, 1, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileRdlcExt_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61245, 2, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61245, 2, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61245, 2, false, 1, '');
        FileCell('none used', 61245, 2, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileRdlcExt_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61245, 3, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61245, 3, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61245, 3, false, 1, '');
        FileCell('none used', 61245, 3, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileWord_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61241, 1, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61241, 1, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61241, 1, false, 0, '');
        FileCell('none used', 61241, 1, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileWord_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61241, 2, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61241, 2, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61241, 2, false, 0, '');
        FileCell('none used', 61241, 2, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileWord_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61241, 3, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61241, 3, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61241, 3, false, 0, '');
        FileCell('none used', 61241, 3, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileWordExt_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61246, 1, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61246, 1, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61246, 1, false, 1, '');
        FileCell('none used', 61246, 1, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileWordExt_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61246, 2, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61246, 2, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61246, 2, false, 1, '');
        FileCell('none used', 61246, 2, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileWordExt_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61246, 3, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61246, 3, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61246, 3, false, 1, '');
        FileCell('none used', 61246, 3, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileExcel_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61243, 1, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61243, 1, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61243, 1, false, 0, '');
        FileCell('none used', 61243, 1, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileExcel_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61243, 2, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61243, 2, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61243, 2, false, 0, '');
        FileCell('none used', 61243, 2, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileExcel_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61243, 3, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61243, 3, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61243, 3, false, 0, '');
        FileCell('none used', 61243, 3, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileExcelExt_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61247, 1, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61247, 1, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61247, 1, false, 1, '');
        FileCell('none used', 61247, 1, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false file=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done file=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true file=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FileExcelExt_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61247, 2, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61247, 2, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61247, 2, false, 1, '');
        FileCell('none used', 61247, 2, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileExcelExt_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61247, 3, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61247, 3, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61247, 3, false, 1, '');
        FileCell('none used', 61247, 3, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false file=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileNone_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61244, 1, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61244, 1, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61244, 1, false, 0, '');
        FileCell('none used', 61244, 1, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileNone_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61244, 2, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61244, 2, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61244, 2, false, 0, '');
        FileCell('none used', 61244, 2, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileNone_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61244, 3, false, 0, '{"Foo":"x"}');
        FileCell('bad used', 61244, 3, true, 0, '{"Foo":"x"}');
        FileCell('none stmt', 61244, 3, false, 0, '');
        FileCell('none used', 61244, 3, true, 0, '');
        Observer.Expect('bad stmt', 'raised file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false file=false text=Report 61244 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileNoneExt_Excel()
    begin
        ClearLastError();
        FileCell('bad stmt', 61248, 1, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61248, 1, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61248, 1, false, 1, '');
        FileCell('none used', 61248, 1, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileNoneExt_Html()
    begin
        ClearLastError();
        FileCell('bad stmt', 61248, 2, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61248, 2, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61248, 2, false, 1, '');
        FileCell('none used', 61248, 2, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FileNoneExt_Word()
    begin
        ClearLastError();
        FileCell('bad stmt', 61248, 3, false, 1, '{"Foo":"x"}');
        FileCell('bad used', 61248, 3, true, 1, '{"Foo":"x"}');
        FileCell('none stmt', 61248, 3, false, 1, '');
        FileCell('none used', 61248, 3, true, 1, '');
        Observer.Expect('bad stmt', 'raised file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false file=false text=Report 61248 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    local procedure FileCell(Name: Text; ReportId: Integer; Method: Integer; Used: Boolean; Writer: Integer; Json: Text)
    var
        Answer: Text;
        Path: Text;
        Returned: Boolean;
    begin
        Log.Init();
        Log.SetPayload(Writer, Json);
        Path := TemporaryPath() + 'rp' + Format(CreateGuid(), 0, 4) + '.out';
        ClearLastError();
        Commit();
        if Used then begin
            if TryFileUsed(ReportId, Method, Path, Returned) then
                Answer := 'returned ' + Format(Returned, 0, 9)
            else
                Answer := 'raised';
        end else
            if TryFile(ReportId, Method, Path) then
                Answer := 'done'
            else
                Answer := 'raised';
        Answer += ' file=' + Format(File.Exists(Path), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode();
        ClearLastError();
        Observer.Observe(Name, Answer + ' log=' + Log.Take());
    end;

    [TryFunction]
    local procedure TryFile(ReportId: Integer; Method: Integer; Path: Text)
    begin
        case Method of
            1:
                Report.SaveAsExcel(ReportId, Path);
            2:
                Report.SaveAsHtml(ReportId, Path);
            3:
                Report.SaveAsWord(ReportId, Path);
        end;
    end;

    [TryFunction]
    local procedure TryFileUsed(ReportId: Integer; Method: Integer; Path: Text; var Returned: Boolean)
    begin
        case Method of
            1:
                Returned := Report.SaveAsExcel(ReportId, Path);
            2:
                Returned := Report.SaveAsHtml(ReportId, Path);
            3:
                Returned := Report.SaveAsWord(ReportId, Path);
        end;
    end;
}
