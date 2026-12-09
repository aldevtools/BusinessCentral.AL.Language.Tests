// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93795 (reports 93750-93782, tables 93789, 93790, permission sets 93791-93794, test codeunit 93795).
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
    procedure Report_NoCodeunitExecute_ExactSet()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('an_run', 'LT RI A', 1);
        RunExact('an_modal', 'LT RI A', 2);
        RunExact('an_save', 'LT RI A', 3);
        RunExact('ap_run', 'LT RI A', 4);
        RunExact('ap_modal', 'LT RI A', 5);
        RunExact('ap_save', 'LT RI A', 6);
        RunExact('ae_run', 'LT RI A', 7);
        RunExact('ae_modal', 'LT RI A', 8);
        RunExact('ae_save', 'LT RI A', 9);
        RunExact('ab_run', 'LT RI A', 10);
        RunExact('ab_modal', 'LT RI A', 11);
        RunExact('ab_save', 'LT RI A', 12);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_ExecuteOnAllCodeunits_ExactSet()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('bn_run', 'LT RI B', 13);
        RunExact('bn_modal', 'LT RI B', 14);
        RunExact('bn_save', 'LT RI B', 15);
        RunExact('bp_run', 'LT RI B', 16);
        RunExact('bp_modal', 'LT RI B', 17);
        RunExact('bp_save', 'LT RI B', 18);
        RunExact('be_run', 'LT RI B', 19);
        RunExact('be_modal', 'LT RI B', 20);
        RunExact('be_save', 'LT RI B', 21);
        RunExact('bb_run', 'LT RI B', 22);
        RunExact('bb_modal', 'LT RI B', 23);
        RunExact('bb_save', 'LT RI B', 24);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_ExecuteOnReportsNoCodeunits_ExactSet()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('x_run', 'LT RI X', 25);
        RunExact('x_modal', 'LT RI X', 26);
        RunExact('x_save', 'LT RI X', 27);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_ExecuteOnReportsAndCodeunits_ExactSet()
    var
        WasStarted: Boolean;
    begin
        WasStarted := StartMock();
        RunExact('c_run', 'LT RI C', 28);
        RunExact('c_modal', 'LT RI C', 29);
        RunExact('c_save', 'LT RI C', 30);
        RestoreMock(WasStarted);
        Observer.Finish();
    end;

    [Test]
    procedure Report_NoPermissionAssignment()
    begin
        RunPlain('u_run', 31);
        RunPlain('u_modal', 32);
        RunPlain('u_save', 33);
        Observer.Finish();
    end;

    local procedure RunPlain(Name: Text; Which: Integer)
    begin
        Row.Data.CreateOutStream(OutS);
        Log.DeleteAll();
        Commit();
        asserterror Op(Which);
        Observer.ObserveError(Name);
        Observer.Observe(Name + '|OnPreReport rows', Format(Log.Count()));
    end;

    local procedure RunExact(Name: Text; SetName: Code[20]; Which: Integer)
    var
        ErrorText: Text;
        ErrorCode: Text;
    begin
        Row.Data.CreateOutStream(OutS);
        Log.DeleteAll();
        Commit();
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
                Report.Run(Report::"LT RI BN Run");
            14:
                Report.RunModal(Report::"LT RI BN Modal");
            15:
                Result := Report.SaveAs(Report::"LT RI BN Save", '', ReportFormat::Xml, OutS);
            16:
                Report.Run(Report::"LT RI BP Run");
            17:
                Report.RunModal(Report::"LT RI BP Modal");
            18:
                Result := Report.SaveAs(Report::"LT RI BP Save", '', ReportFormat::Xml, OutS);
            19:
                Report.Run(Report::"LT RI BE Run");
            20:
                Report.RunModal(Report::"LT RI BE Modal");
            21:
                Result := Report.SaveAs(Report::"LT RI BE Save", '', ReportFormat::Xml, OutS);
            22:
                Report.Run(Report::"LT RI BB Run");
            23:
                Report.RunModal(Report::"LT RI BB Modal");
            24:
                Result := Report.SaveAs(Report::"LT RI BB Save", '', ReportFormat::Xml, OutS);
            25:
                Report.Run(Report::"LT RI X Run");
            26:
                Report.RunModal(Report::"LT RI X Modal");
            27:
                Result := Report.SaveAs(Report::"LT RI X Save", '', ReportFormat::Xml, OutS);
            28:
                Report.Run(Report::"LT RI C Run");
            29:
                Report.RunModal(Report::"LT RI C Modal");
            30:
                Result := Report.SaveAs(Report::"LT RI C Save", '', ReportFormat::Xml, OutS);
            31:
                Report.Run(Report::"LT RI U Run");
            32:
                Report.RunModal(Report::"LT RI U Modal");
            33:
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
