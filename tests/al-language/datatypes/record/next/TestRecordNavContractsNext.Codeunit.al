// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)
// Purpose: CONTRACT tests proving specific non-obvious behaviors in record navigation edge cases

codeunit 56549 "Test Record Nav Contracts Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Next(Negative) goes backward ─────────────────────────────────────────────

    [Test]
    procedure Next_NegativeSteps_GoesBackward()
    var
        Rec: Record "ALT Universal";
        Steps: Integer;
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
        // Next(-1) should move to record 2 and return -1
        Steps := Rec.Next(-1);
        Assert.AreEqual(-1, Steps, 'Next(-1) must return -1 (negative number of steps moved)');
        Assert.AreEqual(2, Rec."Entry No.", 'Next(-1) from record 3 must position at record 2')
    end;

    // ── Next(Negative) beyond first record ───────────────────────────────────────

    [Test]
    procedure Next_NegativeSteps_BeyondFirst_ReturnsZero()
    var
        Rec: Record "ALT Universal";
        Steps: Integer;
    begin
        Initialize();
        // Insert Entry No 1,2
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        // Position at first record
        Rec.FindFirst();
        // Next(-1) from first record must return 0 (cannot move further back)
        Steps := Rec.Next(-1);
        Assert.AreEqual(0, Steps, 'Next(-1) from first record must return 0 (cannot go further back)')
    end;

    // ── Next(-2) jumps back two records ──────────────────────────────────────────

    [Test]
    procedure Next_NegativeTwo_JumpsBackTwo()
    var
        Rec: Record "ALT Universal";
        Steps: Integer;
    begin
        Initialize();
        // Insert Entry No 1,2,3,4,5
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec.Insert();
        Rec."Entry No." := 4;
        Rec.Insert();
        Rec."Entry No." := 5;
        Rec.Insert();
        // Position at last record
        Rec.FindLast();
        // Next(-2) should move from 5 to 3 and return -2
        Steps := Rec.Next(-2);
        Assert.AreEqual(-2, Steps, 'Next(-2) must return -2 (negative number of steps moved)');
        Assert.AreEqual(3, Rec."Entry No.", 'Next(-2) from 5 must position at record 3')
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
