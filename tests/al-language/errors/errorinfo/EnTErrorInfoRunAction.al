// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-addaction-method
// Scope: in-scope
// Probe: al-runner issue 8401. The reporter measured on BC 28.4 W1 that Error(ErrorInfo) whose action names the method Run
// fails with the text and code asserted below; the other cells are what the corpus CI matrix measures.
//
// Error(ErrorInfo) with AddAction: the method name Run (any case, with a description, after another action, on codeunit 0
// or a missing codeunit, collectible in and out of a collecting scope, Internal), the names OnRun and NoSuchMethod, methods
// of other signatures. BC refuses the AddAction call itself for a Run method, so no Error, TestField or FieldError call with such an ErrorInfo is reachable.
// Fixtures used: Probe Observer (69160); table 73026 and codeunit 73027 (EnTErrorInfoProps.al, EnTErrorInfoRaise.al);
// self-contained codeunits 75840, 75841, 75842
// BC versions: 27.5+

codeunit 75842 "LT EnT ErrorInfo Run Action"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Error(ErrorInfo) whose action names the method Run: the area matrix of al-runner issue 8401. Each cell raises one
    // ErrorInfo and observes the text and the code of the error that comes out (or that no error came out).

    [Test]
    procedure RunAction_NoTableNo_AssertError()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'plain with run action';
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_TableNo_AssertError()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'plain with table run action';
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Run Target", 'Run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_CodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('run', Format(Codeunit.Run(Codeunit::"LT EnT ErrorInfo Run Raiser")));
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('run', 'No');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunAction_LowerCase()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'lower case run';
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_WithDescription()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'run with description';
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run', 'A description');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_AfterProperAction()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'proper then run';
        ErrInfo.AddAction('Do it', Codeunit::"LT EnT ErrorInfo Actions", 'DoAction');
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_CodeunitZero()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'run on codeunit zero';
        ErrInfo.AddAction('Fix it', 0, 'Run');
        ExpectRaise(ErrInfo, 'run on codeunit zero', 'Dialog');
    end;

    [Test]
    procedure RunAction_CodeunitMissing()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'run on missing codeunit';
        ErrInfo.AddAction('Fix it', 99999999, 'Run');
        ExpectRaise(ErrInfo, 'run on missing codeunit', 'Dialog');
    end;

    [Test]
    procedure RunAction_EmptyMessage()
    var
        ErrInfo: ErrorInfo;
    begin
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_Internal()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'internal with run action';
        ErrInfo.ErrorType := ErrorType::Internal;
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_Collectible_InCollectScope()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearCollectedErrors();
        asserterror CollectRunAction(Observer);
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('collected', Format(GetCollectedErrors().Count()));
        ClearCollectedErrors();
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Expect('collected', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RunAction_Collectible_OutsideScope()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo := ErrorInfo.Create('collectible run outside scope', true);
        asserterror ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        ExpectLastError('The type Microsoft.Dynamics.Nav.Types.DataError is unknown.', 'NotSupportedType');
    end;

    [Test]
    procedure RunAction_OnRunName()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'onrun as action';
        ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'OnRun');
        ExpectRaise(ErrInfo, 'onrun as action', 'Dialog');
    end;

    [Test]
    procedure RunAction_NoSuchMethod()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'plain with bad action';
        ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'NoSuchMethod');
        ExpectRaise(ErrInfo, 'plain with bad action', 'Dialog');
    end;

    [Test]
    procedure RunAction_RecordParameterMethod()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'record parameter action';
        ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Run Target", 'TakesRecord');
        ExpectRaise(ErrInfo, 'record parameter action', 'Dialog');
    end;

    [Test]
    procedure RunAction_NoParameterMethod()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'no parameter action';
        ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Run Target", 'NoParams');
        ExpectRaise(ErrInfo, 'no parameter action', 'Dialog');
    end;

    // Cells added in review round 1. Each one calls AddAction inside a TryFunction, so the cell observes either outcome:
    // AddAction refused (text and code of that error), or AddAction took the action and Error(ErrInfo) raised (text and code).

    [Test]
    procedure RunCell_MissingCodeunitInAppRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 75843 lies inside this app's idRanges and no object has it (keep it unused).
        ObserveRunCell(Observer, 75843, 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_DependencyAppCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 61100 is in AL Language XApp A: no OnRun, no TableNo, no Subtype.
        ObserveRunCell(Observer, Codeunit::"LT BW XA Order Publisher", 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_SystemApplicationCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Codeunit Math (710) of System Application: no OnRun, no TableNo, no Subtype.
        ObserveRunCell(Observer, Codeunit::Math, 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_OnRunWithoutTableNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Run Raiser", 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_TableNoWithoutOnRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Run TableNo", 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_TestSubtypeCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Run Action", 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_UpperCase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'RUN');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_MixedCase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'rUn');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_TrailingSpace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'Run ');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_DotNetToString()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'ToString');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_DotNetEquals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'Equals');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_DotNetGetHashCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'GetHashCode');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_DotNetGetType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'GetType');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_DotNetDispose()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'Dispose');
        Observer.Finish();
    end;

    // Public members of the classes BC generates for a codeunit (NavCodeunit, NavComplexValue, NavValue), used as the method name.
    [Test]
    procedure RunCell_PlatformMemberNames_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveNamedCell(Observer, 'runasync', Codeunit::"LT EnT ErrorInfo Actions", 'RunAsync');
        ObserveNamedCell(Observer, 'runcodeunit', Codeunit::"LT EnT ErrorInfo Actions", 'RunCodeunit');
        ObserveNamedCell(Observer, 'invoke', Codeunit::"LT EnT ErrorInfo Actions", 'Invoke');
        ObserveNamedCell(Observer, 'invokerun', Codeunit::"LT EnT ErrorInfo Actions", 'InvokeRun');
        ObserveNamedCell(Observer, 'createhandle', Codeunit::"LT EnT ErrorInfo Actions", 'CreateHandle');
        ObserveNamedCell(Observer, 'clear', Codeunit::"LT EnT ErrorInfo Actions", 'Clear');
        ObserveNamedCell(Observer, 'bindsubscription', Codeunit::"LT EnT ErrorInfo Actions", 'BindSubscription');
        ObserveNamedCell(Observer, 'tryinvoke', Codeunit::"LT EnT ErrorInfo Actions", 'TryInvoke');
        Observer.Finish();
    end;

    [Test]
    procedure RunCell_PlatformMemberNames_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveNamedCell(Observer, 'haspublicmethod', Codeunit::"LT EnT ErrorInfo Actions", 'HasPublicMethod');
        ObserveNamedCell(Observer, 'setglobalvariable', Codeunit::"LT EnT ErrorInfo Actions", 'SetGlobalVariable');
        ObserveNamedCell(Observer, 'compareto', Codeunit::"LT EnT ErrorInfo Actions", 'CompareTo');
        ObserveNamedCell(Observer, 'totext', Codeunit::"LT EnT ErrorInfo Actions", 'ToText');
        ObserveNamedCell(Observer, 'getbytes', Codeunit::"LT EnT ErrorInfo Actions", 'GetBytes');
        ObserveNamedCell(Observer, 'storetobytes', Codeunit::"LT EnT ErrorInfo Actions", 'StoreToBytes');
        ObserveNamedCell(Observer, 'getsqlwritablevalue', Codeunit::"LT EnT ErrorInfo Actions", 'GetSqlWritableValue');
        ObserveNamedCell(Observer, 'toint32', Codeunit::"LT EnT ErrorInfo Actions", 'ToInt32');
        Observer.Finish();
    end;

    local procedure ObserveNamedCell(var Observer: Codeunit "Probe Observer"; Prefix: Text; CodeunitId: Integer; MethodName: Text)
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'cell message';
        ClearLastError();
        if not TryAddAction(ErrInfo, CodeunitId, MethodName) then begin
            Observer.Observe(Prefix + ' add action', 'error');
            Observer.Observe(Prefix + ' text', GetLastErrorText());
            Observer.Observe(Prefix + ' code', GetLastErrorCode());
            exit;
        end;
        Observer.Observe(Prefix + ' add action', 'ok');
        asserterror Error(ErrInfo);
        Observer.Observe(Prefix + ' text', GetLastErrorText());
        Observer.Observe(Prefix + ' code', GetLastErrorCode());
    end;

    local procedure ObserveRunCell(var Observer: Codeunit "Probe Observer"; CodeunitId: Integer; MethodName: Text)
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'cell message';
        ClearLastError();
        if not TryAddAction(ErrInfo, CodeunitId, MethodName) then begin
            Observer.Observe('add action', 'error');
            Observer.Observe('text', GetLastErrorText());
            Observer.Observe('code', GetLastErrorCode());
            exit;
        end;
        Observer.Observe('add action', 'ok');
        asserterror Error(ErrInfo);
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryAddAction(var ErrInfo: ErrorInfo; CodeunitId: Integer; MethodName: Text)
    begin
        ErrInfo.AddAction('Fix it', CodeunitId, MethodName);
    end;

    local procedure ExpectLastError(ExpectedText: Text; ExpectedCode: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('text', ExpectedText);
        Observer.Expect('code', ExpectedCode);
        Observer.Verify();
    end;

    local procedure ExpectRaise(ErrInfo: ErrorInfo; ExpectedText: Text; ExpectedCode: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Error(ErrInfo);
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('text', ExpectedText);
        Observer.Expect('code', ExpectedCode);
        Observer.Verify();
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectRunAction(var Observer: Codeunit "Probe Observer")
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo := ErrorInfo.Create('collectible with run action', true);
        ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        Error(ErrInfo);
        Observer.Observe('after raise', 'went on');
    end;
}

// local object: the Run cells need a codeunit with both an OnRun trigger and a TableNo, which no shared fixture has.
codeunit 75840 "LT EnT ErrorInfo Run Target"
{
    TableNo = "LT EnT Info Rec";

    trigger OnRun()
    begin
    end;

    procedure TakesRecord(var Rec: Record "LT EnT Info Rec")
    begin
    end;

    procedure NoParams()
    begin
    end;
}

// local object: the reporter's shape: Codeunit.Run of a codeunit whose OnRun adds a Run action and raises; also the
// codeunit with an OnRun trigger and no TableNo for RunCell_OnRunWithoutTableNo.
codeunit 75841 "LT EnT ErrorInfo Run Raiser"
{
    trigger OnRun()
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'plain with run action';
        ErrInfo.AddAction('Fix it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        Error(ErrInfo);
    end;
}

// local object: the Run cells need a codeunit with a TableNo and no OnRun trigger, which no shared fixture has.
codeunit 75844 "LT EnT ErrorInfo Run TableNo"
{
    TableNo = "LT EnT Info Rec";

    procedure NoParams()
    begin
    end;
}
