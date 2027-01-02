// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testpart/testpart-getfield-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; BC versions: 27.5+
//
// Area: what TestPart.GetField finds by a control's id in a ListPart that a List, a ListPlus and a Worksheet show, and what the calls on it
// answer. GetFieldByControlId.al has the same for a ListPart in a Card and in a Document.
// Result: the host kind changes nothing.
// local object: the page types of the hosts and the containers of the part are what is under test
table 70248 "TP GetField Part Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Price; Decimal) { Caption = 'Unit Price'; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 70248 "TP GetField Part"
{
    PageType = ListPart;
    SourceTable = "TP GetField Part Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."No.") { }
            }
            group(General)
            {
                field(RowName; Rec.Name) { }
                field(RowPrice; Rec.Price) { }
                field(Variable; VarText) { Caption = 'Var Text'; }
                label(Info) { Caption = 'Info'; }
                field(Hidden; Rec.Name) { Visible = false; }
            }
            cuegroup(Cues)
            {
                field(CueName; Rec.Name) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarText := 'G-' + Rec."No.";
    end;

    var
        VarText: Text[30];
}

page 70249 "TP GetField List Host"
{
    PageType = List;
    SourceTable = "TP GetField Part Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "TP GetField Part") { }
        }
    }
}

page 70250 "TP GetField ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "TP GetField Part Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "TP GetField Part") { }
        }
    }
}

page 70251 "TP GetField Worksheet Host"
{
    PageType = Worksheet;
    SourceTable = "TP GetField Part Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "TP GetField Part") { }
        }
    }
}

