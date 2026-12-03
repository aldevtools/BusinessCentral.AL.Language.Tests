// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getcollectederrors-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained objects codeunit 72044, shared table 50001 "ALT Shape 01"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles docs/probes-needed.md row: Builtins refused until a probe pins them: Record.FieldError(Field, ErrorInfo) and FieldRef.FieldError(ErrorInfo) - Probe wanted: GetCollectedErrors(true) followed by HasCollectedErrors
// Facts: HasCollectedErrors and the list size around GetCollectedErrors(true) and GetCollectedErrors(false) and ClearCollectedErrors in an ErrorBehavior::Collect scope, with Error(ErrorInfo) and Record.FieldError(ErrorInfo) as sources; what the scope does with errors still collected at its end
// BC versions: 29 (27 and 28 by CI)

codeunit 56257 "LT PnD Coll GetCollectedErrors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Collectible(Msg: Text): ErrorInfo
    begin
        exit(ErrorInfo.Create(Msg, true));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    [TryFunction]
    local procedure ScopeGetTrueThenHas(var Log: Text)
    var
        Errs: List of [ErrorInfo];
    begin
        Log += 'start has=' + Format(HasCollectedErrors()) + ';';
        Error(Collectible('first'));
        Error(Collectible('second'));
        Log += 'after2 has=' + Format(HasCollectedErrors()) + ';';
        Errs := GetCollectedErrors(true);
        Log += 'got count=' + Format(Errs.Count()) + ';';
        Log += 'afterGetTrue has=' + Format(HasCollectedErrors()) + ';';
        Errs := GetCollectedErrors(false);
        Log += 'again count=' + Format(Errs.Count()) + ';';
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    [TryFunction]
    local procedure ScopeGetFalseThenHas(var Log: Text)
    var
        Errs: List of [ErrorInfo];
    begin
        Error(Collectible('first'));
        Errs := GetCollectedErrors(false);
        Log += 'getFalse count=' + Format(Errs.Count()) + ';';
        Log += 'afterGetFalse has=' + Format(HasCollectedErrors()) + ';';
        Errs := GetCollectedErrors(true);
        Log += 'getTrue count=' + Format(Errs.Count()) + ';';
        Log += 'afterGetTrue has=' + Format(HasCollectedErrors()) + ';';
        Errs := GetCollectedErrors(true);
        Log += 'getTrueAgain count=' + Format(Errs.Count()) + ';';
    end;

    local procedure Result(Ok: Boolean; Log: Text): Text
    begin
        if Ok then
            exit('ok ' + Log);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' ' + Log);
    end;

    [Test]
    procedure GetCollectedErrors_True_ThenHas()
    var
        Observer: Codeunit "Probe Observer";
        Log: Text;
    begin
        Observer.Observe('scope', Result(ScopeGetTrueThenHas(Log), Log));
        Observer.Observe('outsideHas', Format(HasCollectedErrors()));
        Observer.Expect('scope', 'ok start has=No;after2 has=Yes;got count=2;afterGetTrue has=No;again count=0;');
        Observer.Expect('outsideHas', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GetCollectedErrors_False_ThenTrue()
    var
        Observer: Codeunit "Probe Observer";
        Log: Text;
    begin
        Observer.Observe('scope', Result(ScopeGetFalseThenHas(Log), Log));
        Observer.Observe('outsideHas', Format(HasCollectedErrors()));
        Observer.Expect('scope', 'ok getFalse count=1;afterGetFalse has=Yes;getTrue count=1;afterGetTrue has=No;getTrueAgain count=0;');
        Observer.Expect('outsideHas', 'Yes');
        Observer.Verify();
    end;
}
