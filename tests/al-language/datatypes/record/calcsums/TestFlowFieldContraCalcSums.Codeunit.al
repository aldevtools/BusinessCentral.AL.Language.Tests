// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: ALT Parent (60004), ALT Child (60005), ALT Universal (60000)

codeunit 56511 "Test FlowField Contra CalcSums"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── CalcSums: Regular Decimal Fields ─────────────────────────────────────

    [Test]
    procedure CalcSums_OnRegularDecimalField_Works()
    var
        Rec: Record "ALT Universal";
    begin
        // CalcSums works on regular Decimal fields (not FlowFields).
        // Sums all records in the table (or filtered set).
        Initialize();
        Rec."Entry No." := 1;
        Rec."Amount Field" := 40;
        Rec.Insert();

        Rec."Entry No." := 2;
        Rec."Amount Field" := 60;
        Rec.Insert();

        Rec.CalcSums("Amount Field");
        Assert.AreEqual(100, Rec."Amount Field", 'CalcSums on regular Decimal field must return sum of all records');
    end;

    [Test]
    procedure CalcSums_WithFilter_OnlySumsFiltered()
    var
        Rec: Record "ALT Universal";
    begin
        // CalcSums with SetRange filter sums only the filtered records.
        Initialize();
        Rec."Entry No." := 1;
        Rec."Amount Field" := 100;
        Rec.Insert();

        Rec."Entry No." := 2;
        Rec."Amount Field" := 200;
        Rec.Insert();

        Rec."Entry No." := 3;
        Rec."Amount Field" := 300;
        Rec.Insert();

        Rec.SetRange("Entry No.", 1, 2);
        Rec.CalcSums("Amount Field");

        Assert.AreEqual(300, Rec."Amount Field", 'CalcSums with SetRange filter must only sum filtered records (100+200=300)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
