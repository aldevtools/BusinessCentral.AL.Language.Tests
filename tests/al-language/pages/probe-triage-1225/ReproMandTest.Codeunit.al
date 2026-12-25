codeunit 99948 "Repro Show Mandatory Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure TheCodeIsMarkedWhenTheRowNeedsIt()
    var
        MandCard: TestPage "Repro Mand Card";
    begin
        AddRow('NEEDS', true);
        MandCard.OpenEdit();
        MandCard.GoToKey('NEEDS');

        Assert.IsTrue(MandCard."Extra Code".ShowMandatory(), 'ShowMandatory');
    end;

    [Test]
    procedure TheCodeIsNotMarkedWhenTheRowDoesNotNeedIt()
    var
        MandCard: TestPage "Repro Mand Card";
    begin
        AddRow('PLAIN', false);
        MandCard.OpenEdit();
        MandCard.GoToKey('PLAIN');

        Assert.IsFalse(MandCard."Extra Code".ShowMandatory(), 'ShowMandatory');
    end;

    local procedure AddRow(No: Code[20]; NeedsCode: Boolean)
    var
        Row: Record "Repro Mand Row";
    begin
        Row.Init();
        Row."No." := No;
        Row."Needs Code" := NeedsCode;
        Row.Insert();
    end;
}
