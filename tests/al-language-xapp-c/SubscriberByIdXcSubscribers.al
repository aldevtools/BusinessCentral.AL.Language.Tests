// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Subscribers of the probe tests/al-language/events/subscriber-by-id/SubscriberByIdOtherDependencyTests.al:
//   codeunit 98154 subscribes to an event of codeunit 98918 "EVT SubById XA Publisher", which XApp A declares. Its id is lower than those of
//   the subscribers in XApp B (98501, 98503), and XApp C depends on XApp B.
// BC versions: 27 - 29

codeunit 98154 "EVT SubById XC Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnPlain', '', false, false)]
    local procedure ByIdPlain(var Log: Text)
    begin
        Log += 'CI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnPlain', '', false, false)]
    local procedure ByNamePlain(var Log: Text)
    begin
        Log += 'CN;';
    end;
}
