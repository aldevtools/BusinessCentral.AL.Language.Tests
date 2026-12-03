// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-notifications-with-actions
// Scope: in-scope

codeunit 57055 "Test Notification Handler Id"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Notification_Id_SetGet()
    var
        Notif: Notification;
        TestGuid: Guid;
    begin
        Initialize();
        TestGuid := CreateGuid();
        Notif.Id := TestGuid;
        Assert.AreEqual(TestGuid, Notif.Id, 'Notification.Id must return the assigned GUID');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
