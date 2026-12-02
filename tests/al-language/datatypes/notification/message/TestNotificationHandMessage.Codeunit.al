// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-notifications-with-actions
// Scope: in-scope

codeunit 57053 "Test Notification Hand Message"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Notification_Message_SetGet()
    var
        Notif: Notification;
    begin
        Initialize();
        Notif.Message('Hello');
        Assert.AreEqual('Hello', Notif.Message(), 'Notification.Message must return what was set');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
