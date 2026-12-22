// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-editable-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test (page type, properties, triggers and extensions are what each row measures), their
//   table and launcher pages; the tests commit.
// Probe (al-runner issues 10768, 10770, 10776): what a page shows and allows in each way of opening it.
// Axes: StandardDialog, NavigatePage, Worksheet x an empty table (OpenNew, OpenEdit) x SetValue after OpenView.
// Each row is one Assert: pe = TestPage.Editable, no = "No.", nameE/noteE = Editable of the Name field and of the field bound
// to a page variable, cap = Caption, rows = records in the table. Measured on BC 28.5.
// No handler name here starts with another name of the same HandlerFunctions list: with 'H_List,H_Doc,H_ListPlus' BC 28.5
// passed all three rows' Asserts, then failed the test with "The following UI handlers were not executed: lus".

table 75006 "PAG OMe Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 75119 "PAG OMe Dlg"
{
    PageType = StandardDialog;
    SourceTable = "PAG OMe Row";
    layout { area(Content) { group(G) { field("No."; Rec."No.") { ApplicationArea = All; }
        field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Note := 'NEW'; end;
    var Note: Text[30];
}

page 75120 "PAG OMe Nav"
{
    PageType = NavigatePage;
    SourceTable = "PAG OMe Row";
    layout { area(Content) { group(G) { field("No."; Rec."No.") { ApplicationArea = All; }
        field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Note := 'NEW'; end;
    var Note: Text[30];
}

page 75121 "PAG OMe Wksh"
{
    PageType = Worksheet;
    SourceTable = "PAG OMe Row";
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; }
        field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Note := 'NEW'; end;
    var Note: Text[30];
}

codeunit 75002 "PAG OMe EmptyAndView"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        Saw: Text;

    [Test]
    procedure OpenNewAndOpenEdit_EmptyTable_DialogAndNavigatePage()
    begin
        Row_Empty_OpenNew_Dlg();
        Row_Empty_OpenEdit_Dlg();
        Row_Empty_OpenNew_Nav();
        Row_Empty_OpenEdit_Nav();
    end;

    [Test]
    procedure SetValue_AfterOpenView_DialogNavigatePageAndWorksheet()
    begin
        Row_Set_OpenView_Dlg();
        Row_Set_OpenView_Nav();
        Row_Set_OpenView_Wksh();
    end;

    local procedure Row_Empty_OpenNew_Dlg()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Dlg";
    begin
        asserterror
        begin
        Saw := '';
        Row.DeleteAll();
        P.OpenNew();
        S('pe', P.Editable()); S('note', P.NoteF.Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption());
        P."No.".SetValue('K1'); P.NameF.SetValue('N'); P.Close();
        S('rows', Row.Count());
        end;
        Saw := GetLastErrorText();
        Assert.AreEqual('The row does not exist on the TestPage.', Saw, 'Empty_OpenNew_Dlg');
    end;

    local procedure Row_Empty_OpenEdit_Dlg()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Dlg";
    begin
        asserterror
        begin
        Saw := '';
        Row.DeleteAll();
        P.OpenEdit();
        S('pe', P.Editable()); S('note', P.NoteF.Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption());
        P."No.".SetValue('K1'); P.NameF.SetValue('N'); P.Close();
        S('rows', Row.Count());
        end;
        Saw := GetLastErrorText();
        Assert.AreEqual('The row does not exist on the TestPage.', Saw, 'Empty_OpenEdit_Dlg');
    end;

    local procedure Row_Empty_OpenNew_Nav()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Nav";
    begin
        asserterror
        begin
        Saw := '';
        Row.DeleteAll();
        P.OpenNew();
        S('pe', P.Editable()); S('note', P.NoteF.Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption());
        P."No.".SetValue('K1'); P.NameF.SetValue('N'); P.Close();
        S('rows', Row.Count());
        end;
        Saw := GetLastErrorText();
        Assert.AreEqual('The row does not exist on the TestPage.', Saw, 'Empty_OpenNew_Nav');
    end;

    local procedure Row_Empty_OpenEdit_Nav()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Nav";
    begin
        asserterror
        begin
        Saw := '';
        Row.DeleteAll();
        P.OpenEdit();
        S('pe', P.Editable()); S('note', P.NoteF.Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption());
        P."No.".SetValue('K1'); P.NameF.SetValue('N'); P.Close();
        S('rows', Row.Count());
        end;
        Saw := GetLastErrorText();
        Assert.AreEqual('The row does not exist on the TestPage.', Saw, 'Empty_OpenEdit_Nav');
    end;

    local procedure Row_Set_OpenView_Dlg()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Dlg";
    begin
        Saw := '';
        Row.DeleteAll(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert();
        P.OpenView();
        P.NameF.SetValue('Changed'); S('val', P.NameF.Value()); P.Close();
        Row.Get('R1'); S('stored', Row.Name); S('rows', Row.Count());
        Assert.AreEqual('val=Changed;stored=Changed;rows=1;', Saw, 'Set_OpenView_Dlg');
    end;

    local procedure Row_Set_OpenView_Nav()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Nav";
    begin
        Saw := '';
        Row.DeleteAll(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert();
        P.OpenView();
        P.NameF.SetValue('Changed'); S('val', P.NameF.Value()); P.Close();
        Row.Get('R1'); S('stored', Row.Name); S('rows', Row.Count());
        Assert.AreEqual('val=Changed;stored=Changed;rows=1;', Saw, 'Set_OpenView_Nav');
    end;

    local procedure Row_Set_OpenView_Wksh()
    var Row: Record "PAG OMe Row"; P: TestPage "PAG OMe Wksh";
    begin
        Saw := '';
        Row.DeleteAll(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert();
        P.OpenView();
        P.NameF.SetValue('Changed'); S('val', P.NameF.Value()); P.Close();
        Row.Get('R1'); S('stored', Row.Name); S('rows', Row.Count());
        Assert.AreEqual('val=Changed;stored=Changed;rows=1;', Saw, 'Set_OpenView_Wksh');
    end;

    local procedure S(What: Text; Value: Variant)
    begin
        Saw += What + '=' + Format(Value) + ';';
    end;
}
