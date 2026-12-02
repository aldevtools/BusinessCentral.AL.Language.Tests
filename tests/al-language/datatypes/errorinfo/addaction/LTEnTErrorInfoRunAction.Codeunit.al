// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-addaction-method
// Scope: in-scope
// Probe: al-runner issue 8401. The reporter measured on BC 28.4 W1 that an ErrorInfo action that names the method Run fails
// with the text and code asserted below. Every cell is measured on BC 27.5, 28.5 and 29.0 (corpus CI matrix).
//
// ErrorInfo.AddAction(Caption, CodeunitId, MethodName). BC refuses the AddAction call itself (not the later Error call) with
// 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.' / NotSupportedType when MethodName is Run in any case (Run, run,
// RUN, rUn), on every existing codeunit measured: no OnRun and no TableNo (73027), OnRun and TableNo (75840), OnRun only (75841),
// TableNo only (75844), Subtype = Test (75842), a codeunit of the dependency app AL Language XApp A (61100), and the System
// Application codeunit Math (710). The refusal is the same with a description, after a proper action, with an empty message,
// for ErrorType::Internal, for a collectible ErrorInfo in and out of a collecting scope, and inside Codeunit.Run (Run returns false).
// AddAction takes the action, and Error(ErrInfo) raises the plain message with code Dialog, for: Run on codeunit 0, on an id no
// object has (99999999 outside every app range, 75843 inside this app's range), 'Run ' with a trailing space, the names OnRun
// and NoSuchMethod, and AL methods with a Record parameter or none.
// Names of public members of the .NET classes BC generates for a codeunit behave the same way. Refused with 'The type <T> is
// unknown.' / NotSupportedType: RunAsync (T = Microsoft.Dynamics.Nav.Types.DataError), ToString
// (Microsoft.Dynamics.Nav.Runtime.NavSession), CreateHandle (Microsoft.Dynamics.Nav.Runtime.ITreeObject), CompareTo
// (Microsoft.Dynamics.Nav.Runtime.NavValue), StoreToBytes (System.IO.BinaryWriter). Taken: Equals, GetHashCode, GetType, Dispose,
// RunCodeunit, Invoke, InvokeRun, Clear, BindSubscription, TryInvoke, HasPublicMethod, SetGlobalVariable, ToText, GetBytes,
// GetSqlWritableValue, ToInt32. Only the names listed here are measured.
// Fixtures used: Probe Observer (69160); table 73026 and codeunit 73027 (EnTErrorInfoProps.al, EnTErrorInfoRaise.al); codeunit
// 61100 (AL Language XApp A); System Application codeunit Math (710); self-contained codeunits 75840, 75841, 75842, 75844.
// Id 75843 must stay unused: RunCell_MissingCodeunitInAppRange needs an id inside the app range that no object has.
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
        Observer.Expect('add action', 'ok');
        Observer.Expect('text', 'cell message');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_DependencyAppCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 61100 is in AL Language XApp A: no OnRun, no TableNo, no Subtype.
        ObserveRunCell(Observer, Codeunit::"LT BW XA Order Publisher", 'Run');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_SystemApplicationCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Codeunit Math (710) of System Application: no OnRun, no TableNo, no Subtype.
        ObserveRunCell(Observer, Codeunit::Math, 'Run');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_OnRunWithoutTableNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Run Raiser", 'Run');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_TableNoWithoutOnRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Run TableNo", 'Run');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_TestSubtypeCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Run Action", 'Run');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_UpperCase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'RUN');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_MixedCase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'rUn');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_TrailingSpace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'Run ');
        Observer.Expect('add action', 'ok');
        Observer.Expect('text', 'cell message');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_DotNetToString()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'ToString');
        Observer.Expect('add action', 'error');
        Observer.Expect('text', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown.');
        Observer.Expect('code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_DotNetEquals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'Equals');
        Observer.Expect('add action', 'ok');
        Observer.Expect('text', 'cell message');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_DotNetGetHashCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'GetHashCode');
        Observer.Expect('add action', 'ok');
        Observer.Expect('text', 'cell message');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_DotNetGetType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'GetType');
        Observer.Expect('add action', 'ok');
        Observer.Expect('text', 'cell message');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure RunCell_DotNetDispose()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRunCell(Observer, Codeunit::"LT EnT ErrorInfo Actions", 'Dispose');
        Observer.Expect('add action', 'ok');
        Observer.Expect('text', 'cell message');
        Observer.Expect('code', 'Dialog');
        Observer.Verify();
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
        Observer.Expect('runasync add action', 'error');
        Observer.Expect('runasync text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown.');
        Observer.Expect('runasync code', 'NotSupportedType');
        Observer.Expect('runcodeunit add action', 'ok');
        Observer.Expect('runcodeunit text', 'cell message');
        Observer.Expect('runcodeunit code', 'Dialog');
        Observer.Expect('invoke add action', 'ok');
        Observer.Expect('invoke text', 'cell message');
        Observer.Expect('invoke code', 'Dialog');
        Observer.Expect('invokerun add action', 'ok');
        Observer.Expect('invokerun text', 'cell message');
        Observer.Expect('invokerun code', 'Dialog');
        Observer.Expect('createhandle add action', 'error');
        Observer.Expect('createhandle text', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown.');
        Observer.Expect('createhandle code', 'NotSupportedType');
        Observer.Expect('clear add action', 'ok');
        Observer.Expect('clear text', 'cell message');
        Observer.Expect('clear code', 'Dialog');
        Observer.Expect('bindsubscription add action', 'ok');
        Observer.Expect('bindsubscription text', 'cell message');
        Observer.Expect('bindsubscription code', 'Dialog');
        Observer.Expect('tryinvoke add action', 'ok');
        Observer.Expect('tryinvoke text', 'cell message');
        Observer.Expect('tryinvoke code', 'Dialog');
        Observer.Verify();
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
        Observer.Expect('haspublicmethod add action', 'ok');
        Observer.Expect('haspublicmethod text', 'cell message');
        Observer.Expect('haspublicmethod code', 'Dialog');
        Observer.Expect('setglobalvariable add action', 'ok');
        Observer.Expect('setglobalvariable text', 'cell message');
        Observer.Expect('setglobalvariable code', 'Dialog');
        Observer.Expect('compareto add action', 'error');
        Observer.Expect('compareto text', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown.');
        Observer.Expect('compareto code', 'NotSupportedType');
        Observer.Expect('totext add action', 'ok');
        Observer.Expect('totext text', 'cell message');
        Observer.Expect('totext code', 'Dialog');
        Observer.Expect('getbytes add action', 'ok');
        Observer.Expect('getbytes text', 'cell message');
        Observer.Expect('getbytes code', 'Dialog');
        Observer.Expect('storetobytes add action', 'error');
        Observer.Expect('storetobytes text', 'The type System.IO.BinaryWriter is unknown.');
        Observer.Expect('storetobytes code', 'NotSupportedType');
        Observer.Expect('getsqlwritablevalue add action', 'ok');
        Observer.Expect('getsqlwritablevalue text', 'cell message');
        Observer.Expect('getsqlwritablevalue code', 'Dialog');
        Observer.Expect('toint32 add action', 'ok');
        Observer.Expect('toint32 text', 'cell message');
        Observer.Expect('toint32 code', 'Dialog');
        Observer.Verify();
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

    // ---------------------------------------------------------------- claim 13

    [Test]
    procedure AddAction_WithRealTarget_NoThrow_AndLeavesStateIntact()
    var
        EI: ErrorInfo;
    begin
        Initialize();
        EI := ErrorInfo.Create('an error', true);
        EI.Title('a title');

        // A REAL codeunit and a REAL global method taking one ErrorInfo -- not a made-up id.
        // The callback itself cannot fire without a client (see the header note), so the
        // claim is limited to: this binds, it does not throw, and it does not disturb the
        // object it was called on.
        EI.AddAction('Fix it', Codeunit::"ALT ErrorInfo Action Sink", 'HandleErrorAction');

        Assert.AreEqual('an error', EI.Message(), 'AddAction must leave the message intact');
        Assert.AreEqual('a title', EI.Title(), 'AddAction must leave the title intact');
        Assert.IsTrue(EI.Collectible(), 'AddAction must leave collectibility intact');
    end;

    local procedure Initialize()
    var
        Row: Record "ALT ErrorInfo Row";
    begin
        ClearLastError();
        Row.DeleteAll(false);
    end;

    var
        Assert: Codeunit Assert;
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
