codeunit 56525 "Test Record Filter GetView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_GetView_ReturnsCurrentSortAndFilter()
    var
        Rec: Record "ALT Universal";
        View: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1, 5);
        View := Rec.GetView();
        Assert.AreNotEqual('', View, 'GetView should return non-empty string with sort and filter');
    end;

    [Test]
    procedure Record_GetView_UseNamesTrue_ReturnsFieldNames()
    var
        Rec: Record "ALT Universal";
        View: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1);
        View := Rec.GetView(true);
        Assert.IsTrue(StrPos(View, 'Entry No.') > 0, 'GetView(true) should contain field names');
    end;

    [Test]
    procedure Record_GetView_UseNamesFalse_ReturnsFieldNumbers()
    var
        Rec: Record "ALT Universal";
        View: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1);
        View := Rec.GetView(false);
        Assert.AreNotEqual('', View, 'GetView(false) should return non-empty string with field numbers');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
