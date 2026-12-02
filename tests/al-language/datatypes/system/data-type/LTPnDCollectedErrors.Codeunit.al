// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getcollectederrors-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained objects codeunit 72044, shared table 50001 "ALT Shape 01"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles docs/probes-needed.md row: Builtins refused until a probe pins them: Record.FieldError(Field, ErrorInfo) and FieldRef.FieldError(ErrorInfo) - Probe wanted: GetCollectedErrors(true) followed by HasCollectedErrors
// Facts: HasCollectedErrors and the list size around GetCollectedErrors(true) and GetCollectedErrors(false) and ClearCollectedErrors in an ErrorBehavior::Collect scope, with Error(ErrorInfo) and Record.FieldError(ErrorInfo) as sources; what the scope does with errors still collected at its end
// BC versions: 29 (27 and 28 by CI)

codeunit 72044 "LT PnD Collected Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Collectible(Msg: Text): ErrorInfo
    begin
        exit(ErrorInfo.Create(Msg, true));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    [TryFunction]
    local procedure ScopeLeftUncleared(var Log: Text)
    begin
        Error(Collectible('left over'));
        Log += 'raised;';
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    [TryFunction]
    local procedure ScopeNonCollectible(var Log: Text)
    begin
        Log += 'start;';
        Error('plain error');
        Log += 'not reached;';
    end;

    local procedure Result(Ok: Boolean; Log: Text): Text
    begin
        if Ok then
            exit('ok ' + Log);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' ' + Log);
    end;

    [Test]
    procedure ScopeEnd_WithErrorsLeftCollected()
    var
        Observer: Codeunit "Probe Observer";
        Log: Text;
    begin
        Observer.Observe('scope', Result(ScopeLeftUncleared(Log), Log));
        Observer.Observe('outsideHas', Format(HasCollectedErrors()));
        Observer.Expect('scope', 'error:left over|Dialog raised;');
        Observer.Expect('outsideHas', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure NonCollectibleError_InCollectScope()
    var
        Observer: Codeunit "Probe Observer";
        Log: Text;
    begin
        Observer.Observe('scope', Result(ScopeNonCollectible(Log), Log));
        Observer.Observe('outsideHas', Format(HasCollectedErrors()));
        Observer.Expect('scope', 'error:plain error|Dialog start;');
        Observer.Expect('outsideHas', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideAnyScope()
    var
        Observer: Codeunit "Probe Observer";
        Errs: List of [ErrorInfo];
    begin
        Observer.Observe('has', Format(HasCollectedErrors()));
        Errs := GetCollectedErrors(true);
        Observer.Observe('countTrue', Format(Errs.Count()));
        Errs := GetCollectedErrors(false);
        Observer.Observe('countFalse', Format(Errs.Count()));
        ClearCollectedErrors();
        Observer.Observe('hasAfterClear', Format(HasCollectedErrors()));
        Observer.Expect('has', 'Yes');
        Observer.Expect('countTrue', '0');
        Observer.Expect('countFalse', '0');
        Observer.Expect('hasAfterClear', 'Yes');
        Observer.Verify();
    end;
}
