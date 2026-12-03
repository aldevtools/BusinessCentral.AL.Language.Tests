// Observe-only probes (writer A). Rows: AllowScheduling, trigger order of a run, report variable reuse,
// UseRequestPage getter/setter, RunRequestPage parameters text and OK/Cancel, writes inside a request page handler,
// DataItemLink filters after the run, Skip/Break/Quit, UseTemporary data items.
codeunit 56691 "PA Report Contr RunRequestPage"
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

    local procedure Seed(Id: Integer; Grp: Integer)
    var
        R: Record "PA Rpt Row";
    begin
        R.Id := Id;
        R.Grp := Grp;
        R.Insert();
    end;

    [Test]
    [HandlerFunctions('RequestOK')]
    procedure RunRequestPage_ParametersText()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Rpt Log";
        Rpt: Report "PA Rpt Request";
        Params: Text;
        Lf: Text;
    begin
        Start(L);
        Lf[1] := 10;
        Seed(1, 0);
        Commit();
        Params := Rpt.RunRequestPage();
        O.Observe('parameters', Params.Replace(Lf, '<LF>'));
        O.Observe('log', L.Text());
        O.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="PA Rpt Request" id="69806"><Options><Field name="NameValue">typed</Field><Field name="NumValue">12.5</Field><Field name="FlagValue">true</Field><Field name="DateValue">2024-03-05</Field></Options><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..5))</DataItem></DataItems></ReportParameters>');
        O.Expect('log', 'request OnOpenPage name= ; ');
        O.Verify();
    end;

    [RequestPageHandler]
    procedure RequestOK(var RP: TestRequestPage "PA Rpt Request")
    begin
        RP.OptName.SetValue('typed');
        RP.OptNum.SetValue(12.5);
        RP.OptFlag.SetValue(true);
        RP.OptDate.SetValue(DMY2Date(5, 3, 2024));
        RP.Row.SetFilter(Id, '1..5');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('RequestCancel')]
    procedure RunRequestPage_Cancel_ParametersText()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Rpt Log";
        Rpt: Report "PA Rpt Request";
        Params: Text;
    begin
        Start(L);
        Commit();
        Params := Rpt.RunRequestPage();
        O.Observe('parameters_after_cancel', '[' + Params + ']');
        O.Expect('parameters_after_cancel', '[]');
        O.Verify();
    end;

    [RequestPageHandler]
    procedure RequestCancel(var RP: TestRequestPage "PA Rpt Request")
    begin
        RP.OptName.SetValue('typed');
        RP.Cancel().Invoke();
    end;
}
