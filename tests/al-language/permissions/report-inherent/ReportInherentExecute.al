// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93795 (reports 93750-93776, tables 93789, 93790, permission sets 93791, 93792, test codeunit 93795).
// One report per group and entry point, so no cell runs on an object another cell already loaded (Execute is checked when the session loads an object).
// Probe: runner PR 10501. Fixtures: Probe Observer (69160), Permissions Mock (131006).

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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
