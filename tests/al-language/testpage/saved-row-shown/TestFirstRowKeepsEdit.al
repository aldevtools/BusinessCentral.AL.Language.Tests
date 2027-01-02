// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-previous-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup, and "SRS Row" of TestSavedRowShown.al
// Area: the first row of a list holds an edit, and Previous, First, GoToRecord or GoToKey stays on that row: when BC saves the edit.
//   ways that stay: Previous, First, GoToRecord and GoToKey of the first row, one after another, and GoToRecord of an edited second row (it leaves)
//   what ends it: Next, Last, GoToRecord of another row, a filter, New, Close, a page action, an action with RunObject, SetValue on a page variable
//   what does not: AssistEdit, a second edit, a row that test code inserts before the first one
//   the value set back to the stored one before or after the move, and the row deleted by test code in between
//   pages: List with OnAfterGetRecord, List with OnFindRecord and OnNextRecord, List with OnAfterGetCurrRecord and a factbox, ListPart
//   opened with OpenEdit, and with Page.Run on the first, the second and a later row
//   not covered: ShowAsTree, marked rows, a Rename of the edited row
// BC versions: 27.5+
// Every expected value was measured on BC 28.5 with the observing form of Probe Observer.

// local object: a SingleInstance log keeps its state for the session, so this test codeunit has one of its own.
codeunit 62204 "SRS First Log"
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
page 86467 "SRS First List"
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
                field(Checked; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Assist; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(PageVariable; PageVariable)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('variable ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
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
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "SRS First Run";
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Log: Codeunit "SRS First Log";
        PageVariable: Text;
        Shown: Text;
}

// local object: its definition is under test.
page 86468 "SRS First Served"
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

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "SRS First Run";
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

    var
        Log: Codeunit "SRS First Log";
}

// local object: its definition is under test.
page 92496 "SRS First Current"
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
                field(Checked; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Assist; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(PageVariable; PageVariable)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('variable ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "SRS First Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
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
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "SRS First Run";
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Shown := 'current ' + Rec.Value;
    end;

    var
        Log: Codeunit "SRS First Log";
        PageVariable: Text;
        Shown: Text;
}

// local object: the factbox of the list under test.
page 92489 "SRS First Box"
{
    PageType = CardPart;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Value; Rec.Value) { ApplicationArea = All; }
        }
    }
}

// local object: its definition is under test.
page 92498 "SRS First Part"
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
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
                field(Checked; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Assist; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(PageVariable; PageVariable)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('variable ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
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
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "SRS First Run";
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Log: Codeunit "SRS First Log";
        PageVariable: Text;
        Shown: Text;
}

// local object: the host of the part under test.
page 92499 "SRS First Host"
{
    PageType = Document;
    SourceTable = "SRS Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "SRS First Part") { ApplicationArea = All; }
        }
    }
}

// local object: the codeunit an action of the pages under test runs.
codeunit 86469 "SRS First Run"
{
    TableNo = "SRS Row";

    trigger OnRun()
    var
        Log: Codeunit "SRS First Log";
    begin
        Log.Add('codeunit ' + Rec.Value);
    end;
}

