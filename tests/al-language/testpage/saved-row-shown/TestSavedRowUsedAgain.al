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
//   OnAfterGetCurrRecord in a page extension, Page.RunModal with a handler, Page.Run with Trap, ShowAsTree, a linked part whose host moves
//     and returns, each with and without a change of the row by test code
//   page actions that insert a row, assign Rec or change the row, and a page action while a saved row that test code changed is not current
//   a view sorted by the edited field: a second edit and Previous by page shape, Last and Previous at 19, 20, 21 and 45 rows
//   not covered: a part whose host updates it in between, rename of the primary key
// BC versions: 27.5+
// Every expected value was measured on BC 28.5 with the observing form of Probe Observer.

// local object: a SingleInstance log keeps its state for the session, so this test codeunit has one of its own.
codeunit 86466 "SRS Again Log"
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
page 86451 "SRS Again List"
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
page 86452 "SRS Again Plain"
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
page 86453 "SRS Again Find"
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
page 86454 "SRS Again Temp"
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
page 86455 "SRS Again ListPlus"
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
page 86456 "SRS Again FindNext"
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
page 86457 "SRS Again Key"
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
page 86458 "SRS Again Desc"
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
page 86459 "SRS Again Delayed"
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
page 86460 "SRS Again NoInsert"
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
page 86461 "SRS Again ExtBase"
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
page 86462 "SRS Again ModOwn"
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
page 86463 "SRS Again Card"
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
pageextension 86464 "SRS Again Ext" extends "SRS Again ExtBase"
{
    trigger OnAfterGetRecord()
    begin
        Reads += 1;
    end;

    var
        Reads: Integer;
}

// local object: its page extension is under test.
page 92482 "SRS Again CurrBase"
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
            }
        }
    }
}

// local object: its OnAfterGetCurrRecord is under test.
pageextension 92483 "SRS Again CurrExt" extends "SRS Again CurrBase"
{
    layout
    {
        addlast(Rows)
        {
            field(Current; Current) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Current := 'current ' + Rec.Value;
    end;

    var
        Current: Text;
}

// local object: its definition is under test.
page 92484 "SRS Again Tree"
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
                IndentationColumn = Level;
                ShowAsTree = true;
                IndentationControls = "No.";
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
        Level := 0;
        if Rec."No." = 'B' then
            Level := 1;
    end;

    var
        Shown: Text;
        Level: Integer;
}

// local object: its definition is under test.
page 92485 "SRS Again Key Worksheet"
{
    PageType = Worksheet;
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
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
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
page 92486 "SRS Again Key Card"
{
    PageType = Card;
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
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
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
page 92487 "SRS Again Key Quiet"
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
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

// local object: its definition is under test.
page 92488 "SRS Again Key FindNext"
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
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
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

// local object: a part needs a link field and the trigger of its own rows.
table 92490 "SRS Again Line"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Value; Text[20]) { }
        field(3; Note; Text[40]) { }
        field(4; "Host No."; Code[10]) { }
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

// local object: its definition is under test.
page 92491 "SRS Again Part"
{
    PageType = ListPart;
    SourceTable = "SRS Again Line";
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

// local object: the host of the part under test.
page 92492 "SRS Again Host"
{
    PageType = Document;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "SRS Again Part")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }
}

// local object: its definition is under test.
page 92493 "SRS Again Key Part"
{
    PageType = ListPart;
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
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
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

// local object: the host of the part under test.
page 92494 "SRS Again Key Host"
{
    PageType = Document;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "SRS Again Key Part")
            {
                ApplicationArea = All;
            }
        }
    }
}

// local object: its definition is under test.
page 92495 "SRS Again Actions"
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
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertInside)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Insert(false);
                end;
            }
            action(InsertLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'X';
                    Row.Insert(false);
                end;
            }
            action(AssignRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'assigned';
                end;
            }
            action(ChangeStored)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Get(Rec."No.");
                    Row.Value := 'by action';
                    Row.Modify(false);
                end;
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

