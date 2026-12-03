// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: ALT Parent (60004), ALT Child (60005), ALT Universal (60000)

codeunit 56510 "Test FlowFie SetAutoCalcFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── SetAutoCalcFields: Auto-calculation on Find ──────────────────────────

    [Test]
    procedure SetAutoCalcFields_Calculates_On_FindFirst()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
    begin
        // SetAutoCalcFields automatically calculates specified FlowFields when FindFirst is called.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();

        Child."Entry No." := 1;
        Child."Parent Entry No." := 1;
        Child."Amount" := 33;
        Child.Insert();

        Parent.SetAutoCalcFields("Child Count", "Child Amount");
        Parent.FindFirst();

        Assert.AreEqual(1, Parent."Child Count", 'SetAutoCalcFields must auto-calc Child Count on FindFirst');
        Assert.AreEqual(33, Parent."Child Amount", 'SetAutoCalcFields must auto-calc Child Amount on FindFirst');
    end;

    [Test]
    procedure SetAutoCalcFields_Calculates_On_Next()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
    begin
        // SetAutoCalcFields automatically calculates when Next() is called, per-record.
        Initialize();
        Parent."Entry No." := 1;
        Parent.Insert();
        Parent."Entry No." := 2;
        Parent.Insert();

        Child."Entry No." := 1;
        Child."Parent Entry No." := 2;
        Child."Amount" := 77;
        Child.Insert();

        Parent.SetAutoCalcFields("Child Amount");
        Parent.FindFirst();  // Parent 1 has no children
        Assert.AreEqual(0, Parent."Child Amount", 'SetAutoCalcFields: first record with no children = 0');

        Parent.Next();  // Parent 2 has one child
        Assert.AreEqual(77, Parent."Child Amount", 'SetAutoCalcFields must auto-calc on Next() too');
    end;

    [Test]
    procedure SetAutoCalcFields_TempRecord_DoesNotCalculate()
    var
        TempParent: Record "ALT Parent" temporary;
    begin
        // SetAutoCalcFields on a temporary record does not error, but FlowField
        // values remain 0 since temp records have no database backing.
        Initialize();
        TempParent."Entry No." := 1;
        TempParent.Insert();

        TempParent.SetAutoCalcFields("Child Count");
        TempParent.FindFirst();

        // For a temp record, Child Count FlowField must be 0 (cannot query real DB children)
        Assert.AreEqual(0, TempParent."Child Count", 'SetAutoCalcFields on temp record must return 0 (no DB access)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