codeunit 92497 "SRS First Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cleanup: Codeunit ALTFixtureCleanup;
        Log: Codeunit "SRS First Log";
        Observer: Codeunit "Probe Observer";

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
        Row.Value := 'old';
        Row.Insert(false);
    end;

    local procedure GetRow(No: Code[10]) Row: Record "SRS Row"
    begin
        Row.Get(No);
    end;

    // The rows a save or an action changed, and what page code logged since the last call.
    local procedure Stored() Result: Text
    var
        Row: Record "SRS Row";
    begin
        Row.SetFilter(Note, '<>%1', '');
        if Row.FindSet() then
            repeat
                Result += Row."No." + ' ' + Row.Value + '/' + Row.Note + ';';
            until Row.Next() = 0;
        exit('|' + Result + '|' + Log.Take());
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenNext()
    // CLAIM: Previous on the edited first row answers No and saves nothing; Next saves the edit.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_First_ThenNext()
    // CLAIM: First on the edited first row answers Yes and saves nothing; Next saves the edit.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_PreviousTwiceAndFirst_ThenNext()
    // CLAIM: More moves that stay on the edited first row save nothing either.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Previous', 'No A/new/||');
        Observer.Expect('4 First', 'Yes A/new/||');
        Observer.Expect('5 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('6 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_GoToRecord_ThenNext()
    // CLAIM: GoToRecord of the edited first row itself answers Yes and saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToRecord A', Format(Rows.GoToRecord(GetRow('A'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_GoToKey_ThenNext()
    // CLAIM: GoToKey of the edited first row itself answers Yes and saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToKey A', Format(Rows.GoToKey('A')) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToKey A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_GoToKeyLowercase_ThenNext()
    // CLAIM: GoToKey with a lowercase text for a Code key finds no row: it answers No and saves the edit of the first row.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToKey a', Format(Rows.GoToKey('a')) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToKey a', 'No A/new/modified new|A new/modified new;|');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_ActionModifiesRec_RowNotEdited()
    // CLAIM: An action that modifies Rec itself on a row the test did not edit: the page saves nothing after it.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.ModifyRec.Invoke();
        Observer.Observe('1 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 ModifyRec', 'A/old/by action|A old/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_PreviousAndGoToRecord_ThenClose()
    // CLAIM: Close saves the edit that Previous and GoToRecord left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 GoToRecord A', Format(Rows.GoToRecord(GetRow('A'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('4 Close', Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('4 Close', '|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_SecondRow_GoToRecord_Saves()
    // CLAIM: GoToRecord of an edited row that is not the first one saves the edit.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('new');
        Observer.Observe('2 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 GoToRecord B', Format(Rows.GoToRecord(GetRow('B'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 Next', 'Yes B/old/||');
        Observer.Expect('2 SetValue', 'B/new/||');
        Observer.Expect('3 GoToRecord B', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Expect('4 Next', 'Yes C/old/|B new/modified new;|');
        Observer.Expect('5 Previous', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenLast()
    // CLAIM: Last saves the edit that Previous left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Last', 'Yes C/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenGoToRecordOfAnotherRow()
    // CLAIM: GoToRecord of another row saves the edit that Previous left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 GoToRecord C', Format(Rows.GoToRecord(GetRow('C'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 GoToRecord C', 'Yes C/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenFilter()
    // CLAIM: A filter saves the edit that Previous left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Filter.SetFilter("No.", '<>Y');
        Observer.Observe('3 filter', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 filter', 'A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenNew()
    // CLAIM: New saves the edit that Previous left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.New();
        Observer.Observe('3 New', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 New', '//|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenClose()
    // CLAIM: Close saves the edit that Previous left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Close', '|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_First_ThenClose()
    // CLAIM: Close saves the edit that First left unsaved.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 Close', '|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenAction()
    // CLAIM: A page action saves the edit that Previous left unsaved before its trigger runs.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Look', 'A/new/modified new|A new/modified new;|look new, before new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenActionModifiesRec()
    // CLAIM: An action that modifies Rec itself: the page saves the edit before it and nothing after it.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.ModifyRec.Invoke();
        Observer.Observe('3 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 ModifyRec', 'A/new/by action|A new/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_First_ThenRunObject()
    // CLAIM: An action with RunObject saves the edit before the codeunit runs.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.RunCodeunit.Invoke();
        Observer.Observe('3 RunCodeunit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 RunCodeunit', 'A/new/modified new|A new/modified new;|codeunit new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenSecondEdit()
    // CLAIM: A second edit after Previous is saved with the first one.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('newer');
        Observer.Observe('3 second SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 second SetValue', 'A/newer/||');
        Observer.Expect('4 Next', 'Yes B/old/|A newer/modified newer;|');
        Observer.Expect('5 Previous', 'Yes A/newer/modified newer|A newer/modified newer;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenStoredValue_Next()
    // CLAIM: The value set back to the stored one after Previous is still saved by Next (OnModify runs).
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('old');
        Observer.Observe('3 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 SetValue of the stored value', 'A/old/||');
        Observer.Expect('4 Next', 'Yes B/old/|A old/modified old;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValue_Previous_Next()
    // CLAIM: The value set back to the stored one before Previous is saved by Next as well.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('old');
        Observer.Observe('2 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 SetValue of the stored value', 'A/old/||');
        Observer.Expect('3 Previous', 'No A/old/||');
        Observer.Expect('4 Next', 'Yes B/old/|A old/modified old;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueValidated_Previous_Close()
    // CLAIM: SetValue of the stored value on a control with OnValidate, then Previous: Close saves the row (OnModify runs).
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Checked.SetValue('old');
        Observer.Observe('1 SetValue of the stored value, OnValidate', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue of the stored value, OnValidate', 'A/old/||validate old, before old;');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 Close', '|A old/modified old;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueOnly_Previous_Close()
    // CLAIM: SetValue of the stored value on a control without OnValidate is no edit: Close saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('old');
        Observer.Observe('1 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue of the stored value', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 Close', '||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_BlankSetToBlank_Previous_Close()
    // CLAIM: SetValue of a blank text on a blank field, then Previous: Close saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Note.SetValue('');
        Observer.Observe('1 SetValue of the blank Note', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue of the blank Note', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 Close', '||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_BlankSetToBlank_Previous_ThenPageVariable()
    // CLAIM: SetValue of a blank text on a blank field is no edit: SetValue on a page variable control saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Note.SetValue('');
        Observer.Observe('1 SetValue of the blank Note', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the blank Note', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/||variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenAssistEdit()
    // CLAIM: AssistEdit sees the edit and saves nothing; Next saves it.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Assist.AssistEdit();
        Observer.Observe('3 AssistEdit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 AssistEdit', 'A/new/||assist new, before old;');
        Observer.Expect('4 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenPageVariable()
    // CLAIM: SetValue on a page variable control saves the edit first.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 SetValue of the page variable', 'A/new/modified new|A new/modified new;|variable new, before new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueValidated_Previous_ThenPageVariable()
    // CLAIM: SetValue on a page variable control saves the row first, also when the edit set the stored value.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Checked.SetValue('old');
        Observer.Observe('1 SetValue of the stored value, OnValidate', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the stored value, OnValidate', 'A/old/||validate old, before old;');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/modified old|A old/modified old;|variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueOnly_Previous_ThenPageVariable()
    // CLAIM: SetValue of the stored value on a control without OnValidate is no edit: SetValue on a page variable control saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('old');
        Observer.Observe('1 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the stored value', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/||variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowInsertedBefore()
    // CLAIM: A row that test code inserts before the first one does not change what Previous answers.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        AddRow('0');
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Previous', 'No A/new/||');
        Observer.Expect('5 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_OpenedOnTheFirstRow_First()
    // CLAIM: Page.Run on the first row: First saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"SRS First List", GetRow('A'));
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_OpenedOnTheSecondRow_Previous()
    // CLAIM: Page.Run on the second row: Previous from there leaves the row and saves it.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"SRS First List", GetRow('B'));
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'B/new/||');
        Observer.Expect('2 Previous', 'Yes A/old/|B new/modified new;|');
        Observer.Expect('3 Next', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_OpenedOnTheSecondRow_PreviousTwice()
    // CLAIM: Page.Run on the second row, Previous to the first one, an edit there: Previous saves nothing.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"SRS First List", GetRow('B'));
        Observer.Observe('1 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('new');
        Observer.Observe('2 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 Previous', 'Yes A/old/||');
        Observer.Expect('2 SetValue', 'A/new/||');
        Observer.Expect('3 Previous', 'No A/new/||');
        Observer.Expect('4 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_Previous_ThenNext()
    // CLAIM: The same on a list served by OnFindRecord and OnNextRecord.
    var
        Rows: TestPage "SRS First Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_First_ThenActionModifiesRec()
    // CLAIM: The same on a list served by OnFindRecord and OnNextRecord, with an action that modifies Rec.
    var
        Rows: TestPage "SRS First Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.ModifyRec.Invoke();
        Observer.Observe('3 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 ModifyRec', 'A/new/by action|A new/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_ActionModifiesRec_RowNotEdited()
    // CLAIM: The same on a list served by OnFindRecord and OnNextRecord.
    var
        Rows: TestPage "SRS First Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.ModifyRec.Invoke();
        Observer.Observe('1 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 ModifyRec', 'A/old/by action|A old/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_OpenedOnTheSecondRow_Previous()
    // CLAIM: Opened on the second row, Previous leaves it and saves it.
    var
        Rows: TestPage "SRS First Served";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"SRS First Served", GetRow('B'));
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'B/new/||');
        Observer.Expect('2 Previous', 'Yes A/old/|B new/modified new;|');
        Observer.Expect('3 Next', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_GoToRecord_ThenNext()
    // CLAIM: GoToRecord of the edited first row saves nothing.
    var
        Rows: TestPage "SRS First Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToRecord A', Format(Rows.GoToRecord(GetRow('A'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_Previous_ThenNext()
    // CLAIM: The same on a list with OnAfterGetCurrRecord; the factbox shows the stored row.
    var
        Rows: TestPage "SRS First Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 Previous', 'No A/new//old||');
        Observer.Expect('3 Next', 'Yes B/old//old|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new/new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_First_ThenRunObject()
    // CLAIM: After the action the factbox shows the value the page saved before it.
    var
        Rows: TestPage "SRS First Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Rows.RunCodeunit.Invoke();
        Observer.Observe('3 RunCodeunit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 First', 'Yes A/new//old||');
        Observer.Expect('3 RunCodeunit', 'A/new/modified new/new|A new/modified new;|codeunit new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_Previous_ThenAction()
    // CLAIM: After the action the factbox shows the value the page saved before it.
    var
        Rows: TestPage "SRS First Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 Previous', 'No A/new//old||');
        Observer.Expect('3 Look', 'A/new/modified new/new|A new/modified new;|look new, before new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_First_ThenAssistEdit()
    // CLAIM: AssistEdit saves nothing; Next saves the edit.
    var
        Rows: TestPage "SRS First Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Rows.Assist.AssistEdit();
        Observer.Observe('3 AssistEdit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 First', 'Yes A/new//old||');
        Observer.Expect('3 AssistEdit', 'A/new//old||assist new, before old;');
        Observer.Expect('4 Next', 'Yes B/old//old|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_Previous_ThenNext()
    // CLAIM: The same on a ListPart.
    var
        Host: TestPage "SRS First Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Value.SetValue('new');
        Observer.Observe('1 SetValue', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_GoToRecord_ThenNext()
    // CLAIM: GoToRecord of the edited first row saves nothing on a ListPart.
    var
        Host: TestPage "SRS First Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Value.SetValue('new');
        Observer.Observe('1 SetValue', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 GoToRecord A', Format(Host.Lines.GoToRecord(GetRow('A'))) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_StoredValueValidated_Previous_ThenPageVariable()
    // CLAIM: SetValue on a page variable control saves the row first on a ListPart.
    var
        Host: TestPage "SRS First Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Checked.SetValue('old');
        Observer.Observe('1 SetValue of the stored value, OnValidate', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Host.Lines.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the stored value, OnValidate', 'A/old/||validate old, before old;');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/modified old|A old/modified old;|variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_First_ThenAssistEdit()
    // CLAIM: AssistEdit saves nothing on a ListPart; Next saves the edit.
    var
        Host: TestPage "SRS First Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Value.SetValue('new');
        Observer.Observe('1 SetValue', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Host.Lines.First()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Host.Lines.Assist.AssistEdit();
        Observer.Observe('3 AssistEdit', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 AssistEdit', 'A/new/||assist new, before old;');
        Observer.Expect('4 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Next()
    // CLAIM: Test code deleted the edited row: Next answers No, and the page stays on it.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Next', 'No A/new/||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Last()
    // CLAIM: Test code deleted the edited row: Last answers Yes, and the page stays on it.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        Observer.Observe('4 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Last', 'Yes A/new/||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Action()
    // CLAIM: Test code deleted the edited row: a page action does not run its trigger.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Look', 'A/new/||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Close()
    // CLAIM: Test code deleted the edited row: Close raises an error.
    var
        Rows: TestPage "SRS First List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        asserterror Rows.Close();
        Observer.ObserveError('4 Close');
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Close|text', 'The SRS Row does not exist. Identification fields and values: No.=''A''');
        Observer.Expect('4 Close|code', 'TestWrapped');
        Observer.Verify();
    end;
}
