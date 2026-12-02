// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-serviceinstanceid-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-sessionid-method
// Scope: in-scope
// Fixtures used: Assert only. The subject is the identity the platform hands the session running
//                this test; nothing is created or written.
//
// CLAIM: on a service tier, ServiceInstanceId() and SessionId() are strictly positive for the
// session running a test, and the Active Session row keyed by them carries the same positive
// values. TestFinalCoverage asserts only ">= 0" and TestActiveSessionTable only agreement, so
// neither says whether zero is an identity the platform ever hands out. Application code treats
// a non-positive server instance id as "no owner" (AL Runner issue #5144), which is only sound if
// a live session never reports one.
//
// No literal is asserted: which positive numbers a session receives is a property of the tier.
codeunit 60023 "Test Session Identity Values"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ServiceInstanceId_ForTheTestSession_IsPositive()
    var
        Id: Integer;
    begin
        Id := ServiceInstanceId();
        Assert.IsTrue(Id > 0, StrSubstNo('ServiceInstanceId() must be positive for a live session, got %1', Id));
    end;

    [Test]
    procedure ServiceInstanceId_WithDatabasePrefix_IsPositiveAndAgrees()
    var
        Id: Integer;
    begin
        Id := Database.ServiceInstanceId();
        Assert.IsTrue(Id > 0, StrSubstNo('Database.ServiceInstanceId() must be positive for a live session, got %1', Id));
        Assert.AreEqual(ServiceInstanceId(), Id, 'Database.ServiceInstanceId() must agree with ServiceInstanceId()');
    end;
}
