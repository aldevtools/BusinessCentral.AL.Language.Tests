// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56541 "Test Record Find Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Next_DefaultStep_AdvancesOne()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 3);
        Assert.IsTrue(Rec.FindSet(), 'FindSet must return true');
        Assert.AreEqual(1, Rec."Entry No.", 'Initial record must be Entry No. 1');
        Rec.Next();
        Assert.AreEqual(2, Rec."Entry No.", 'After Next(), Entry No. must be 2');
    end;

    [Test]
    procedure Record_Next_NegativeStep_GoesBackward()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 3);
        Assert.IsTrue(Rec.FindLast(), 'FindLast must return true');
        Assert.AreEqual(3, Rec."Entry No.", 'Initial record must be Entry No. 3');
        Rec.Next(-1);
        Assert.AreEqual(2, Rec."Entry No.", 'After Next(-1), Entry No. must be 2');
    end;

    [Test]
    procedure Record_Next_EndOfSet_ReturnsZero()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        Assert.IsTrue(Rec.FindSet(), 'FindSet must return true');
        Assert.IsTrue(Rec.Next() <> 0, 'First Next() must not return 0');
        Assert.AreEqual(0, Rec.Next(), 'Second Next() at end of set must return 0');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure InsertRecord(var Rec: Record "ALT Universal"; EntryNo: Integer)
    begin
        Rec."Entry No." := EntryNo;
        Rec."Integer Field" := EntryNo * 10;
        Rec."Text Field" := 'Test ' + Format(EntryNo);
        Rec."Code Field" := 'CODE' + Format(EntryNo);
        Rec."Amount Field" := EntryNo * 100;
        Rec.Insert();
    end;
}
