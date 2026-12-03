// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)
// Purpose: CONTRACT tests proving specific non-obvious behaviors in record navigation edge cases

codeunit 60155 "Test Record Nav Contracts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Find(">") at Last Record ─────────────────────────────────────────────────

    [Test]
    procedure Find_GreaterThan_AtLastRecord_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        // Insert Entry No 1,2,3
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec.Insert();
        // Position at last record
        Rec.FindLast();
        // Find(">") from last record must return false
        Assert.IsFalse(Rec.Find('>'), 'Find(">") at last record must return false — no record is greater');
        Assert.AreEqual(3, Rec."Entry No.", 'Record pointer must remain at last record after failed Find(">")')
    end;

    // ── Find("<") at First Record ────────────────────────────────────────────────

    [Test]
    procedure Find_LessThan_AtFirstRecord_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        // Insert Entry No 1,2,3
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec.Insert();
        // Position at first record
        Rec.FindFirst();
        // Find("<") from first record must return false
        Assert.IsFalse(Rec.Find('<'), 'Find("<") at first record must return false — no record is less');
        Assert.AreEqual(1, Rec."Entry No.", 'Record pointer must remain at first record after failed Find("<")')
    end;

    // ── Find(">") from middle record ─────────────────────────────────────────────

    [Test]
    procedure Find_GreaterThan_PositionsAtNextRecord()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        // Insert Entry No 1,2,3
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec.Insert();
        // Position at record 1 using Find(=)
        Rec."Entry No." := 1;
        Rec.Find('=');
        // Find(">") from record 1 should position at record 2
        Assert.IsTrue(Rec.Find('>'), 'Find(">") from record 1 must return true');
        Assert.AreEqual(2, Rec."Entry No.", 'Find(">") must move to next record (2)')
    end;

    // ── Find("<") from middle record ─────────────────────────────────────────────

    [Test]
    procedure Find_LessThan_PositionsAtPreviousRecord()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        // Insert Entry No 1,2,3
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec.Insert();
        // Position at last record
        Rec.FindLast();
        // Find("<") from record 3 should position at record 2
        Assert.IsTrue(Rec.Find('<'), 'Find("<") from record 3 must return true');
        Assert.AreEqual(2, Rec."Entry No.", 'Find("<") must move to previous record (2)')
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
