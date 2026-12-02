// Observe-only probes (writer A). Rows: AllowScheduling, trigger order of a run, report variable reuse,
// UseRequestPage getter/setter, RunRequestPage parameters text and OK/Cancel, writes inside a request page handler,
// DataItemLink filters after the run, Skip/Break/Quit, UseTemporary data items.
codeunit 56693 "PA Report C Requestpagehandler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HLog: Text;

    local procedure Start(var L: Codeunit "PA Rpt Log")
    var
        R: Record "PA Rpt Row";
    begin
        R.DeleteAll();
        L.Reset();
        HLog := '';
    end;

    [Test]
    [HandlerFunctions('RequestWriteInside')]
    procedure RequestPage_TableWriteInsideHandler()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Rpt Log";
        Rpt: Report "PA Rpt Request";
        Params: Text;
        R: Record "PA Rpt Row";
    begin
        Start(L);
        Commit();
        Params := Rpt.RunRequestPage();
        O.Observe('handler_log', HLog);
        O.Observe('row_count_after', Format(R.Count()));
        O.Expect('handler_log', 'insert error=A transaction must be started before changes can be made to the database. code=DB:BWTMissing');
        O.Expect('row_count_after', '0');
        O.Verify();
    end;

    [RequestPageHandler]
    procedure RequestWriteInside(var RP: TestRequestPage "PA Rpt Request")
    var
        R: Record "PA Rpt Row";
    begin
        R.Id := 500;
        asserterror R.Insert();
        HLog := 'insert error=' + GetLastErrorText() + ' code=' + GetLastErrorCode();
        RP.OK().Invoke();
    end;
}
