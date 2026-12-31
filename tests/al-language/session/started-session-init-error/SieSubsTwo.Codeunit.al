// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionInitErrorTests.al. Used by no other test.
codeunit 96154 "LT SIE Subs Two"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure OnInit()
    var
        State: Codeunit "LT SIE State";
    begin
        State.Step('INIT', 2);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        State: Codeunit "LT SIE State";
    begin
        State.Step('OPEN', 2);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    var
        State: Codeunit "LT SIE State";
    begin
        State.Step('LOGIN', 2);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnDone()
    var
        State: Codeunit "LT SIE State";
    begin
        State.Step('DONE', 2);
    end;
}
