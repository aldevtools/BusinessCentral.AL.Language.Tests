// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope

codeunit 60176 "Test BC Locking Contracts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure ReadIsolation_Default_IsCallable()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.ReadIsolation(IsolationLevel::Default);
        Assert.IsTrue(true, 'ReadIsolation(Default) must be callable without throwing in BC Cloud');
    end;

    [Test]
    procedure ReadIsolation_ReadUncommitted_IsCallable()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.ReadIsolation(IsolationLevel::ReadUncommitted);
        Assert.IsTrue(true, 'ReadIsolation(ReadUncommitted) must be callable without throwing in BC Cloud');
    end;

    [Test]
    procedure ReadIsolation_ReadCommitted_IsCallable()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.ReadIsolation(IsolationLevel::ReadCommitted);
        Assert.IsTrue(true, 'ReadIsolation(ReadCommitted) must be callable without throwing in BC Cloud');
    end;

    [Test]
    procedure ReadIsolation_RepeatableRead_IsCallable()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.ReadIsolation(IsolationLevel::RepeatableRead);
        Assert.IsTrue(true, 'ReadIsolation(RepeatableRead) must be callable without throwing in BC Cloud');
    end;

    [Test]
    procedure ReadIsolation_WithReadUncommitted_IsCallable()
    var
        Rec: Record "ALT Universal";
        Rec2: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1; Rec.Insert(); Commit();
        Rec2.ReadIsolation(IsolationLevel::ReadUncommitted);
        Assert.IsTrue(true, 'ReadIsolation(ReadUncommitted) must be callable without throwing in BC Cloud');
    end;

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
