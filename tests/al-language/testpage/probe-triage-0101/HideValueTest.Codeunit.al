codeunit 99951 "Repro Hide Value Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure TheQuantityOfTheHeaderRowIsHidden()
    var
        HideList: TestPage "Repro Hide List";
    begin
        Initialize();
        HideList.OpenView();
        Assert.IsTrue(HideList.First(), 'First');
        Assert.IsTrue(HideList.Quantity.HideValue(), 'HideValue of the header row');
    end;

    [Test]
    procedure TheQuantityOfTheOtherRowIsShown()
    var
        HideList: TestPage "Repro Hide List";
    begin
        Initialize();
        HideList.OpenView();
        Assert.IsTrue(HideList.First(), 'First');
        Assert.IsTrue(HideList.Next(), 'Next');
        Assert.IsFalse(HideList.Quantity.HideValue(), 'HideValue of the second row');
    end;

    local procedure Initialize()
    var
        Row: Record "Repro Hide Row";
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row."Is Header" := true;
        Row.Quantity := 0;
        Row.Insert();
        Row."No." := 'B';
        Row."Is Header" := false;
        Row.Quantity := 5;
        Row.Insert();
    end;
}