codeunit 86465 "SRS Again Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRS Again Log";
        Cleanup: Codeunit ALTFixtureCleanup;
        Lines: Record "SRS Again Line";

    local procedure Initialize()
    var
        Row: Record "SRS Row";
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
        Lines.DeleteAll();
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

    // Lines A, B and C belong to host row A, D and E to B, F to C.
    local procedure AddLines()
    begin
        AddLine('A', 'A');
        AddLine('B', 'A');
        AddLine('C', 'A');
        AddLine('D', 'B');
        AddLine('E', 'B');
        AddLine('F', 'C');
    end;

    local procedure AddLine(No: Code[10]; HostNo: Code[10])
    begin
        Lines.Init();
        Lines."No." := No;
        Lines."Host No." := HostNo;
        Lines.Insert(false);
    end;

    local procedure ChangeLine(No: Code[10])
    begin
        Lines.Get(No);
        Lines.Value := 'other';
        Lines.Note := 'by test code';
        Lines.Modify(false);
    end;

    local procedure StoredLine(No: Code[10]): Text
    begin
        Lines.Get(No);
        exit(Lines.Value + '|' + Lines.Note);
    end;

    [Test]
    procedure SavedRow_ExtensionOnAfterGetCurrRecord_NextPrevious()
    // CLAIM: on a List whose page extension has OnAfterGetCurrRecord: the row a move saved, when the cursor comes back.
    var
        Rows: TestPage "SRS Again CurrBase";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Current.Value());
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Current.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||current ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|current new');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SavedRow_RunModalHandler_NextPrevious_Handler')]
    procedure SavedRow_RunModalHandler_NextPrevious()
    // CLAIM: in the handler of Page.RunModal: the row a move saved, when the cursor comes back.
    begin
        Initialize();
        Page.RunModal(Page::"SRS Again List");
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure SavedRow_RunModalHandler_NextPrevious_Handler(var Rows: TestPage "SRS Again List")
    begin
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
    end;

    [Test]
    procedure SavedRow_TrappedPageRun_NextPrevious()
    // CLAIM: on a page that Page.Run opened and the test trapped: the row a move saved, when the cursor comes back.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"SRS Again List");
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Tree_NextPrevious()
    // CLAIM: on a List with ShowAsTree, where Next goes from the first row to the next row that is not indented: the row a move saved, when the cursor comes back.
    var
        Rows: TestPage "SRS Again Tree";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('C'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|new|modified new|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_GoToKeyOffTheRow_Next()
    // CLAIM: GoToKey leaves the edited row and Next of the row above comes back.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToKey('A');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_HostMovesAndReturns()
    // CLAIM: on a linked ListPart: the row a move of the part saved, when the host went to the next row and came back.
    var
        Rows: TestPage "SRS Again Host";
    begin
        Initialize();
        AddLines();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Next of the host', Format(Rows.Next()));
        Observer.Observe('row after Next of the host', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous of the host', Format(Rows.Previous()));
        Observer.Observe('row after Previous of the host', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous 2', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('stored', StoredLine('B'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next of the host', 'Yes');
        Observer.Expect('row after Next of the host', 'D|||read ');
        Observer.Expect('Previous of the host', 'Yes');
        Observer.Expect('row after Previous of the host', 'C|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'B|new|modified new|read new');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_ExtensionOnAfterGetCurrRecord_ChangedByTestCode_NextPrevious()
    // CLAIM: on a List whose page extension has OnAfterGetCurrRecord: the row a move saved, when the cursor comes back after test code changed it.
    var
        Rows: TestPage "SRS Again CurrBase";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Current.Value());
        ChangeRow('B');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Current.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||current ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|other|by test code|current other');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SavedRow_RunModalHandler_ChangedByTestCode_NextPrevious_Handler')]
    procedure SavedRow_RunModalHandler_ChangedByTestCode_NextPrevious()
    // CLAIM: in the handler of Page.RunModal: the row a move saved, when the cursor comes back after test code changed it.
    begin
        Initialize();
        Page.RunModal(Page::"SRS Again List");
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|read ');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure SavedRow_RunModalHandler_ChangedByTestCode_NextPrevious_Handler(var Rows: TestPage "SRS Again List")
    begin
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        ChangeRow('B');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
    end;

    [Test]
    procedure SavedRow_TrappedPageRun_ChangedByTestCode_NextPrevious()
    // CLAIM: on a page that Page.Run opened and the test trapped: the row a move saved, when the cursor comes back after test code changed it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"SRS Again List");
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        ChangeRow('B');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|read ');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Tree_ChangedByTestCode_NextPrevious()
    // CLAIM: on a List with ShowAsTree, where Next goes from the first row to the next row that is not indented: the row a move saved, when the cursor comes back after test code changed it.
    var
        Rows: TestPage "SRS Again Tree";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        ChangeRow('C');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('C'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|new|modified new|read ');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_ChangedByTestCode_GoToKeyOffTheRow_Next()
    // CLAIM: GoToKey leaves the edited row and Next of the row above comes back after test code changed it.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Rows.GoToKey('A');
        ChangeRow('B');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|new|modified new|read ');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_ChangedByTestCode_HostMovesAndReturns()
    // CLAIM: on a linked ListPart: the row a move of the part saved, when the host went to the next row and came back after test code changed it.
    var
        Rows: TestPage "SRS Again Host";
    begin
        Initialize();
        AddLines();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        ChangeLine('B');
        Observer.Observe('Next of the host', Format(Rows.Next()));
        Observer.Observe('row after Next of the host', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous of the host', Format(Rows.Previous()));
        Observer.Observe('row after Previous of the host', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous 2', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('stored', StoredLine('B'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|||read ');
        Observer.Expect('Next of the host', 'Yes');
        Observer.Expect('row after Next of the host', 'D|||read ');
        Observer.Expect('Previous of the host', 'Yes');
        Observer.Expect('row after Previous of the host', 'C|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'B|other|by test code|read other');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_HostMoveSavesTheRow()
    // CLAIM: on a linked ListPart: the edited row, when a move of the host saved it and the host came back.
    var
        Rows: TestPage "SRS Again Host";
    begin
        Initialize();
        AddLines();
        Rows.OpenEdit();
        Rows.Lines.Next();
        Rows.Lines.Value.SetValue('new');
        Observer.Observe('Next of the host', Format(Rows.Next()));
        Observer.Observe('row after Next of the host', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous of the host', Format(Rows.Previous()));
        Observer.Observe('row after Previous of the host', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('stored', StoredLine('B'));
        Observer.Expect('Next of the host', 'Yes');
        Observer.Expect('row after Next of the host', 'D|||read ');
        Observer.Expect('Previous of the host', 'Yes');
        Observer.Expect('row after Previous of the host', 'C|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|new|modified new|read new');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_List_OtherRowChangedByTestCode_Action_ShowsTheStoredRow()
    // CLAIM: a page action makes a List read a saved row that test code changed and that is not the current one.
    var
        Rows: TestPage "SRS Again List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        ChangeRow('C');
        Rows.Look.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('C'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|||read ');
        Observer.Expect('row after the action', 'B|||read ');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|other|by test code|read other');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Plain_OtherRowChangedByTestCode_Action_ShowsTheStoredRow()
    // CLAIM: the same on a List without OnAfterGetRecord.
    var
        Rows: TestPage "SRS Again Plain";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        ChangeRow('C');
        Rows.Look.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('stored', StoredRow('C'));
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B||');
        Observer.Expect('row after the action', 'B||');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|other|by test code');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Actions_ChangedByTestCode_ActionInsertsARowAbove_ShowsTheStoredRow()
    // CLAIM: an action that inserts a row above the current one makes a List read a saved row that test code changed.
    var
        Rows: TestPage "SRS Again Actions";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        ChangeRow('B');
        Rows.InsertInside.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|||read ');
        Observer.Expect('row after the action', 'C|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|other|by test code|read other');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Actions_ChangedByTestCode_ActionInsertsTheLastRow_ShowsTheStoredRow()
    // CLAIM: an action that inserts a last row makes a List read a saved row that test code changed.
    var
        Rows: TestPage "SRS Again Actions";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        ChangeRow('B');
        Rows.InsertLast.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|||read ');
        Observer.Expect('row after the action', 'C|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|other|by test code|read other');
        Observer.Expect('stored', 'other|by test code');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Actions_ActionAssignsRec_ShowsTheStoredRow()
    // CLAIM: an action that only assigns a field of Rec, on a saved row the cursor came back to, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Actions";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.AssignRec.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|new|modified new|read ');
        Observer.Expect('row after the action', 'B|assigned|modified assigned|read assigned');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'C|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'B|assigned|modified assigned|read assigned');
        Observer.Expect('stored', 'assigned|modified assigned');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Actions_ActionChangesTheRow_ShowsTheStoredRow()
    // CLAIM: an action that changes the saved row through a record variable of its own.
    var
        Rows: TestPage "SRS Again Actions";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.ChangeStored.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|new|modified new|read ');
        Observer.Expect('row after the action', 'B|by action|modified new|read by action');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'C|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'B|by action|modified new|read by action');
        Observer.Expect('stored', 'by action|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_FirstRow_SecondEdit_Previous()
    // CLAIM: on a List sorted by the edited field: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 3', Format(Rows.Previous()));
        Observer.Observe('row after Previous 3', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new|read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|||read ');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKeyWorksheet_FirstRow_SecondEdit_Previous()
    // CLAIM: on a Worksheet sorted by the edited field: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Key Worksheet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 3', Format(Rows.Previous()));
        Observer.Observe('row after Previous 3', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new|read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|||read ');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKeyCard_FirstRow_SecondEdit_Previous()
    // CLAIM: on a Card with a repeater sorted by the edited field: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Key Card";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 3', Format(Rows.Previous()));
        Observer.Observe('row after Previous 3', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new|read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|||read ');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKeyQuiet_FirstRow_SecondEdit_Previous()
    // CLAIM: on a List sorted by the edited field, without OnAfterGetRecord: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Key Quiet";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Rows.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Previous 3', Format(Rows.Previous()));
        Observer.Observe('row after Previous 3', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B||');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B||');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKeyFindNext_FirstRow_SecondEdit_Previous()
    // CLAIM: on a List sorted by the edited field, with OnFindRecord and OnNextRecord: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Key FindNext";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 3', Format(Rows.Previous()));
        Observer.Observe('row after Previous 3', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new|read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|||read ');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKeyPart_FirstRow_SecondEdit_Previous()
    // CLAIM: on a ListPart sorted by the edited field: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Key Host";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Lines.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Lines.Next()));
        Observer.Observe('row after Next', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Rows.Lines.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous 2', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Lines.Next()));
        Observer.Observe('row after Next 2', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous 3', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous 3', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new|read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|||read ');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_FindNext_FirstRow_SecondEdit_Previous()
    // CLAIM: on a List with OnFindRecord and OnNextRecord: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again FindNext";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Rows.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Previous 3', Format(Rows.Previous()));
        Observer.Observe('row after Previous 3', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B||');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B||');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_Part_FirstRow_SecondEdit_Previous()
    // CLAIM: on a ListPart: a second edit of the saved first row, Previous, and the row after one more move away and back.
    var
        Rows: TestPage "SRS Again Host";
    begin
        Initialize();
        AddLines();
        Rows.OpenEdit();
        Rows.Lines.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Lines.Next()));
        Observer.Observe('row after Next', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Rows.Lines.Value.SetValue('second');
        Observer.Observe('Previous 2', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous 2', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Lines.Next()));
        Observer.Observe('row after Next 2', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('Previous 3', Format(Rows.Lines.Previous()));
        Observer.Observe('row after Previous 3', Rows.Lines."No.".Value() + '|' + Rows.Lines.Value.Value() + '|' + Rows.Lines.Note.Value() + '|' + Rows.Lines.Shown.Value());
        Observer.Observe('stored', StoredLine('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Previous 2', 'No');
        Observer.Expect('row after Previous 2', 'A|second|modified new|read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|||read ');
        Observer.Expect('Previous 3', 'Yes');
        Observer.Expect('row after Previous 3', 'A|second|modified second|read ');
        Observer.Expect('stored', 'second|modified second');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_19Rows_FirstRow_LastPrevious()
    // CLAIM: on a List sorted by the edited field with 19 rows: where Last and then Previous go after the save of the first row.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        AddRows(19);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Last', Format(Rows.Last()));
        Observer.Observe('row after Last', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('row after Last', 'C1019|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'C1018|||read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_20Rows_FirstRow_LastPrevious()
    // CLAIM: on a List sorted by the edited field with 20 rows: where Last and then Previous go after the save of the first row.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        AddRows(20);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Last', Format(Rows.Last()));
        Observer.Observe('row after Last', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('row after Last', 'C1020|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'C1019|||read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_21Rows_FirstRow_LastPrevious()
    // CLAIM: on a List sorted by the edited field with 21 rows: where Last and then Previous go after the save of the first row.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Last', Format(Rows.Last()));
        Observer.Observe('row after Last', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('row after Last', 'A|new|modified new|read new');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'C1021|||read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_45Rows_FirstRow_LastTwicePrevious()
    // CLAIM: on a List sorted by the edited field with 45 rows: Last twice and then Previous after the save of the first row.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Last', Format(Rows.Last()));
        Observer.Observe('row after Last', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Last 2', Format(Rows.Last()));
        Observer.Observe('row after Last 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new|read ');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('row after Last', 'A|new|modified new|read new');
        Observer.Expect('Last 2', 'Yes');
        Observer.Expect('row after Last 2', 'A|new|modified new|read new');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'C1045|||read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKeyQuiet_19Rows_FirstRow_LastPrevious()
    // CLAIM: the same without OnAfterGetRecord and with 19 rows: where Last and then Previous go.
    var
        Rows: TestPage "SRS Again Key Quiet";
    begin
        Initialize();
        AddRows(19);
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Last', Format(Rows.Last()));
        Observer.Observe('row after Last', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value());
        Observer.Observe('stored', StoredRow('A'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'B||');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'A|new|modified new');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('row after Last', 'C1019||');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'C1018||');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_Action_NextOffTheRow()
    // CLAIM: on a List sorted by the edited field: a page action on the next row, then Next and Previous twice.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.Look.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous 2', Format(Rows.Previous()));
        Observer.Observe('row after Previous 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|||read ');
        Observer.Expect('row after the action', 'C|||read ');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', 'B|new|modified new|read new');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'C|||read ');
        Observer.Expect('Previous 2', 'Yes');
        Observer.Expect('row after Previous 2', 'A|||read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_OtherKey_ActionOnTheRow_Next()
    // CLAIM: on a List sorted by the edited field: a page action on the saved row the cursor came back to, then Next.
    var
        Rows: TestPage "SRS Again Key";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Next();
        Rows.Value.SetValue('new');
        Observer.Observe('Next', Format(Rows.Next()));
        Observer.Observe('row after Next', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Previous', Format(Rows.Previous()));
        Observer.Observe('row after Previous', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Rows.Look.Invoke();
        Observer.Observe('row after the action', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('Next 2', Format(Rows.Next()));
        Observer.Observe('row after Next 2', Rows."No.".Value() + '|' + Rows.Value.Value() + '|' + Rows.Note.Value() + '|' + Rows.Shown.Value());
        Observer.Observe('stored', StoredRow('B'));
        Observer.Expect('Next', 'Yes');
        Observer.Expect('row after Next', 'C|||read ');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('row after Previous', 'B|new|modified new|read ');
        Observer.Expect('row after the action', 'B|new|modified new|read new');
        Observer.Expect('Next 2', 'Yes');
        Observer.Expect('row after Next 2', '|||read ');
        Observer.Expect('stored', 'new|modified new');
        Observer.Verify();
    end;
}
