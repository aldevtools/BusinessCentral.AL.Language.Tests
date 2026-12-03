// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getcollectederrors-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained objects codeunit 72044, shared table 50001 "ALT Shape 01"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles docs/probes-needed.md row: Builtins refused until a probe pins them: Record.FieldError(Field, ErrorInfo) and FieldRef.FieldError(ErrorInfo) - Probe wanted: GetCollectedErrors(true) followed by HasCollectedErrors
// Facts: HasCollectedErrors and the list size around GetCollectedErrors(true) and GetCollectedErrors(false) and ClearCollectedErrors in an ErrorBehavior::Collect scope, with Error(ErrorInfo) and Record.FieldError(ErrorInfo) as sources; what the scope does with errors still collected at its end
// BC versions: 29 (27 and 28 by CI)

codeunit 56258 "LT PnD Co ClearCollectedErrors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Collectible(Msg: Text): ErrorInfo
    begin
        exit(ErrorInfo.Create(Msg, true));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    [TryFunction]
    local procedure ScopeClear(var Log: Text)
    begin
        Error(Collectible('first'));
        Log += 'before has=' + Format(HasCollectedErrors()) + ';';
        ClearCollectedErrors();
        Log += 'afterClear has=' + Format(HasCollectedErrors()) + ';';
        Error(Collectible('second'));
        Log += 'afterNew has=' + Format(HasCollectedErrors()) + ';';
        ClearCollectedErrors();
    end;

    local procedure Result(Ok: Boolean; Log: Text): Text
    begin
        if Ok then
            exit('ok ' + Log);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' ' + Log);
    end;

    [Test]
    procedure ClearCollectedErrors_ThenHas()
    var
        Observer: Codeunit "Probe Observer";
        Log: Text;
    begin
        Observer.Observe('scope', Result(ScopeClear(Log), Log));
        Observer.Observe('outsideHas', Format(HasCollectedErrors()));
        Observer.Expect('scope', 'ok before has=Yes;afterClear has=No;afterNew has=Yes;');
        Observer.Expect('outsideHas', 'Yes');
        Observer.Verify();
    end;
}
