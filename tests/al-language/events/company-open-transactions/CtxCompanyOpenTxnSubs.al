// Fixture of CtxCompanyOpenTxnTests.al: the app under test's company-open subscribers.
// Silent unless armed: it only forwards to "LT CTX XA State", which returns without an armed cell (see CtxXaCompanyOpenTxn.al).
codeunit 70243 "LT CTX Subs"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure OnInit()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('B', 'INIT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('B', 'OPEN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompleted()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('B', 'COMPL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        St: Codeunit "LT CTX XA State";
    begin
        St.Run('B', 'LOGIN');
    end;
}
