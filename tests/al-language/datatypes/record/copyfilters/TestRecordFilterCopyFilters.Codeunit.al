codeunit 56528 "Test Record Filter CopyFilters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_CopyFilters_CopiesAllFilters()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        Filter2: Text;
    begin
        Initialize();
        Rec1.SetRange("Entry No.", 1, 3);
        Rec1.SetRange("Integer Field", 42);
        Rec2.CopyFilters(Rec1);
        Filter2 := Rec2.GetFilter("Entry No.");
        Assert.AreNotEqual('', Filter2, 'CopyFilters should copy all filters to target record');
    end;

    [Test]
    procedure Record_CopyFilters_TargetFiltersMatchSource()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
    begin
        Initialize();
        Rec1.SetRange("Entry No.", 1, 3);
        Rec1.SetRange("Integer Field", 5);
        Rec2.CopyFilters(Rec1);
        Assert.AreEqual(Rec1.GetFilters(), Rec2.GetFilters(), 'CopyFilters should result in identical filter strings');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
