// Host moves while a part holds an entry too long for its field, and a ConfirmationDialog opened by the code of a
// page handler (al-runner 11383). A GoToKey or GoToRecord past the next row raises a CLR exception on a Card and on a
// Document host, so only the List host has those two.

codeunit 90889 "LT OVN Move Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Seed()
    var
        H: Record "LT OVM Head";
        L: Record "LT OVM Line";
        N: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to 3 do begin
            H."No." := 'H' + Format(N);
            H.Insert();
            L.Doc := H."No.";
            L.LineNo := 1;
            L.T := 'a' + Format(N);
            L.Insert();
        end;
        Commit();
    end;

    [Test]
    procedure Card_ToRec1()
    var
        P: TestPage "LT OVM Card";
        H: Record "LT OVM Head";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        H.Get('H1'); P.GoToRecord(H);
        Assert.AreEqual('', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H1', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        asserterror P.Close();
        Assert.ExpectedError('The length of the string is 4');
    end;

    [Test]
    procedure Card_ToKey2()
    var
        P: TestPage "LT OVM Card";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.GoToKey('H2');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H2', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Card_FiltAway()
    var
        P: TestPage "LT OVM Card";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'H3');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H3', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Card_FiltKeep()
    var
        P: TestPage "LT OVM Card";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'H1|H2');
        Assert.AreEqual('', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H1', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        asserterror P.Close();
        Assert.ExpectedError('The length of the string is 4');
    end;

    [Test]
    procedure Card_FiltNone()
    var
        P: TestPage "LT OVM Card";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'ZZ');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Card_Next()
    var
        P: TestPage "LT OVM Card";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Next();
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H2', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Document_ToRec1()
    var
        P: TestPage "LT OVM Document";
        H: Record "LT OVM Head";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        H.Get('H1'); P.GoToRecord(H);
        Assert.AreEqual('', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H1', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        asserterror P.Close();
        Assert.ExpectedError('The length of the string is 4');
    end;

    [Test]
    procedure Document_ToKey2()
    var
        P: TestPage "LT OVM Document";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.GoToKey('H2');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H2', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Document_FiltAway()
    var
        P: TestPage "LT OVM Document";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'H3');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H3', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Document_FiltKeep()
    var
        P: TestPage "LT OVM Document";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'H1|H2');
        Assert.AreEqual('', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H1', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        asserterror P.Close();
        Assert.ExpectedError('The length of the string is 4');
    end;

    [Test]
    procedure Document_FiltNone()
    var
        P: TestPage "LT OVM Document";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'ZZ');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure Document_Next()
    var
        P: TestPage "LT OVM Document";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Next();
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H2', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure List_ToRec1()
    var
        P: TestPage "LT OVM List";
        H: Record "LT OVM Head";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        H.Get('H1'); P.GoToRecord(H);
        Assert.AreEqual('', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H1', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        asserterror P.Close();
        Assert.ExpectedError('The length of the string is 4');
    end;

    [Test]
    procedure List_ToKey2()
    var
        P: TestPage "LT OVM List";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.GoToKey('H2');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H2', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure List_FiltAway()
    var
        P: TestPage "LT OVM List";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'H3');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H3', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure List_FiltKeep()
    var
        P: TestPage "LT OVM List";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'H1|H2');
        Assert.AreEqual('', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H1', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        asserterror P.Close();
        Assert.ExpectedError('The length of the string is 4');
    end;

    [Test]
    procedure List_FiltNone()
    var
        P: TestPage "LT OVM List";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Filter.SetFilter("No.", 'ZZ');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure List_Next()
    var
        P: TestPage "LT OVM List";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.Next();
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H2', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure List_ToRec3()
    var
        P: TestPage "LT OVM List";
        H: Record "LT OVM Head";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        H.Get('H3'); P.GoToRecord(H);
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H3', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;

    [Test]
    procedure List_ToKey3()
    var
        P: TestPage "LT OVM List";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.T.SetValue('abcd');
        ClearLastError();
        P.GoToKey('H3');
        Assert.AreEqual('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', GetLastErrorText(), 'error after the move');
        Assert.AreEqual('H3', P."No.".Value(), 'host row');
        Assert.AreEqual('abcd', P.Lines.T.Value(), 'part value');
        P.Close();
    end;
}

codeunit 90890 "LT OVN Handler Dlg Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Kind: Integer;

    local procedure Seed()
    var
        R: Record "LT OVM Row";
    begin
        R.DeleteAll();
        R."No." := 'B1';
        R.Insert();
        R."No." := 'B2';
        R.Insert();
        Commit();
    end;

    local procedure Rows(): Integer
    var
        R: Record "LT OVM Row";
    begin
        exit(R.Count());
    end;

    local procedure Run(RunKind: Integer)
    var
        Outer: Page "LT OVM Outer";
    begin
        Seed();
        Kind := RunKind;
        Outer.RunModal();
    end;

    [ModalPageHandler]
    procedure OuterHandler(var Outer: TestPage "LT OVM Outer")
    var
        D: TestPage "LT OVM Dlg";
    begin
        D.OpenNew();
        if Kind in [1, 3] then
            D."No.".SetValue('N1');
        if Kind in [1, 2] then
            D.T.SetValue('ab')
        else
            D.T.SetValue('abcd');
        if Kind <> 4 then
            D.C.SetValue('x');
        Assert.AreEqual(2, Rows(), 'rows after the second control');
        if Kind in [1, 2] then begin
            D.Close();
            Assert.AreEqual(2, Rows(), 'rows after Close');
        end else begin
            asserterror D.Close();
            Assert.ExpectedError('The length of the string is 4');
        end;
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Handler_Valid()
    begin
        Run(1);
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Handler_ValidNoKey()
    begin
        Run(2);
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Handler_Held()
    begin
        Run(3);
    end;

    [Test]
    [HandlerFunctions('OuterHandler')]
    procedure Handler_HeldOnly()
    begin
        Run(4);
    end;
}

table 90908 "LT OVM Head"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 90909 "LT OVM Line"
{
    fields
    {
        field(1; Doc; Code[10]) { }
        field(2; LineNo; Integer) { }
        field(3; T; Text[2]) { }
    }
    keys { key(PK; Doc, LineNo) { Clustered = true; } }
}

table 90910 "LT OVM Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; T; Text[2]) { }
        field(3; C; Code[2]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 90915 "LT OVM Lines"
{
    PageType = ListPart;
    SourceTable = "LT OVM Line";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(T; Rec.T) { ApplicationArea = All; }
            }
        }
    }
}

page 90916 "LT OVM Card"
{
    PageType = Card;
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

page 90917 "LT OVM Document"
{
    PageType = Document;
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

page 90918 "LT OVM List"
{
    PageType = List;
    SourceTable = "LT OVM Head";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }
        }
    }
}

page 90919 "LT OVM Dlg"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVM Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(T; Rec.T) { ApplicationArea = All; }
            field(C; Rec.C) { ApplicationArea = All; }
        }
    }
}

page 90920 "LT OVM Outer"
{
    PageType = Card;

    layout
    {
        area(Content) { }
    }
}
