// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-delete-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 60052 "Test Record Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Delete_ExistingRecord_ReturnsTrue()
    var
        Universal: Record "ALT Universal";
        Result: Boolean;
        EntryNo: Integer;
    begin
        Initialize();
        Universal."Entry No." := 1;
        Universal."Integer Field" := 10;
        Universal.Insert();
        EntryNo := Universal."Entry No.";

        Universal.Get(EntryNo);
        Result := Universal.Delete();

        Assert.IsTrue(Result, 'Delete() must return true when record exists');
    end;

    [Test]
    procedure Record_Delete_NonExistentRecord_ReturnsFalse()
    var
        Universal: Record "ALT Universal";
        Result: Boolean;
    begin
        Initialize();
        Universal."Entry No." := 9999;
        Universal."Integer Field" := 10;

        Result := Universal.Delete();

        Assert.IsFalse(Result, 'Delete() must return false when record does not exist in table');
    end;

    [Test]
    procedure Record_Delete_RunTriggerTrue_FiresOnDelete()
    var
        Triggered: Record "ALT Triggered";
        TrigLog: Record "ALT Trigger Log";
        InitialCount: Integer;
        EntryNo: Integer;
    begin
        Initialize();
        Triggered."Entry No." := 1;
        Triggered."Name" := 'Test';
        Triggered.Insert(false);
        EntryNo := Triggered."Entry No.";

        TrigLog.SetRange("TriggerName", 'OnDelete');
        InitialCount := TrigLog.Count();

        Triggered.Get(EntryNo);
        Triggered.Delete(true);

        TrigLog.SetRange("TriggerName", 'OnDelete');
        Assert.AreEqual(InitialCount + 1, TrigLog.Count(), 'OnDelete trigger must fire exactly once when RunTrigger=true');
    end;

    [Test]
    procedure Record_Delete_TableEmptyAfterDelete()
    var
        Universal: Record "ALT Universal";
        EntryNo: Integer;
    begin
        Initialize();
        Universal."Entry No." := 1;
        Universal."Integer Field" := 10;
        Universal.Insert();
        EntryNo := Universal."Entry No.";

        Universal.Get(EntryNo);
        Universal.Delete();

        Assert.IsTrue(Universal.IsEmpty(), 'Table must be empty after deleting the only record');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
