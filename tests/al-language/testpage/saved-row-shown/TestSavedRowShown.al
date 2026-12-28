// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup
// Area: what a list row shows after the test edited it, a move off the row saved it and a later move came back to it.
//   page kinds: List, Worksheet, ListPart, List with OnFindRecord, List with OnModifyRecord (all with OnAfterGetRecord and without
//     OnAfterGetCurrRecord), List without triggers, List and ListPart with OnFindRecord and a filtered view, List whose
//     OnAfterGetRecord writes a field of Rec; the filtered views leave out a row on each side of the edited one
//   ways off and back: Next/Previous, Previous/Next, First/Next, Last/Previous, GoToRecord/GoToRecord
//   read on every way back: the typed value, a field OnModify wrote, and a FlowField over the typed value
//   beside it: a row that test code changed after the save (also by GoToRecord); the first row, where Previous and First answer
//     without a move; the OnAfterGetRecord calls of the save; CurrPage.SaveRecord in OnValidate
//   not covered: DelayedInsert, rename of the primary key, rows past the first window
// BC versions: 27.5+
// Every expected value was measured on BC 28.5 with the observing form of Probe Observer.

// local object: its OnModify and its FlowField over the same table are under test.
table 95795 "SRS Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Value; Text[20]) { }
        field(3; Note; Text[40]) { }
        field(4; "Same Value"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("SRS Row" where(Value = field(Value)));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    begin
        Note := 'modified ' + Value;
    end;
}

// local object: SingleInstance log of the page triggers under test.
codeunit 95796 "SRS Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// local object: its triggers are under test.
page 95797 "SRS List"
{
    PageType = List;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('read ' + Rec."No." + ' ' + Rec.Value);
    end;

    var
        Log: Codeunit "SRS Log";
}

// local object: its triggers are under test.
page 95798 "SRS Worksheet"
{
    PageType = Worksheet;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('read ' + Rec."No." + ' ' + Rec.Value);
    end;

    var
        Log: Codeunit "SRS Log";
}

// local object: its triggers are under test.
page 95799 "SRS Part"
{
    PageType = ListPart;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('read ' + Rec."No." + ' ' + Rec.Value);
    end;

    var
        Log: Codeunit "SRS Log";
}

// local object: its triggers are under test.
page 95800 "SRS Find"
{
    PageType = List;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('read ' + Rec."No." + ' ' + Rec.Value);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    var
        Log: Codeunit "SRS Log";
}

// local object: its triggers are under test.
page 95801 "SRS Modify"
{
    PageType = List;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('read ' + Rec."No." + ' ' + Rec.Value);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Rec.Value := CopyStr(Rec.Value + ' page', 1, MaxStrLen(Rec.Value));
        exit(true);
    end;

    var
        Log: Codeunit "SRS Log";
}

// local object: its triggers are under test.
page 95802 "SRS Quiet"
{
    PageType = List;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }
}

// local object: its triggers are under test.
page 95803 "SRS SaveRecord"
{
    PageType = List;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('read ' + Rec."No." + ' ' + Rec.Value);
    end;

    var
        Log: Codeunit "SRS Log";
}

// local object: the host of the part under test.
page 95804 "SRS Host"
{
    PageType = Document;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "SRS Part") { ApplicationArea = All; }
        }
    }
}

// local object: its triggers are under test.
page 95806 "SRS Filtered Find"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableView = where(Value = filter(<> 'hidden'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;
}

// local object: its triggers are under test.
page 95807 "SRS Filtered Part"
{
    PageType = ListPart;
    SourceTable = "SRS Row";
    SourceTableView = where(Value = filter(<> 'hidden'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;
}

// local object: the host of the part under test.
page 95808 "SRS Filtered Host"
{
    PageType = Document;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "SRS Filtered Part") { ApplicationArea = All; }
        }
    }
}

// local object: its triggers are under test.
page 95809 "SRS Read Writes"
{
    PageType = List;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Rec.Note := CopyStr('read:' + Rec.Value, 1, MaxStrLen(Rec.Note));
    end;
}

