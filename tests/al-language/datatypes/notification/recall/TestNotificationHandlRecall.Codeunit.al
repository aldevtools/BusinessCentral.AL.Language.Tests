// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-notifications-with-actions
// Scope: in-scope

codeunit 57056 "Test Notification Handl Recall"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    [HandlerFunctions('NotificationHandlerForRecall')]
    procedure Notification_Recall_DoesNotThrow()
    var
        Notif: Notification;
    begin
        Initialize();
        Notif.Id := CreateGuid();
        Notif.Message('Message to recall');
        Notif.Scope(NotificationScope::LocalScope);
        Notif.Send();
        Notif.Recall();
        Assert.IsTrue(true, 'Notification.Recall must not throw');
    end;

    [SendNotificationHandler]
    procedure NotificationHandlerForRecall(var Notification: Notification): Boolean
    begin
        Assert.IsTrue(Notification.Message() <> '', 'Notification for recall must contain message');
        exit(true);
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
