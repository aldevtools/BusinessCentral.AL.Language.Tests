codeunit 67281 "LT P Upgrade Full"
{
    Subtype = Upgrade;

    trigger OnRun()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnRun');
    end;

    trigger OnCheckPreconditionsPerCompany()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('CheckPerCompany');
    end;

    trigger OnCheckPreconditionsPerDatabase()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('CheckPerDatabase');
    end;

    trigger OnUpgradePerCompany()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('UpgradePerCompany');
    end;

    trigger OnUpgradePerDatabase()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('UpgradePerDatabase');
    end;

    trigger OnValidateUpgradePerCompany()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('ValidatePerCompany');
    end;

    trigger OnValidateUpgradePerDatabase()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('ValidatePerDatabase');
    end;
}

codeunit 67282 "LT P Upgrade Empty"
{
    Subtype = Upgrade;
}

codeunit 67283 "LT P Upgrade Triggers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRun(CodeunitId: Integer)
    begin
        Codeunit.Run(CodeunitId);
    end;

    local procedure RunAndObserve(var Observer: Codeunit "Probe Observer"; CodeunitId: Integer)
    var
        Log: Codeunit "SH Trace";
        Ok: Boolean;
    begin
        Log.Reset();
        ClearLastError();
        Ok := TryRun(CodeunitId);
        Observer.Observe('run_ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run_error');
        Observer.Observe('log', Log.Joined());
    end;

    [Test]
    procedure PUpgrade_RunWithTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAndObserve(Observer, Codeunit::"LT P Upgrade Full");
        Observer.Expect('run_ok', 'No');
        Observer.Expect('run_error|text', 'Upgrade codeunit ''67281'' cannot be invoked outside the schema synchronization process.');
        Observer.Expect('run_error|code', 'UpgradeCodeunitOnRunCall');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PUpgrade_RunWithoutTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAndObserve(Observer, Codeunit::"LT P Upgrade Empty");
        Observer.Expect('run_ok', 'No');
        Observer.Expect('run_error|text', 'Upgrade codeunit ''67282'' cannot be invoked outside the schema synchronization process.');
        Observer.Expect('run_error|code', 'UpgradeCodeunitOnRunCall');
        Observer.Expect('log', '');
        Observer.Verify();
    end;
}
