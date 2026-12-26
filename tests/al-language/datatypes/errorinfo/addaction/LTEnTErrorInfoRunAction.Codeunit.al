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
// A codeunit that declares the name itself (al-runner issue 11351; tests ErrorInfo_AddAction_*). In the measured cells these procedures
// (events and subscribers too) count: not local, exactly one parameter, and a matching name. Letter case does not count. A space or a
// double quote in the declared name counts as an underscore; the method name is taken as written. The declared name then has to be the
// method name, or go on after it with an underscore. Not found in the cells: a declared name that begins with a digit ("1Loo"), and
// "Ioo-Bar" asked for as Ioo-Bar. The procedures are tried in ordinal order of the name, overloads in source order. An ErrorInfo or
// Variant parameter takes the action; an array or one of the platform option types of ErrorInfo_AddAction_OptionTypeParameter_* is
// refused with the name of that type; the other parameter types of codeunits "ERR AddAct Run Others" and "ERR AddAct Run More Others"
// are passed over. With none left, the names above are refused as before.
// Not part of this measurement: Run without parameters and events or subscribers named Run. The compiler rejects them (AL0440, AL0155).
// Fixtures used: Probe Observer (69160); table 73026 and codeunit 73027 (EnTErrorInfoProps.al, EnTErrorInfoRaise.al); codeunit
// 61100 (AL Language XApp A); System Application codeunit Math (710); self-contained codeunits 75840, 75841, 75842, 75844,
// 88750 to 88777; codeunits 84838, 67281, 69599 and 77173 for their Subtype; ALTFixtureCleanup (60019).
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

    // Cells of al-runner issue 11351: the codeunit declares a procedure with the name AddAction gets.

    [Test]
    procedure ErrorInfo_AddAction_SecondActionNamesOwnRun_TakesBothActions()
    // CLAIM: AddAction takes the method Run of a codeunit that declares Run(ErrorInfo), after an earlier action and before one.
    var
        Observer: Codeunit "Probe Observer";
        ErrInfo: ErrorInfo;
    begin
        Initialize();

        ErrInfo.Message := 'two actions';
        ErrInfo.AddAction('Fix it', Codeunit::"ERR AddAct Run ErrorInfo", 'FixIt');
        ErrInfo.AddAction('Run it', Codeunit::"ERR AddAct Run ErrorInfo", 'Run');
        Observer.Observe('second', 'taken');
        asserterror ErrInfo.AddAction('Run it', Codeunit::"LT EnT ErrorInfo Actions", 'Run');
        Observer.Observe('third', GetLastErrorText() + '/' + GetLastErrorCode());
        asserterror Error(ErrInfo);
        Observer.Observe('raise', GetLastErrorText() + '/' + GetLastErrorCode());
        Observer.Expect('second', 'taken');
        Observer.Expect('third', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('raise', 'two actions/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunWithErrorInfo_TakesTheAction()
    // CLAIM: a codeunit that declares a public or internal Run with one ErrorInfo or Variant parameter takes the action.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'errorinfo', Codeunit::"ERR AddAct Run ErrorInfo", 'Run', '');
        ObserveAddAction(Observer, 'var errorinfo', Codeunit::"ERR AddAct Run Lower Var", 'Run', '');
        ObserveAddAction(Observer, 'variant', Codeunit::"ERR AddAct Run Variant", 'Run', '');
        ObserveAddAction(Observer, 'internal', Codeunit::"ERR AddAct Run Internal", 'Run', '');
        ObserveAddAction(Observer, 'scope onprem', Codeunit::"ERR AddAct Run OnPrem", 'Run', '');
        Observer.Expect('errorinfo', 'taken: cell message/Dialog');
        Observer.Expect('var errorinfo', 'taken: cell message/Dialog');
        Observer.Expect('variant', 'taken: cell message/Dialog');
        Observer.Expect('internal', 'taken: cell message/Dialog');
        Observer.Expect('scope onprem', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunSpellings_TakeTheAction()
    // CLAIM: the letter case of the name and a description make no difference.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'upper decl run', Codeunit::"ERR AddAct Run ErrorInfo", 'run', '');
        ObserveAddAction(Observer, 'upper decl RUN', Codeunit::"ERR AddAct Run ErrorInfo", 'RUN', '');
        ObserveAddAction(Observer, 'upper decl rUn', Codeunit::"ERR AddAct Run ErrorInfo", 'rUn', '');
        ObserveAddAction(Observer, 'upper decl Run description', Codeunit::"ERR AddAct Run ErrorInfo", 'Run', 'Why');
        ObserveAddAction(Observer, 'lower decl run', Codeunit::"ERR AddAct Run Lower Var", 'run', '');
        ObserveAddAction(Observer, 'lower decl RUN', Codeunit::"ERR AddAct Run Lower Var", 'RUN', '');
        ObserveAddAction(Observer, 'lower decl rUn', Codeunit::"ERR AddAct Run Lower Var", 'rUn', '');
        ObserveAddAction(Observer, 'lower decl Run description', Codeunit::"ERR AddAct Run Lower Var", 'Run', 'Why');
        Observer.Expect('upper decl run', 'taken: cell message/Dialog');
        Observer.Expect('upper decl RUN', 'taken: cell message/Dialog');
        Observer.Expect('upper decl rUn', 'taken: cell message/Dialog');
        Observer.Expect('upper decl Run description', 'taken: cell message/Dialog');
        Observer.Expect('lower decl run', 'taken: cell message/Dialog');
        Observer.Expect('lower decl RUN', 'taken: cell message/Dialog');
        Observer.Expect('lower decl rUn', 'taken: cell message/Dialog');
        Observer.Expect('lower decl Run description', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunNoErrorHandler_Refuses()
    // CLAIM: a local Run, one with two parameters and one with another parameter type do not count: BC refuses as without them.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'local', Codeunit::"ERR AddAct Run Local", 'Run', '');
        ObserveAddAction(Observer, 'two parameters', Codeunit::"ERR AddAct Run Two", 'Run', '');
        ObserveAddAction(Observer, 'other types', Codeunit::"ERR AddAct Run Others", 'Run', '');
        ObserveAddAction(Observer, 'more other types', Codeunit::"ERR AddAct Run More Others", 'Run', '');
        ObserveAddAction(Observer, 'local errorinfo and text', Codeunit::"ERR AddAct Run Local Info", 'Run', '');
        Observer.Expect('local', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('two parameters', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('other types', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('more other types', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('local errorinfo and text', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunOverloads_FirstCandidateDecides()
    // CLAIM: of the overloads with one parameter, an ErrorInfo takes the action, an array or an ObjectType before it refuses with the name of that type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'errorinfo last', Codeunit::"ERR AddAct Run Text First", 'Run', '');
        ObserveAddAction(Observer, 'errorinfo first', Codeunit::"ERR AddAct Run Info First", 'Run', '');
        ObserveAddAction(Observer, 'local array first', Codeunit::"ERR AddAct Run Local Array", 'Run', '');
        ObserveAddAction(Observer, 'array first', Codeunit::"ERR AddAct Run Array First", 'Run', '');
        ObserveAddAction(Observer, 'objecttype first', Codeunit::"ERR AddAct Run Option First", 'Run', '');
        Observer.Expect('errorinfo last', 'taken: cell message/Dialog');
        Observer.Expect('errorinfo first', 'taken: cell message/Dialog');
        Observer.Expect('local array first', 'taken: cell message/Dialog');
        Observer.Expect('array first', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('objecttype first', 'The type Microsoft.Dynamics.Nav.Types.NavObjectType is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnRunInOtherCodeunitShapes_TakesTheAction()
    // CLAIM: OnRun, TableNo and Subtype = TestRunner make no difference to a codeunit with its own Run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'tableno and onrun', Codeunit::"ERR AddAct Run Table", 'Run', '');
        ObserveAddAction(Observer, 'subtype testrunner', Codeunit::"ERR AddAct Run Runner", 'Run', '');
        Observer.Expect('tableno and onrun', 'taken: cell message/Dialog');
        Observer.Expect('subtype testrunner', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_RunOnOtherSubtypes_Refuses()
    // CLAIM: Run without a procedure of that name is refused for every Subtype and with SingleInstance, EventSubscriberInstance and Access.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"LT CM Install", 'Run', '');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"LT P Upgrade Full", 'Run', '');
        ObserveAddAction(Observer, 'testrunner', Codeunit::"LT U Runner Function", 'Run', '');
        ObserveAddAction(Observer, 'normal', Codeunit::"CLQ Normal Owner", 'Run', '');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Bare Props", 'Run', '');
        Observer.Expect('install', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('upgrade', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('testrunner', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('normal', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('properties', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ToStringOnEveryCodeunitShape_Refuses()
    // CLAIM: the platform member ToString is refused for every codeunit shape.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"LT CM Install", 'ToString', '');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"LT P Upgrade Full", 'ToString', '');
        ObserveAddAction(Observer, 'testrunner', Codeunit::"LT U Runner Function", 'ToString', '');
        ObserveAddAction(Observer, 'normal', Codeunit::"CLQ Normal Owner", 'ToString', '');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Bare Props", 'ToString', '');
        ObserveAddAction(Observer, 'onrun and tableno', Codeunit::"LT EnT ErrorInfo Run Target", 'ToString', '');
        ObserveAddAction(Observer, 'onrun', Codeunit::"LT EnT ErrorInfo Run Raiser", 'ToString', '');
        ObserveAddAction(Observer, 'tableno', Codeunit::"LT EnT ErrorInfo Run TableNo", 'ToString', '');
        ObserveAddAction(Observer, 'test', Codeunit::"LT EnT ErrorInfo Run Action", 'ToString', '');
        Observer.Expect('install', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('upgrade', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('testrunner', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('normal', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('properties', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('onrun and tableno', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('onrun', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('tableno', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('test', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_RunAsyncOnEveryCodeunitShape_Refuses()
    // CLAIM: the platform member RunAsync is refused for every codeunit shape.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"LT CM Install", 'RunAsync', '');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"LT P Upgrade Full", 'RunAsync', '');
        ObserveAddAction(Observer, 'testrunner', Codeunit::"LT U Runner Function", 'RunAsync', '');
        ObserveAddAction(Observer, 'normal', Codeunit::"CLQ Normal Owner", 'RunAsync', '');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Bare Props", 'RunAsync', '');
        ObserveAddAction(Observer, 'onrun and tableno', Codeunit::"LT EnT ErrorInfo Run Target", 'RunAsync', '');
        ObserveAddAction(Observer, 'onrun', Codeunit::"LT EnT ErrorInfo Run Raiser", 'RunAsync', '');
        ObserveAddAction(Observer, 'tableno', Codeunit::"LT EnT ErrorInfo Run TableNo", 'RunAsync', '');
        ObserveAddAction(Observer, 'test', Codeunit::"LT EnT ErrorInfo Run Action", 'RunAsync', '');
        Observer.Expect('install', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('upgrade', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('testrunner', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('normal', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('properties', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('onrun and tableno', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('onrun', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('tableno', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('test', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_CreateHandleOnEveryCodeunitShape_Refuses()
    // CLAIM: the platform member CreateHandle is refused for every codeunit shape.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"LT CM Install", 'CreateHandle', '');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"LT P Upgrade Full", 'CreateHandle', '');
        ObserveAddAction(Observer, 'testrunner', Codeunit::"LT U Runner Function", 'CreateHandle', '');
        ObserveAddAction(Observer, 'normal', Codeunit::"CLQ Normal Owner", 'CreateHandle', '');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Bare Props", 'CreateHandle', '');
        ObserveAddAction(Observer, 'onrun and tableno', Codeunit::"LT EnT ErrorInfo Run Target", 'CreateHandle', '');
        ObserveAddAction(Observer, 'onrun', Codeunit::"LT EnT ErrorInfo Run Raiser", 'CreateHandle', '');
        ObserveAddAction(Observer, 'tableno', Codeunit::"LT EnT ErrorInfo Run TableNo", 'CreateHandle', '');
        ObserveAddAction(Observer, 'test', Codeunit::"LT EnT ErrorInfo Run Action", 'CreateHandle', '');
        Observer.Expect('install', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('upgrade', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('testrunner', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('normal', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('properties', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('onrun and tableno', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('onrun', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('tableno', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('test', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_CompareToOnEveryCodeunitShape_Refuses()
    // CLAIM: the platform member CompareTo is refused for every codeunit shape.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"LT CM Install", 'CompareTo', '');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"LT P Upgrade Full", 'CompareTo', '');
        ObserveAddAction(Observer, 'testrunner', Codeunit::"LT U Runner Function", 'CompareTo', '');
        ObserveAddAction(Observer, 'normal', Codeunit::"CLQ Normal Owner", 'CompareTo', '');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Bare Props", 'CompareTo', '');
        ObserveAddAction(Observer, 'onrun and tableno', Codeunit::"LT EnT ErrorInfo Run Target", 'CompareTo', '');
        ObserveAddAction(Observer, 'onrun', Codeunit::"LT EnT ErrorInfo Run Raiser", 'CompareTo', '');
        ObserveAddAction(Observer, 'tableno', Codeunit::"LT EnT ErrorInfo Run TableNo", 'CompareTo', '');
        ObserveAddAction(Observer, 'test', Codeunit::"LT EnT ErrorInfo Run Action", 'CompareTo', '');
        Observer.Expect('install', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('upgrade', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('testrunner', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('normal', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('properties', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('onrun and tableno', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('onrun', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('tableno', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('test', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_StoreToBytesOnEveryCodeunitShape_Refuses()
    // CLAIM: the platform member StoreToBytes is refused for every codeunit shape.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'install', Codeunit::"LT CM Install", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'upgrade', Codeunit::"LT P Upgrade Full", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'testrunner', Codeunit::"LT U Runner Function", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'normal', Codeunit::"CLQ Normal Owner", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'properties', Codeunit::"ERR AddAct Bare Props", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'onrun and tableno', Codeunit::"LT EnT ErrorInfo Run Target", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'onrun', Codeunit::"LT EnT ErrorInfo Run Raiser", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'tableno', Codeunit::"LT EnT ErrorInfo Run TableNo", 'StoreToBytes', '');
        ObserveAddAction(Observer, 'test', Codeunit::"LT EnT ErrorInfo Run Action", 'StoreToBytes', '');
        Observer.Expect('install', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('upgrade', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('testrunner', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('normal', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('properties', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('onrun and tableno', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('onrun', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('tableno', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('test', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_MemberNameSpellings_Refuse()
    // CLAIM: the platform member names are refused in any letter case and with a description.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'TOSTRING', Codeunit::"LT EnT ErrorInfo Actions", 'TOSTRING', '');
        ObserveAddAction(Observer, 'RUNASYNC', Codeunit::"LT EnT ErrorInfo Actions", 'RUNASYNC', '');
        ObserveAddAction(Observer, 'CREATEHANDLE', Codeunit::"LT EnT ErrorInfo Actions", 'CREATEHANDLE', '');
        ObserveAddAction(Observer, 'COMPARETO', Codeunit::"LT EnT ErrorInfo Actions", 'COMPARETO', '');
        ObserveAddAction(Observer, 'STORETOBYTES', Codeunit::"LT EnT ErrorInfo Actions", 'STORETOBYTES', '');
        ObserveAddAction(Observer, 'ToString description', Codeunit::"LT EnT ErrorInfo Actions", 'ToString', 'Why');
        ObserveAddAction(Observer, 'RunAsync description', Codeunit::"LT EnT ErrorInfo Actions", 'RunAsync', 'Why');
        ObserveAddAction(Observer, 'CreateHandle description', Codeunit::"LT EnT ErrorInfo Actions", 'CreateHandle', 'Why');
        ObserveAddAction(Observer, 'CompareTo description', Codeunit::"LT EnT ErrorInfo Actions", 'CompareTo', 'Why');
        ObserveAddAction(Observer, 'StoreToBytes description', Codeunit::"LT EnT ErrorInfo Actions", 'StoreToBytes', 'Why');
        Observer.Expect('TOSTRING', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('RUNASYNC', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('CREATEHANDLE', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('COMPARETO', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('STORETOBYTES', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Expect('ToString description', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('RunAsync description', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('CreateHandle description', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('CompareTo description', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('StoreToBytes description', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_MemberNamesOnDependencyCodeunit_Refuse()
    // CLAIM: the platform member names are refused for a codeunit of another app too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'ToString', Codeunit::Math, 'ToString', '');
        ObserveAddAction(Observer, 'RunAsync', Codeunit::Math, 'RunAsync', '');
        ObserveAddAction(Observer, 'CreateHandle', Codeunit::Math, 'CreateHandle', '');
        ObserveAddAction(Observer, 'CompareTo', Codeunit::Math, 'CompareTo', '');
        ObserveAddAction(Observer, 'StoreToBytes', Codeunit::Math, 'StoreToBytes', '');
        Observer.Expect('ToString', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('RunAsync', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('CreateHandle', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('CompareTo', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('StoreToBytes', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnMemberNameWithErrorInfo_TakesTheAction()
    // CLAIM: an own procedure with the name of a platform member and one ErrorInfo or Variant parameter takes the action.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'ToString', Codeunit::"ERR AddAct Members Info", 'ToString', '');
        ObserveAddAction(Observer, 'RunAsync', Codeunit::"ERR AddAct Members Info", 'RunAsync', '');
        ObserveAddAction(Observer, 'CreateHandle', Codeunit::"ERR AddAct Members Info", 'CreateHandle', '');
        ObserveAddAction(Observer, 'CompareTo', Codeunit::"ERR AddAct Members Info", 'CompareTo', '');
        ObserveAddAction(Observer, 'StoreToBytes', Codeunit::"ERR AddAct Members Info", 'StoreToBytes', '');
        Observer.Expect('ToString', 'taken: cell message/Dialog');
        Observer.Expect('RunAsync', 'taken: cell message/Dialog');
        Observer.Expect('CreateHandle', 'taken: cell message/Dialog');
        Observer.Expect('CompareTo', 'taken: cell message/Dialog');
        Observer.Expect('StoreToBytes', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OwnMemberNameNoErrorHandler_Refuses()
    // CLAIM: an own procedure with the name of a platform member that takes no ErrorInfo changes nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'ToString', Codeunit::"ERR AddAct Members Other", 'ToString', '');
        ObserveAddAction(Observer, 'RunAsync', Codeunit::"ERR AddAct Members Other", 'RunAsync', '');
        ObserveAddAction(Observer, 'CreateHandle', Codeunit::"ERR AddAct Members Other", 'CreateHandle', '');
        ObserveAddAction(Observer, 'CompareTo', Codeunit::"ERR AddAct Members Other", 'CompareTo', '');
        ObserveAddAction(Observer, 'StoreToBytes', Codeunit::"ERR AddAct Members Other", 'StoreToBytes', '');
        Observer.Expect('ToString', 'The type Microsoft.Dynamics.Nav.Runtime.NavSession is unknown./NotSupportedType');
        Observer.Expect('RunAsync', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Expect('CreateHandle', 'The type Microsoft.Dynamics.Nav.Runtime.ITreeObject is unknown./NotSupportedType');
        Observer.Expect('CompareTo', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('StoreToBytes', 'The type System.IO.BinaryWriter is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_LongerOwnName_CountsAfterSpaceOrUnderscore()
    // CLAIM: a procedure whose name continues with a space or an underscore after the method name counts too; one that continues otherwise does not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'Run it', Codeunit::"ERR AddAct Run Space", 'Run', '');
        ObserveAddAction(Observer, 'Run_It', Codeunit::"ERR AddAct Run Underscore", 'Run', '');
        ObserveAddAction(Observer, 'Run and Run it', Codeunit::"ERR AddAct Run Space Later", 'Run', '');
        ObserveAddAction(Observer, 'RunIt Run2 Runs DoRun Run-it Run.it Run/it Run%', Codeunit::"ERR AddAct Run Glued", 'Run', '');
        Observer.Expect('Run it', 'taken: cell message/Dialog');
        Observer.Expect('Run_It', 'taken: cell message/Dialog');
        Observer.Expect('Run and Run it', 'taken: cell message/Dialog');
        Observer.Expect('RunIt Run2 Runs DoRun Run-it Run.it Run/it Run%', 'The type Microsoft.Dynamics.Nav.Types.DataError is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_MethodNameAgainstLongerNames_Matches()
    // CLAIM: the space and the quote of a name count as an underscore, the method name is taken as written, letter case does not count, a name that begins with a digit is not found, and neither is Ioo-Bar by its own name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'Foo Bar by Foo', Codeunit::"ERR AddAct Names", 'Foo', '');
        ObserveAddAction(Observer, 'Foo Bar by Foo_Bar', Codeunit::"ERR AddAct Names", 'Foo_Bar', '');
        ObserveAddAction(Observer, 'Foo Bar by foo_bar', Codeunit::"ERR AddAct Names", 'foo_bar', '');
        ObserveAddAction(Observer, 'Foo Bar by Foo Bar', Codeunit::"ERR AddAct Names", 'Foo Bar', '');
        ObserveAddAction(Observer, 'Foo Bar by Foo Ba', Codeunit::"ERR AddAct Names", 'Foo Ba', '');
        ObserveAddAction(Observer, 'Foo Bar by Fo', Codeunit::"ERR AddAct Names", 'Fo', '');
        ObserveAddAction(Observer, 'Goo_Bar by Goo', Codeunit::"ERR AddAct Names", 'Goo', '');
        ObserveAddAction(Observer, 'Goo_Bar by GOO', Codeunit::"ERR AddAct Names", 'GOO', '');
        ObserveAddAction(Observer, 'Goo_Bar by Goo_Bar', Codeunit::"ERR AddAct Names", 'Goo_Bar', '');
        ObserveAddAction(Observer, 'Goo_Bar by Goo Bar', Codeunit::"ERR AddAct Names", 'Goo Bar', '');
        ObserveAddAction(Observer, 'Hoo quote Bar by Hoo', Codeunit::"ERR AddAct Names", 'Hoo', '');
        ObserveAddAction(Observer, 'Ioo-Bar by Ioo', Codeunit::"ERR AddAct Names", 'Ioo', '');
        ObserveAddAction(Observer, 'Ioo-Bar by Ioo-Bar', Codeunit::"ERR AddAct Names", 'Ioo-Bar', '');
        ObserveAddAction(Observer, 'JooBar by Joo', Codeunit::"ERR AddAct Names", 'Joo', '');
        ObserveAddAction(Observer, 'JooBar by JooBar', Codeunit::"ERR AddAct Names", 'JooBar', '');
        ObserveAddAction(Observer, '_Koo by _Koo', Codeunit::"ERR AddAct Names", '_Koo', '');
        ObserveAddAction(Observer, '1Loo by 1Loo', Codeunit::"ERR AddAct Names", '1Loo', '');
        ObserveAddAction(Observer, 'OnRun_Bar by OnRun', Codeunit::"ERR AddAct Names", 'OnRun', '');
        ObserveAddAction(Observer, 'ToString_Bar by ToString', Codeunit::"ERR AddAct Names", 'ToString', '');
        ObserveAddAction(Observer, 'Oel umlaut by lower case', Codeunit::"ERR AddAct Names", 'öl', '');
        ObserveAddAction(Observer, 'Loo2_Bar by loo2', Codeunit::"ERR AddAct Names", 'loo2', '');
        Observer.Expect('Foo Bar by Foo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Foo Bar by Foo_Bar', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Foo Bar by foo_bar', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Foo Bar by Foo Bar', 'taken: cell message/Dialog');
        Observer.Expect('Foo Bar by Foo Ba', 'taken: cell message/Dialog');
        Observer.Expect('Foo Bar by Fo', 'taken: cell message/Dialog');
        Observer.Expect('Goo_Bar by Goo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Goo_Bar by GOO', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Goo_Bar by Goo_Bar', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Goo_Bar by Goo Bar', 'taken: cell message/Dialog');
        Observer.Expect('Hoo quote Bar by Hoo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Ioo-Bar by Ioo', 'taken: cell message/Dialog');
        Observer.Expect('Ioo-Bar by Ioo-Bar', 'taken: cell message/Dialog');
        Observer.Expect('JooBar by Joo', 'taken: cell message/Dialog');
        Observer.Expect('JooBar by JooBar', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('_Koo by _Koo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('1Loo by 1Loo', 'taken: cell message/Dialog');
        Observer.Expect('OnRun_Bar by OnRun', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('ToString_Bar by ToString', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Oel umlaut by lower case', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Loo2_Bar by loo2', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_SeveralNames_OrdinalOrderDecides()
    // CLAIM: names are tried in ordinal order of the declared name, not in source order.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'Aa_b array, Aa_a errorinfo', Codeunit::"ERR AddAct Order", 'Aa', '');
        ObserveAddAction(Observer, 'Ba_b errorinfo, Ba_a array', Codeunit::"ERR AddAct Order", 'Ba', '');
        ObserveAddAction(Observer, 'Ca_B array, Ca_a errorinfo', Codeunit::"ERR AddAct Order", 'Ca', '');
        ObserveAddAction(Observer, 'Da z array, Da_y errorinfo', Codeunit::"ERR AddAct Order", 'Da', '');
        ObserveAddAction(Observer, 'ea errorinfo, Ea_x array', Codeunit::"ERR AddAct Order", 'Ea', '');
        ObserveAddAction(Observer, 'Fa_x array, Fa errorinfo', Codeunit::"ERR AddAct Order", 'Fa', '');
        ObserveAddAction(Observer, 'Ga text, Ga_x array', Codeunit::"ERR AddAct Order", 'Ga', '');
        Observer.Expect('Aa_b array, Aa_a errorinfo', 'taken: cell message/Dialog');
        Observer.Expect('Ba_b errorinfo, Ba_a array', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Ca_B array, Ca_a errorinfo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Da z array, Da_y errorinfo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('ea errorinfo, Ea_x array', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('Fa_x array, Fa errorinfo', 'taken: cell message/Dialog');
        Observer.Expect('Ga text, Ga_x array', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_EventNamedLikeMember_CountsUnlessLocal()
    // CLAIM: an event publisher or subscriber counts like any procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'ToString integration publisher', Codeunit::"ERR AddAct Events", 'ToString', '');
        ObserveAddAction(Observer, 'RunAsync business publisher', Codeunit::"ERR AddAct Events", 'RunAsync', '');
        ObserveAddAction(Observer, 'CreateHandle internal publisher', Codeunit::"ERR AddAct Events", 'CreateHandle', '');
        ObserveAddAction(Observer, 'CompareTo local publisher', Codeunit::"ERR AddAct Events", 'CompareTo', '');
        ObserveAddAction(Observer, 'StoreToBytes subscriber', Codeunit::"ERR AddAct Events", 'StoreToBytes', '');
        Observer.Expect('ToString integration publisher', 'taken: cell message/Dialog');
        Observer.Expect('RunAsync business publisher', 'taken: cell message/Dialog');
        Observer.Expect('CreateHandle internal publisher', 'taken: cell message/Dialog');
        Observer.Expect('CompareTo local publisher', 'The type Microsoft.Dynamics.Nav.Runtime.NavValue is unknown./NotSupportedType');
        Observer.Expect('StoreToBytes subscriber', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OptionTypeParameter_RefusesWithTheTypeName_1()
    // CLAIM: a procedure whose one parameter has one of these platform option types is refused with the name of that type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'AuditCategory', Codeunit::"ERR AddAct Param Types", 'OfAuditCategory', '');
        ObserveAddAction(Observer, 'ClientType', Codeunit::"ERR AddAct Param Types", 'OfClientType', '');
        ObserveAddAction(Observer, 'DefaultLayout', Codeunit::"ERR AddAct Param Types", 'OfDefaultLayout', '');
        ObserveAddAction(Observer, 'ExecutionContext', Codeunit::"ERR AddAct Param Types", 'OfExecutionContext', '');
        ObserveAddAction(Observer, 'ExecutionMode', Codeunit::"ERR AddAct Param Types", 'OfExecutionMode', '');
        ObserveAddAction(Observer, 'FieldClass', Codeunit::"ERR AddAct Param Types", 'OfFieldClass', '');
        ObserveAddAction(Observer, 'FieldType', Codeunit::"ERR AddAct Param Types", 'OfFieldType', '');
        ObserveAddAction(Observer, 'HttpRequestType', Codeunit::"ERR AddAct Param Types", 'OfHttpRequestType', '');
        ObserveAddAction(Observer, 'NotificationScope', Codeunit::"ERR AddAct Param Types", 'OfNotificationScope', '');
        ObserveAddAction(Observer, 'ObjectType', Codeunit::"ERR AddAct Param Types", 'OfObjectType', '');
        Observer.Expect('AuditCategory', 'The type Microsoft.Dynamics.Nav.Runtime.ALAuditCategory is unknown./NotSupportedType');
        Observer.Expect('ClientType', 'The type Microsoft.Dynamics.Nav.Types.NavClientType is unknown./NotSupportedType');
        Observer.Expect('DefaultLayout', 'The type Microsoft.Dynamics.Nav.Runtime.NavDefaultLayout is unknown./NotSupportedType');
        Observer.Expect('ExecutionContext', 'The type Microsoft.Dynamics.Nav.Types.ExecutionContext is unknown./NotSupportedType');
        Observer.Expect('ExecutionMode', 'The type Microsoft.Dynamics.Nav.Types.ExecutionMode is unknown./NotSupportedType');
        Observer.Expect('FieldClass', 'The type Microsoft.Dynamics.Nav.Types.Metadata.FieldClass is unknown./NotSupportedType');
        Observer.Expect('FieldType', 'The type Microsoft.Dynamics.Nav.Types.NavType is unknown./NotSupportedType');
        Observer.Expect('HttpRequestType', 'The type Microsoft.Dynamics.Nav.Types.HttpRequestType is unknown./NotSupportedType');
        Observer.Expect('NotificationScope', 'The type Microsoft.Dynamics.Nav.Types.NotificationScope is unknown./NotSupportedType');
        Observer.Expect('ObjectType', 'The type Microsoft.Dynamics.Nav.Types.NavObjectType is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_OptionTypeParameter_RefusesWithTheTypeName_2()
    // CLAIM: a procedure whose one parameter has one of these platform option types is refused with the name of that type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'PageStyle', Codeunit::"ERR AddAct Param Types", 'OfPageStyle', '');
        ObserveAddAction(Observer, 'PromptMode', Codeunit::"ERR AddAct Param Types", 'OfPromptMode', '');
        ObserveAddAction(Observer, 'ReportFormat', Codeunit::"ERR AddAct Param Types", 'OfReportFormat', '');
        ObserveAddAction(Observer, 'SecurityFilter', Codeunit::"ERR AddAct Param Types", 'OfSecurityFilter', '');
        ObserveAddAction(Observer, 'SecurityOperationResult', Codeunit::"ERR AddAct Param Types", 'OfSecurityOperationResult', '');
        ObserveAddAction(Observer, 'TableConnectionType', Codeunit::"ERR AddAct Param Types", 'OfTableConnectionType', '');
        ObserveAddAction(Observer, 'TelemetryScope', Codeunit::"ERR AddAct Param Types", 'OfTelemetryScope', '');
        ObserveAddAction(Observer, 'TextEncoding', Codeunit::"ERR AddAct Param Types", 'OfTextEncoding', '');
        ObserveAddAction(Observer, 'TransactionType', Codeunit::"ERR AddAct Param Types", 'OfTransactionType', '');
        ObserveAddAction(Observer, 'Verbosity', Codeunit::"ERR AddAct Param Types", 'OfVerbosity', '');
        Observer.Expect('PageStyle', 'The type Microsoft.Dynamics.Nav.Types.ALPageStyle is unknown./NotSupportedType');
        Observer.Expect('PromptMode', 'The type Microsoft.Dynamics.Nav.Types.Metadata.PromptMode is unknown./NotSupportedType');
        Observer.Expect('ReportFormat', 'The type Microsoft.Dynamics.Nav.Runtime.NavReportFormat is unknown./NotSupportedType');
        Observer.Expect('SecurityFilter', 'The type Microsoft.Dynamics.Nav.Runtime.SecurityFiltering is unknown./NotSupportedType');
        Observer.Expect('SecurityOperationResult', 'The type Microsoft.Dynamics.Nav.Runtime.ALSecurityOperationResult is unknown./NotSupportedType');
        Observer.Expect('TableConnectionType', 'The type Microsoft.Dynamics.Nav.Types.TableConnectionType is unknown./NotSupportedType');
        Observer.Expect('TelemetryScope', 'The type Microsoft.Dynamics.Nav.Runtime.ALTelemetryScope is unknown./NotSupportedType');
        Observer.Expect('TextEncoding', 'The type Microsoft.Dynamics.Nav.Runtime.TextEncoding is unknown./NotSupportedType');
        Observer.Expect('TransactionType', 'The type Microsoft.Dynamics.Nav.Types.TransactionType is unknown./NotSupportedType');
        Observer.Expect('Verbosity', 'The type Microsoft.Dynamics.Nav.Types.ALVerbosity is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_ArrayParameter_RefusesWithTheTypeName()
    // CLAIM: a procedure whose one parameter is an array is refused with the name of the array type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'array of Integer', Codeunit::"ERR AddAct Param Types", 'OfArrayOfInteger', '');
        ObserveAddAction(Observer, 'array of Text', Codeunit::"ERR AddAct Param Types", 'OfArrayOfText', '');
        ObserveAddAction(Observer, 'array of Record', Codeunit::"ERR AddAct Param Types", 'OfArrayOfRecord', '');
        ObserveAddAction(Observer, 'array of Variant', Codeunit::"ERR AddAct Param Types", 'OfArrayOfVariant', '');
        ObserveAddAction(Observer, 'array of ErrorInfo', Codeunit::"ERR AddAct Param Types", 'OfArrayOfErrorInfo', '');
        Observer.Expect('array of Integer', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[System.Int32] is unknown./NotSupportedType');
        Observer.Expect('array of Text', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavText] is unknown./NotSupportedType');
        Observer.Expect('array of Record', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.INavRecordHandle] is unknown./NotSupportedType');
        Observer.Expect('array of Variant', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavVariant] is unknown./NotSupportedType');
        Observer.Expect('array of ErrorInfo', 'The type Microsoft.Dynamics.Nav.Runtime.NavArray`1[Microsoft.Dynamics.Nav.Runtime.NavALErrorInfo] is unknown./NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_AddAction_NegativeCodeunitId_TakesTheAction()
    // CLAIM: a negative codeunit id takes the action, like 0 and an id that no codeunit has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ObserveAddAction(Observer, 'run', -1, 'Run', '');
        ObserveAddAction(Observer, 'upper', -1, 'RUN', '');
        ObserveAddAction(Observer, 'minus an existing id', -75840, 'Run', '');
        ObserveAddAction(Observer, 'tostring', -1, 'ToString', '');
        Observer.Expect('run', 'taken: cell message/Dialog');
        Observer.Expect('upper', 'taken: cell message/Dialog');
        Observer.Expect('minus an existing id', 'taken: cell message/Dialog');
        Observer.Expect('tostring', 'taken: cell message/Dialog');
        Observer.Verify();
    end;

    // Adds the action inside a TryFunction and observes one value: the text and code of the refusal, or "taken: " with the text and
    // code of the Error call that raises the ErrorInfo.
    local procedure ObserveAddAction(var Observer: Codeunit "Probe Observer"; CellName: Text; CodeunitId: Integer; MethodName: Text; Description: Text)
    var
        ErrInfo: ErrorInfo;
    begin
        ErrInfo.Message := 'cell message';
        ClearLastError();
        if not TryAddActionWithDescription(ErrInfo, CodeunitId, MethodName, Description) then begin
            Observer.Observe(CellName, GetLastErrorText() + '/' + GetLastErrorCode());
            exit;
        end;
        asserterror Error(ErrInfo);
        Observer.Observe(CellName, 'taken: ' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryAddActionWithDescription(var ErrInfo: ErrorInfo; CodeunitId: Integer; MethodName: Text; Description: Text)
    begin
        if Description = '' then
            ErrInfo.AddAction('Fix it', CodeunitId, MethodName)
        else
            ErrInfo.AddAction('Fix it', CodeunitId, MethodName, Description);
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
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

// local object: the codeunit of al-runner issue 11351: a procedure Run and a second one, each with an ErrorInfo parameter, which no shared fixture has.
codeunit 88750 "ERR AddAct Run ErrorInfo"
{
    procedure Run(Info: ErrorInfo)
    begin
    end;

    procedure FixIt(Info: ErrorInfo)
    begin
    end;
}

// local object: Run spelled in lower case, with a var ErrorInfo parameter, which no shared fixture has.
codeunit 88751 "ERR AddAct Run Lower Var"
{
    procedure run(var Info: ErrorInfo)
    begin
    end;
}

// local object: Run with a Variant parameter, which no shared fixture has.
codeunit 88752 "ERR AddAct Run Variant"
{
    procedure Run(V: Variant)
    begin
    end;
}

// local object: an internal Run, which no shared fixture has.
codeunit 88753 "ERR AddAct Run Internal"
{
    internal procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: a local Run, which no shared fixture has.
codeunit 88754 "ERR AddAct Run Local"
{
    local procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: Run with an ErrorInfo and a second parameter, which no shared fixture has.
codeunit 88755 "ERR AddAct Run Two"
{
    procedure Run(Info: ErrorInfo; N: Integer)
    begin
    end;
}

// local object: one overload of Run for each parameter type that is no ErrorInfo, which no shared fixture has.
codeunit 88756 "ERR AddAct Run Others"
{
    procedure Run(V: Integer)
    begin
    end;

    procedure Run(V: BigInteger)
    begin
    end;

    procedure Run(V: Decimal)
    begin
    end;

    procedure Run(V: Boolean)
    begin
    end;

    procedure Run(V: Text)
    begin
    end;

    procedure Run(V: Char)
    begin
    end;

    procedure Run(V: Byte)
    begin
    end;

    procedure Run(V: Date)
    begin
    end;

    procedure Run(V: Time)
    begin
    end;

    procedure Run(V: DateTime)
    begin
    end;

    procedure Run(V: Duration)
    begin
    end;

    procedure Run(V: Guid)
    begin
    end;

    procedure Run(V: DateFormula)
    begin
    end;

    procedure Run(V: RecordId)
    begin
    end;

    procedure Run(V: RecordRef)
    begin
    end;

    procedure Run(V: FieldRef)
    begin
    end;

    procedure Run(V: KeyRef)
    begin
    end;

    procedure Run(V: Record "LT EnT Info Rec")
    begin
    end;

    procedure Run(V: Codeunit "LT EnT ErrorInfo Actions")
    begin
    end;

    procedure Run(V: Enum "Sales Document Type")
    begin
    end;

    procedure Run(V: Option A,B)
    begin
    end;

    procedure Run(V: Interface IALTCompute)
    begin
    end;

    procedure Run(V: Page "Customer List")
    begin
    end;

    procedure Run(V: List of [Text])
    begin
    end;

    procedure Run(V: List of [ErrorInfo])
    begin
    end;

    procedure Run(V: Dictionary of [Text, Text])
    begin
    end;

    procedure Run(V: InStream)
    begin
    end;

    procedure Run(V: OutStream)
    begin
    end;

    procedure Run(V: BigText)
    begin
    end;

    procedure Run(V: TextBuilder)
    begin
    end;

    procedure Run(V: SecretText)
    begin
    end;

    procedure Run(V: JsonObject)
    begin
    end;

    procedure Run(V: JsonArray)
    begin
    end;

    procedure Run(V: JsonToken)
    begin
    end;

    procedure Run(V: JsonValue)
    begin
    end;

    procedure Run(V: XmlDocument)
    begin
    end;

    procedure Run(V: XmlElement)
    begin
    end;

    procedure Run(V: XmlNode)
    begin
    end;

    procedure Run(V: HttpClient)
    begin
    end;

    procedure Run(V: HttpContent)
    begin
    end;

    procedure Run(V: HttpHeaders)
    begin
    end;

    procedure Run(V: HttpRequestMessage)
    begin
    end;

    procedure Run(V: HttpResponseMessage)
    begin
    end;

    procedure Run(V: Notification)
    begin
    end;

    procedure Run(V: FilterPageBuilder)
    begin
    end;

    procedure Run(V: SessionSettings)
    begin
    end;

    procedure Run(V: ModuleInfo)
    begin
    end;

    procedure Run(V: DataTransfer)
    begin
    end;

    procedure Run(V: ErrorType)
    begin
    end;

    procedure Run(V: DataClassification)
    begin
    end;

    procedure Run(V: DataScope)
    begin
    end;

    procedure Run(V: IsolationLevel)
    begin
    end;

    procedure Run(V: TestPermissions)
    begin
    end;

    procedure Run(V: WebServiceActionResultCode)
    begin
    end;

    procedure Run(V: ReportLayoutType)
    begin
    end;

    procedure Run(V: PageBackgroundTaskErrorLevel)
    begin
    end;

    procedure Run(V: Cookie)
    begin
    end;

    procedure Run(V: File)
    begin
    end;

    procedure Run(V: FileUpload)
    begin
    end;

    procedure Run(V: ModuleDependencyInfo)
    begin
    end;

    procedure Run(V: TestHttpRequestMessage)
    begin
    end;

    procedure Run(V: TestHttpResponseMessage)
    begin
    end;

    procedure Run(V: Version)
    begin
    end;

    procedure Run(V: WebServiceActionContext)
    begin
    end;

    procedure Run(V: XmlAttribute)
    begin
    end;

    procedure Run(V: XmlAttributeCollection)
    begin
    end;

    procedure Run(V: XmlCData)
    begin
    end;

    procedure Run(V: XmlComment)
    begin
    end;

    procedure Run(V: XmlDeclaration)
    begin
    end;

    procedure Run(V: XmlDocumentType)
    begin
    end;

    procedure Run(V: XmlNamespaceManager)
    begin
    end;

    procedure Run(V: XmlNameTable)
    begin
    end;

    procedure Run(V: XmlNodeList)
    begin
    end;

    procedure Run(V: XmlProcessingInstruction)
    begin
    end;

    procedure Run(V: XmlText)
    begin
    end;

    procedure Run(V: XmlReadOptions)
    begin
    end;

    procedure Run(V: XmlWriteOptions)
    begin
    end;

    procedure Run(V: Report "Customer - List")
    begin
    end;

    procedure Run(V: XmlPort "Export Contact")
    begin
    end;

    procedure Run(V: Query "Dimension Sets")
    begin
    end;

    procedure Run(V: TestPage "Customer List")
    begin
    end;

    procedure Run(V: TestRequestPage "Customer - List")
    begin
    end;
}

// local object: overloads before the ErrorInfo one that BC passes over, which no shared fixture has.
codeunit 88757 "ERR AddAct Run Text First"
{
    procedure Run(V: Text)
    begin
    end;

    procedure Run(Info: ErrorInfo; N: Integer)
    begin
    end;

    procedure Run(V: Record "LT EnT Info Rec")
    begin
    end;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: the ErrorInfo overload before an array and an ObjectType overload, which no shared fixture has.
codeunit 88758 "ERR AddAct Run Info First"
{
    procedure Run(Info: ErrorInfo)
    begin
    end;

    procedure Run(V: array[2] of Integer)
    begin
    end;

    procedure Run(V: ObjectType)
    begin
    end;
}

// local object: an array overload before the ErrorInfo one, which no shared fixture has.
codeunit 88759 "ERR AddAct Run Array First"
{
    procedure Run(V: array[2] of Integer)
    begin
    end;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: an ObjectType overload before the ErrorInfo one, which no shared fixture has.
codeunit 88760 "ERR AddAct Run Option First"
{
    procedure Run(V: ObjectType)
    begin
    end;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: a local ErrorInfo overload and a public Text overload, which no shared fixture has.
codeunit 88761 "ERR AddAct Run Local Info"
{
    local procedure Run(Info: ErrorInfo)
    begin
    end;

    procedure Run(V: Text)
    begin
    end;
}

// local object: a local array overload before the public ErrorInfo one, which no shared fixture has.
codeunit 88762 "ERR AddAct Run Local Array"
{
    local procedure Run(V: array[2] of Integer)
    begin
    end;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: Run with an ErrorInfo parameter in a codeunit with TableNo and OnRun, which no shared fixture has.
codeunit 88763 "ERR AddAct Run Table"
{
    TableNo = "LT EnT Info Rec";

    trigger OnRun()
    begin
    end;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: Run with an ErrorInfo parameter in a codeunit with a Subtype, which no shared fixture has.
codeunit 88764 "ERR AddAct Run Runner"
{
    Subtype = TestRunner;

    procedure Run(Info: ErrorInfo)
    begin
    end;
}

// local object: a codeunit without procedures that sets SingleInstance, EventSubscriberInstance and Access, which no shared fixture has.
codeunit 88765 "ERR AddAct Bare Props"
{
    SingleInstance = true;
    EventSubscriberInstance = Manual;
    Access = Internal;
}

// local object: procedures with the names of the platform members and an ErrorInfo parameter, with an attribute or a result, which no shared fixture has.
codeunit 88766 "ERR AddAct Members Info"
{
    procedure ToString(Info: ErrorInfo): Boolean
    begin
    end;

    [TryFunction]
    procedure RunAsync(Info: ErrorInfo)
    begin
    end;

    [NonDebuggable]
    procedure CreateHandle(Info: ErrorInfo)
    begin
    end;

    procedure CompareTo(V: Variant)
    begin
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure StoreToBytes(var Info: ErrorInfo)
    begin
    end;
}

// local object: procedures with the names of the platform members that take no action, which no shared fixture has.
codeunit 88767 "ERR AddAct Members Other"
{
    procedure ToString()
    begin
    end;

    procedure RunAsync(V: Text)
    begin
    end;

    procedure CreateHandle(Info: ErrorInfo; N: Integer)
    begin
    end;

    local procedure CompareTo(Info: ErrorInfo)
    begin
    end;

    procedure StoreToBytes(V: Integer)
    begin
    end;
}

// local object: a procedure whose name is Run, a space and more, which no shared fixture has.
codeunit 88768 "ERR AddAct Run Space"
{
    procedure "Run it"(Info: ErrorInfo)
    begin
    end;
}

// local object: a procedure whose name is Run, an underscore and more, which no shared fixture has.
codeunit 88769 "ERR AddAct Run Underscore"
{
    procedure Run_It(Info: ErrorInfo)
    begin
    end;
}

// local object: procedures whose names hold Run without a space or an underscore after it, which no shared fixture has.
codeunit 88770 "ERR AddAct Run Glued"
{
    procedure RunIt(Info: ErrorInfo)
    begin
    end;

    procedure Run2(Info: ErrorInfo)
    begin
    end;

    procedure Runs(Info: ErrorInfo)
    begin
    end;

    procedure DoRun(Info: ErrorInfo)
    begin
    end;

    procedure "Run-it"(Info: ErrorInfo)
    begin
    end;

    procedure "Run.it"(Info: ErrorInfo)
    begin
    end;

    procedure "Run/it"(Info: ErrorInfo)
    begin
    end;

    procedure "Run%"(Info: ErrorInfo)
    begin
    end;
}

// local object: a Run that is passed over and a longer name that takes the action, which no shared fixture has.
codeunit 88771 "ERR AddAct Run Space Later"
{
    procedure Run(V: Text)
    begin
    end;

    procedure "Run it"(Info: ErrorInfo)
    begin
    end;
}

// local object: procedures with an array parameter, so that BC names the array when it finds one, which no shared fixture has.
codeunit 88772 "ERR AddAct Names"
{
    procedure "Foo Bar"(V: array[2] of Integer)
    begin
    end;

    procedure Goo_Bar(V: array[2] of Integer)
    begin
    end;

    procedure "Hoo""Bar"(V: array[2] of Integer)
    begin
    end;

    procedure "Ioo-Bar"(V: array[2] of Integer)
    begin
    end;

    procedure JooBar(V: array[2] of Integer)
    begin
    end;

    procedure _Koo(V: array[2] of Integer)
    begin
    end;

    procedure "1Loo"(V: array[2] of Integer)
    begin
    end;

    procedure OnRun_Bar(V: array[2] of Integer)
    begin
    end;

    procedure ToString_Bar(V: array[2] of Integer)
    begin
    end;

    procedure "Öl Bar"(V: array[2] of Integer)
    begin
    end;

    procedure Loo2_Bar(V: array[2] of Integer)
    begin
    end;
}

// local object: pairs of names that begin alike; the first name in ordinal order decides, which no shared fixture has.
codeunit 88773 "ERR AddAct Order"
{
    procedure Aa_b(V: array[2] of Integer)
    begin
    end;

    procedure Aa_a(Info: ErrorInfo)
    begin
    end;

    procedure Ba_b(Info: ErrorInfo)
    begin
    end;

    procedure Ba_a(V: array[2] of Integer)
    begin
    end;

    procedure Ca_B(V: array[2] of Integer)
    begin
    end;

    procedure Ca_a(Info: ErrorInfo)
    begin
    end;

    procedure "Da z"(V: array[2] of Integer)
    begin
    end;

    procedure Da_y(Info: ErrorInfo)
    begin
    end;

    procedure ea(Info: ErrorInfo)
    begin
    end;

    procedure Ea_x(V: array[2] of Integer)
    begin
    end;

    procedure Fa_x(V: array[2] of Integer)
    begin
    end;

    procedure Fa(Info: ErrorInfo)
    begin
    end;

    procedure Ga(V: Text)
    begin
    end;

    procedure Ga_x(V: array[2] of Integer)
    begin
    end;
}

// local object: event publishers and subscribers with the names of platform members, which no shared fixture has.
codeunit 88774 "ERR AddAct Events"
{
    [IntegrationEvent(false, false)]
    procedure ToString(Info: ErrorInfo)
    begin
    end;

    [BusinessEvent(true)]
    procedure RunAsync(Info: ErrorInfo)
    begin
    end;

    [InternalEvent(false)]
    internal procedure CreateHandle(Info: ErrorInfo)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure CompareTo(Info: ErrorInfo)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"ERR AddAct Events", 'ToString', '', false, false)]
    procedure StoreToBytes(Info: ErrorInfo)
    begin
    end;
}

// local object: one procedure for each parameter type whose name BC reports, which no shared fixture has.
codeunit 88775 "ERR AddAct Param Types"
{
    procedure OfAuditCategory(V: AuditCategory)
    begin
    end;

    procedure OfClientType(V: ClientType)
    begin
    end;

    procedure OfDefaultLayout(V: DefaultLayout)
    begin
    end;

    procedure OfExecutionContext(V: ExecutionContext)
    begin
    end;

    procedure OfExecutionMode(V: ExecutionMode)
    begin
    end;

    procedure OfFieldClass(V: FieldClass)
    begin
    end;

    procedure OfFieldType(V: FieldType)
    begin
    end;

    procedure OfHttpRequestType(V: HttpRequestType)
    begin
    end;

    procedure OfNotificationScope(V: NotificationScope)
    begin
    end;

    procedure OfObjectType(V: ObjectType)
    begin
    end;

    procedure OfPageStyle(V: PageStyle)
    begin
    end;

    procedure OfPromptMode(V: PromptMode)
    begin
    end;

    procedure OfReportFormat(V: ReportFormat)
    begin
    end;

    procedure OfSecurityFilter(V: SecurityFilter)
    begin
    end;

    procedure OfSecurityOperationResult(V: SecurityOperationResult)
    begin
    end;

    procedure OfTableConnectionType(V: TableConnectionType)
    begin
    end;

    procedure OfTelemetryScope(V: TelemetryScope)
    begin
    end;

    procedure OfTextEncoding(V: TextEncoding)
    begin
    end;

    procedure OfTransactionType(V: TransactionType)
    begin
    end;

    procedure OfVerbosity(V: Verbosity)
    begin
    end;

    procedure OfArrayOfInteger(V: array[2] of Integer)
    begin
    end;

    procedure OfArrayOfText(V: array[2] of Text)
    begin
    end;

    procedure OfArrayOfRecord(V: array[2] of Record "LT EnT Info Rec")
    begin
    end;

    procedure OfArrayOfVariant(V: array[2] of Variant)
    begin
    end;

    procedure OfArrayOfErrorInfo(V: array[2] of ErrorInfo)
    begin
    end;
}

// local object: more overloads of Run whose parameter is no ErrorInfo, which no shared fixture has.
codeunit 88776 "ERR AddAct Run More Others"
{
    procedure Run(V: Code[20])
    begin
    end;

    procedure Run(V: Text[30])
    begin
    end;

    procedure Run(V: Record "LT EnT Info Rec" temporary)
    begin
    end;

    procedure Run(var V: Dialog)
    begin
    end;
}

// local object: a Run with Scope OnPrem, which no shared fixture has.
codeunit 88777 "ERR AddAct Run OnPrem"
{
    [Scope('OnPrem')]
    procedure Run(Info: ErrorInfo)
    begin
    end;
}
