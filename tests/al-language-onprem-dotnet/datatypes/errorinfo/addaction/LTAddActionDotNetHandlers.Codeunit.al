// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-addaction-method
// Scope: in-scope, but only for a Target = OnPrem app: the parameters are DotNet types
// Area: ErrorInfo.AddAction with the name of a procedure whose one parameter is a DotNet type (al-runner issue 11351). Every other parameter
// type is in codeunit 88874 "ERR AddAct Own Handlers" of the main app.
// Fixtures used: Probe Observer (69160) and ALTFixtureCleanup (60019); self-contained codeunits 61452 to 61454, 61466 and 61467
// BC versions: 27, 28, 29
dotnet
{
    assembly("Newtonsoft.Json")
    {
        type("Newtonsoft.Json.Linq.JObject"; ErrAddActJObject) { }
    }
}

codeunit 61452 "ERR AddAct DN Handlers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ErrorInfo_AddAction_DotNetParameter_TakesTheAction()
    // CLAIM: a procedure whose one parameter is a DotNet type takes the action like one with an ErrorInfo, and an array of a DotNet type is refused.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'run', Codeunit::"ERR AddAct DN Run", 'Run');
        ObserveAddAction(Observer, 'another name', Codeunit::"ERR AddAct DN Types", 'OfDotNet');
        ObserveAddAction(Observer, 'array of dotnet', Codeunit::"ERR AddAct DN Types", 'OfArray');
        ObserveAddAction(Observer, 'dotnet before an array overload', Codeunit::"ERR AddAct DN First", 'Run');
        ObserveAddAction(Observer, 'array before a dotnet overload', Codeunit::"ERR AddAct DN Second", 'Run');
        Observer.Expect('run', 'taken: cell message/Dialog');
        Observer.Expect('another name', 'taken: cell message/Dialog');
        Observer.Expect('array of dotnet', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavDotNet] is unknown./NotSupportedType');
        Observer.Expect('dotnet before an array overload', 'taken: cell message/Dialog');
        Observer.Expect('array before a dotnet overload', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    // Adds the action inside a TryFunction and observes one value: the text and code of the refusal, or "taken: " with the text and
    // code of the Error call that raises the ErrorInfo.
    local procedure ObserveAddAction(var Observer: Codeunit "Probe Observer"; CellName: Text; CodeunitId: Integer; MethodName: Text)
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'cell message';
        ClearLastError();
        if not TryAddAction(ErrInfo, CodeunitId, MethodName) then begin
            Observer.Observe(CellName, GetLastErrorText() + '/' + GetLastErrorCode());
            exit;
        end;
        asserterror Error(ErrInfo);
        Observer.Observe(CellName, 'taken: ' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryAddAction(var ErrInfo: ErrorInfo; CodeunitId: Integer; MethodName: Text)
    begin
        ErrInfo.AddAction('Fix it', CodeunitId, MethodName);
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;
}

// local object: its procedures with DotNet parameters are under test, which no shared fixture has.
codeunit 61453 "ERR AddAct DN Run"
{
    procedure Run(V: DotNet ErrAddActJObject)
    begin
    end;
}

// local object: its procedures with DotNet parameters are under test, which no shared fixture has.
codeunit 61454 "ERR AddAct DN Types"
{
    procedure OfDotNet(V: DotNet ErrAddActJObject)
    begin
    end;

    procedure OfArray(V: array[2] of DotNet ErrAddActJObject)
    begin
    end;
}

// local object: its procedures with DotNet parameters are under test, which no shared fixture has.
codeunit 61466 "ERR AddAct DN First"
{
    procedure Run(V: DotNet ErrAddActJObject)
    begin
    end;

    procedure Run(V: array[2] of Integer)
    begin
    end;
}

// local object: its procedures with DotNet parameters are under test, which no shared fixture has.
codeunit 61467 "ERR AddAct DN Second"
{
    procedure Run(V: array[2] of Integer)
    begin
    end;

    procedure Run(V: DotNet ErrAddActJObject)
    begin
    end;
}
