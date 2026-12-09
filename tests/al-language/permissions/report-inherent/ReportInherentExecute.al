// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Probe: runner PR 10501. Fixtures: Probe Observer (69160), Permissions Mock (131006).
// Object ids 93750-93767 (reports 93750-93764, table 93765, permission sets 93766, 93767).
// One report per shape and entry point, so no cell runs on an object another cell already loaded (Execute is checked when the session loads an object).

codeunit 93768 "LT RI Report Execute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Row: Record "LT RI Row" temporary;
        OutS: OutStream;

    [Test]
    procedure Report_Run_ExactSetWithoutExecute()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('n_run', 'LT RI No Exec', 1);
        RunExact('p_run', 'LT RI No Exec', 2);
        RunExact('e_run', 'LT RI No Exec', 3);
        RunExact('b_run', 'LT RI No Exec', 4);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_Modal_ExactSetWithoutExecute()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('n_modal', 'LT RI No Exec', 5);
        RunExact('p_modal', 'LT RI No Exec', 6);
        RunExact('e_modal', 'LT RI No Exec', 7);
        RunExact('b_modal', 'LT RI No Exec', 8);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_Save_ExactSetWithoutExecute()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('n_save', 'LT RI No Exec', 9);
        RunExact('p_save', 'LT RI No Exec', 10);
        RunExact('e_save', 'LT RI No Exec', 11);
        RunExact('b_save', 'LT RI No Exec', 12);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_Control_ExactSetWithExecute()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('control_run', 'LT RI Exec', 13);
        RunExact('control_modal', 'LT RI Exec', 14);
        RunExact('control_save', 'LT RI Exec', 15);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    local procedure RunExact(Name: Text; SetName: Code[20]; Which: Integer)
    var
        ErrorText: Text;
        ErrorCode: Text;
    begin
        Row.Id := Which;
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
    end;

    local procedure Op(Which: Integer)
    var
        Result: Boolean;
    begin
        case Which of
            1:
                Report.Run(Report::"LT RI N Run");
            2:
                Report.Run(Report::"LT RI P Run");
            3:
                Report.Run(Report::"LT RI E Run");
            4:
                Report.Run(Report::"LT RI B Run");
            5:
                Report.RunModal(Report::"LT RI N Modal");
            6:
                Report.RunModal(Report::"LT RI P Modal");
            7:
                Report.RunModal(Report::"LT RI E Modal");
            8:
                Report.RunModal(Report::"LT RI B Modal");
            9:
                Result := Report.SaveAs(Report::"LT RI N Save", '', ReportFormat::Xml, OutS);
            10:
                Result := Report.SaveAs(Report::"LT RI P Save", '', ReportFormat::Xml, OutS);
            11:
                Result := Report.SaveAs(Report::"LT RI E Save", '', ReportFormat::Xml, OutS);
            12:
                Result := Report.SaveAs(Report::"LT RI B Save", '', ReportFormat::Xml, OutS);
            13:
                Report.Run(Report::"LT RI C Run");
            14:
                Report.RunModal(Report::"LT RI C Modal");
            15:
                Result := Report.SaveAs(Report::"LT RI C Save", '', ReportFormat::Xml, OutS);
        end;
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
