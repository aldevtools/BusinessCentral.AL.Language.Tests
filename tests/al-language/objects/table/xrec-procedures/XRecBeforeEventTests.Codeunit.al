// al-runner issue 10591: a subscriber of the table's OnBeforeValidateEvent calls a table procedure that reads xRec, in a Validate
// from the test (B1) and in one that another field's OnValidate starts (B2). xRec holds the value before the Validate.
// Values measured on BC 28.5 only.
codeunit 88006 "LT XBE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure B1_ValidateFromTest()
    var
        Line: Record "LT XBE Line";
    begin
        Prepare(Line);
        Line.Validate(Quantity, 7);
        Check(Line);
    end;

    [Test]
    procedure B2_ValidateFromAnotherFieldTrigger()
    var
        Line: Record "LT XBE Line";
    begin
        Prepare(Line);
        Line.Validate("Unit Code", 'PCS');
        Check(Line);
    end;

    local procedure Prepare(var Line: Record "LT XBE Line")
    begin
        Line.DeleteAll();
        Line.Init();
        Line."Entry No." := 1;
        Line.Quantity := 5;
        Line.Insert();
    end;

    local procedure Check(Line: Record "LT XBE Line")
    begin
        Assert.AreEqual(5, Line."Seen xRec Quantity", 'xRec.Quantity in the table procedure');
    end;
}
