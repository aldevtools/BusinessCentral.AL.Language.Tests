// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables, S1 and S2 extend them,
//   R, Q, V, W extend two of them, E extends the bulk tables, SUB subscribes to them, Z depends on S2 and extends nothing)
// Probe: written against a local BC 29.0 service tier (al-runner pull request 10793); 27 and 28 by the corpus CI matrix.
// Facts: the order in which the triggers of table extensions in different apps run: the walk starts only from the apps that hold an extension of the
//   table, in ascending app id, and visits the dependencies of an app first (V R Q S1 S2 W; Q depends on R and has the lower id). Z has the lowest id
//   of S2's dependents, depends on S2 alone and extends nothing: it does not move S2. This app depends on T only.
// BC versions: 27, 28, 29

codeunit 79660 "LT TX Runner"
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

codeunit 79651 "LT TX Order Tests"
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

}
