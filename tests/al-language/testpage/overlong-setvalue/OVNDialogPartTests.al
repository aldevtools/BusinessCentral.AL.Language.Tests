// An entry too long for its field on a part of a ConfirmationDialog (al-runner 11383): Close raises the length message
// alone. Objects: OVNMoveTests.al.

page 90921 "LT OVM Part Dlg"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVM Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }
        }
    }
}

codeunit 90892 "LT OVN Dialog Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Seed()
    var
        H: Record "LT OVM Head";
        L: Record "LT OVM Line";
    begin
        H.DeleteAll();
        L.DeleteAll();
        H."No." := 'B1';
        H.Insert();
        H."No." := 'B2';
        H.Insert();
        Commit();
    end;

    local procedure SetAndClose()
    var
        D: TestPage "LT OVM Part Dlg";
        L: Record "LT OVM Line";
    begin
        D.OpenNew();
        D."No.".SetValue('N1');
        D.Lines.T.SetValue('abcd');
        Assert.AreEqual('', GetLastErrorText(), 'error at SetValue');
        Assert.AreEqual(0, L.Count(), 'part rows');
        asserterror D.Close();
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error at Close');
        Assert.AreEqual('TestWrapped', GetLastErrorCode(), 'error code at Close');
    end;

    [Test]
    procedure Direct5()
    begin
        Seed();
        SetAndClose();
    end;

    [ModalPageHandler]
    procedure OuterHandler(var Outer: TestPage "LT OVM Outer")
    begin
        SetAndClose();
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Handled5()
    var
        Outer: Page "LT OVM Outer";
    begin
        Seed();
        Outer.RunModal();
    end;
}
