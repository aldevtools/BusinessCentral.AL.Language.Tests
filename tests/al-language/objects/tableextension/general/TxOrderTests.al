// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables, S1 and S2 extend them,
//   R, Q, V, W extend two of them, E extends the bulk tables, SUB subscribes to them, Z depends on S2 and extends nothing)
// Probe: measured on a local BC 27.5, 28.5 and 29.0 service tier (al-runner pull request 10793).
// Facts: the order in which the triggers of table extensions in different apps run: the walk starts only from the apps that hold an extension of the
//   table, in ascending app id, and visits the dependencies of an app first (V R Q S1 S2 W; Q depends on R and has the lower id). Z has the lowest id
//   of S2's dependents, depends on S2 alone and extends nothing: it does not move S2. This app depends on T only.
// BC versions: 27, 28, 29

codeunit 65108 "LT TX Runner"
{
    trigger OnRun()
    var
        L: Record "LT TX Log";
        S: Record "LT TX Set";
    begin
        L."No." := 90; L.Name := 'b'; L.Insert(false);
        L.Qty := 1; L.Modify(true);
        S."No." := 90; S.Name := 'b'; S.Insert(false);
        S.Qty := 1; S.Modify(true);
    end;
}

codeunit 65106 "LT TX Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ExtensionTriggers_Log_AllTriggersAscendingAppId()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX Log";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('insert', 'S1.BI S2.BI S1.I S2.I S1.AI S2.AI');
        Observer.Expect('modify', 'S1.BM S2.BM S1.M S2.M S1.AM S2.AM');
        Observer.Expect('rename', 'S1.BR S2.BR S1.R S2.R S1.AR S2.AR');
        Observer.Expect('delete', 'S1.BD S2.BD S1.D S2.D S1.AD S2.AD');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionTriggers_SameField_LaterAppWritesLast()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX Set";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'b'; Row.Insert(false);
        Row.Qty := 5; Row.Modify(true);
        Observer.Observe('record', Row.Name + '/' + Format(Row.Qty));
        Row.Get(1);
        Observer.Observe('stored', Row.Name + '/' + Format(Row.Qty));
        Observer.Expect('record', 'b>S1>S2/2');
        Observer.Expect('stored', 'b>S1>S2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionTriggers_Error_FirstAppStopsTheRest()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX Err";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'b'; Row.Insert(false);
        Log.Take();
        Row.Qty := 5;
        asserterror Row.Modify(true);
        Observer.Observe('log', Log.Take());
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('log', 'S1');
        Observer.Expect('error', 'S1 stop');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionTriggers_FiveApps_DependenciesFirst()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX Ord";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'b'; Row.Insert(false);
        Log.Take();
        Row.Qty := 5; Row.Modify(true);
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'V.BM R.BM Q.BM S1.BM S2.BM W.BM');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_FiveApps_DependenciesFirst()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX Val";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Insert(false);
        Log.Take();
        Row.Validate(Name, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'V.BV R.BV Q.BV S1.BV S2.BV W.BV V.AV R.AV Q.AV S1.AV S2.AV W.AV');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionTriggers_MicrosoftTable_ReasonCode()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "Reason Code";
    begin
        Row.Init(); Row.Code := 'LTTX1'; Row.Description := 'd'; Row.Insert(false);
        Log.Take();
        Row.Description := 'e';
        Row.Modify(true);
        Observer.Observe('log', Log.Take());
        Row.Delete(false);
        Observer.Expect('log', 'S1.BM S2.BM S1.M S2.M');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionTriggers_CodeunitRun_SameOrder()
    var
        Log: Codeunit "LT TX Log";
        Observer: Codeunit "Probe Observer";
        L: Record "LT TX Log";
        S: Record "LT TX Set";
    begin
        L.DeleteAll(); S.DeleteAll();
        Log.Take();
        Codeunit.Run(Codeunit::"LT TX Runner");
        Observer.Observe('log', Log.Take());
        S.Get(90);
        Observer.Observe('set', S.Name + '/' + Format(S.Qty));
        Observer.Expect('log', 'S1.BM S2.BM S1.M S2.M S1.AM S2.AM');
        Observer.Expect('set', 'b>S1>S2/2');
        Observer.Verify();
    end;

}
