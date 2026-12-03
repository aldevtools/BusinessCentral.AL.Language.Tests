// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-notifications-with-actions
// Scope: in-scope

codeunit 57054 "Test Notification Handle Scope"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Notification_Scope_SetLocalScope()
    var
        Notif: Notification;
    begin
        Initialize();
        Notif.Scope(NotificationScope::LocalScope);
        Assert.IsTrue(true, 'Notification.Scope(LocalScope) must not throw');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
