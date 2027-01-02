// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup, and "SRS Row" of TestSavedRowShown.al
// Area: a list is sorted by the field the test edits, and the save gives the edited row another place in the view: which rows the moves after it find.
//   the row moves to the end, to the start, or out of the filtered view; the first, a middle and the last row
//   ways off and back: Next, Previous, First, Last, GoToRecord, several edits one after another
//   actions after the save: one that does nothing, CurrPage.Update(false), CurrPage.SaveRecord, one that inserts a row, one that only assigns the sort field
//   5 rows, and 19, 20, 21 and 45 rows (the client reads 20 rows at a time)
//   pages: List with OnAfterGetRecord (also with a temporary source table), without triggers, with OnFindRecord and OnNextRecord, with OnAfterGetCurrRecord, filtered, descending; Worksheet; ListPart; ListPlus, Card and Document with a repeater
//   not covered: the value a page variable shows on a row that is not read again, ShowAsTree, marked rows, a key field that is edited
// BC versions: 27.5+
// Every expected value was measured on BC 28.5 with the observing form of Probe Observer.

// local object: its view and its triggers are under test.
page 92152 "SRS Sorted List"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92153 "SRS Sorted Quiet"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
                end;
            }
        }
    }
}

// local object: its view and its triggers are under test.
page 92154 "SRS Sorted Served"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;
}

// local object: its view and its triggers are under test.
page 92155 "SRS Sorted Current"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Shown := 'current ' + Rec.Value;
    end;

    var
        Shown: Text;
}

// local object: its view and its triggers are under test.
page 92156 "SRS Sorted Filtered"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableView = sorting(Value, "No.") where(Value = filter(<> 'hidden'));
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
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92157 "SRS Sorted Descending"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableView = sorting(Value, "No.") order(descending);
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
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92158 "SRS Sorted Worksheet"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92159 "SRS Sorted Part"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: the host of the part under test.
page 92160 "SRS Sorted Host"
{
    PageType = Document;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "SRS Sorted Part") { ApplicationArea = All; }
        }
    }
}