codeunit 70248 "TP GetField Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "TP GetField Part Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'Alpha';
        Row.Price := 1.5;
        Row.Insert();
    end;

    // The read-only calls on a Decimal control, a variable and a label of the ListPart, by the id.
    [Test]
    procedure ListHost_ReadsById()
    var
        Pg: TestPage "TP GetField List Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Shown += Format(Pg.Lines.GetField(1755070387).Visible()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).Enabled()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).Editable()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).AsDecimal()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).HideValue()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).ShowMandatory()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).ValidationErrorCount()) + '/';
        Shown += Pg.Lines.GetField(1755070387).Caption() + '/';
        Shown += Pg.Lines.GetField(1755070387).Value() + '/';
        Shown += Pg.Lines.GetField(2077794446).Caption() + '/';
        Shown += Pg.Lines.GetField(2077794446).Value() + '/';
        Shown += Pg.Lines.GetField(63136426).Value() + '/';
        Pg.Close();
        Assert.AreEqual(
            'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Info/',
            Shown, 'ReadsById');
    end;

    // The read-only calls on a Decimal control, a variable and a label of the ListPart, by the name.
    [Test]
    procedure ListHost_ReadsByName()
    var
        Pg: TestPage "TP GetField List Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Shown += Format(Pg.Lines.RowPrice.Visible()) + '/';
        Shown += Format(Pg.Lines.RowPrice.Enabled()) + '/';
        Shown += Format(Pg.Lines.RowPrice.Editable()) + '/';
        Shown += Format(Pg.Lines.RowPrice.AsDecimal()) + '/';
        Shown += Format(Pg.Lines.RowPrice.HideValue()) + '/';
        Shown += Format(Pg.Lines.RowPrice.ShowMandatory()) + '/';
        Shown += Format(Pg.Lines.RowPrice.ValidationErrorCount()) + '/';
        Shown += Pg.Lines.RowPrice.Caption() + '/';
        Shown += Pg.Lines.RowPrice.Value() + '/';
        Shown += Pg.Lines.Variable.Caption() + '/';
        Shown += Pg.Lines.Variable.Value() + '/';
        Shown += Pg.Lines.Info.Value() + '/';
        Pg.Close();
        Assert.AreEqual(
            'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Info/',
            Shown, 'ReadsByName');
    end;

    // SetValue by the id: the control by its name shows the value, and Close saves it.
    [Test]
    procedure ListHost_SetValueById()
    var
        Pg: TestPage "TP GetField List Host";
        Row: Record "TP GetField Part Row";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lines.GetField(1642429927).SetValue('Zed');
        Shown := Pg.Lines.RowName.Value() + '/';
        Pg.Close();
        Row.Get('R1');
        Shown += Row.Name;
        Assert.AreEqual(
            'Zed/Zed',
            Shown, 'SetValueById');
    end;

    // A control in a cuegroup, the cuegroup, then a hidden field, a group, the repeater and the part, which GetField does not find.
    [Test]
    procedure ListHost_OtherIds()
    var
        Pg: TestPage "TP GetField List Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        Shown += ReadList(Pg, 481007448) + '/';
        Shown += ReadList(Pg, 1061090876) + '/';
        Shown += ReadList(Pg, 1797837166) + '/';
        Shown += ReadList(Pg, 248050866) + '/';
        Shown += ReadList(Pg, 340083467) + '/';
        Shown += ReadList(Pg, 1565373208) + '/';
        Pg.Close();
        Assert.AreEqual(
            '0//error TestFieldNotFound: The field with ID = 1797837166 is not found on the page./error TestFieldNotFound: The field with ID = 248050866 is not found on the page./error TestFieldNotFound: The field with ID = 340083467 is not found on the page./error TestFieldNotFound: The field with ID = 1565373208 is not found on the page./',
            Shown, 'OtherIds');
    end;

    // The read-only calls on a Decimal control, a variable and a label of the ListPart, by the id.
    [Test]
    procedure ListPlusHost_ReadsById()
    var
        Pg: TestPage "TP GetField ListPlus Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Shown += Format(Pg.Lines.GetField(1755070387).Visible()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).Enabled()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).Editable()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).AsDecimal()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).HideValue()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).ShowMandatory()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).ValidationErrorCount()) + '/';
        Shown += Pg.Lines.GetField(1755070387).Caption() + '/';
        Shown += Pg.Lines.GetField(1755070387).Value() + '/';
        Shown += Pg.Lines.GetField(2077794446).Caption() + '/';
        Shown += Pg.Lines.GetField(2077794446).Value() + '/';
        Shown += Pg.Lines.GetField(63136426).Value() + '/';
        Pg.Close();
        Assert.AreEqual(
            'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Info/',
            Shown, 'ReadsById');
    end;

    // The read-only calls on a Decimal control, a variable and a label of the ListPart, by the name.
    [Test]
    procedure ListPlusHost_ReadsByName()
    var
        Pg: TestPage "TP GetField ListPlus Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Shown += Format(Pg.Lines.RowPrice.Visible()) + '/';
        Shown += Format(Pg.Lines.RowPrice.Enabled()) + '/';
        Shown += Format(Pg.Lines.RowPrice.Editable()) + '/';
        Shown += Format(Pg.Lines.RowPrice.AsDecimal()) + '/';
        Shown += Format(Pg.Lines.RowPrice.HideValue()) + '/';
        Shown += Format(Pg.Lines.RowPrice.ShowMandatory()) + '/';
        Shown += Format(Pg.Lines.RowPrice.ValidationErrorCount()) + '/';
        Shown += Pg.Lines.RowPrice.Caption() + '/';
        Shown += Pg.Lines.RowPrice.Value() + '/';
        Shown += Pg.Lines.Variable.Caption() + '/';
        Shown += Pg.Lines.Variable.Value() + '/';
        Shown += Pg.Lines.Info.Value() + '/';
        Pg.Close();
        Assert.AreEqual(
            'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Info/',
            Shown, 'ReadsByName');
    end;

    // SetValue by the id: the control by its name shows the value, and Close saves it.
    [Test]
    procedure ListPlusHost_SetValueById()
    var
        Pg: TestPage "TP GetField ListPlus Host";
        Row: Record "TP GetField Part Row";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lines.GetField(1642429927).SetValue('Zed');
        Shown := Pg.Lines.RowName.Value() + '/';
        Pg.Close();
        Row.Get('R1');
        Shown += Row.Name;
        Assert.AreEqual(
            'Zed/Zed',
            Shown, 'SetValueById');
    end;

    // A control in a cuegroup, the cuegroup, then a hidden field, a group, the repeater and the part, which GetField does not find.
    [Test]
    procedure ListPlusHost_OtherIds()
    var
        Pg: TestPage "TP GetField ListPlus Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        Shown += ReadListPlus(Pg, 481007448) + '/';
        Shown += ReadListPlus(Pg, 1061090876) + '/';
        Shown += ReadListPlus(Pg, 1797837166) + '/';
        Shown += ReadListPlus(Pg, 248050866) + '/';
        Shown += ReadListPlus(Pg, 340083467) + '/';
        Shown += ReadListPlus(Pg, 584610552) + '/';
        Pg.Close();
        Assert.AreEqual(
            '0//error TestFieldNotFound: The field with ID = 1797837166 is not found on the page./error TestFieldNotFound: The field with ID = 248050866 is not found on the page./error TestFieldNotFound: The field with ID = 340083467 is not found on the page./error TestFieldNotFound: The field with ID = 584610552 is not found on the page./',
            Shown, 'OtherIds');
    end;

    // The read-only calls on a Decimal control, a variable and a label of the ListPart, by the id.
    [Test]
    procedure WorksheetHost_ReadsById()
    var
        Pg: TestPage "TP GetField Worksheet Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Shown += Format(Pg.Lines.GetField(1755070387).Visible()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).Enabled()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).Editable()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).AsDecimal()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).HideValue()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).ShowMandatory()) + '/';
        Shown += Format(Pg.Lines.GetField(1755070387).ValidationErrorCount()) + '/';
        Shown += Pg.Lines.GetField(1755070387).Caption() + '/';
        Shown += Pg.Lines.GetField(1755070387).Value() + '/';
        Shown += Pg.Lines.GetField(2077794446).Caption() + '/';
        Shown += Pg.Lines.GetField(2077794446).Value() + '/';
        Shown += Pg.Lines.GetField(63136426).Value() + '/';
        Pg.Close();
        Assert.AreEqual(
            'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Info/',
            Shown, 'ReadsById');
    end;

    // The read-only calls on a Decimal control, a variable and a label of the ListPart, by the name.
    [Test]
    procedure WorksheetHost_ReadsByName()
    var
        Pg: TestPage "TP GetField Worksheet Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Shown += Format(Pg.Lines.RowPrice.Visible()) + '/';
        Shown += Format(Pg.Lines.RowPrice.Enabled()) + '/';
        Shown += Format(Pg.Lines.RowPrice.Editable()) + '/';
        Shown += Format(Pg.Lines.RowPrice.AsDecimal()) + '/';
        Shown += Format(Pg.Lines.RowPrice.HideValue()) + '/';
        Shown += Format(Pg.Lines.RowPrice.ShowMandatory()) + '/';
        Shown += Format(Pg.Lines.RowPrice.ValidationErrorCount()) + '/';
        Shown += Pg.Lines.RowPrice.Caption() + '/';
        Shown += Pg.Lines.RowPrice.Value() + '/';
        Shown += Pg.Lines.Variable.Caption() + '/';
        Shown += Pg.Lines.Variable.Value() + '/';
        Shown += Pg.Lines.Info.Value() + '/';
        Pg.Close();
        Assert.AreEqual(
            'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Info/',
            Shown, 'ReadsByName');
    end;

    // SetValue by the id: the control by its name shows the value, and Close saves it.
    [Test]
    procedure WorksheetHost_SetValueById()
    var
        Pg: TestPage "TP GetField Worksheet Host";
        Row: Record "TP GetField Part Row";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lines.GetField(1642429927).SetValue('Zed');
        Shown := Pg.Lines.RowName.Value() + '/';
        Pg.Close();
        Row.Get('R1');
        Shown += Row.Name;
        Assert.AreEqual(
            'Zed/Zed',
            Shown, 'SetValueById');
    end;

    // A control in a cuegroup, the cuegroup, then a hidden field, a group, the repeater and the part, which GetField does not find.
    [Test]
    procedure WorksheetHost_OtherIds()
    var
        Pg: TestPage "TP GetField Worksheet Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        Shown += ReadWorksheet(Pg, 481007448) + '/';
        Shown += ReadWorksheet(Pg, 1061090876) + '/';
        Shown += ReadWorksheet(Pg, 1797837166) + '/';
        Shown += ReadWorksheet(Pg, 248050866) + '/';
        Shown += ReadWorksheet(Pg, 340083467) + '/';
        Shown += ReadWorksheet(Pg, 1864964233) + '/';
        Pg.Close();
        Assert.AreEqual(
            '0//error TestFieldNotFound: The field with ID = 1797837166 is not found on the page./error TestFieldNotFound: The field with ID = 248050866 is not found on the page./error TestFieldNotFound: The field with ID = 340083467 is not found on the page./error TestFieldNotFound: The field with ID = 1864964233 is not found on the page./',
            Shown, 'OtherIds');
    end;

    [TryFunction]
    local procedure TryList(var Pg: TestPage "TP GetField List Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Lines.GetField(Id).Value();
    end;

    local procedure ReadList(var Pg: TestPage "TP GetField List Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryList(Pg, Id, Shown) then
            exit(Shown);
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryListPlus(var Pg: TestPage "TP GetField ListPlus Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Lines.GetField(Id).Value();
    end;

    local procedure ReadListPlus(var Pg: TestPage "TP GetField ListPlus Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryListPlus(Pg, Id, Shown) then
            exit(Shown);
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryWorksheet(var Pg: TestPage "TP GetField Worksheet Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Lines.GetField(Id).Value();
    end;

    local procedure ReadWorksheet(var Pg: TestPage "TP GetField Worksheet Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryWorksheet(Pg, Id, Shown) then
            exit(Shown);
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;
}
