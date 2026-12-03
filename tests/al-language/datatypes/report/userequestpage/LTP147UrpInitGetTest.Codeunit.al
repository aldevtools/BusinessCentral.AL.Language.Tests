// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/reportinstance/reportinstance-userequestpage-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT P147 Trace Log (70277); own report 70269, test codeunit 70270
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// No request page handler is declared: if the request page opens, the run raises an error (observed); if it does not open, the triggers run and no error is raised.
// A trace of the triggers reached is observed after each of Report.Run(id, true, false), RunModal on a report variable and Report.Run(id, false, false).
// BC versions: 29 (27 and 28 by CI)

report 70269 "LT P147 Urp InitGet"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Dummy; DummyTxt)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('OnInitReport');
        Log.Add('get=' + Format(CurrReport.UseRequestPage()));
    end;

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;


    var
        Log: Codeunit "LT P147 Trace Log 1";
        DummyTxt: Text[10];
}

codeunit 70270 "LT P147 Urp InitGet Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRunId(WithRequestPage: Boolean)
    begin
        Report.Run(Report::"LT P147 Urp InitGet", WithRequestPage, false);
    end;

    [TryFunction]
    local procedure TryRunVar()
    var
        Rep: Report "LT P147 Urp InitGet";
    begin
        Rep.RunModal();
    end;

    [Test]
    procedure P147_Urp_InitGet_RunWithoutRequestPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P147 Trace Log 1";
        Ok: Boolean;
    begin
        Log.Clear();
        Ok := TryRunId(false);
        Observer.Observe('ran without error', Format(Ok));
        Observer.ObserveError('Report.Run(id, false, false) error');
        Observer.Observe('trace', Log.Get());
        Observer.Expect('ran without error', 'Yes');
        Observer.Expect('Report.Run(id, false, false) error|text', '');
        Observer.Expect('Report.Run(id, false, false) error|code', '');
        Observer.Expect('trace', 'OnInitReport;get=Yes;OnPreReport;');
        Observer.Verify();
    end;

    local procedure Start(var L: Codeunit "PA Rpt Log")
    var
        R: Record "PA Rpt Row";
    begin
        R.DeleteAll();
        L.Reset();
        HLog := '';
    end;

    local procedure Seed(Id: Integer; Grp: Integer)
    var
        R: Record "PA Rpt Row";
    begin
        R.Id := Id;
        R.Grp := Grp;
        R.Insert();
    end;

    [Test]
    procedure UseRequestPage_GetterAndSetter()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Rpt Log";
        Rpt: Report "PA Rpt Globals";
        RptReq: Report "PA Rpt Request";
    begin
        Start(L);
        O.Observe('declared_false_getter', Format(Rpt.UseRequestPage()));
        Rpt.UseRequestPage(true);
        O.Observe('declared_false_after_set_true_getter', Format(Rpt.UseRequestPage()));
        O.Observe('declared_true_getter', Format(RptReq.UseRequestPage()));
        RptReq.UseRequestPage(false);
        O.Observe('declared_true_after_set_false', Format(RptReq.UseRequestPage()));
        Seed(1, 0);
        O.Observe('run_declared_false_set_true_no_handler', TryRunGlobals(Rpt));
        O.Observe('log', L.Text());
        L.Reset();
        O.Observe('run_declared_true_set_false', TryRunRequest(RptReq));
        O.Observe('log_request', L.Text());
        O.Expect('declared_false_getter', 'No');
        O.Expect('declared_false_after_set_true_getter', 'Yes');
        O.Expect('declared_true_getter', 'Yes');
        O.Expect('declared_true_after_set_false', 'No');
        O.Expect('run_declared_false_set_true_no_handler', 'ERR:An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance./DB:Ok');
        O.Expect('log', 'OnInitReport initcount=1 counter=0 ; ');
        O.Expect('run_declared_true_set_false', 'ok');
        O.Expect('log_request', 'OnPreReport name= num=0 flag=No rowfilters= ; ');
        O.Verify();
    end;

    local procedure TryRunGlobals(var Rpt: Report "PA Rpt Globals"): Text
    begin
        if TryRunGlobalsF(Rpt) then
            exit('ok');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryRunGlobalsF(var Rpt: Report "PA Rpt Globals")
    begin
        Rpt.Run();
    end;

    local procedure TryRunRequest(var Rpt: Report "PA Rpt Request"): Text
    begin
        if TryRunRequestF(Rpt) then
            exit('ok');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryRunRequestF(var Rpt: Report "PA Rpt Request")
    begin
        Rpt.Run();
    end;

    var
        HLog: Text;
}

codeunit 70280 "LT P147 Trace Log 1"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}
