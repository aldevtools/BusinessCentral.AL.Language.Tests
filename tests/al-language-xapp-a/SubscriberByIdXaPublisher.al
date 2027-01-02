// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Publisher of the probe tests/al-language/events/subscriber-by-id/SubscriberByIdOtherDependencyTests.al:
//   codeunit 98918 raises its own local events. Each raise returns the text that the subscribers append their tag to.
// BC versions: 27 - 29

codeunit 98918 "EVT SubById XA Publisher"
{
    procedure Name(): Text
    begin
        exit('pub');
    end;

    procedure RaisePlain() Log: Text
    begin
        OnPlain(Log);
    end;

    procedure RaiseBusiness() Log: Text
    begin
        OnBusiness(Log);
    end;

    procedure RaiseSender() Log: Text
    begin
        OnSender(Log);
    end;

    procedure RaiseMixed() Log: Text
    begin
        OnMixed(Log);
    end;

    procedure RaiseSkip() Log: Text
    begin
        OnSkip(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPlain(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBusiness(var Log: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnSender(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMixed(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSkip(var Log: Text)
    begin
    end;
}
