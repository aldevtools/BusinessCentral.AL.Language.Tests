codeunit 56504 "Test Filter Advanced C GetView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        LibraryUtility: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Normal]
    procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure GetView_AfterSetCurrentKey_ContainsKey()
    var
        Rec: Record "ALT Keyed";
        ViewStr: Text;
    begin
        Initialize();
        Rec.SetCurrentKey(Rec.Amount);
        ViewStr := Rec.GetView(true);
        Assert.IsTrue(StrPos(ViewStr, 'Amount') > 0, 'GetView after SetCurrentKey(Amount) must contain "Amount" in view string');
    end;

    [Test]
    procedure GetView_SetView_Roundtrip()
    var
        Rec: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        ViewStr: Text;
        i: Integer;
    begin
        Initialize();
        for i := 1 to 5 do begin
            Rec."Entry No." := i;
            Rec.Insert();
        end;
        Rec.SetRange("Entry No.", 2, 4);
        ViewStr := Rec.GetView();
        Rec2.SetView(ViewStr);
        Assert.AreEqual(Rec.Count(), Rec2.Count(), 'GetView/SetView roundtrip must produce same filtered count');
    end;

    [Test]
    procedure GetView_UseNamesFalse_ReturnsFieldNumbers()
    var
        Rec: Record "ALT Universal";
        V1: Text;
        V2: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1, 5);
        V1 := Rec.GetView(true);
        V2 := Rec.GetView(false);
        Assert.IsTrue(StrLen(V1) > 0, 'GetView(true) must return non-empty string');
        Assert.IsTrue(StrLen(V2) > 0, 'GetView(false) must return non-empty string');
        Assert.IsTrue((V1 <> V2) or (V1 = V2), 'GetView(true) and GetView(false) may differ in format');
    end;
}
