// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup, and "SRS Row", "SRS List" of TestSavedRowShown.al
// Area: a list row that the test edited, left (a move saved it) and came back to is used again. TestSavedRowShown.al measures what it shows.
//   what page code sees in Rec and xRec, on a List with OnAfterGetRecord and one without row triggers, each with and without a change
//     of the row by test code before the cursor comes back: a second edit, SetValue of the value from before the first edit, a page action
//   a page action after the save and after a change by test code, with the cursor on the row and off it
//   lists that hold more than one load of rows (45 and 60 rows), opened on their first row and on a row in the middle: back with Next onto
//     the last row held, with Previous onto the top row held, and with First
//   GoToKey off the row and back
//   more page shapes: a temporary source table, ListPlus, OnNextRecord, a view in another key, a descending view, DelayedInsert,
//     InsertAllowed = false, OnAfterGetRecord in a page extension, OnModifyRecord that stores the row itself, a Card with a repeater
//   the first row of a list: its place after the save in a view sorted by the edited field (Previous at once, after a page action, after Last),
//     and a second edit followed by Previous
//   not covered: a part whose host moves or updates in between, Page.RunModal, rename of the primary key
// BC versions: 27.5+
// Every expected value was measured on BC 28.5 with the observing form of Probe Observer.

// local object: a SingleInstance log keeps its state for the session, so this test codeunit has one of its own.
codeunit 93536 "SRS Again Log"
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

// local object: its definition is under test.
page 93521 "SRS Again List"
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
                        Log.Add('validate ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('action ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
        exit(true);
    end;

    var
        Log: Codeunit "SRS Again Log";
        Shown: Text;
}

// local object: its definition is under test.
page 93522 "SRS Again Plain"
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
                        Log.Add('validate ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('action ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
        exit(true);
    end;

    var
        Log: Codeunit "SRS Again Log";
}

// local object: its definition is under test.
page 93523 "SRS Again Find"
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('action ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    var
        Log: Codeunit "SRS Again Log";
        Shown: Text;
}

// local object: its definition is under test.
page 93524 "SRS Again Temp"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableTemporary = true;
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "SRS Row";
    begin
        if Row.FindSet() then
            repeat
                Rec := Row;
                Rec.Insert(false);
            until Row.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its definition is under test.
page 93525 "SRS Again ListPlus"
{
    PageType = ListPlus;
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its definition is under test.
page 93526 "SRS Again FindNext"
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    var
        Shown: Text;
}

// local object: its definition is under test.
page 93527 "SRS Again Key"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableView = sorting(Value, "No.");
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('action ' + Rec.Value + ',' + Rec.Note + '~' + xRec.Value + ',' + xRec.Note);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Log: Codeunit "SRS Again Log";
        Shown: Text;
}

