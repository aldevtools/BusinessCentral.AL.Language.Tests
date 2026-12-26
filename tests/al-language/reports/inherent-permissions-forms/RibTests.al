// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of RibObjects.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - with TestPermissions = Disabled, a report with InherentPermissions = X, InherentEntitlements = X or both gives the same
//     result as its twin without them for SaveAs with a runtime id and the Blob stream of a temporary record (from a local procedure
//     with the result used or dropped, and from another codeunit) and for Run and RunModal with a runtime id.
// BC versions: 27 - 29

codeunit 61927 "LT RIB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Outcome(ReportId: Integer; Form: Text) Result: Text
    var
        Row: Record "LT RIB Row";
        Other: Record "LT RIB Other";
        Saved: Text;
        i: Integer;
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        for i := 1 to 2 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Other.Id := 1;
        Other.Insert();
        Commit();
        ClearLastError();
        if (Form = 'RUN') or (Form = 'MODAL') then begin
            asserterror RunAndStop(ReportId, Form = 'MODAL');
            Saved := 'error=' + GetLastErrorText().Replace(Format(ReportId, 0, 9), '<id>');
            ClearLastError();
        end;
        case Form of
            'LOCAL':
                SaveLocal(ReportId, Saved);
            'DROP':
                SaveDrop(ReportId, Saved);
            'OTHER':
                SaveOther(ReportId, Saved);
        end;
        Other.Get(1);
        Result := Saved + ' pre=' + Format(Other.Pre) + ' hits=' + Format(Other.Hits) + ' lasterror=' + GetLastErrorText();
    end;

    local procedure SaveLocal(ReportId: Integer; var Saved: Text)
    var
        Holder: Record "LT RIB Row" temporary;
        OutS: OutStream;
    begin
        Holder.Data.CreateOutStream(OutS);
        if not Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS) then
            Error('SaveAs answered false');
        Saved := 'bytes=' + Format(Holder.Data.HasValue());
    end;

    local procedure SaveDrop(ReportId: Integer; var Saved: Text)
    var
        Holder: Record "LT RIB Row" temporary;
        OutS: OutStream;
    begin
        Holder.Data.CreateOutStream(OutS);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        Saved := 'bytes=' + Format(Holder.Data.HasValue());
    end;

    local procedure SaveOther(ReportId: Integer; var Saved: Text)
    var
        Caller: Codeunit "LT RIB Caller";
    begin
        Caller.Save(ReportId, Saved);
    end;

    local procedure RunAndStop(ReportId: Integer; Modal: Boolean)
    begin
        if Modal then
            Report.RunModal(ReportId, false)
        else
            Report.Run(ReportId, false);
        Error('no error');
    end;

    [Test]
    procedure RIB_SaveAs_LocalProc_IfNotError_TempRecordStream()
    begin
        Observer.Observe('N', Outcome(Report::"LT RIB N", 'LOCAL'));
        Observer.Observe('X', Outcome(Report::"LT RIB X", 'LOCAL'));
        Observer.Observe('E', Outcome(Report::"LT RIB E", 'LOCAL'));
        Observer.Observe('B', Outcome(Report::"LT RIB B", 'LOCAL'));
        Observer.Expect('N', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('X', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('E', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('B', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Verify();
    end;

    [Test]
    procedure RIB_SaveAs_LocalProc_Dropped_TempRecordStream()
    begin
        Observer.Observe('N', Outcome(Report::"LT RIB N", 'DROP'));
        Observer.Observe('X', Outcome(Report::"LT RIB X", 'DROP'));
        Observer.Observe('E', Outcome(Report::"LT RIB E", 'DROP'));
        Observer.Observe('B', Outcome(Report::"LT RIB B", 'DROP'));
        Observer.Expect('N', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('X', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('E', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('B', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Verify();
    end;

    [Test]
    procedure RIB_SaveAs_OtherCodeunit_TempRecordStream()
    begin
        Observer.Observe('N', Outcome(Report::"LT RIB N", 'OTHER'));
        Observer.Observe('X', Outcome(Report::"LT RIB X", 'OTHER'));
        Observer.Observe('E', Outcome(Report::"LT RIB E", 'OTHER'));
        Observer.Observe('B', Outcome(Report::"LT RIB B", 'OTHER'));
        Observer.Expect('N', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('X', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('E', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Expect('B', 'bytes=Yes pre=1 hits=2 lasterror=');
        Observer.Verify();
    end;

    [Test]
    procedure RIB_Run_LocalProc_RuntimeId()
    begin
        Observer.Observe('N', Outcome(Report::"LT RIB N", 'RUN'));
        Observer.Observe('X', Outcome(Report::"LT RIB X", 'RUN'));
        Observer.Observe('E', Outcome(Report::"LT RIB E", 'RUN'));
        Observer.Observe('B', Outcome(Report::"LT RIB B", 'RUN'));
        Observer.Expect('N', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Expect('X', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Expect('E', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Expect('B', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Verify();
    end;

    [Test]
    procedure RIB_RunModal_LocalProc_RuntimeId()
    begin
        Observer.Observe('N', Outcome(Report::"LT RIB N", 'MODAL'));
        Observer.Observe('X', Outcome(Report::"LT RIB X", 'MODAL'));
        Observer.Observe('E', Outcome(Report::"LT RIB E", 'MODAL'));
        Observer.Observe('B', Outcome(Report::"LT RIB B", 'MODAL'));
        Observer.Expect('N', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Expect('X', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Expect('E', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Expect('B', 'error=Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. pre=0 hits=0 lasterror=');
        Observer.Verify();
    end;
}