codeunit 95805 "SRS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRS Log";
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "SRS Row";
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
        AddRow('A');
        AddRow('B');
        AddRow('C');
        Log.Take();
    end;

    local procedure AddRow(No: Code[10])
    var
        Row: Record "SRS Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Insert(false);
    end;

    // A row the filtered views leave out; it sorts between two rows they show.
    local procedure AddHiddenRow(No: Code[10])
    var
        Row: Record "SRS Row";
    begin
        AddRow(No);
        Row.Get(No);
        Row.Value := 'hidden';
        Row.Modify(false);
    end;

    local procedure StoredRow(No: Code[10]): Text
    var
        Row: Record "SRS Row";
    begin
        Row.Get(No);
        exit(Row.Value + '|' + Row.Note);
    end;

    [Test]
    procedure SavedRow_List_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List the row left with Next shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a List the row left with Previous shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_FirstNext_ShowsTheStoredRow()
    // CLAIM: on a List the row left with First shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.First();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_LastPrevious_ShowsTheStoredRow()
    // CLAIM: on a List the row left with Last shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Last();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_GoToRecord_ShowsTheStoredRow()
    // CLAIM: on a List the row left with GoToRecord shows what the save stored when GoToRecord comes back to it, FlowField included.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToRecord(Other);
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.GoToRecord(Edited);
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Worksheet_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a Worksheet the row left with Next shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Worksheet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Worksheet_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a Worksheet the row left with Previous shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Worksheet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Worksheet_FirstNext_ShowsTheStoredRow()
    // CLAIM: on a Worksheet the row left with First shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Worksheet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.First();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Worksheet_LastPrevious_ShowsTheStoredRow()
    // CLAIM: on a Worksheet the row left with Last shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Worksheet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Last();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Worksheet_GoToRecord_ShowsTheStoredRow()
    // CLAIM: on a Worksheet the row left with GoToRecord shows what the save stored when GoToRecord comes back to it, FlowField included.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS Worksheet";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToRecord(Other);
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.GoToRecord(Edited);
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a ListPart the row left with Next shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Host";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.Next();
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.Previous();
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a ListPart the row left with Previous shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Host";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.Previous();
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.Next();
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_FirstNext_ShowsTheStoredRow()
    // CLAIM: on a ListPart the row left with First shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Host";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.First();
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.Next();
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_LastPrevious_ShowsTheStoredRow()
    // CLAIM: on a ListPart the row left with Last shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Host";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.Last();
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.Previous();
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_GoToRecord_ShowsTheStoredRow()
    // CLAIM: on a ListPart the row left with GoToRecord shows what the save stored when GoToRecord comes back to it, FlowField included.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS Host";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.GoToRecord(Other);
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.GoToRecord(Edited);
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Find_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with OnFindRecord the row left with Next shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Find";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Find_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a List with OnFindRecord the row left with Previous shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Find";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Find_FirstNext_ShowsTheStoredRow()
    // CLAIM: on a List with OnFindRecord the row left with First shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Find";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.First();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Find_LastPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with OnFindRecord the row left with Last shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Find";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Last();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Find_GoToRecord_ShowsTheStoredRow()
    // CLAIM: on a List with OnFindRecord the row left with GoToRecord shows what the save stored when GoToRecord comes back to it, FlowField included.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS Find";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToRecord(Other);
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.GoToRecord(Edited);
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Modify_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List whose OnModifyRecord changes the row the row left with Next shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Modify";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new page|modified new page|1');
        Observer.Expect('stored', 'new page|modified new page');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Modify_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a List whose OnModifyRecord changes the row the row left with Previous shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Modify";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new page|modified new page|1');
        Observer.Expect('stored', 'new page|modified new page');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Modify_FirstNext_ShowsTheStoredRow()
    // CLAIM: on a List whose OnModifyRecord changes the row the row left with First shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Modify";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.First();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new page|modified new page|1');
        Observer.Expect('stored', 'new page|modified new page');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Modify_LastPrevious_ShowsTheStoredRow()
    // CLAIM: on a List whose OnModifyRecord changes the row the row left with Last shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Modify";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Last();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new page|modified new page|1');
        Observer.Expect('stored', 'new page|modified new page');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Modify_GoToRecord_ShowsTheStoredRow()
    // CLAIM: on a List whose OnModifyRecord changes the row the row left with GoToRecord shows what the save stored when GoToRecord comes back to it, FlowField included.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS Modify";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToRecord(Other);
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.GoToRecord(Edited);
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new page|modified new page|1');
        Observer.Expect('stored', 'new page|modified new page');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List without triggers the row left with Next shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a List without triggers the row left with Previous shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_FirstNext_ShowsTheStoredRow()
    // CLAIM: on a List without triggers the row left with First shows what the save stored when Next comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.First();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_LastPrevious_ShowsTheStoredRow()
    // CLAIM: on a List without triggers the row left with Last shows what the save stored when Previous comes back to it, FlowField included.
    var
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Last();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_GoToRecord_ShowsTheStoredRow()
    // CLAIM: on a List without triggers the row left with GoToRecord shows what the save stored when GoToRecord comes back to it, FlowField included.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToRecord(Other);
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.GoToRecord(Edited);
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ChangedByTestCodeAfterTheSave_ShowsTheSavedRow()
    // CLAIM: the client shows the row it saved, not a later change test code made to the stored row.
    var
        Edited: Record "SRS Row";
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Edited.Get('B');
        Edited.Note := 'by test code';
        Edited.Modify(false);
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_TwoEditedRows_BothShowTheStoredRow()
    // CLAIM: every row that was edited and left shows what its save stored.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('one');
        Rows.Next();
        Rows.Value.SetValue('two');
        Rows.Next();
        Rows.Previous();
        Observer.Observe('second', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('first', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('second', 'B|two|modified two|1');
        Observer.Expect('first', 'A|one|modified one|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ReadsOfTheSave()
    // CLAIM: a move that saves a row the page did not read last runs OnAfterGetRecord for it with the stored values first; coming back runs no trigger.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Observer.Observe('open', Log.Take());
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('typed', Log.Take());
        Rows.Next();
        Observer.Observe('left', Log.Take());
        Rows.Previous();
        Observer.Observe('back', Log.Take());
        Observer.Observe('back row', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('open', 'read A ;read B ;read C ;read A ;');
        Observer.Expect('typed', '');
        Observer.Expect('left', 'read B ;');
        Observer.Expect('back', '');
        Observer.Expect('back row', 'B|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_FirstRow_ReadsOfTheSave()
    // CLAIM: a move that saves the row the page read last reads nothing again.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Observer.Observe('open', Log.Take());
        Rows.Value.SetValue('new');
        Observer.Observe('typed', Log.Take());
        Rows.Next();
        Observer.Observe('left', Log.Take());
        Rows.Previous();
        Observer.Observe('back', Log.Take());
        Observer.Observe('back row', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('open', 'read A ;read B ;read C ;read A ;');
        Observer.Expect('typed', '');
        Observer.Expect('left', '');
        Observer.Expect('back', '');
        Observer.Expect('back row', 'A|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure EditedFirstRow_List_Previous_SavesNothing()
    // CLAIM: Previous on the first row does not leave the row, so the edit is not stored until the next move that does.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('answer', Format(Rows.Previous()));
        Observer.Observe('row', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('A'));
        Rows.Next();
        Observer.Observe('stored after Next', StoredRow('A'));
        Observer.Observe('answer on B', Format(Rows.Previous()));
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('answer', 'No');
        Observer.Expect('row', 'A|new||3');
        Observer.Expect('stored', '|');
        Observer.Expect('stored after Next', 'new|modified new');
        Observer.Expect('answer on B', 'Yes');
        Observer.Expect('back', 'A|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure EditedFirstRow_List_First_SavesNothing()
    // CLAIM: First on the first row does not leave the row, so the edit is not stored until the next move that does.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('answer', Format(Rows.First()));
        Observer.Observe('row', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('A'));
        Rows.Next();
        Observer.Observe('stored after Next', StoredRow('A'));
        Observer.Expect('answer', 'Yes');
        Observer.Expect('row', 'A|new||3');
        Observer.Expect('stored', '|');
        Observer.Expect('stored after Next', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SaveRecordInOnValidate_ShowsTheStoredRow()
    // CLAIM: a row that CurrPage.SaveRecord stored in the control trigger shows the stored value when a move comes back to it.
    var
        Rows: TestPage "SRS SaveRecord";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|3');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FilteredFind_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with a filtered view and OnFindRecord, without row triggers, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Filtered Find";
    begin
        Initialize();
        AddHiddenRow('AH');
        AddHiddenRow('BH');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FilteredFind_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a List with a filtered view and OnFindRecord, without row triggers, the row left with Previous shows what the save stored when Next comes back to it.
    var
        Rows: TestPage "SRS Filtered Find";
    begin
        Initialize();
        AddHiddenRow('AH');
        AddHiddenRow('BH');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FilteredFindPart_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a ListPart with a filtered view and OnFindRecord, without row triggers, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Filtered Host";
    begin
        Initialize();
        AddHiddenRow('AH');
        AddHiddenRow('BH');
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.Next();
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.Previous();
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FilteredFindPart_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a ListPart with a filtered view and OnFindRecord, without row triggers, the row left with Previous shows what the save stored when Next comes back to it.
    var
        Rows: TestPage "SRS Filtered Host";
    begin
        Initialize();
        AddHiddenRow('AH');
        AddHiddenRow('BH');
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Rows.Lines.Previous();
        Observer.Observe('off', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Rows.Lines.Next();
        Observer.Observe('back', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_ReadWritesRec_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List whose OnAfterGetRecord writes a field of Rec, the row left with Next shows the stored value of that field, not the one the trigger writes, when Previous comes back to it.
    var
        Rows: TestPage "SRS Read Writes";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C||read:|3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_ReadWritesRec_PreviousNext_ShowsTheStoredRow()
    // CLAIM: on a List whose OnAfterGetRecord writes a field of Rec, the row left with Previous shows the stored value of that field, not the one the trigger writes, when Next comes back to it.
    var
        Rows: TestPage "SRS Read Writes";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A||read:|3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_ChangedByTestCodeAfterTheSave_Next_ShowsTheSavedRow()
    // CLAIM: on a List without triggers the client shows the row it saved, not a later change test code made to the stored row.
    var
        Edited: Record "SRS Row";
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Edited.Get('B');
        Edited.Note := 'by test code';
        Edited.Modify(false);
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Quiet_ChangedByTestCodeAfterTheSave_GoToRecord_ShowsTheSavedRow()
    // CLAIM: on a List without triggers GoToRecord shows the row the client saved, not a later change test code made to the stored row.
    var
        Edited: Record "SRS Row";
        Other: Record "SRS Row";
        Rows: TestPage "SRS Quiet";
    begin
        Initialize();
        Edited.Get('B');
        Other.Get('A');
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToRecord(Other);
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Edited.Get('B');
        Edited.Note := 'by test code';
        Edited.Modify(false);
        Rows.GoToRecord(Edited);
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('stored', 'new|by test code');
        Observer.Verify();
    end;
}
