// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-get-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Composite (60001)

codeunit 56547 "Test Record Get Copy"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Copy_CopiedRecord_HasSameFilters()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        FilterText: Text;
    begin
        Initialize();
        Rec1."Entry No." := 1;
        Rec1.Insert();
        Rec1."Entry No." := 2;
        Rec1.Insert();
        Rec1.SetRange("Entry No.", 1, 2);
        FilterText := Rec1.GetFilter("Entry No.");
        Rec2.Copy(Rec1);
        Assert.AreEqual(FilterText, Rec2.GetFilter("Entry No."), 'Copy() must preserve filters from source record');
    end;

    [Test]
    procedure Record_Copy_ShareTableTrue_SameUnderlying()
    var
        Rec1: Record "ALT Universal" temporary;
        Rec2: Record "ALT Universal" temporary;
    begin
        Initialize();
        Rec1."Entry No." := 1;
        Rec1."Integer Field" := 100;
        Rec1.Insert();
        Rec2.Copy(Rec1, true);
        Rec2."Entry No." := 2;
        Rec2."Integer Field" := 100;
        Rec2.Insert();
        Rec1.SetRange("Integer Field", 100);
        Assert.AreEqual(2, Rec1.Count(), 'Copy(true) with shared table reference: both records reference same table data');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
