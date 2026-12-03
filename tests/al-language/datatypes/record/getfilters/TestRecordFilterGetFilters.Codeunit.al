codeunit 56527 "Test Record Filter GetFilters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_GetFilters_MultipleFilters_ReturnsAllAsString()
    var
        Rec: Record "ALT Universal";
        FiltersStr: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1, 3);
        Rec.SetRange("Integer Field", 5);
        FiltersStr := Rec.GetFilters();
        Assert.AreNotEqual('', FiltersStr, 'GetFilters should return non-empty string for multiple filters');
        Assert.IsTrue(StrPos(FiltersStr, 'Entry No.') > 0, 'GetFilters should contain Entry No. field reference');
    end;

    [Test]
    procedure Record_GetFilters_NoFilters_ReturnsEmpty()
    var
        Rec: Record "ALT Universal";
        FiltersStr: Text;
    begin
        Initialize();
        FiltersStr := Rec.GetFilters();
        Assert.AreEqual('', FiltersStr, 'GetFilters on fresh record should return empty string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
