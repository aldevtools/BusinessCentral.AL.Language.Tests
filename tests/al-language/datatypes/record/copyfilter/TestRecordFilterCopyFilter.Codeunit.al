codeunit 56535 "Test Record Filter CopyFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_CopyFilter_CopiesFilterToAnotherField()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        Filter1: Text;
        Filter2: Text;
    begin
        Initialize();
        Rec1.SetRange("Entry No.", 1, 5);
        Rec1.CopyFilter("Entry No.", Rec2."Entry No.");
        Filter1 := Rec1.GetFilter("Entry No.");
        Filter2 := Rec2.GetFilter("Entry No.");
        Assert.AreEqual(Filter1, Filter2, 'CopyFilter should copy filter string from source to target field');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
