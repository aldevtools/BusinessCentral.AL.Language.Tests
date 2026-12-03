// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-notifications-with-actions
// Scope: in-scope

codeunit 60114 "Test Notification Handler"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Notification ───────────────────────────────────────────────────────

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure Notification_Send_WithMessage_HandlerCaptures()
    var
        Notif: Notification;
    begin
        Initialize();
        Notif.Id := CreateGuid();
        Notif.Message('Test notification from test');
        Notif.Scope(NotificationScope::LocalScope);
        Notif.Send();
    end;

    [SendNotificationHandler]
    procedure NotificationHandler(var Notification: Notification): Boolean
    begin
        Assert.IsTrue(Notification.Message() <> '', 'Notification message must not be empty');
        exit(true);
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
