// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93795 (reports 93750-93776, tables 93789, 93790, permission sets 93791, 93792, test codeunit 93795).
// One report per group and entry point, so no cell runs on an object another cell already loaded (Execute is checked when the session loads an object).
// Probe: runner PR 10501 (Reports: accept InherentPermissions and InherentEntitlements). One report per shape (no property, InherentPermissions = X,
//   InherentEntitlements = X, both), each reached through Report.Run, Report.RunModal and Report.SaveAs(Xml) by id, under SetExactPermissionSet of
//   a set that holds table data of the probe tables and nothing else (group A, no Execute on any object), and under a set with Execute on the
//   reports and all codeunits (group C, control). The cell records the error text and code, and whether OnPreReport ran (a row it commits).
//   Every test first runs one report with no assignment (Warm), so the platform codeunits, tables and event subscribers a report run loads are
//   already loaded when the exact set is assigned: Execute is checked when the session loads an object, and a fresh session would end in a denial
//   on a platform codeunit before the report is looked at.
// Facts (BC 27.5, 28.5, 29.0), group A (no Execute grant):
//   - no property and InherentEntitlements only: Run and RunModal raise "Sorry, the current permissions prevented the action. (Report <id> <name>
//     Execute: AL Language Coverage Tests)", DB:ExecuteObjDenied, OnPreReport does not run;
//   - InherentPermissions = X (alone or with InherentEntitlements = X): Run and RunModal run, OnPreReport runs;
//   - SaveAs: the denied shapes raise no error and return false without running OnPreReport; the shapes with InherentPermissions run
//     OnPreReport. SaveAs returns true on 27.5 and 28.5 and false on 29.0 for the ones that ran under the exact set (also in group C);
//   - group C (Execute granted): all four shapes run through all three entry points.
//   No assignment: all three entry points run OnPreReport (SaveAs returns true on all three versions).
// Fixtures used: Probe Observer (69160), Permissions Mock (131006); the report layout of corpus:reports/layouts-saveas/LtAmRdlcText.rdlc.
// BC versions: 27, 28, 29

