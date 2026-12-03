// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), AsFixtures.al (tables 79902, 79903, helper 79913)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced (corpus issue 644, item 5).
// Facts: two of three rows marked, MarkedOnly(true), DeleteAll: which rows remain; the same with a filter that excludes a marked row;
//   DeleteAll(true) with an OnDelete trigger (the trigger log).
// BC versions: 27-29

codeunit 79923 "LT AS Marked DeleteAll"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT AS Helper";
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure MarkAC(var Row: Record "LT AS Row")
    begin
        Row.Get('A');
        Row.Mark(true);
        Row.Get('C');
        Row.Mark(true);
        Row.MarkedOnly(true);
    end;

    [Test]
    procedure MarkedOnly_DeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT AS Row";
        Log: Record "LT AS Log";
    begin
        Helper.SeedRows();
        MarkAC(Row);
        Row.DeleteAll();
        Observer.Observe('remain', Helper.Rows());
        Observer.Observe('log', Log.Dump());
        Observer.Expect('remain', 'B');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FilterExcludesMarked_DeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT AS Row";
    begin
        Helper.SeedRows();
        MarkAC(Row);
        Row.SetFilter("No.", '<>C');
        Observer.Observe('count', Format(Row.Count()));
        Row.DeleteAll();
        Observer.Observe('remain', Helper.Rows());
        Observer.Expect('count', '1');
        Observer.Expect('remain', 'BC');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_DeleteAllTrue_Trigger()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT AS Row";
        Log: Record "LT AS Log";
    begin
        Helper.SeedRows();
        MarkAC(Row);
        Row.DeleteAll(true);
        Observer.Observe('remain', Helper.Rows());
        Observer.Observe('log', Log.Dump());
        Observer.Expect('remain', 'B');
        Observer.Expect('log', 'OnDelete A,OnDelete C');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_Filter_DeleteAllTrue_Trigger()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT AS Row";
        Log: Record "LT AS Log";
    begin
        Helper.SeedRows();
        MarkAC(Row);
        Row.SetFilter("No.", '<>A');
        Row.DeleteAll(true);
        Observer.Observe('remain', Helper.Rows());
        Observer.Observe('log', Log.Dump());
        Observer.Observe('marks_left', Format(Row.Count()));
        Observer.Expect('remain', 'AB');
        Observer.Expect('log', 'OnDelete C');
        Observer.Expect('marks_left', '0');
        Observer.Verify();
    end;

    // ── MarkedOnly(true) with no marks ───────────────────────────────────────────

    [Test]
    procedure MarkedOnly_True_WithNoMarks_FindFirst_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        // Insert Entry No 1,2,3 (no marks applied)
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec.Insert();
        // Enable MarkedOnly filter with no marks
        Rec.MarkedOnly(true);
        // FindFirst must return false (no marked records)
        Assert.IsFalse(Rec.FindFirst(), 'MarkedOnly(true) with no marked records must cause FindFirst to return false')
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure Seed()
    var
        Row: Record "W7 PF Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Id := 3;
        Row.Insert();
    end;

    [Test]
    procedure MarkedOnly_AssignmentAndCall()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 PF Row";
    begin
        Seed();
        Row.Get(1);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Observer.Observe('start', Format(Row.MarkedOnly()));
        Row.MarkedOnly := true;
        Observer.Observe('after assignment, read as call', Format(Row.MarkedOnly()));
        Observer.Observe('after assignment, read as property', Format(Row.MarkedOnly));
        Observer.Observe('count', Format(Row.Count()));
        Row.MarkedOnly(false);
        Observer.Observe('after call, read as property', Format(Row.MarkedOnly));
        Observer.Observe('count after call', Format(Row.Count()));
        Row.MarkedOnly := true;
        Row.FindFirst();
        Observer.Observe('first marked', Format(Row.Id));
        Row.MarkedOnly := false;
        Row.Reset();
        Observer.Observe('after Reset', Format(Row.MarkedOnly()));
        Observer.Expect('start', 'No');
        Observer.Expect('after assignment, read as call', 'Yes');
        Observer.Expect('after assignment, read as property', 'Yes');
        Observer.Expect('count', '2');
        Observer.Expect('after call, read as property', 'No');
        Observer.Expect('count after call', '3');
        Observer.Expect('first marked', '1');
        Observer.Expect('after Reset', 'No');
        Observer.Verify();
    end;
}
