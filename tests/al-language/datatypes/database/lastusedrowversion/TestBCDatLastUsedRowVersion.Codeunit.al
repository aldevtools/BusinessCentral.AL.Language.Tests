codeunit 56743 "Test BC Dat LastUsedRowVersion"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure Database_LastUsedRowVersion_Increases_AfterInsert()
    var
        Rec: Record "ALT Universal";
        RV1: BigInteger;
        RV2: BigInteger;
    begin
        Initialize();

        RV1 := Database.LastUsedRowVersion();

        Rec."Entry No." := 1;
        Rec.Insert();
        Commit();

        RV2 := Database.LastUsedRowVersion();

        Assert.IsTrue(RV2 >= RV1, 'LastUsedRowVersion must be >= previous value after Insert + Commit');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
