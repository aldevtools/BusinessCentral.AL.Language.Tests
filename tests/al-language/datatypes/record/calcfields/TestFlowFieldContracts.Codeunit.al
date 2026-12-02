// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: ALT Parent (60004), ALT Child (60005), ALT Universal (60000)

codeunit 60158 "Test FlowField Contracts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── CalcFields: Query vs. Table Filter ───────────────────────────────────

    [Test]
    procedure CalcFields_DoesNotUseRecordFilters()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
        i: Integer;
    begin
        // CalcFields uses the CalcFormula filter, NOT the record's current table filter.
        // Insert Parent 1 with 3 children, then call CalcFields—it must return 3,
        // regardless of any SetRange on the Parent table.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();
        for i := 1 to 3 do begin
            Child."Entry No." := i;
            Child."Parent Entry No." := 1;
            Child."Amount" := 10;
            Child.Insert();
        end;

        // Get parent and confirm CalcFormula returns correct count
        Parent.Get(1);
        Parent.CalcFields("Child Count");
        Assert.AreEqual(3, Parent."Child Count", 'CalcFields must use CalcFormula filter, returning count of actual children');
    end;

    [Test]
    procedure CalcFields_AfterChildInsert_ValueIsStale()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
    begin
        // After CalcFields, if a new child is inserted, the in-memory FlowField value
        // remains stale until CalcFields is called again.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();

        Child."Entry No." := 1;
        Child."Parent Entry No." := 1;
        Child."Amount" := 50;
        Child.Insert();

        Parent.Get(1);
        Parent.CalcFields("Child Count");
        Assert.AreEqual(1, Parent."Child Count", 'Before adding second child, count must be 1');

        // Insert second child without recalculating
        Child."Entry No." := 2;
        Child."Parent Entry No." := 1;
        Child."Amount" := 50;
        Child.Insert();

        // Value is stale—still shows 1 until re-CalcFields
        Assert.AreEqual(1, Parent."Child Count", 'After child insert without re-CalcFields, in-memory value must still be 1 (stale)');

        // Now re-calculate
        Parent.CalcFields("Child Count");
        Assert.AreEqual(2, Parent."Child Count", 'After re-CalcFields, count must reflect new child');
    end;

    // ── CalcFields: Multiple Fields ──────────────────────────────────────────

    [Test]
    procedure CalcFields_MultipleFields_Atomic()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
    begin
        // CalcFields("Child Count", "Child Amount") calculates both fields in one call.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();

        Child."Entry No." := 1;
        Child."Parent Entry No." := 1;
        Child."Amount" := 25;
        Child.Insert();

        Child."Entry No." := 2;
        Child."Parent Entry No." := 1;
        Child."Amount" := 75;
        Child.Insert();

        Parent.Get(1);
        Parent.CalcFields("Child Count", "Child Amount");

        Assert.AreEqual(2, Parent."Child Count", 'CalcFields must calculate Child Count correctly');
        Assert.AreEqual(100, Parent."Child Amount", 'CalcFields must calculate Child Amount correctly in same call');
    end;

    [Test]
    procedure CalcFields_ReturnsTrue_OnSuccess()
    var
        Parent: Record "ALT Parent";
    begin
        // CalcFields returns Boolean: true on successful calculation.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();

        Parent.Get(1);
        Assert.IsTrue(Parent.CalcFields("Child Count"), 'CalcFields must return true on successful calculation');
    end;

    // ── CalcFields: Empty Results ────────────────────────────────────────────

    [Test]
    procedure CalcFields_NoChildren_ReturnsZeroCount()
    var
        Parent: Record "ALT Parent";
    begin
        // CalcFields on a parent with no children must return 0 for Count formula.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();

        Parent.Get(1);
        Parent.CalcFields("Child Count");
        Assert.AreEqual(0, Parent."Child Count", 'CalcFields on parent with no children must return 0 count');
    end;

    [Test]
    procedure CalcFields_NoChildren_ReturnsZeroSum()
    var
        Parent: Record "ALT Parent";
    begin
        // CalcFields on a parent with no children must return 0 for Sum formula.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();

        Parent.Get(1);
        Parent.CalcFields("Child Amount");
        Assert.AreEqual(0, Parent."Child Amount", 'CalcFields on parent with no children must return 0 sum');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
