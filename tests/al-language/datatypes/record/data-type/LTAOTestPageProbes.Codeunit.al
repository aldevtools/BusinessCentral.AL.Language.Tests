// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160); AoFixtures.al (79500-79518); LT AO Dep Card (61051) in the internals fixture app
// Probe: corpus issue 641 (TestPage behavior the runtime decides without a pin, part 2), writer AO. Every literal is what the corpus CI tier produced.
// Writer SF (al-runtime-rs assumptions subpagelink-empty-term-selects-blank, testfilter-setfilter-empty-clears): SF_ tests, pages 89066-89067 in AoFixtures.al.
//   Facts (corpus CI 27.5, 28.5, 29.0 agree): SubPageLink F = const('') and F = filter('') show only the rows with a blank F. On a request
//   page, SetFilter(F, 'A') reaches the report (filter A, 1 row); SetFilter(F, '  ') after it leaves GetFilter at A on the request page but
//   the report runs without a filter (3 rows), like ' ' in item 15. On a TestPage list '  ' clears the filter like ' ' and ''.
// BC versions: 27, 28, 29

codeunit 79590 "LT AO TestPage Probes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ReqMode: Text;

    local procedure Clean()
    var
        Row: Record "LT AO Row";
        Hdr: Record "LT AO Hdr";
        Line: Record "LT AO Line";
        Dep: Record "LT AO Dep Row";
        Log: Codeunit "LT AO Log";
    begin
        Row.DeleteAll();
        Hdr.DeleteAll();
        Line.DeleteAll();
        Dep.DeleteAll();
        Log.Take();
    end;

    local procedure AddRow(Id: Integer; F: Code[10]; Op: Text[30])
    var
        Row: Record "LT AO Row";
    begin
        Row.Id := Id;
        Row.F := F;
        Row.Name := 'r' + Format(Id);
        Row.Op := Op;
        Row.Insert();
    end;

    // ---- item 1: page background task worker does Commit, Codeunit.Run unguarded or Modify ----

    local procedure BgRun(var Observer: Codeunit "Probe Observer"; Op: Text[30])
    var
        Row: Record "LT AO Row";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Bg Card";
    begin
        Clean();
        AddRow(1, '', Op);
        AddRow(2, '', '');
        TP.OpenView();
        Observer.Observe('log', Log.Take());
        TP.Close();
        Observer.Observe('rows', Format(Row.Count()));
        Row.Get(1);
        Observer.Observe('r1', Row.Name);
        Row.Get(2);
        Observer.Observe('r2', Row.Name);
        Observer.Observe('wtx', Format(Database.IsInWriteTransaction()));
    end;

    [Test]
    procedure Bg_RunOkUnguarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BgRun(Observer, 'runok');
        Observer.Expect('log', 'done runok ok;');
        Observer.Expect('rows', '2');
        Observer.Expect('r1', 'r1');
        Observer.Expect('r2', 'r2');
        Observer.Expect('wtx', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Bg_RunFailUnguarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BgRun(Observer, 'runfail');
        Observer.Expect('log', 'error code=Dialog text=LT AO inner failure;');
        Observer.Expect('rows', '2');
        Observer.Expect('r1', 'r1');
        Observer.Expect('r2', 'r2');
        Observer.Expect('wtx', 'Yes');
        Observer.Verify();
    end;

    // ---- item 2: SetValue on an invisible control ----

    [Test]
    procedure Invisible_DependencyAppPage()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT AO Dep Card";
    begin
        Clean();
        TP.OpenNew();
        Observer.Observe('ok', Format(TrySetHiddenDep(TP)));
        Observer.ObserveError('set');
        TP.Close();
        Observer.Expect('ok', 'No');
        Observer.Expect('set|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('set|code', 'TestFieldNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Invisible_SameAppPage()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT AO Vis Card";
    begin
        Clean();
        TP.OpenNew();
        Observer.Observe('ok', Format(TrySetHiddenSame(TP)));
        Observer.ObserveError('set');
        TP.Close();
        Observer.Expect('ok', 'No');
        Observer.Expect('set|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('set|code', 'TestFieldNotFound');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetHiddenDep(var TP: TestPage "LT AO Dep Card")
    begin
        TP.Hidden.SetValue('x');
    end;

    [TryFunction]
    local procedure TrySetHiddenSame(var TP: TestPage "LT AO Vis Card")
    begin
        TP.Hidden.SetValue('x');
    end;

    [TryFunction]
    local procedure TryCallIt(var TP: TestPage "LT AO Addin Card")
    begin
        TP.CallIt.Invoke();
    end;

    // ---- item 4: header SetValue, part line modifies the header, then a card action ----

    [TryFunction]
    local procedure TryActLog(var Card: TestPage "LT AO Hdr Card")
    begin
        Card.ActLog.Invoke();
    end;

    [TryFunction]
    local procedure TryActModify(var Card: TestPage "LT AO Hdr Card")
    begin
        Card.ActModify.Invoke();
    end;

    local procedure HeaderChanged(var Observer: Codeunit "Probe Observer"; Modify: Boolean)
    var
        Hdr: Record "LT AO Hdr";
        Log: Codeunit "LT AO Log";
        Card: TestPage "LT AO Hdr Card";
        Ok: Boolean;
    begin
        Clean();
        Hdr."No." := 'H4';
        Hdr.Name := 'a';
        Hdr.Insert();
        Card.OpenEdit();
        Card.Name.SetValue('b');
        Card.Lines.New();
        Card.Lines.Descr.SetValue('l1');
        Hdr.Get('H4');
        Observer.Observe('db1', Hdr.Name + '/' + Format(Hdr.Total));
        if Modify then
            Ok := TryActModify(Card)
        else
            Ok := TryActLog(Card);
        Observer.Observe('ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('act');
        Observer.Observe('log', Log.Take());
        Hdr.Get('H4');
        Observer.Observe('db2', Hdr.Name + '/' + Format(Hdr.Total));
    end;

    [Test]
    procedure HeaderChangedByLine_ActionLogs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HeaderChanged(Observer, false);
        Observer.Expect('db1', 'b/0');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('log', 'act name=b total=1;');
        Observer.Expect('db2', 'b/1');
        Observer.Verify();
    end;

    [Test]
    procedure HeaderChangedByLine_ActionModifies()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HeaderChanged(Observer, true);
        Observer.Expect('db1', 'b/0');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('log', 'act modified total=1;');
        Observer.Expect('db2', 'act/1');
        Observer.Verify();
    end;

    // ---- item 7: SetValue of numbers on Text[30] / Code[30] controls ----

    [Test]
    procedure NumberIntoTextField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT AO Row";
        TP: TestPage "LT AO Text Card";
    begin
        Clean();
        AddRow(1, '', '');
        TP.OpenEdit();
        TP.Txt.SetValue(14);
        Observer.Observe('i', TP.Txt.Value());
        TP.Txt.SetValue(14.0);
        Observer.Observe('d', TP.Txt.Value());
        TP.Txt.SetValue(1234);
        Observer.Observe('k', TP.Txt.Value());
        TP.Txt.SetValue(-3);
        Observer.Observe('n', TP.Txt.Value());
        TP.Close();
        Row.Get(1);
        Observer.Observe('db', Row.Txt);
        Observer.Expect('i', '14');
        Observer.Expect('d', '14');
        Observer.Expect('k', '1234');
        Observer.Expect('n', '-3');
        Observer.Expect('db', '-3');
        Observer.Verify();
    end;

    [Test]
    procedure NumberIntoCodeField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT AO Row";
        TP: TestPage "LT AO Text Card";
    begin
        Clean();
        AddRow(1, '', '');
        TP.OpenEdit();
        TP.Cd.SetValue(14);
        Observer.Observe('i', TP.Cd.Value());
        TP.Cd.SetValue(14.0);
        Observer.Observe('d', TP.Cd.Value());
        TP.Cd.SetValue(1234);
        Observer.Observe('k', TP.Cd.Value());
        TP.Cd.SetValue(-3);
        Observer.Observe('n', TP.Cd.Value());
        TP.Close();
        Row.Get(1);
        Observer.Observe('db', Row.Cd);
        Observer.Expect('i', '14');
        Observer.Expect('d', '14');
        Observer.Expect('k', '1234');
        Observer.Expect('n', '-3');
        Observer.Expect('db', '-3');
        Observer.Verify();
    end;

    [Test]
    procedure NumberIntoTextVariable()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Text Card";
    begin
        Clean();
        AddRow(1, '', '');
        TP.OpenEdit();
        TP.VTxt.SetValue(14);
        TP.VTxt.SetValue(14.0);
        TP.VTxt.SetValue(1234);
        TP.VTxt.SetValue(-3);
        Observer.Observe('log', Log.Take());
        Observer.Observe('v', TP.VTxt.Value());
        TP.Close();
        Observer.Expect('log', '[14];[14];[1234];[-3];');
        Observer.Expect('v', '-3');
        Observer.Verify();
    end;

    [Test]
    procedure NumberIntoCodeVariable()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Text Card";
    begin
        Clean();
        AddRow(1, '', '');
        TP.OpenEdit();
        TP.VCd.SetValue(14);
        TP.VCd.SetValue(14.0);
        TP.VCd.SetValue(1234);
        TP.VCd.SetValue(-3);
        Observer.Observe('log', Log.Take());
        Observer.Observe('v', TP.VCd.Value());
        TP.Close();
        Observer.Expect('log', '[14];[14];[1234];[-3];');
        Observer.Expect('v', '-3');
        Observer.Verify();
    end;

    // ---- item 13: OpenNew on a card with a part linked on the card key ----

    [Test]
    procedure PartDraftLine_LinkFieldAfterKey()
    var
        Observer: Codeunit "Probe Observer";
        Hdr: Record "LT AO Hdr";
        Line: Record "LT AO Line";
        Card: TestPage "LT AO Hdr Card";
    begin
        Clean();
        Card.OpenNew();
        Observer.Observe('d0', '[' + Card.Lines."Doc No.".Value() + ']');
        Card."No.".SetValue('H13');
        Observer.Observe('d1', '[' + Card.Lines."Doc No.".Value() + ']');
        Observer.Observe('h1', Format(Hdr.Get('H13')));
        Card.Name.SetValue('nm');
        Observer.Observe('d2', '[' + Card.Lines."Doc No.".Value() + ']');
        Observer.Observe('h2', Format(Hdr.Get('H13')));
        Observer.Observe('lines', Format(Line.Count()));
        Card.Close();
        Observer.Expect('d0', '[]');
        Observer.Expect('d1', '[]');
        Observer.Expect('h1', 'No');
        Observer.Expect('d2', '[]');
        Observer.Expect('h2', 'No');
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    // ---- item 18: an action calls a control add-in procedure on a TestPage ----

    [Test]
    procedure AddinProcedureFromAction()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT AO Log";
        TP: TestPage "LT AO Addin Card";
    begin
        Clean();
        AddRow(1, '', '');
        TP.OpenEdit();
        Observer.Observe('ok', Format(TryCallIt(TP)));
        Observer.ObserveError('call');
        Observer.Observe('log', Log.Take());
        Observer.Expect('ok', 'No');
#if BC28PLUS
        // Windows BC 28.5 (Windows check 2026-10-20) and 27.5/29.0 in a client session (Windows check 3). Before the bc-linux #133 fix the
        // Linux image gave 'A call to Say failed with this message: Object reference not set to an instance of an object.' (TestWrapped:DotNetInvoke).
        Observer.Expect('call|text', 'The control add-in on control Ctl on page LT AO Addin Card has not been instantiated.');
        Observer.Expect('call|code', 'TestWrapped:DotNetControlAddInNotCreated');
#else
        // BC 27.5 depends on the test runner: through the TestRunnerHub (Windows check 2026-10-20) the call fails earlier with
        // 'Microsoft Dynamics 365 Business Central Data Services attempted to issue a client callback to get a DotNet object Page 79511
        // LT AO Addin Card. ...' (TestWrapped:CallbackNotAllowed); a client session gives the 28.5 text.
        Observer.Ignore('call|text');
        Observer.Ignore('call|code');
#endif
        Observer.Expect('log', 'before;');
        Observer.Verify();
    end;
}
