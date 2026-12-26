// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 56830 to 56832, codeunits 97612 (walker) and 97613 (tests), pages 56830 to 56836
// local object: what a part with a link from a sibling part (Provider) reads, and what its host's close reads, after a value
//   typed into an unlinked moved-Rec ListPart that supplies the linked field.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8, HIGH 2): PartOpenOnMovedRecCalls.al measured a value typed
//   into an editable moved-Rec part of a host with no other part (OpenEdit_NoAsk_PartSetValue_ThenClose). This file measures the
//   same SetValue (Lines.Note.SetValue('X'), then Close) on a ListPlus host opened by OpenEdit whose part Lines (a ListPart over a
//   temporary source without a link, rows 1 to 30, OnOpenPage gets row 2, an editable Note without OnValidate) has a sibling Dep
//   (a ListPart over a stored table, rows 1 and 2 with Note blank, rows 3 and 4 with Note X):
//   - B1 no sibling (control);
//   - B2 Dep with SubPageLink Note = field(Note) and Provider = Lines;
//   - B3 Dep with SubPageLink "No." = field("No.") and Provider = Lines (a field other than the one typed into);
//   - B4 as B2 with Dep hidden: Visible = false (B4a) and a Visible expression that is false (B4b).
//   Log: O<n> where Lines' OnOpenPage left Rec, P<n> for each OnAfterGetRecord of Lines, DO for the OnOpenPage of Dep and D<n> for
//   each OnAfterGetRecord of Dep. Each test opens the host once and closes it (a warm open), then observes Lines' row and the log
//   of the second open, the row, its Note and the log of SetValue, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): SetValue reads nothing more of Lines. Dep linked on the typed field through
//   Provider reads again (D3;D4;D3;); Dep linked on another field reads nothing. Dep with Visible = false never opens; Dep
//   whose Visible expression is false opens and reads as a visible one. The close reads Lines' row (P2;) in every cell.
// Not measured: a Dep over a temporary source, a Dep that is not linked to the host's row, two providers, a Note with an OnValidate,
//   other row counts or targets, other host types, OpenView, calls other than SetValue and Close.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 56830 "LT PB Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// The host's rows.
table 56831 "LT PB Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// The rows of the sibling part Dep.
table 56832 "LT PB Dep Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The log (Add, Take) and the setup a test sets for its parts: Rows (N) and Target (K).
codeunit 97612 "LT PB Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
    end;

    // Fills rows 1 to Rows and gets row Target; logs Prefix and the row.
    procedure Fill(var Row: Record "LT PB Seq Row"; Prefix: Text)
    var
        No: Integer;
    begin
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
        Row.Get(TargetNo);
        Add(Prefix + Format(Row."No."));
    end;
}

// The moved-Rec ListPart: OnOpenPage fills rows 1 to Rows and gets row Target; an editable Note without OnValidate.
page 56830 "LT PB Lines Part"
{
    PageType = ListPart;
    SourceTable = "LT PB Seq Row";
    SourceTableTemporary = true;
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Fill(Rec, 'O');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PB Walker";
}

// The sibling ListPart over the stored rows; it logs DO when it opens and D<n> for each row it reads.
page 56831 "LT PB Dep Part"
{
    PageType = ListPart;
    SourceTable = "LT PB Dep Row";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('DO');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('D' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PB Walker";
}

// A ListPlus host of the Lines part that has no sibling (control).
page 56832 "LT PB Host NoDep"
{
    PageType = ListPlus;
    SourceTable = "LT PB Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PB Lines Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the Lines part that has Dep linked on Note through Provider = Lines.
page 56833 "LT PB Host DepNote"
{
    PageType = ListPlus;
    SourceTable = "LT PB Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PB Lines Part") { ApplicationArea = All; }
            part(Dep; "LT PB Dep Part") { ApplicationArea = All; SubPageLink = Note = field(Note); Provider = Lines; }
        }
    }
}

// A ListPlus host of the Lines part that has Dep linked on "No." through Provider = Lines.
page 56834 "LT PB Host DepNo"
{
    PageType = ListPlus;
    SourceTable = "LT PB Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PB Lines Part") { ApplicationArea = All; }
            part(Dep; "LT PB Dep Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); Provider = Lines; }
        }
    }
}

