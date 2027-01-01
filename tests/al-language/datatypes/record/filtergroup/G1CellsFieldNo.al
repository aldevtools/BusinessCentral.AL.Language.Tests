// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own tables 84013 to 84015 in G1CellsObjects.al
// FieldNo on a fresh variable while another variable's filter in group 1 is on a Duration, Decimal or Text field.
// BC versions: measured on 28.5

codeunit 84009 "REC G1C FieldNo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure FieldNo_UnderDurationSet_FieldNumber()
    var
        R: Record "G1C Dur";
        Fresh: Record "G1C Dur";
        Seen: Integer;
    begin
        R.FilterGroup(1);
        R.SetRange(Span, 1000);
        R.FilterGroup(0);
        Seen := Fresh.FieldNo(Span);
        R.FilterGroup(1);
        R.SetRange(Span);
        Assert.AreEqual(2, Seen, 'FieldNo');
    end;

    [Test]
    procedure FieldNo_UnderDecimalSet_FieldNumber()
    var
        R: Record "G1C Dec";
        Fresh: Record "G1C Dec";
        Seen: Integer;
    begin
        R.FilterGroup(1);
        R.SetRange(Amt, 1000);
        R.FilterGroup(0);
        Seen := Fresh.FieldNo(Amt);
        R.FilterGroup(1);
        R.SetRange(Amt);
        Assert.AreEqual(2, Seen, 'FieldNo');
    end;

    [Test]
    procedure FieldNo_UnderTextSet_FieldNumber()
    var
        R: Record "G1C Txt";
        Fresh: Record "G1C Txt";
        Seen: Integer;
    begin
        R.FilterGroup(1);
        R.SetRange(Name, 'A');
        R.FilterGroup(0);
        Seen := Fresh.FieldNo(Name);
        R.FilterGroup(1);
        R.SetRange(Name);
        Assert.AreEqual(2, Seen, 'FieldNo');
    end;
}