// local object: its definition is under test.
page 93528 "SRS Again Desc"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableView = sorting("No.") order(descending);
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its definition is under test.
page 93529 "SRS Again Delayed"
{
    PageType = List;
    SourceTable = "SRS Row";
    DelayedInsert = true;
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its definition is under test.
page 93530 "SRS Again NoInsert"
{
    PageType = List;
    SourceTable = "SRS Row";
    InsertAllowed = false;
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its page extension is under test.
page 93531 "SRS Again ExtBase"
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

// local object: its definition is under test.
page 93532 "SRS Again ModOwn"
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Rec.Modify(true);
        exit(false);
    end;

    var
        Shown: Text;
}

// local object: its definition is under test.
page 93533 "SRS Again Card"
{
    PageType = Card;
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its OnAfterGetRecord is under test.
pageextension 93534 "SRS Again Ext" extends "SRS Again ExtBase"
{
    trigger OnAfterGetRecord()
    begin
        Reads += 1;
    end;

    var
        Reads: Integer;
}

codeunit 93535 "SRS Again Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRS Again Log";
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

    // Rows A, B, C and then C004 up to the row number given.
    local procedure AddRows(Total: Integer)
    var
        I: Integer;
    begin
        for I := 4 to Total do
            AddRow(RowNo(I));
    end;

    local procedure RowNo(I: Integer): Code[10]
    begin
        if I <= 3 then
            exit(CopyStr('ABC', I, 1));
        exit(CopyStr('C' + Format(1000 + I), 1, 10));
    end;

    local procedure ChangeRow(No: Code[10])
    var
        Row: Record "SRS Row";
    begin
        Row.Get(No);
        Row.Value := 'other';
        Row.Note := 'by test code';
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
    procedure SavedRow_List_SecondEdit_RecAndXRec()
    // CLAIM: on a List with OnAfterGetRecord, a second edit of a row a move saved: Rec and xRec in OnValidate and OnModifyRecord, and the row stored.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('second');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate second,modified new~new,modified new;');
        Observer.Expect('save', 'modify second,modified new~new,modified new;');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_FirstValueTypedAgain_RecAndXRec()
    // CLAIM: on a List with OnAfterGetRecord, SetValue of the value the row had before the first edit: the row is saved with it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate ,modified new~new,modified new;');
        Observer.Expect('save', 'modify ,modified new~new,modified new;');
        Observer.Expect('stored', '|modified ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_Action_RecAndXRec()
    // CLAIM: on a List with OnAfterGetRecord, a page action on a row a move saved: Rec and xRec in OnAction, and the row the page shows after it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Look.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Rows.Next();
        Observer.Observe('back again', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('code when coming back', '');
        Observer.Expect('action', 'action new,modified new~new,modified new;');
        Observer.Expect('after the action', 'B|new|modified new|1|read new');
        Observer.Expect('back again', 'B|new|modified new|1|read new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ChangedByTestCode_SecondEdit_RecAndXRec()
    // CLAIM: on a List with OnAfterGetRecord, a second edit of a row a move saved, after test code changed the stored row: Rec and xRec in OnValidate and OnModifyRecord, and the row stored.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('second');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate second,modified new~new,modified new;');
        Observer.Expect('save', 'modify second,modified new~new,modified new;');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ChangedByTestCode_FirstValueTypedAgain_RecAndXRec()
    // CLAIM: on a List with OnAfterGetRecord, SetValue of the value the row had before the first edit, after test code changed the stored row: the row is saved with it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate ,modified new~new,modified new;');
        Observer.Expect('save', 'modify ,modified new~new,modified new;');
        Observer.Expect('stored', '|modified ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ChangedByTestCode_Action_RecAndXRec()
    // CLAIM: on a List with OnAfterGetRecord, a page action on a row a move saved, after test code changed the stored row: Rec and xRec in OnAction, and the row the page shows after it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Look.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Rows.Next();
        Observer.Observe('back again', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('code when coming back', '');
        Observer.Expect('action', 'action new,modified new~new,modified new;');
        Observer.Expect('after the action', 'B|other|by test code|1|read other');
        Observer.Expect('back again', 'B|other|by test code|1|read other');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ActionOnAnotherRow_ShowsTheStoredRow()
    // CLAIM: on a List with OnAfterGetRecord, a page action on another row reads the rows again: a row test code changed after the save shows the stored row.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Rows.Look.Invoke();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('back', 'B|other|by test code|1|read other');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_GoToKey_ShowsTheStoredRow()
    // CLAIM: on a List with OnAfterGetRecord, GoToKey off the row and back shows what the save stored.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToKey('C');
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.GoToKey('B');
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_SecondEdit_RecAndXRec()
    // CLAIM: on a List without OnAfterGetRecord, a second edit of a row a move saved: Rec and xRec in OnValidate and OnModifyRecord, and the row stored.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('second');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate second,modified new~new,modified new;');
        Observer.Expect('save', 'modify second,modified new~new,modified new;');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_FirstValueTypedAgain_RecAndXRec()
    // CLAIM: on a List without OnAfterGetRecord, SetValue of the value the row had before the first edit: the row is saved with it.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate ,modified new~new,modified new;');
        Observer.Expect('save', 'modify ,modified new~new,modified new;');
        Observer.Expect('stored', '|modified ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_Action_RecAndXRec()
    // CLAIM: on a List without OnAfterGetRecord, a page action on a row a move saved: Rec and xRec in OnAction, and the row the page shows after it.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Look.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Rows.Next();
        Observer.Observe('back again', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('code when coming back', '');
        Observer.Expect('action', 'action new,modified new~new,modified new;');
        Observer.Expect('after the action', 'B|new|modified new|1');
        Observer.Expect('back again', 'B|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_ChangedByTestCode_SecondEdit_RecAndXRec()
    // CLAIM: on a List without OnAfterGetRecord, a second edit of a row a move saved, after test code changed the stored row: Rec and xRec in OnValidate and OnModifyRecord, and the row stored.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('second');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate second,modified new~new,modified new;');
        Observer.Expect('save', 'modify second,modified new~new,modified new;');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_ChangedByTestCode_FirstValueTypedAgain_RecAndXRec()
    // CLAIM: on a List without OnAfterGetRecord, SetValue of the value the row had before the first edit, after test code changed the stored row: the row is saved with it.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Value.SetValue('');
        Observer.Observe('validate', Log.Take());
        Rows.Next();
        Observer.Observe('save', Log.Take());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('code when coming back', '');
        Observer.Expect('validate', 'validate ,modified new~new,modified new;');
        Observer.Expect('save', 'modify ,modified new~new,modified new;');
        Observer.Expect('stored', '|modified ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_ChangedByTestCode_Action_RecAndXRec()
    // CLAIM: on a List without OnAfterGetRecord, a page action on a row a move saved, after test code changed the stored row: Rec and xRec in OnAction, and the row the page shows after it.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Log.Take();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Observe('code when coming back', Log.Take());
        Rows.Look.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Rows.Next();
        Observer.Observe('back again', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Expect('code when coming back', '');
        Observer.Expect('action', 'action new,modified new~new,modified new;');
        Observer.Expect('after the action', 'B|other|by test code|1');
        Observer.Expect('back again', 'B|other|by test code|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_ActionOnAnotherRow_ShowsTheStoredRow()
    // CLAIM: on a List without OnAfterGetRecord, a page action on another row reads the rows again: a row test code changed after the save shows the stored row.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Rows.Look.Invoke();
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('back', 'B|other|by test code|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_GoToKey_ShowsTheStoredRow()
    // CLAIM: on a List without OnAfterGetRecord, GoToKey off the row and back shows what the save stored.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToKey('C');
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.GoToKey('B');
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('off', 'C|||3');
        Observer.Expect('back', 'B|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Find_ChangedByTestCode_Action_ShowsTheStoredRow()
    // CLAIM: on a List with OnAfterGetRecord and OnFindRecord, a page action on a row test code changed after the save: Rec and xRec in OnAction, and the page then shows the stored row.
    var
        Rows: TestPage "SRS Again Find";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        ChangeRow('B');
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Look.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('action', 'action new,modified new~new,modified new;');
        Observer.Expect('after the action', 'B|other|by test code|1|read other');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_45Rows_OpenedOnTheFirst_NextOntoTheLastRowHeld()
    // CLAIM: on a List with OnAfterGetRecord with 45 rows, opened on its first row, the last row the client holds shows what the save stored when Next comes back to it, and a second edit sees it in xRec.
    var
        Rows: TestPage "SRS List";
        I: Integer;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        for I := 1 to 19 do
            Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Value.SetValue('second');
        Rows.Next();
        Observer.Observe('stored', StoredRow(RowNo(20)));
        Observer.Expect('off', 'C1019|||45');
        Observer.Expect('back', 'C1020|new|modified new|1');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_45Rows_OpenedOnTheFirst_PreviousOntoTheTopRow()
    // CLAIM: on a List with OnAfterGetRecord with 45 rows, opened on its first row, the top row shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS List";
        I: Integer;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        for I := 1 to 20 do
            Rows.Previous();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('off', 'B|||45');
        Observer.Expect('back', 'A|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_60Rows_OpenedInTheMiddle_NextOntoTheLastRowHeld()
    // CLAIM: on a List with OnAfterGetRecord with 60 rows, opened on row 30, the last row the client holds shows what the save stored when Next comes back to it, and a second edit sees it in xRec.
    var
        Row: Record "SRS Row";
        Rows: TestPage "SRS List";
        I: Integer;
    begin
        Initialize();
        AddRows(60);
        Row.Get(RowNo(30));
        Rows.Trap();
        Page.Run(Page::"SRS List", Row);
        for I := 1 to 19 do
            Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Value.SetValue('second');
        Rows.Next();
        Observer.Observe('stored', StoredRow(RowNo(49)));
        Observer.Expect('off', 'C1048|||60');
        Observer.Expect('back', 'C1049|new|modified new|1');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_60Rows_OpenedInTheMiddle_PreviousOntoTheTopRow()
    // CLAIM: on a List with OnAfterGetRecord with 60 rows, opened on row 30, the top row shows what the save stored when Previous comes back to it.
    var
        Row: Record "SRS Row";
        Rows: TestPage "SRS List";
        I: Integer;
    begin
        Initialize();
        AddRows(60);
        Row.Get(RowNo(30));
        Rows.Trap();
        Page.Run(Page::"SRS List", Row);
        for I := 1 to 20 do
            Rows.Previous();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('off', 'C1011|||60');
        Observer.Expect('back', 'C1010|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_45Rows_OpenedOnTheFirst_First()
    // CLAIM: on a List with OnAfterGetRecord with 45 rows, First comes back to the edited first row and shows what the save stored.
    var
        Rows: TestPage "SRS List";
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Rows.First();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value());
        Observer.Expect('off', 'B|||45');
        Observer.Expect('back', 'A|new|modified new|1');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_45Rows_OpenedOnTheFirst_NextOntoTheLastRowHeld()
    // CLAIM: on a List with OnAfterGetRecord, OnFindRecord and OnNextRecord with 45 rows, opened on its first row, the last row the client holds shows what the save stored when Next comes back to it, and a second edit sees it in xRec.
    var
        Rows: TestPage "SRS Again FindNext";
        I: Integer;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        for I := 1 to 19 do
            Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Value.SetValue('second');
        Rows.Next();
        Observer.Observe('stored', StoredRow(RowNo(20)));
        Observer.Expect('off', 'C1019|||45|read ');
        Observer.Expect('back', 'C1020|new|modified new|1|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_45Rows_OpenedOnTheFirst_PreviousOntoTheTopRow()
    // CLAIM: on a List with OnAfterGetRecord, OnFindRecord and OnNextRecord with 45 rows, opened on its first row, the top row shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again FindNext";
        I: Integer;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        for I := 1 to 20 do
            Rows.Previous();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('off', 'B|||45|read ');
        Observer.Expect('back', 'A|new|modified new|1|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_60Rows_OpenedInTheMiddle_NextOntoTheLastRowHeld()
    // CLAIM: on a List with OnAfterGetRecord, OnFindRecord and OnNextRecord with 60 rows, opened on row 30, the last row the client holds shows what the save stored when Next comes back to it, and a second edit sees it in xRec.
    var
        Row: Record "SRS Row";
        Rows: TestPage "SRS Again FindNext";
        I: Integer;
    begin
        Initialize();
        AddRows(60);
        Row.Get(RowNo(30));
        Rows.Trap();
        Page.Run(Page::"SRS Again FindNext", Row);
        for I := 1 to 19 do
            Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Previous();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Next();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Value.SetValue('second');
        Rows.Next();
        Observer.Observe('stored', StoredRow(RowNo(49)));
        Observer.Expect('off', 'C1048|||60|read ');
        Observer.Expect('back', 'C1049|new|modified new|1|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_60Rows_OpenedInTheMiddle_PreviousOntoTheTopRow()
    // CLAIM: on a List with OnAfterGetRecord, OnFindRecord and OnNextRecord with 60 rows, opened on row 30, the top row shows what the save stored when Previous comes back to it.
    var
        Row: Record "SRS Row";
        Rows: TestPage "SRS Again FindNext";
        I: Integer;
    begin
        Initialize();
        AddRows(60);
        Row.Get(RowNo(30));
        Rows.Trap();
        Page.Run(Page::"SRS Again FindNext", Row);
        for I := 1 to 20 do
            Rows.Previous();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('off', 'C1011|||60|read ');
        Observer.Expect('back', 'C1010|new|modified new|1|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_45Rows_OpenedOnTheFirst_First()
    // CLAIM: on a List with OnAfterGetRecord, OnFindRecord and OnNextRecord with 45 rows, First comes back to the edited first row and shows what the save stored.
    var
        Rows: TestPage "SRS Again FindNext";
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.First();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('off', 'B|||45|read ');
        Observer.Expect('back', 'A|new|modified new|1|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_ListPlus_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a ListPlus, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again ListPlus";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with OnFindRecord and OnNextRecord, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again FindNext";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Descending_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with a descending view, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again Desc";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'A|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_DelayedInsert_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with DelayedInsert, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again Delayed";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_NoInsert_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List with InsertAllowed = false, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again NoInsert";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_PageExtension_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List whose page extension declares OnAfterGetRecord, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again ExtBase";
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
    procedure SavedRow_ModifiesItself_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List whose OnModifyRecord stores the row itself and answers false, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again ModOwn";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Card_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a Card with a repeater, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again Card";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|1|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Temporary_NextPrevious_ShowsTheStoredRow()
    // CLAIM: on a List over a temporary table, the row left with Next shows what the save stored when Previous comes back to it.
    var
        Rows: TestPage "SRS Again Temp";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('off', 'C|||3|read ');
        Observer.Expect('back', 'B|new|modified new|0|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_FirstRow_StaysFirst()
    // CLAIM: on a List sorted by the edited field, the first row keeps its place after the save: Previous comes back to it, and the next Previous answers No.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Rows.Next();
        Observer.Observe('off', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('answer', Format(Rows.Previous()));
        Observer.Observe('still', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('off', 'B|||3|read ');
        Observer.Expect('back', 'A|new|modified new|1|read ');
        Observer.Expect('answer', 'No');
        Observer.Expect('still', 'A|new|modified new|1|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_FirstRow_Action_TakesItsNewPlace()
    // CLAIM: on a List sorted by the edited field, a page action gives the saved first row its new place: Previous then goes to the row above it.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Rows.Next();
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Look.Invoke();
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('answer', Format(Rows.Previous()));
        Observer.Observe('above', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('back', 'A|new|modified new|1|read ');
        Observer.Expect('after the action', 'A|new|modified new|1|read new');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('above', 'C|||2|read ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_45Rows_FirstRow_LastPrevious_TakesItsNewPlace()
    // CLAIM: on a List sorted by the edited field with 45 rows, Last gives the saved first row its new place at the end: Previous then goes to the row above it.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Rows.Next();
        Rows.Previous();
        Observer.Observe('back', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Rows.Last();
        Observer.Observe('last', Rows."No.".Value() + '|' + Rows.Value.Value());
        Observer.Observe('answer', Format(Rows.Previous()));
        Observer.Observe('above', Rows."No.".Value() + '|' + Rows.Value.Value());
        Observer.Expect('back', 'A|new|modified new|1|read ');
        Observer.Expect('last', 'A|new');
        Observer.Expect('answer', 'Yes');
        Observer.Expect('above', 'C1045|');
        Observer.Verify();
    end;

    [Test]
    procedure EditedRow_OtherKey_FirstRow_Previous_StaysFirst()
    // CLAIM: on a List sorted by the edited field, Previous right after the edit of the first row answers No and stays on it.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('answer', Format(Rows.Previous()));
        Observer.Observe('row', Rows."No.".Value() + '|' + Rows.Value.Value());
        Observer.Expect('answer', 'No');
        Observer.Expect('row', 'A|new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FirstRow_SecondEdit_Previous_SavesNothing()
    // CLAIM: on a List, a second edit of the saved first row: Previous answers No and saves nothing, the next move that leaves the row saves it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Rows.Next();
        Rows.Previous();
        Rows.Value.SetValue('second');
        Log.Take();
        Observer.Observe('answer', Format(Rows.Previous()));
        Observer.Observe('row', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Observe('code of Previous', Log.Take());
        Observer.Observe('stored', StoredRow('A'));
        Rows.Next();
        Observer.Observe('code of Next', Log.Take());
        Observer.Observe('stored after Next', StoredRow('A'));
        Observer.Expect('answer', 'No');
        Observer.Expect('row', 'A|second|modified new|1|read ');
        Observer.Expect('code of Previous', '');
        Observer.Expect('stored', 'new|modified new');
        Observer.Expect('code of Next', 'modify second,modified new~new,modified new;');
        Observer.Expect('stored after Next', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_GoToKeyOntoItself_Action_FlowFieldCalculated()
    // CLAIM: on a List, GoToKey onto the edited row itself saves it, and a page action then shows the FlowField calculated after the save.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToKey('B');
        Rows.Look.Invoke();
        Observer.Observe('after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows."Same Value".Value() + '|' + Rows.Shown.Value());
        Observer.Expect('after the action', 'B|new|modified new|1|read new');
        Observer.Verify();
    end;
}