// A ListPlus host of the Lines part that has Dep linked on Note through Provider = Lines with Visible = false.
page 56835 "LT PB Host DepNoteHidden"
{
    PageType = ListPlus;
    SourceTable = "LT PB Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PB Lines Part") { ApplicationArea = All; }
            part(Dep; "LT PB Dep Part") { ApplicationArea = All; SubPageLink = Note = field(Note); Provider = Lines; Visible = false; }
        }
    }
}

// A ListPlus host of the Lines part that has Dep linked on Note through Provider = Lines with a Visible expression that is false.
page 56836 "LT PB Host DepNoteHiddenExpr"
{
    PageType = ListPlus;
    SourceTable = "LT PB Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PB Lines Part") { ApplicationArea = All; }
            part(Dep; "LT PB Dep Part") { ApplicationArea = All; SubPageLink = Note = field(Note); Provider = Lines; Visible = DepVisible; }
        }
    }

    var
        DepVisible: Boolean;
}

codeunit 97613 "LT PB Provider Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PB Walker";

    // Host row A; Dep rows 1 and 2 (Note blank) and 3 and 4 (Note X); the part's setup; an empty log.
    local procedure Initialize()
    var
        HostRow: Record "LT PB Host Row";
        DepRow: Record "LT PB Dep Row";
        No: Integer;
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        for No := 1 to 4 do begin
            DepRow."No." := No;
            if No > 2 then
                DepRow.Note := 'X'
            else
                DepRow.Note := '';
            DepRow.Insert();
        end;
        Walker.Setup(30, 2);
        Walker.Take();
    end;

    // No host row or Dep row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PB Host Row";
        DepRow: Record "LT PB Dep Row";
    begin
        HostRow.DeleteAll();
        DepRow.DeleteAll();
    end;

    // Cell B1: a value typed into Lines' Note on a host that has no sibling (control); then Close.
    [Test]
    procedure OpenEdit_NoDependent_PartSetValue_ThenClose()
    var
        Host: TestPage "LT PB Host NoDep";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Host.Lines.Note.Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', '2|X|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell B2: a value typed into Lines' Note on a host that has Dep linked on Note through Provider = Lines; then Close.
    [Test]
    procedure OpenEdit_DepLinkedOnNote_PartSetValue_ThenClose()
    var
        Host: TestPage "LT PB Host DepNote";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Host.Lines.Note.Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;DO;' + Reads('P', 2, 21) + 'P2;P1;D1;D2;D1;');
        Observer.Expect('setvalue', '2|X|D3;D4;D3;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell B3: a value typed into Lines' Note on a host that has Dep linked on "No." through Provider = Lines; then Close.
    [Test]
    procedure OpenEdit_DepLinkedOnNo_PartSetValue_ThenClose()
    var
        Host: TestPage "LT PB Host DepNo";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Host.Lines.Note.Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;DO;' + Reads('P', 2, 21) + 'P2;P1;D2;');
        Observer.Expect('setvalue', '2|X|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell B4a: a value typed into Lines' Note on a host that has Dep linked on Note through Provider = Lines with Visible = false; then Close.
    [Test]
    procedure OpenEdit_DepLinkedOnNote_VisibleFalse_PartSetValue_ThenClose()
    var
        Host: TestPage "LT PB Host DepNoteHidden";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Host.Lines.Note.Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', '2|X|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell B4b: a value typed into Lines' Note on a host that has Dep linked on Note through Provider = Lines with a Visible expression that is false; then Close.
    [Test]
    procedure OpenEdit_DepLinkedOnNote_VisibleExprFalse_PartSetValue_ThenClose()
    var
        Host: TestPage "LT PB Host DepNoteHiddenExpr";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Host.Lines.Note.Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;DO;' + Reads('P', 2, 21) + 'P2;P1;D1;D2;D1;');
        Observer.Expect('setvalue', '2|X|D3;D4;D3;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    local procedure Reads(Prefix: Text; FromNo: Integer; ToNo: Integer) Log: Text
    var
        No: Integer;
    begin
        if FromNo <= ToNo then
            for No := FromNo to ToNo do
                Log += Prefix + Format(No) + ';'
        else
            for No := FromNo downto ToNo do
                Log += Prefix + Format(No) + ';';
    end;
}