// local object: its view and its triggers are under test.
page 92162 "SRS Sorted ListPlus"
{
    PageType = ListPlus;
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92163 "SRS Sorted Card"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92164 "SRS Sorted Document"
{
    PageType = Document;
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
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

// local object: its view and its triggers are under test.
page 92165 "SRS Sorted Temporary"
{
    PageType = List;
    SourceTable = "SRS Row";
    SourceTableTemporary = true;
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(AssignEnd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'zz';
                end;
            }
            action(AssignStart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := 'b';
                end;
            }
            action(InsertRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "SRS Row";
                begin
                    Row.Init();
                    Row."No." := 'AA';
                    Row.Value := 'old';
                    Row.Insert(false);
                end;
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
}

codeunit 92161 "SRS Sorted Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cleanup: Codeunit ALTFixtureCleanup;
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "SRS Row";
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
    end;

    // Rows A, B, C, C104, C105, ... with the value 'old'.
    local procedure AddRows(Number: Integer)
    var
        Row: Record "SRS Row";
        i: Integer;
    begin
        for i := 1 to Number do begin
            Row.Init();
            if i <= 3 then
                Row."No." := CopyStr('ABC', i, 1)
            else
                Row."No." := 'C' + Format(100 + i);
            Row.Value := 'old';
            Row.Insert(false);
        end;
    end;

    local procedure StoredValues() Result: Text
    var
        Row: Record "SRS Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '=' + Row.Value + ' ';
            until Row.Next() = 0;
    end;

    local procedure GetRow(No: Code[10]) Row: Record "SRS Row"
    begin
        Row.Get(No);
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The saved row keeps its place among the rows the client holds: Previous comes back to it. After the last of them the list reads on and finds the row again at its new place.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_FirstRowToTheEnd_NextPrevious()
    // CLAIM: The same for the first row.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Previous', 'Yes A/x');
        Observer.Expect('4 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_FourthRowToTheStart_NextPrevious()
    // CLAIM: A row that moves to the start keeps its place too.
    var
        Rows: TestPage "SRS Sorted List";
        i: Integer;
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        for i := 1 to 3 do
            Rows.Next();
        Observer.Observe('1 Next 3 times', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('a');
        Observer.Observe('2 SetValue a', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next 3 times', 'C104/old');
        Observer.Expect('2 SetValue a', 'C104/a');
        Observer.Expect('3 Next', 'Yes C105/old');
        Observer.Expect('4 Previous', 'Yes C104/a');
        Observer.Expect('5 rows after it', 'C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_First()
    // CLAIM: First goes to the first row the client holds.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 First', 'Yes A/old');
        Observer.Expect('4 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_FirstRowToTheEnd_First()
    // CLAIM: First goes back to the saved first row, which the view now has at its end.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 First', 'Yes A/x');
        Observer.Expect('4 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_Last()
    // CLAIM: Last goes to the last row the client holds, not to the saved row at the end of the view.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Last', 'Yes C105/old');
        Observer.Expect('4 rows before it', 'C104 C B A | A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_FirstRowToTheEnd_Last()
    // CLAIM: The same when Last saves the first row.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('3 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Last', 'Yes C105/old');
        Observer.Expect('3 rows before it', 'C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_Previous()
    // CLAIM: Previous saves the row and goes to the one before it.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Previous', 'Yes A/old');
        Observer.Expect('4 rows before it', '| A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_GoToRecord()
    // CLAIM: GoToRecord of a row the client holds keeps the order.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 GoToRecord C', Format(Rows.GoToRecord(GetRow('C'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 GoToRecord C', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_TwoRowsToTheEnd()
    // CLAIM: Two rows saved one after another both keep their places.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('y');
        Observer.Observe('4 SetValue y', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('7 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('8 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 SetValue y', 'C/y');
        Observer.Expect('5 Next', 'Yes C104/old');
        Observer.Expect('6 Previous', 'Yes C/y');
        Observer.Expect('7 Previous', 'Yes B/x');
        Observer.Expect('8 Previous', 'Yes A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowEditedTwice()
    // CLAIM: A second edit of the saved row keeps its place again.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('y');
        Observer.Observe('5 SetValue y', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('7 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('8 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 SetValue y', 'B/y');
        Observer.Expect('6 Next', 'Yes C/old');
        Observer.Expect('7 Previous', 'Yes B/y');
        Observer.Expect('8 rows after it', 'C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_OtherFieldEdited()
    // CLAIM: An edit that does not change the place in the view.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Note.SetValue('note');
        Observer.Observe('2 SetValue of Note', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue of Note', 'B/old');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/old');
        Observer.Expect('5 rows after it', 'C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_Action()
    // CLAIM: A page action reads the rows again: the saved row is at its new place.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_Action_Previous()
    // CLAIM: After a page action Previous does not find the saved row before the current one.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 Previous', 'No A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_Action_Last()
    // CLAIM: After a page action Last goes to the saved row.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 Last', 'Yes B/x');
        Observer.Expect('6 rows before it', 'C105 C104 C A | A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_ActionOnTheEditedRow()
    // CLAIM: A page action on the edited row saves it and reads the rows again.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Look', 'B/x');
        Observer.Expect('4 Previous', 'Yes C105/old');
        Observer.Expect('5 rows before it', 'C104 C A | A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_ActionSaveRecord()
    // CLAIM: An action with CurrPage.SaveRecord keeps the order in which the rows were read.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.SaveRecord.Invoke();
        Observer.Observe('4 SaveRecord', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 SaveRecord', 'C/old');
        Observer.Expect('5 Previous', 'Yes B/x');
        Observer.Expect('6 Previous', 'Yes A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_ActionUpdateFalse()
    // CLAIM: CurrPage.Update(false) reads the rows again.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.UpdateFalse.Invoke();
        Observer.Observe('4 UpdateFalse', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 UpdateFalse', 'C/old');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 Previous', 'No A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_ActionInserts()
    // CLAIM: An action that inserts a row: the rows are read again and the new one is among them.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.InsertRow.Invoke();
        Observer.Observe('4 InsertRow', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('7 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 InsertRow', 'C/old');
        Observer.Expect('5 Previous', 'Yes AA/old');
        Observer.Expect('6 Previous', 'Yes A/old');
        Observer.Expect('7 rows after it', 'AA C C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_ActionAssignsTheSortField_End()
    // CLAIM: An action only assigns a last value to the sort field of Rec: nothing is saved, and the page goes to the last row of the view.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.AssignEnd.Invoke();
        Observer.Observe('2 AssignEnd', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 AssignEnd', 'C105/old');
        Observer.Expect('3 Previous', 'Yes C104/old');
        Observer.Expect('4 stored', 'A=old B=old C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_ActionAssignsTheSortField_Start()
    // CLAIM: An action only assigns a first value to the sort field of Rec: nothing is saved, and the page goes to the first row of the view.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.AssignStart.Invoke();
        Observer.Observe('2 AssignStart', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 AssignStart', 'A/old');
        Observer.Expect('3 Next', 'Yes B/old');
        Observer.Expect('4 stored', 'A=old B=old C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_MiddleRowToTheEnd_ActionAssignsTheSortField_End()
    // CLAIM: The same after a save moved a row: the page goes to the saved row at the end of the view.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.AssignEnd.Invoke();
        Observer.Observe('4 AssignEnd', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 AssignEnd', 'B/x');
        Observer.Expect('5 Previous', 'Yes C105/old');
        Observer.Expect('6 stored', 'A=old B=x C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedQuiet_MiddleRowToTheEnd_ActionAssignsTheSortField_End()
    // CLAIM: The same on a list without row triggers.
    var
        Rows: TestPage "SRS Sorted Quiet";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.AssignEnd.Invoke();
        Observer.Observe('4 AssignEnd', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 AssignEnd', 'B/x');
        Observer.Expect('5 Previous', 'Yes C105/old');
        Observer.Expect('6 stored', 'A=old B=x C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_MiddleRowToTheEnd_ActionAssignsTheSortField_End()
    // CLAIM: The same on a list served by OnFindRecord and OnNextRecord.
    var
        Rows: TestPage "SRS Sorted Served";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.AssignEnd.Invoke();
        Observer.Observe('4 AssignEnd', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 AssignEnd', 'B/x');
        Observer.Expect('5 Previous', 'Yes C105/old');
        Observer.Expect('6 stored', 'A=old B=x C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedWorksheet_ActionAssignsTheSortField_End()
    // CLAIM: The same on a Worksheet.
    var
        Rows: TestPage "SRS Sorted Worksheet";
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.AssignEnd.Invoke();
        Observer.Observe('2 AssignEnd', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 AssignEnd', 'C105/old');
        Observer.Expect('3 Previous', 'Yes C104/old');
        Observer.Expect('4 stored', 'A=old B=old C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedPart_ActionAssignsTheSortField_End()
    // CLAIM: The same on a ListPart.
    var
        Host: TestPage "SRS Sorted Host";
    begin
        Initialize();
        AddRows(5);
        Host.OpenEdit();
        Observer.Observe('1 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Host.Lines.AssignEnd.Invoke();
        Observer.Observe('2 AssignEnd', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('3 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('4 stored', StoredValues());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 AssignEnd', 'C105/old');
        Observer.Expect('3 Previous', 'Yes C104/old');
        Observer.Expect('4 stored', 'A=old B=old C=old C104=old C105=old ');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_19Rows_FirstRowToTheEnd_Last()
    // CLAIM: With 19 rows the client knows the end of the list when it opens: Last goes to the old last row.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(19);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes C119/old');
        Observer.Expect('4 rows before it', 'C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_20Rows_FirstRowToTheEnd_Last()
    // CLAIM: With 20 rows Last goes to the old last row as well.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(20);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes C120/old');
        Observer.Expect('4 rows before it', 'C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_21Rows_FirstRowToTheEnd_Last()
    // CLAIM: With 21 rows the client has read 20: Last reads on and ends on the saved row.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes A/x');
        Observer.Expect('4 rows before it', 'C121 C120 C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_21Rows_LastSavesTheFirstRow()
    // CLAIM: With 21 rows Last reads on before it saves the first row, so it ends on the old last row.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('3 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Last', 'Yes C121/old');
        Observer.Expect('3 rows before it', 'C120 C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_45Rows_MiddleRowToTheEnd()
    // CLAIM: A row past the first 20 rows keeps its place among the rows read.
    var
        Rows: TestPage "SRS Sorted List";
        i: Integer;
        Walk: Text;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        for i := 1 to 25 do
            Rows.Next();
        Observer.Observe('1 Next 25 times', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next 25 times', 'C126/old');
        Observer.Expect('2 SetValue x', 'C126/x');
        Observer.Expect('3 Next', 'Yes C127/old');
        Observer.Expect('4 Previous', 'Yes C126/x');
        Observer.Expect('5 Previous', 'Yes C125/old');
        Observer.Expect('6 rows after it', 'C126 C127 C128 C129 C130 C131 C132 C133 C134 C135 C136 C137 C138 C139 C140 C141 C142 C143 C144 C145 C126  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_45Rows_FirstRowToTheEnd()
    // CLAIM: A walk to the end finds the saved first row a second time at its new place.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Previous', 'Yes A/x');
        Observer.Expect('4 rows after it', 'B C C104 C105 C106 C107 C108 C109 C110 C111 C112 C113 C114 C115 C116 C117 C118 C119 C120 C121 C122 C123 C124 C125 C126 C127 C128 C129 C130 C131 C132 C133 C134 C135 C136 C137 C138 C139 C140 C141 C142 C143 C144 C145 A  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_45Rows_FirstRowToTheEnd_Action()
    // CLAIM: After a page action the walk finds the saved row once, at its new place.
    var
        Rows: TestPage "SRS Sorted List";
        Walk: Text;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Look', 'B/old');
        Observer.Expect('4 rows after it', 'C C104 C105 C106 C107 C108 C109 C110 C111 C112 C113 C114 C115 C116 C117 C118 C119 C120 C121 C122 C123 C124 C125 C126 C127 C128 C129 C130 C131 C132 C133 C134 C135 C136 C137 C138 C139 C140 C141 C142 C143 C144 C145 A  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedList_45Rows_FirstRowToTheEnd_LastPrevious()
    // CLAIM: Last ends on the saved row, Previous goes to the old last row.
    var
        Rows: TestPage "SRS Sorted List";
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes A/x');
        Observer.Expect('4 Previous', 'Yes C145/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedQuiet_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a list without row triggers.
    var
        Rows: TestPage "SRS Sorted Quiet";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedQuiet_FourthRowToTheStart_NextPrevious()
    // CLAIM: The same on a list without row triggers.
    var
        Rows: TestPage "SRS Sorted Quiet";
        i: Integer;
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        for i := 1 to 3 do
            Rows.Next();
        Observer.Observe('1 Next 3 times', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('a');
        Observer.Observe('2 SetValue a', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next 3 times', 'C104/old');
        Observer.Expect('2 SetValue a', 'C104/a');
        Observer.Expect('3 Next', 'Yes C105/old');
        Observer.Expect('4 Previous', 'Yes C104/a');
        Observer.Expect('5 rows after it', 'C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedQuiet_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a list without row triggers.
    var
        Rows: TestPage "SRS Sorted Quiet";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedQuiet_20Rows_FirstRowToTheEnd_Last()
    // CLAIM: The same on a list without row triggers.
    var
        Rows: TestPage "SRS Sorted Quiet";
        Walk: Text;
    begin
        Initialize();
        AddRows(20);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes C120/old');
        Observer.Expect('4 rows before it', 'C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedQuiet_21Rows_FirstRowToTheEnd_Last()
    // CLAIM: The same on a list without row triggers.
    var
        Rows: TestPage "SRS Sorted Quiet";
        Walk: Text;
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes A/x');
        Observer.Expect('4 rows before it', 'C121 C120 C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a list served by OnFindRecord and OnNextRecord.
    var
        Rows: TestPage "SRS Sorted Served";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a list served by OnFindRecord and OnNextRecord.
    var
        Rows: TestPage "SRS Sorted Served";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_ActionOnTheEditedRow()
    // CLAIM: A page action on the edited row of a list served by OnFindRecord and OnNextRecord saves it before its trigger and reads the rows again.
    var
        Rows: TestPage "SRS Sorted Served";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Look', 'B/x');
        Observer.Expect('4 Previous', 'Yes C105/old');
        Observer.Expect('5 rows before it', 'C104 C A | A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_21Rows_ActionOnTheEditedFirstRow()
    // CLAIM: On such a list of 21 rows the saved first row is not among the 20 rows read again after the action: the page stands on the row below its old place.
    var
        Rows: TestPage "SRS Sorted Served";
        Walk: Text;
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('2 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Look', 'B/old');
        Observer.Expect('3 Previous', 'No B/old');
        Observer.Expect('4 rows before it', '| B/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_45Rows_ActionOnTheEditedRow()
    // CLAIM: The same on a later row of a list of 45 rows.
    var
        Rows: TestPage "SRS Sorted Served";
        i: Integer;
    begin
        Initialize();
        AddRows(45);
        Rows.OpenEdit();
        for i := 1 to 24 do
            Rows.Next();
        Observer.Observe('1 Next 24 times', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next 24 times', 'C125/old');
        Observer.Expect('2 SetValue x', 'C125/x');
        Observer.Expect('3 Look', 'C126/old');
        Observer.Expect('4 Previous', 'Yes C124/old');
        Observer.Expect('5 Next', 'Yes C126/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_21Rows_ActionOnALaterEditedRow()
    // CLAIM: The saved row is among the 20 rows read again: the page stays on it.
    var
        Rows: TestPage "SRS Sorted Served";
        i: Integer;
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        for i := 1 to 18 do
            Rows.Next();
        Observer.Observe('1 Next 18 times', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next 18 times', 'C119/old');
        Observer.Expect('2 SetValue x', 'C119/x');
        Observer.Expect('3 Look', 'C119/x');
        Observer.Expect('4 Previous', 'Yes C121/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_19Rows_FirstRowToTheEnd_Last()
    // CLAIM: With 19 rows Last goes to the old last row.
    var
        Rows: TestPage "SRS Sorted Served";
        Walk: Text;
    begin
        Initialize();
        AddRows(19);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes C119/old');
        Observer.Expect('4 rows before it', 'C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedServed_20Rows_FirstRowToTheEnd_Last()
    // CLAIM: With 20 rows such a list does not know yet that it has read them all: Last reads on and ends on the saved row.
    var
        Rows: TestPage "SRS Sorted Served";
        Walk: Text;
    begin
        Initialize();
        AddRows(20);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes A/x');
        Observer.Expect('4 rows before it', 'C120 C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedCurrent_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a list with OnAfterGetCurrRecord.
    var
        Rows: TestPage "SRS Sorted Current";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedCurrent_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a list with OnAfterGetCurrRecord.
    var
        Rows: TestPage "SRS Sorted Current";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedCurrent_21Rows_FirstRowToTheEnd_Last()
    // CLAIM: The same on a list with OnAfterGetCurrRecord.
    var
        Rows: TestPage "SRS Sorted Current";
        Walk: Text;
    begin
        Initialize();
        AddRows(21);
        Rows.OpenEdit();
        Rows.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('2 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes A/x');
        Observer.Expect('4 rows before it', 'C121 C120 C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedFiltered_RowLeavesTheView_NextPrevious()
    // CLAIM: The saved row no longer matches the filter of the view and still keeps its place among the rows the client holds.
    var
        Rows: TestPage "SRS Sorted Filtered";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('hidden');
        Observer.Observe('2 SetValue hidden', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue hidden', 'B/hidden');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/hidden');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedFiltered_RowLeavesTheView_Action()
    // CLAIM: After a page action the row is gone.
    var
        Rows: TestPage "SRS Sorted Filtered";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('hidden');
        Observer.Observe('2 SetValue hidden', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('7 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue hidden', 'B/hidden');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 Previous', 'No A/old');
        Observer.Expect('7 rows after it', 'C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedFiltered_RowLeavesTheView_WalkBack()
    // CLAIM: Previous from the next row finds the saved row.
    var
        Rows: TestPage "SRS Sorted Filtered";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('hidden');
        Observer.Observe('2 SetValue hidden', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Previous() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue hidden', 'B/hidden');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 rows before it', 'B A | A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedDescending_MiddleRowToTheStart_NextPrevious()
    // CLAIM: The same in a descending view, where the row moves to the start.
    var
        Rows: TestPage "SRS Sorted Descending";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes C104/old');
        Observer.Expect('2 SetValue x', 'C104/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes C104/x');
        Observer.Expect('5 Previous', 'Yes C105/old');
        Observer.Expect('6 rows after it', 'C104 C B A  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedDescending_MiddleRowToTheEnd_Next()
    // CLAIM: The same in a descending view, where the row moves to the end.
    var
        Rows: TestPage "SRS Sorted Descending";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('a');
        Observer.Observe('2 SetValue a', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('4 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes C104/old');
        Observer.Expect('2 SetValue a', 'C104/a');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 rows after it', 'B A  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedWorksheet_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a Worksheet.
    var
        Rows: TestPage "SRS Sorted Worksheet";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedWorksheet_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a Worksheet.
    var
        Rows: TestPage "SRS Sorted Worksheet";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedPart_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a ListPart.
    var
        Host: TestPage "SRS Sorted Host";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Host.OpenEdit();
        Observer.Observe('1 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Host.Lines.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('3 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('4 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('5 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        while Host.Lines.Next() and (StrLen(Walk) < 400) do
            Walk += Host.Lines."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedPart_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a ListPart.
    var
        Host: TestPage "SRS Sorted Host";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Host.OpenEdit();
        Observer.Observe('1 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Host.Lines.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('3 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Host.Lines.Look.Invoke();
        Observer.Observe('4 Look', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        while Host.Lines.Next() and (StrLen(Walk) < 400) do
            Walk += Host.Lines."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedPart_ActionOnTheEditedRow()
    // CLAIM: The same on a ListPart.
    var
        Host: TestPage "SRS Sorted Host";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Host.OpenEdit();
        Observer.Observe('1 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Host.Lines.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Host.Lines.Look.Invoke();
        Observer.Observe('3 Look', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('4 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        while Host.Lines.Previous() and (StrLen(Walk) < 400) do
            Walk += Host.Lines."No.".Value() + ' ';
        Observer.Observe('5 rows before it', Walk + '| ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Look', 'B/x');
        Observer.Expect('4 Previous', 'Yes C105/old');
        Observer.Expect('5 rows before it', 'C104 C A | A/old');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedPart_21Rows_FirstRowToTheEnd_Last()
    // CLAIM: The same on a ListPart.
    var
        Host: TestPage "SRS Sorted Host";
        Walk: Text;
    begin
        Initialize();
        AddRows(21);
        Host.OpenEdit();
        Host.Lines.Value.SetValue('x');
        Observer.Observe('1 SetValue x', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('2 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Observe('3 Last', Format(Host.Lines.Last()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        while Host.Lines.Previous() and (StrLen(Walk) < 400) do
            Walk += Host.Lines."No.".Value() + ' ';
        Observer.Observe('4 rows before it', Walk + '| ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value());
        Observer.Expect('1 SetValue x', 'A/x');
        Observer.Expect('2 Next', 'Yes B/old');
        Observer.Expect('3 Last', 'Yes A/x');
        Observer.Expect('4 rows before it', 'C121 C120 C119 C118 C117 C116 C115 C114 C113 C112 C111 C110 C109 C108 C107 C106 C105 C104 C B A | A/x');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedListPlus_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a ListPlus page.
    var
        Rows: TestPage "SRS Sorted ListPlus";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedListPlus_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a ListPlus page.
    var
        Rows: TestPage "SRS Sorted ListPlus";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedCard_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a Card with a repeater.
    var
        Rows: TestPage "SRS Sorted Card";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedCard_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a Card with a repeater.
    var
        Rows: TestPage "SRS Sorted Card";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedDocument_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a Document page with a repeater.
    var
        Rows: TestPage "SRS Sorted Document";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedDocument_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a Document page with a repeater.
    var
        Rows: TestPage "SRS Sorted Document";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedTemporary_MiddleRowToTheEnd_NextPrevious()
    // CLAIM: The same on a list with a temporary source table.
    var
        Rows: TestPage "SRS Sorted Temporary";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('6 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Previous', 'Yes B/x');
        Observer.Expect('5 Previous', 'Yes A/old');
        Observer.Expect('6 rows after it', 'B C C104 C105  | /');
        Observer.Verify();
    end;

    [Test]
    procedure SavedRow_SortedTemporary_MiddleRowToTheEnd_Action()
    // CLAIM: The same on a list with a temporary source table.
    var
        Rows: TestPage "SRS Sorted Temporary";
        Walk: Text;
    begin
        Initialize();
        AddRows(5);
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Value.SetValue('x');
        Observer.Observe('2 SetValue x', Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value());
        while Rows.Next() and (StrLen(Walk) < 400) do
            Walk += Rows."No.".Value() + ' ';
        Observer.Observe('5 rows after it', Walk + '| ' + Rows."No.".Value() + '/' + Rows.Value.Value());
        Observer.Expect('1 Next', 'Yes B/old');
        Observer.Expect('2 SetValue x', 'B/x');
        Observer.Expect('3 Next', 'Yes C/old');
        Observer.Expect('4 Look', 'C/old');
        Observer.Expect('5 rows after it', 'C104 C105 B  | /');
        Observer.Verify();
    end;
}