codeunit 93795 "LT RI Report Execute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Row: Record "LT RI Row" temporary;
        Log: Record "LT RI Log";
        OutS: OutStream;

    [Test]
    procedure Report_NoAssignment_Baseline()
    begin
        RunPlain('u_run', 25);
        RunPlain('u_modal', 26);
        RunPlain('u_save', 27);
        Observer.Expect('u_run|text', 'LT RI no error No');
        Observer.Expect('u_run|code', 'Dialog');
        Observer.Expect('u_run|OnPreReport rows', '1');
        Observer.Expect('u_modal|text', 'LT RI no error No');
        Observer.Expect('u_modal|code', 'Dialog');
        Observer.Expect('u_modal|OnPreReport rows', '1');
        Observer.Expect('u_save|text', 'LT RI no error Yes');
        Observer.Expect('u_save|code', 'Dialog');
        Observer.Expect('u_save|OnPreReport rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Run_ExactSetWithoutExecute()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        RunExact('an_run', 'LT RI A', 1);
        RunExact('ap_run', 'LT RI A', 4);
        RunExact('ae_run', 'LT RI A', 7);
        RunExact('ab_run', 'LT RI A', 10);
        RestoreMock(WasStarted);
        Observer.Expect('an_run|text', 'Sorry, the current permissions prevented the action. (Report 93750 LT RI AN Run Execute: AL Language Coverage Tests)');
        Observer.Expect('an_run|code', 'DB:ExecuteObjDenied');
        Observer.Expect('an_run|OnPreReport rows', '0');
        Observer.Expect('ap_run|text', 'LT RI no error No');
        Observer.Expect('ap_run|code', 'Dialog');
        Observer.Expect('ap_run|OnPreReport rows', '1');
        Observer.Expect('ae_run|text', 'Sorry, the current permissions prevented the action. (Report 93756 LT RI AE Run Execute: AL Language Coverage Tests)');
        Observer.Expect('ae_run|code', 'DB:ExecuteObjDenied');
        Observer.Expect('ae_run|OnPreReport rows', '0');
        Observer.Expect('ab_run|text', 'LT RI no error No');
        Observer.Expect('ab_run|code', 'Dialog');
        Observer.Expect('ab_run|OnPreReport rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Modal_ExactSetWithoutExecute()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        RunExact('an_modal', 'LT RI A', 2);
        RunExact('ap_modal', 'LT RI A', 5);
        RunExact('ae_modal', 'LT RI A', 8);
        RunExact('ab_modal', 'LT RI A', 11);
        RestoreMock(WasStarted);
        Observer.Expect('an_modal|text', 'Sorry, the current permissions prevented the action. (Report 93751 LT RI AN Modal Execute: AL Language Coverage Tests)');
        Observer.Expect('an_modal|code', 'DB:ExecuteObjDenied');
        Observer.Expect('an_modal|OnPreReport rows', '0');
        Observer.Expect('ap_modal|text', 'LT RI no error No');
        Observer.Expect('ap_modal|code', 'Dialog');
        Observer.Expect('ap_modal|OnPreReport rows', '1');
        Observer.Expect('ae_modal|text', 'Sorry, the current permissions prevented the action. (Report 93757 LT RI AE Modal Execute: AL Language Coverage Tests)');
        Observer.Expect('ae_modal|code', 'DB:ExecuteObjDenied');
        Observer.Expect('ae_modal|OnPreReport rows', '0');
        Observer.Expect('ab_modal|text', 'LT RI no error No');
        Observer.Expect('ab_modal|code', 'Dialog');
        Observer.Expect('ab_modal|OnPreReport rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Save_ExactSetWithoutExecute()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        RunExact('an_save', 'LT RI A', 3);
        RunExact('ap_save', 'LT RI A', 6);
        RunExact('ae_save', 'LT RI A', 9);
        RunExact('ab_save', 'LT RI A', 12);
        RestoreMock(WasStarted);
        Observer.Expect('an_save|text', 'LT RI no error No');
        Observer.Expect('an_save|code', 'Dialog');
        Observer.Expect('an_save|OnPreReport rows', '0');
#if BC29PLUS
        Observer.Expect('ap_save|text', 'LT RI no error No');
#else
        Observer.Expect('ap_save|text', 'LT RI no error Yes');
#endif
        Observer.Expect('ap_save|code', 'Dialog');
        Observer.Expect('ap_save|OnPreReport rows', '1');
        Observer.Expect('ae_save|text', 'LT RI no error No');
        Observer.Expect('ae_save|code', 'Dialog');
        Observer.Expect('ae_save|OnPreReport rows', '0');
#if BC29PLUS
        Observer.Expect('ab_save|text', 'LT RI no error No');
#else
        Observer.Expect('ab_save|text', 'LT RI no error Yes');
#endif
        Observer.Expect('ab_save|code', 'Dialog');
        Observer.Expect('ab_save|OnPreReport rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Run_ExactSetWithExecute()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        RunExact('cn_run', 'LT RI C', 13);
        RunExact('cp_run', 'LT RI C', 16);
        RunExact('ce_run', 'LT RI C', 19);
        RunExact('cb_run', 'LT RI C', 22);
        RestoreMock(WasStarted);
        Observer.Expect('cn_run|text', 'LT RI no error No');
        Observer.Expect('cn_run|code', 'Dialog');
        Observer.Expect('cn_run|OnPreReport rows', '1');
        Observer.Expect('cp_run|text', 'LT RI no error No');
        Observer.Expect('cp_run|code', 'Dialog');
        Observer.Expect('cp_run|OnPreReport rows', '1');
        Observer.Expect('ce_run|text', 'LT RI no error No');
        Observer.Expect('ce_run|code', 'Dialog');
        Observer.Expect('ce_run|OnPreReport rows', '1');
        Observer.Expect('cb_run|text', 'LT RI no error No');
        Observer.Expect('cb_run|code', 'Dialog');
        Observer.Expect('cb_run|OnPreReport rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Modal_ExactSetWithExecute()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        RunExact('cn_modal', 'LT RI C', 14);
        RunExact('cp_modal', 'LT RI C', 17);
        RunExact('ce_modal', 'LT RI C', 20);
        RunExact('cb_modal', 'LT RI C', 23);
        RestoreMock(WasStarted);
        Observer.Expect('cn_modal|text', 'LT RI no error No');
        Observer.Expect('cn_modal|code', 'Dialog');
        Observer.Expect('cn_modal|OnPreReport rows', '1');
        Observer.Expect('cp_modal|text', 'LT RI no error No');
        Observer.Expect('cp_modal|code', 'Dialog');
        Observer.Expect('cp_modal|OnPreReport rows', '1');
        Observer.Expect('ce_modal|text', 'LT RI no error No');
        Observer.Expect('ce_modal|code', 'Dialog');
        Observer.Expect('ce_modal|OnPreReport rows', '1');
        Observer.Expect('cb_modal|text', 'LT RI no error No');
        Observer.Expect('cb_modal|code', 'Dialog');
        Observer.Expect('cb_modal|OnPreReport rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Save_ExactSetWithExecute()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        RunExact('cn_save', 'LT RI C', 15);
        RunExact('cp_save', 'LT RI C', 18);
        RunExact('ce_save', 'LT RI C', 21);
        RunExact('cb_save', 'LT RI C', 24);
        RestoreMock(WasStarted);
#if BC29PLUS
        Observer.Expect('cn_save|text', 'LT RI no error No');
#else
        Observer.Expect('cn_save|text', 'LT RI no error Yes');
#endif
        Observer.Expect('cn_save|code', 'Dialog');
        Observer.Expect('cn_save|OnPreReport rows', '1');
#if BC29PLUS
        Observer.Expect('cp_save|text', 'LT RI no error No');
#else
        Observer.Expect('cp_save|text', 'LT RI no error Yes');
#endif
        Observer.Expect('cp_save|code', 'Dialog');
        Observer.Expect('cp_save|OnPreReport rows', '1');
#if BC29PLUS
        Observer.Expect('ce_save|text', 'LT RI no error No');
#else
        Observer.Expect('ce_save|text', 'LT RI no error Yes');
#endif
        Observer.Expect('ce_save|code', 'Dialog');
        Observer.Expect('ce_save|OnPreReport rows', '1');
#if BC29PLUS
        Observer.Expect('cb_save|text', 'LT RI no error No');
#else
        Observer.Expect('cb_save|text', 'LT RI no error Yes');
#endif
        Observer.Expect('cb_save|code', 'Dialog');
        Observer.Expect('cb_save|OnPreReport rows', '1');
        Observer.Verify();
    end;

    // The first load of an object is what the Execute check looks at, so every test first runs one report with no assignment: the platform
    // codeunits, tables and event subscribers that a report run loads are then loaded, and the cells below reach the check of the report itself.
    local procedure Warm()
    begin
        Seed();
        Row.Data.CreateOutStream(OutS);
        asserterror Op(25);
        ClearLastError();
    end;

    local procedure Seed()
    var
        Seeded: Record "LT RI Row";
    begin
        Seeded.DeleteAll();
        Log.DeleteAll();
        Seeded.Id := 1;
        Seeded.Insert();
        Commit();
    end;

    local procedure RunPlain(Name: Text; Which: Integer)
    begin
        Seed();
        Row.Data.CreateOutStream(OutS);
        asserterror Op(Which);
        Observer.ObserveError(Name);
        Observer.Observe(Name + '|OnPreReport rows', Format(Log.Count()));
    end;

    local procedure RunExact(Name: Text; SetName: Code[20]; Which: Integer)
    var
        ErrorText: Text;
        ErrorCode: Text;
    begin
        Seed();
        Row.Data.CreateOutStream(OutS);
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet(SetName);
        asserterror Op(Which);
        ErrorText := GetLastErrorText();
        ErrorCode := GetLastErrorCode();
        Mock.ClearAssignments();
        ClearLastError();
        Observer.Observe(Name + '|text', ErrorText);
        Observer.Observe(Name + '|code', ErrorCode);
        Observer.Observe(Name + '|OnPreReport rows', Format(Log.Count()));
    end;

    local procedure Op(Which: Integer)
    var
        Result: Boolean;
    begin
        case Which of
            1:
                Report.Run(Report::"LT RI AN Run");
            2:
                Report.RunModal(Report::"LT RI AN Modal");
            3:
                Result := Report.SaveAs(Report::"LT RI AN Save", '', ReportFormat::Xml, OutS);
            4:
                Report.Run(Report::"LT RI AP Run");
            5:
                Report.RunModal(Report::"LT RI AP Modal");
            6:
                Result := Report.SaveAs(Report::"LT RI AP Save", '', ReportFormat::Xml, OutS);
            7:
                Report.Run(Report::"LT RI AE Run");
            8:
                Report.RunModal(Report::"LT RI AE Modal");
            9:
                Result := Report.SaveAs(Report::"LT RI AE Save", '', ReportFormat::Xml, OutS);
            10:
                Report.Run(Report::"LT RI AB Run");
            11:
                Report.RunModal(Report::"LT RI AB Modal");
            12:
                Result := Report.SaveAs(Report::"LT RI AB Save", '', ReportFormat::Xml, OutS);
            13:
                Report.Run(Report::"LT RI CN Run");
            14:
                Report.RunModal(Report::"LT RI CN Modal");
            15:
                Result := Report.SaveAs(Report::"LT RI CN Save", '', ReportFormat::Xml, OutS);
            16:
                Report.Run(Report::"LT RI CP Run");
            17:
                Report.RunModal(Report::"LT RI CP Modal");
            18:
                Result := Report.SaveAs(Report::"LT RI CP Save", '', ReportFormat::Xml, OutS);
            19:
                Report.Run(Report::"LT RI CE Run");
            20:
                Report.RunModal(Report::"LT RI CE Modal");
            21:
                Result := Report.SaveAs(Report::"LT RI CE Save", '', ReportFormat::Xml, OutS);
            22:
                Report.Run(Report::"LT RI CB Run");
            23:
                Report.RunModal(Report::"LT RI CB Modal");
            24:
                Result := Report.SaveAs(Report::"LT RI CB Save", '', ReportFormat::Xml, OutS);
            25:
                Report.Run(Report::"LT RI U Run");
            26:
                Report.RunModal(Report::"LT RI U Modal");
            27:
                Result := Report.SaveAs(Report::"LT RI U Save", '', ReportFormat::Xml, OutS);
        end;
        Commit();
        Error('LT RI no error %1', Result);
    end;

    local procedure StartMock() WasStarted: Boolean
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
    end;

    local procedure RestoreMock(WasStarted: Boolean)
    begin
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
    end;
}
