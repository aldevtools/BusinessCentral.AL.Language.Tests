// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)
// Purpose: CONTRACT tests proving specific non-obvious behaviors in record navigation edge cases

codeunit 56550 "Test Record Nav Contracts Copy"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Copy(ShareTable=true) shares underlying table ──────────────────────────────

    [Test]
    procedure Copy_ShareTable_True_InsertVisibleInBoth()
    var
        Rec1: Record "ALT Universal" temporary;
        Rec2: Record "ALT Universal" temporary;
    begin
        Initialize();
        // Insert first record
        Rec1."Entry No." := 1;
        Rec1.Insert();
        // Copy with ShareTable=true → same underlying table
        Rec2.Copy(Rec1, true);
        // Both must see same count
        Assert.AreEqual(Rec1.Count(), Rec2.Count(), 'After Copy(ShareTable:=true), both must see same count');
        // Insert via Rec1
        Rec1."Entry No." := 2;
        Rec1.Insert();
        // Rec2 with shared table must see new record
        Assert.AreEqual(Rec1.Count(), Rec2.Count(), 'After insert via Rec1, Rec2 with shared table must see new record')
    end;

    // ── Copy(ShareTable=false) creates independent view ──────────────────────────

    [Test]
    procedure Copy_ShareTable_False_IndependentView()
    var
        Rec: Record "ALT Universal" temporary;
        Rec1: Record "ALT Universal" temporary;
        Rec2: Record "ALT Universal" temporary;
        i: Integer;
    begin
        Initialize();
        // Insert 5 records into Rec
        for i := 1 to 5 do begin
            Rec."Entry No." := i;
            Rec.Insert();
        end;
        // Copy Rec into Rec1 with ShareTable=true so Rec1 shares Rec's temp table (sees all 5 records)
        Rec1.Copy(Rec, true);
        Rec1.SetRange("Entry No.", 1, 3);
        // Copy Rec1 into Rec2 with ShareTable=false (independent copy, inherits the 1..3 filter)
        Rec2.Copy(Rec1, false);
        // Rec1 has filter 1..3 → count = 3
        Assert.AreEqual(3, Rec1.Count(), 'Rec1 with SetRange 1..3 must count 3 records');
        // Rec2 is an independent copy (ShareTable=false) — only the filter is copied, not the temp table data
        Assert.AreEqual(0, Rec2.Count(), 'Copy(ShareTable:=false) on temp record creates empty independent buffer — only filter is copied')
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
