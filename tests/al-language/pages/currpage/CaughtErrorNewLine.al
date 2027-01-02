// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// local object: the table field's OnValidate that inserts the page's new line, the code of the control's OnValidate and the
//   page's row triggers are what is under test; the nine pages differ in one property each
// Fixtures used: own tables 85523, 85524 and 85537, codeunits 85525 and 85526, pages 85527 and 85529 to 85536 and 85538, test
//   codeunit 85528
// Area: the new line of a list that the table field's OnValidate inserted, when an error the control's OnValidate catches with
//   asserterror takes that insert back. Codeunit 95643 "LT NC Tests" has the four cells with SaveRecord and Update(false).
//   steps: an error caught directly, in a procedure, around Codeunit.Run; then SaveRecord, Update(false), Update(), Update(true),
//     alone, in pairs, before the error, or none; Commit before and after the error; Rec changed in the control or in the table
//     field; another row inserted; an error nobody catches
//   pages: List without and with row triggers, Worksheet, DelayedInsert, no AutoSplitKey, a descending view, a CardPart FactBox, a
//     table whose code numbers the key instead of AutoIncrement, a table with the number as its only key field
//   views: 0, 1, 2, 3 and 60 rows; the line started from the first and from the last row
//   opens: Page.Run of a filtered record, OpenEdit, RunModal with and without a filter, a filter set by the test (also one the lost line is outside of)
//   before: nothing, or the Value typed first
//   next calls: Value and Name SetValue, Next, Previous, First, Last, New, close
//   The reads of the open and of the first move are left out: they depend on what the test before left in the table.
//   Steps of a test are the letters of its Initialize call, run in order by the page.
//   Skipped: New() between two rows with adjacent numbers, and below the last of a descending view: BC raises "The line cannot be
//     split." before the validation starts.
//   Not covered: a ListPart, OpenNew, a row that code deletes, an error caught in the table field.
// BC versions: 27, 28, 29
table 85523 "PAG LostLine Line"
{
    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "PAG LostLine Log";
            begin
                if "Entry No." = 0 then
                    Insert(true);
                if StrPos(Log.Plan(), 'c') > 0 then
                    Value := 'c';
            end;
        }
        field(4; Value; Text[30]) { }
    }
    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.Add('T.Ins');
    end;

    trigger OnModify()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.Add('T.Mod');
    end;
}

table 85524 "PAG LostLine Key Line"
{
    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "PAG LostLine Log";
            begin
                if "Entry No." = 0 then begin
                    "Entry No." := 5000;
                    Insert(true);
                end;
                if StrPos(Log.Plan(), 'c') > 0 then
                    Value := 'c';
            end;
        }
        field(4; Value; Text[30]) { }
    }
    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.Add('T.Ins');
    end;

    trigger OnModify()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.Add('T.Mod');
    end;
}

codeunit 85525 "PAG LostLine Log"
{
    SingleInstance = true;

    var
        Steps: Text;
        Seen: Text;
        BoxReads: Text;
        TestNo: Integer;

    procedure Start(NewSteps: Text)
    begin
        TestNo += 1;
        Steps := NewSteps;
        Seen := '';
        BoxReads := '';
    end;

    procedure CurrentTest(): Integer
    begin
        exit(TestNo);
    end;

    /// <summary>A trigger of the page an earlier test opened is not logged: a page an error left reads on in the next test.</summary>
    procedure AddFrom(OpenedInTest: Integer; Entry: Text)
    begin
        if OpenedInTest = TestNo then
            Add(Entry);
    end;

    procedure Plan(): Text
    begin
        exit(Steps);
    end;

    procedure Add(Entry: Text)
    begin
        Seen += Entry + ';';
    end;

    procedure AddBox(Row: Text)
    begin
        BoxReads += Row + ';';
    end;

    procedure TakeBox() Result: Text
    begin
        Result := BoxReads;
        BoxReads := '';
    end;

    procedure Take() Result: Text
    begin
        Result := Seen;
        Seen := '';
    end;

    procedure InsertOther()
    var
        Line: Record "PAG LostLine Line";
    begin
        Line."Group Code" := 'G1';
        Line.Name := 'W';
        Line.Insert();
    end;
}

codeunit 85526 "PAG LostLine Fails"
{
    trigger OnRun()
    begin
        Error('caught around Codeunit.Run');
    end;
}

page 85527 "PAG LostLine Box"
{
    PageType = CardPart;
    SourceTable = "PAG LostLine Line";

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.AddBox(Rec.Name);
    end;
}

page 85529 "PAG LostLine Quiet"
{
    PageType = List;
    SourceTable = "PAG LostLine Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
}

page 85530 "PAG LostLine List"
{
    PageType = List;
    SourceTable = "PAG LostLine Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

page 85531 "PAG LostLine Sheet"
{
    PageType = Worksheet;
    SourceTable = "PAG LostLine Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

page 85532 "PAG LostLine Delayed"
{
    PageType = List;
    SourceTable = "PAG LostLine Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

page 85533 "PAG LostLine NoSplit"
{
    PageType = List;
    SourceTable = "PAG LostLine Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

page 85534 "PAG LostLine Descend"
{
    PageType = List;
    SourceTable = "PAG LostLine Line";
    AutoSplitKey = true;
    SourceTableView = sorting("Group Code", "Entry No.") order(descending);
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

page 85535 "PAG LostLine FactBox"
{
    PageType = List;
    SourceTable = "PAG LostLine Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PAG LostLine Box")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

page 85536 "PAG LostLine OwnKey"
{
    PageType = List;
    SourceTable = "PAG LostLine Key Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

table 85537 "PAG LostLine Single"
{
    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "PAG LostLine Log";
            begin
                if "Entry No." = 0 then
                    Insert(true);
                if StrPos(Log.Plan(), 'c') > 0 then
                    Value := 'c';
            end;
        }
        field(4; Value; Text[30]) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.Add('T.Ins');
    end;

    trigger OnModify()
    var
        Log: Codeunit "PAG LostLine Log";
    begin
        Log.Add('T.Mod');
    end;
}

page 85538 "PAG LostLine OneKey"
{
    PageType = List;
    SourceTable = "PAG LostLine Single";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        I: Integer;
                    begin
                        for I := 1 to StrLen(Log.Plan()) do
                            case Log.Plan()[I] of
                                'E':
                                    asserterror Error('taken back');
                                'H':
                                    TakeBack();
                                'R':
                                    asserterror Codeunit.Run(Codeunit::"PAG LostLine Fails");
                                'S':
                                    CurrPage.SaveRecord();
                                'F':
                                    CurrPage.Update(false);
                                'U':
                                    CurrPage.Update();
                                'T':
                                    CurrPage.Update(true);
                                'C':
                                    Commit();
                                'V':
                                    Rec.Value := 'x';
                                'W':
                                    Log.InsertOther();
                                'X':
                                    Error('not caught');
                            end;
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TestNo := Log.CurrentTest();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.AddFrom(TestNo, 'New(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.AddFrom(TestNo, 'Ins(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.AddFrom(TestNo, 'Mod(' + Rec.Name + '/' + Rec.Value + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddFrom(TestNo, 'AGR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddFrom(TestNo, 'AGCR(' + Rec.Name + '/' + Rec.Value + ')');
    end;

    local procedure TakeBack()
    begin
        asserterror Error('taken back');
    end;

    var
        Log: Codeunit "PAG LostLine Log";
        TestNo: Integer;
}

codeunit 85528 "PAG LostLine Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PAG LostLine Log";
        Trace: Text;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=/ T.Ins; | value=/V  | rows=/V; T.Ins;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B1/ T.Ins; | value=B1/V  | rows=B1/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins; | value=B2/V  | rows=B1/;B2/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=/ T.Ins;T.Mod; | value=/V  | rows=/V; T.Ins;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B1/ T.Ins;T.Mod; | value=B1/V  | rows=B1/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins;T.Mod; | value=B2/V  | rows=B1/;B2/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateTrue_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(true): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ET', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=/ T.Ins;T.Mod; | value=/V  | rows=/V; T.Ins;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateTrue_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(true): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ET', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B1/ T.Ins;T.Mod; | value=B1/V  | rows=B1/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateTrue_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(true): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ET', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins;T.Mod; | value=B2/V  | rows=B1/;B2/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=/ T.Ins;T.Mod; | value=/V  | rows=/V; T.Ins;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B1/ T.Ins;T.Mod; | value=B1/V  | rows=B1/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins;T.Mod; | value=B2/V  | rows=B1/;B2/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateTrue_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(true): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ET', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateTrue_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(true): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ET', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateTrue_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(true): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ET', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'next=true / New(/);AGCR(/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'previous=true B2/ AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.First();
        See('first', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'first=true B1/ AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenLast()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Last();
        See('last', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'last=true B3/ New(/);AGCR(/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenNew()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenNextValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'next=true / New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=B1/;B2/;B3/;/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenPreviousValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/V;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'previous=true B2/ AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V;B3/; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenNewValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=B1/;B2/;B3/;/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_ThreeRows_ThenValueNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'value=B3/V  | ' +
            'next=true / Mod(B3/V);T.Mod;New(/);AGCR(/); | ' +
            'rows=B1/;B2/;B3/V;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'next=true / New(/);AGCR(/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'previous=true B2/ AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.First();
        See('first', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'first=true B1/ AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenLast()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Last();
        See('last', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'last=true B3/ New(/);AGCR(/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenNew()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'rows=B1/;B2/;B3/;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenNextValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'next=true / New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=B1/;B2/;B3/;/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenPreviousValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/V;B3/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'previous=true B2/ AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V;B3/; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenNewValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/;/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=B1/;B2/;B3/;/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_ThreeRows_ThenValueNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B3/' and the table holds 'B1/;B2/;B3/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('ESF', 3);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B3/ T.Ins;Mod(A/);T.Mod;AGR(B3/);AGR(B2/);AGR(B1/);AGR(B3/);AGR(B3/);AGCR(B3/); | ' +
            'value=B3/V  | ' +
            'next=true / Mod(B3/V);T.Mod;New(/);AGCR(/); | ' +
            'rows=B1/;B2/;B3/V;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | next=false /  | rows=');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenNew()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | new=/ New(/);AGCR(/); | rows=');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenNewValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | new=/ New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_OneRow_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | next=true / New(/);AGCR(/); | rows=B1/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_OneRow_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | previous=false B1/  | rows=B1/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_OneRow_ThenFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.First();
        See('first', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | first=true B1/  | rows=B1/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_OneRow_ThenLast()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
        Moved: Boolean;
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Last();
        See('last', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'last=true B1/ New(/);AGCR(/);AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'rows=B1/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | name again=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | rows=');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenValueNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'name again=/ Ins(/V);T.Ins;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'rows=');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'name again=B2/ AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'rows=B1/;B2/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_ThenValueNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'name again=B2/ AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'rows=B1/;B2/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_EmptyView_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'name again=/ T.Ins;Mod(Z/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'rows=');
    end;

    [Test]
    [HandlerFunctions('List_ErrorUpdate_EmptyView_RunModal_ThenValueNameAgain_Handler')]
    procedure LostLine_List_ErrorUpdate_EmptyView_RunModal_ThenValueNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'name again=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not ex Ins(/V);T.Ins;Mod(Z/V);T.Mod; | ' +
            'rows=');
    end;

    [ModalPageHandler]
    procedure List_ErrorUpdate_EmptyView_RunModal_ThenValueNameAgain_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('Z');
        See('name again', CopyStr(GetLastErrorText(), 1, 79));
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;Z/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'name again=Z/ Mod(Z/);T.Mod;AGR(Z/);AGR(B1/);AGR(Z/);AGR(Z/);AGCR(Z/); | ' +
            'rows=B1/;Z/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows_ThenValueNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;Z/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'name again=Z/V Mod(Z/V);T.Mod;AGR(Z/V);AGR(B1/);AGR(Z/V);AGR(Z/V);AGCR(Z/V); | ' +
            'rows=B1/;Z/V;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_EmptyView_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=/ T.Ins; | name again=/ T.Ins; | rows=');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_TwoRows_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins; | name again=B2/  | rows=B1/;B2/;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_EmptyView_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=/ T.Ins;T.Mod; | name again=/ T.Ins;T.Mod; | rows=');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_TwoRows_ThenNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;Z/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins;T.Mod; | name again=Z/ T.Mod; | rows=B1/;Z/;');
    end;

    [Test]
    [HandlerFunctions('List_Error_EmptyView_RunModal_Handler')]
    procedure LostLine_List_Error_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins; | value=A/V  | rows=');
    end;

    [ModalPageHandler]
    procedure List_Error_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Error_TwoRows_RunModal_Handler')]
    procedure LostLine_List_Error_TwoRows_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins; | value=A/V  | rows=B1/;B2/;');
    end;

    [ModalPageHandler]
    procedure List_Error_TwoRows_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorSave_EmptyView_RunModal_Handler')]
    procedure LostLine_List_ErrorSave_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord: the page then shows 'A/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ES', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins;Mod(A/);T.Mod; | value=A/V  | rows= Mod(A/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_ErrorSave_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorSave_TwoRows_RunModal_Handler')]
    procedure LostLine_List_ErrorSave_TwoRows_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord: the page then shows 'A/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ES', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins;Mod(A/);T.Mod; | value=A/V  | rows=B1/;B2/; Mod(A/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_ErrorSave_TwoRows_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Error_TwoRows_RunModal_ThenNext_Handler')]
    procedure LostLine_List_Error_TwoRows_RunModal_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins; | next=false A/  | rows=B1/;B2/;');
    end;

    [ModalPageHandler]
    procedure List_Error_TwoRows_RunModal_ThenNext_Handler(var P: TestPage "PAG LostLine List")
    var
        Moved: Boolean;
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Error_TwoRows_RunModal_ThenPrevious_Handler')]
    procedure LostLine_List_Error_TwoRows_RunModal_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins; | previous=false A/  | rows=B1/;B2/;');
    end;

    [ModalPageHandler]
    procedure List_Error_TwoRows_RunModal_ThenPrevious_Handler(var P: TestPage "PAG LostLine List")
    var
        Moved: Boolean;
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Error_TwoRows_RunModal_ThenLast_Handler')]
    procedure LostLine_List_Error_TwoRows_RunModal_ThenLast()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins; | last=true A/  | rows=B1/;B2/;');
    end;

    [ModalPageHandler]
    procedure List_Error_TwoRows_RunModal_ThenLast_Handler(var P: TestPage "PAG LostLine List")
    var
        Moved: Boolean;
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Last();
        See('last', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_List_ErrorRecChangedUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, a change of Rec, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EVF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    [HandlerFunctions('List_ErrorRecChangedSave_OneRow_RunModal_Handler')]
    procedure LostLine_List_ErrorRecChangedSave_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, a change of Rec, SaveRecord: the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EVS', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;Mod(A/x);T.Mod; | ' +
            'name=/  | ' +
            'rows=B1/;');
    end;

    [ModalPageHandler]
    procedure List_ErrorRecChangedSave_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorRecChangedUpdate_OneRow_RunModal_Handler')]
    procedure LostLine_List_ErrorRecChangedUpdate_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, a change of Rec, Update(): the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EVU', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;Mod(A/x);T.Mod; | ' +
            'name=/  | ' +
            'rows=B1/;');
    end;

    [ModalPageHandler]
    procedure List_ErrorRecChangedUpdate_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_Sheet_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Sheet";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Sheet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Sheet_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Sheet";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Sheet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Sheet_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Sheet";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Sheet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Sheet_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Sheet";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Sheet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Sheet_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Sheet";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Sheet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Sheet_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Sheet";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Sheet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_NoSplit_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine NoSplit";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine NoSplit", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_NoSplit_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine NoSplit";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine NoSplit", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_NoSplit_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine NoSplit";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine NoSplit", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_NoSplit_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine NoSplit";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine NoSplit", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_NoSplit_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine NoSplit";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine NoSplit", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_NoSplit_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine NoSplit";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine NoSplit", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Descend_ErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Descend";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Descend", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Descend_ErrorUpdate_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Descend";
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Descend", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Descend_ErrorSaveUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Descend";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Descend", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Descend_ErrorUpdateFalse_TwoRows_FromLastRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Descend";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Descend", Line);
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Descend_ErrorUpdate_TwoRows_FromLastRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Descend";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Descend", Line);
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Descend_ErrorSaveUpdateFalse_TwoRows_FromLastRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Descend";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Descend", Line);
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | box reads= T.Ins;New(/);AGCR(/);New(/);AGCR(/); | name=/  | value=: /V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads=B1; T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'name=B1/  | ' +
            'value=B1: B1/V  | ' +
            'rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads=B2; T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'name=B2/  | ' +
            'value=B2: B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads= T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'name=/  | ' +
            'value=: /V  | ' +
            'rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorUpdate_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('EU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads=B1; T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'name=B1/  | ' +
            'value=B1: B1/V  | ' +
            'rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads=B2; T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'name=B2/  | ' +
            'value=B2: B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads= T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'name=/  | ' +
            'value=: /V  | ' +
            'rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorSaveUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads=B1; T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'name=B1/  | ' +
            'value=B1: B1/V  | ' +
            'rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_FactBox_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine FactBox";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine FactBox", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        Log.TakeBox();
        P.Name.SetValue('A');
        See('box reads', Log.TakeBox());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Box.Name.Value() + ': ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'box reads=B2; T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'name=B2/  | ' +
            'value=B2: B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_OwnKey_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '#/V;'.
    var
        KeyLine: Record "PAG LostLine Key Line";
        P: TestPage "PAG LostLine OwnKey";
    begin
        Initialize('EF', 0);
        KeyLine.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OwnKey", KeyLine);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=#/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_OwnKey_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;'.
    var
        KeyLine: Record "PAG LostLine Key Line";
        P: TestPage "PAG LostLine OwnKey";
    begin
        Initialize('EF', 2);
        KeyLine.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OwnKey", KeyLine);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/; Mod(B2/V);T.Mod;');
    end;

    [Test]
    [HandlerFunctions('OwnKey_ErrorUpdate_EmptyView_RunModal_Handler')]
    procedure LostLine_OwnKey_ErrorUpdate_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the Name SetValue raises the error, and the table holds ''.
    var
        Line: Record "PAG LostLine Key Line";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine OwnKey", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Key Line does not e T.Ins;Mod(A/);T.Mod; | ' +
            'name=/  | ' +
            'rows=');
    end;

    [ModalPageHandler]
    procedure OwnKey_ErrorUpdate_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine OwnKey")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 82));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OwnKey_ErrorUpdate_TwoRows_RunModal_Handler')]
    procedure LostLine_OwnKey_ErrorUpdate_TwoRows_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the Name SetValue raises the error, and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Key Line";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine OwnKey", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Key Line does not e T.Ins;Mod(A/);T.Mod; | ' +
            'name=/  | ' +
            'rows=B1/;B2/;');
    end;

    [ModalPageHandler]
    procedure OwnKey_ErrorUpdate_TwoRows_RunModal_Handler(var P: TestPage "PAG LostLine OwnKey")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 82));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_OpenEdit()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'Other/' and the table holds ''.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        P.OpenEdit();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=Other/ T.Ins;AGR(Other/);AGR(Other/);AGCR(Other/); | value=Other/V  | rows= Mod(Other/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_EmptyView_OpenEdit()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'Other/' and the table holds ''.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 0);
        P.OpenEdit();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=Other/ T.Ins;Mod(A/);T.Mod;AGR(Other/);AGR(Other/);AGCR(Other/); | ' +
            'value=Other/V  | ' +
            'rows= Mod(Other/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_OpenEdit()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'Other/' and the table holds 'B1/;B2/;'.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        P.OpenEdit();
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=Other/ T.Ins;AGR(Other/);AGR(B1/);AGR(B2/);AGR(Other/);AGR(Other/);AGCR(Other/); | ' +
            'value=Other/V  | ' +
            'rows=B1/;B2/; Mod(Other/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalse_TwoRows_OpenEdit()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'Other/' and the table holds 'B1/;B2/;'.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESF', 2);
        P.OpenEdit();
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=Other/ T.Ins;Mod(A/);T.Mod;AGR(Other/);AGR(B1/);AGR(B2/);AGR(Other/);AGR(Other/);AGCR(Other/); | ' +
            'value=Other/V  | ' +
            'rows=B1/;B2/; Mod(Other/V);T.Mod;');
    end;

    [Test]
    [HandlerFunctions('List_ErrorUpdateFalse_EmptyView_RunModal_Handler')]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [ModalPageHandler]
    procedure List_ErrorUpdateFalse_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorUpdateFalse_TwoRows_RunModal_Handler')]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_ErrorUpdateFalse_TwoRows_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorSaveUpdateFalse_EmptyView_RunModal_Handler')]
    procedure LostLine_List_ErrorSaveUpdateFalse_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [ModalPageHandler]
    procedure List_ErrorSaveUpdateFalse_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorSaveUpdateFalse_TwoRows_RunModal_Handler')]
    procedure LostLine_List_ErrorSaveUpdateFalse_TwoRows_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESF', 2);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_ErrorSaveUpdateFalse_TwoRows_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorUpdateFalse_TwoRows_RunModalNoFilter_Handler')]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_RunModalNoFilter()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'Other/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EF', 2);
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=Other/ T.Ins;AGR(Other/);AGR(B1/);AGR(B2/);AGR(Other/);AGR(Other/);AGCR(Other/); | ' +
            'value=Other/V  | ' +
            'rows=B1/;B2/; Mod(Other/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_ErrorUpdateFalse_TwoRows_RunModalNoFilter_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_List_ErrorInProcedureUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs an error caught in a procedure, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('HF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorInCodeunitUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs an error caught around Codeunit.Run, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('RF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_OtherInsertErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs the insert of another row, a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('WEF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorOtherInsertUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, the insert of another row, Update(false): the page then shows 'W/' and the table holds 'B1/;W/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EWF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=W/ T.Ins;AGR(W/);AGR(B1/);AGR(W/);AGR(W/);AGCR(W/); | value=W/V  | rows=B1/;W/V; Mod(W/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorOtherInsertSaveUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, the insert of another row, SaveRecord, Update(false): the page then shows 'W/' and the table holds 'B1/;W/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EWSF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=W/ T.Ins;Mod(A/);T.Mod;AGR(W/);AGR(B1/);AGR(W/);AGR(W/);AGCR(W/); | ' +
            'value=W/V  | ' +
            'rows=B1/;W/V; Mod(W/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_CommitErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs Commit, a caught error, Update(false): the page then shows 'A/' and the table holds 'B1/;A/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('CEF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=A/ T.Ins;AGR(A/);AGR(B1/);AGR(A/);AGR(A/);AGCR(A/); | value=A/V  | rows=B1/;A/V; Mod(A/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorCommitUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Commit, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ECF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalseUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false), Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EFF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorSaveUpdateFalseUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false), Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('ESFF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalseUpdate_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false), Update(): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EFU', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(), Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EUF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_TableFieldChangesRecErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs nothing before the table field changed Rec after its insert, a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('cEF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_TableFieldChangesRecErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs nothing before the table field changed Rec after its insert, a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('cEF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    [HandlerFunctions('List_TableFieldChangesRecErrorUpdate_EmptyView_RunModal_Handler')]
    procedure LostLine_List_TableFieldChangesRecErrorUpdate_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs nothing before the table field changed Rec after its insert, a caught error, Update(): the Name SetValue raises the error, and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('cEU', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;Mod(A/c);T.Mod; | ' +
            'name=/  | ' +
            'rows=');
    end;

    [ModalPageHandler]
    procedure List_TableFieldChangesRecErrorUpdate_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_TableFieldChangesRecErrorUpdate_OneRow_RunModal_Handler')]
    procedure LostLine_List_TableFieldChangesRecErrorUpdate_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs nothing before the table field changed Rec after its insert, a caught error, Update(): the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('cEU', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;Mod(A/c);T.Mod; | ' +
            'name=/  | ' +
            'rows=B1/;');
    end;

    [ModalPageHandler]
    procedure List_TableFieldChangesRecErrorUpdate_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_TableFieldChangesRecErrorSaveUpdateFalse_EmptyView_RunModal_Handler')]
    procedure LostLine_List_TableFieldChangesRecErrorSaveUpdateFalse_EmptyView_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs nothing before the table field changed Rec after its insert, a caught error, SaveRecord, Update(false): the Name SetValue raises the error, and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('cESF', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;Mod(A/c);T.Mod; | ' +
            'name=/  | ' +
            'rows=');
    end;

    [ModalPageHandler]
    procedure List_TableFieldChangesRecErrorSaveUpdateFalse_EmptyView_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_TableFieldChangesRecErrorSaveUpdateFalse_OneRow_RunModal_Handler')]
    procedure LostLine_List_TableFieldChangesRecErrorSaveUpdateFalse_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs nothing before the table field changed Rec after its insert, a caught error, SaveRecord, Update(false): the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('cESF', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;Mod(A/c);T.Mod; | ' +
            'name=/  | ' +
            'rows=B1/;');
    end;

    [ModalPageHandler]
    procedure List_TableFieldChangesRecErrorSaveUpdateFalse_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorUpdateFalseUncaught_OneRow_RunModal_Handler')]
    procedure LostLine_List_ErrorUpdateFalseUncaught_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false), an error nobody catches: the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('EFX', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''not caught'' T.Ins; | ' +
            'name=/  | ' +
            'value=/V T.Ins; | ' +
            'rows=B1/; Ins(/V);T.Ins;');
    end;

    [ModalPageHandler]
    procedure List_ErrorUpdateFalseUncaught_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', GetLastErrorText());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorSaveUncaught_OneRow_RunModal_Handler')]
    procedure LostLine_List_ErrorSaveUncaught_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, an error nobody catches: the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESX', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''not caught'' T.Ins;Mod(A/);T.Mod; | ' +
            'name=/  | ' +
            'value=/V T.Ins;Mod(A/V);T.Mod; | ' +
            'rows=B1/; Ins(/V);T.Ins;Mod(A/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_ErrorSaveUncaught_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', GetLastErrorText());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Uncaught_OneRow_RunModal_Handler')]
    procedure LostLine_List_Uncaught_OneRow_RunModal()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs an error nobody catches: the Name SetValue raises the error, and the table holds 'B1/;/V;A/V;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('X', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'error=Validation error for Field: Name,  Message = ''not caught'' T.Ins; | ' +
            'name=/  | ' +
            'value=/V T.Ins; | ' +
            'rows=B1/;/V;A/V; Ins(/V);T.Ins;AGR(/V);AGCR(/V);AGR(A/V);AGR(A/V);AGCR(A/V);');
    end;

    [ModalPageHandler]
    procedure List_Uncaught_OneRow_RunModal_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', GetLastErrorText());
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_SixtyRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins; | ' +
            'value=B60/V  | ' +
            'rows=0 not B, B60/V;#B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_SixtyRows_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
        Moved: Boolean;
    begin
        Initialize('EF', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins; | ' +
            'previous=true B59/  | ' +
            'rows=0 not B, #B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_SixtyRows_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
        Moved: Boolean;
    begin
        Initialize('EF', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins; | ' +
            'next=true /  | ' +
            'rows=0 not B, #B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_SixtyRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('ESF', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins;T.Mod; | ' +
            'value=B60/V  | ' +
            'rows=0 not B, B60/V;#B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_SixtyRows_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
        Moved: Boolean;
    begin
        Initialize('ESF', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins;T.Mod; | ' +
            'previous=true B59/  | ' +
            'rows=0 not B, #B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_SixtyRows_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
        Moved: Boolean;
    begin
        Initialize('ESF', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins;T.Mod; | ' +
            'next=true /  | ' +
            'rows=0 not B, #B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_SixtyRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EU', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins;T.Mod; | ' +
            'value=B60/V  | ' +
            'rows=0 not B, B60/V;#B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/; T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_SixtyRows_ThenPrevious()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
        Moved: Boolean;
    begin
        Initialize('EU', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Previous();
        See('previous', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins;T.Mod; | ' +
            'previous=true B59/  | ' +
            'rows=0 not B, #B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdate_SixtyRows_ThenNext()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B60/' and the table holds '0'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
        Moved: Boolean;
    begin
        Initialize('EU', 60);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        Moved := P.Next();
        See('next', Format(Moved, 0, 9) + ' ' + P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/  | ' +
            'name=B60/ T.Ins;T.Mod; | ' +
            'next=true /  | ' +
            'rows=0 not B, #B4/;#B5/;#B6/;#B7/;#B8/;#B9/;#B10/;#B11/;#B12/;#B13/;#B14/;#B15/;#B16/;#B17/;#B18/;#B19/;#B20/;#B21/;#B22/;#B23/;#B24/;#B25/;#B26/;#B27/;#B28/;#B29/;#B30/;#B31/;#B32/;#B33/;#B34/;#B35/;#B36/;#B37/;#B38/;#B39/;#B40/;#B41/;#B42/;#B43/;#B44/;#B45/;#B46/;#B47/;#B48/;#B49/;#B50/;#B51/;#B52/;#B53/;#B54/;#B55/;#B56/;#B57/;#B58/;#B59/;#B60/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_TestFilter()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        P.OpenEdit();
        P.Filter.SetFilter("Group Code", 'G1');
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows_TestFilter()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        P.OpenEdit();
        P.Filter.SetFilter("Group Code", 'G1');
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_TwoRows_FromLastRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.Last();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | name=B2/ T.Ins; | value=B2/V  | rows=B1/;B2/V; T.Mod;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '*/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('EF', 0);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=*/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/;*B1/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('EF', 1);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/;*B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;*B2/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('EF', 2);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/;*B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorUpdate_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '*/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('EU', 0);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=*/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorUpdate_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/;*B1/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('EU', 1);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/;*B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorUpdate_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/;*B2/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('EU', 2);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/;*B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorSaveUpdateFalse_EmptyView()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '*/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('ESF', 0);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=*/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorSaveUpdateFalse_OneRow()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B1/' and the table holds 'B1/;*B1/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('ESF', 1);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/;*B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_OneKey_ErrorSaveUpdateFalse_TwoRows()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;*B2/V;'.
    var
        Single: Record "PAG LostLine Single";
        P: TestPage "PAG LostLine OneKey";
    begin
        Initialize('ESF', 2);
        Single.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine OneKey", Single);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/;*B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_NameFilter()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;B2/;'.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        P.OpenEdit();
        P.Filter.SetFilter(Name, 'B*');
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B1/ T.Ins;AGR(B1/);AGR(B2/);AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'value=B1/V  | ' +
            'rows=B1/V;B2/; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows_NameFilter()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B1/' and the table holds 'B1/V;B2/;'.
    var
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        P.OpenEdit();
        P.Filter.SetFilter(Name, 'B*');
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B1/ T.Ins;Mod(A/);T.Mod;AGR(B1/);AGR(B2/);AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'value=B1/V  | ' +
            'rows=B1/V;B2/; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_EmptyView_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | value first=/v  | name=/ T.Ins; | value=/V  | rows=/V; T.Ins;');
    end;

    [Test]
    procedure LostLine_Quiet_ErrorUpdateFalse_OneRow_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Quiet";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Quiet", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/  | value first=/v  | name=B1/ T.Ins; | value=B1/V  | rows=B1/V; T.Mod;');
    end;

    [Test]
    [HandlerFunctions('Quiet_ErrorSaveUpdateFalse_EmptyView_RunModal_ValueFirst_Handler')]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_EmptyView_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the Name SetValue raises the error, and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine Quiet", Line);
        Verify(
            'new=/  | ' +
            'value first=/v  | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;T.Mod; | ' +
            'name=/v  | ' +
            'rows=');
    end;

    [ModalPageHandler]
    procedure Quiet_ErrorSaveUpdateFalse_EmptyView_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine Quiet")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Quiet_ErrorSaveUpdateFalse_OneRow_RunModal_ValueFirst_Handler')]
    procedure LostLine_Quiet_ErrorSaveUpdateFalse_OneRow_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine Quiet", Line);
        Verify(
            'new=/  | ' +
            'value first=/v  | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e T.Ins;T.Mod; | ' +
            'name=/v  | ' +
            'rows=B1/;');
    end;

    [ModalPageHandler]
    procedure Quiet_ErrorSaveUpdateFalse_OneRow_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine Quiet")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Quiet_Error_EmptyView_RunModal_ValueFirst_Handler')]
    procedure LostLine_Quiet_Error_EmptyView_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/v' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine Quiet", Line);
        Verify('new=/  | value first=/v  | name=A/v T.Ins; | value=A/V  | rows= T.Mod;');
    end;

    [ModalPageHandler]
    procedure Quiet_Error_EmptyView_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine Quiet")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Quiet_Error_OneRow_RunModal_ValueFirst_Handler')]
    procedure LostLine_Quiet_Error_OneRow_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/v' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine Quiet", Line);
        Verify('new=/  | value first=/v  | name=A/v T.Ins; | value=A/V  | rows=B1/; T.Mod;');
    end;

    [ModalPageHandler]
    procedure Quiet_Error_OneRow_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine Quiet")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=/ Ins(/v);T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_OneRow_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'value first=/v  | ' +
            'name=B1/ Ins(/v);T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'value=B1/V  | ' +
            'rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    [HandlerFunctions('List_ErrorSaveUpdateFalse_EmptyView_RunModal_ValueFirst_Handler')]
    procedure LostLine_List_ErrorSaveUpdateFalse_EmptyView_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the Name SetValue raises the error, and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'value first=/v  | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e Ins(/v);T.Ins;Mod(A/v);T.Mod; | ' +
            'name=/v  | ' +
            'rows=');
    end;

    [ModalPageHandler]
    procedure List_ErrorSaveUpdateFalse_EmptyView_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_ErrorSaveUpdateFalse_OneRow_RunModal_ValueFirst_Handler')]
    procedure LostLine_List_ErrorSaveUpdateFalse_OneRow_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the Name SetValue raises the error, and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'value first=/v  | ' +
            'error=Validation error for Field: Name,  Message = ''The PAG LostLine Line does not e Ins(/v);T.Ins;Mod(A/v);T.Mod; | ' +
            'name=/v  | ' +
            'rows=B1/;');
    end;

    [ModalPageHandler]
    procedure List_ErrorSaveUpdateFalse_OneRow_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        asserterror P.Name.SetValue('A');
        See('error', CopyStr(GetLastErrorText(), 1, 78));
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Error_EmptyView_RunModal_ValueFirst_Handler')]
    procedure LostLine_List_Error_EmptyView_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/v' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=A/v Ins(/v);T.Ins; | value=A/V  | rows= Mod(A/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_Error_EmptyView_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine List")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Error_OneRow_RunModal_ValueFirst_Handler')]
    procedure LostLine_List_Error_OneRow_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/v' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine List", Line);
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=A/v Ins(/v);T.Ins; | value=A/V  | rows=B1/; Mod(A/V);T.Mod;');
    end;

    [ModalPageHandler]
    procedure List_Error_OneRow_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine List")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_Delayed_ErrorUpdateFalse_EmptyView_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | value=/V  | rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorUpdateFalse_OneRow_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('EF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=B1/ T.Ins;AGR(B1/);AGR(B1/);AGCR(B1/); | value=B1/V  | rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorSaveUpdateFalse_EmptyView_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('ESF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'value first=/v  | ' +
            'name=/ T.Ins;Mod(A/v);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_Delayed_ErrorSaveUpdateFalse_OneRow_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, SaveRecord, Update(false): the page then shows 'B1/' and the table holds 'B1/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine Delayed";
    begin
        Initialize('ESF', 1);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine Delayed", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'value first=/v  | ' +
            'name=B1/ T.Ins;Mod(A/v);T.Mod;AGR(B1/);AGR(B1/);AGCR(B1/); | ' +
            'value=B1/V  | ' +
            'rows=B1/V; Mod(B1/V);T.Mod;');
    end;

    [Test]
    [HandlerFunctions('Delayed_Error_EmptyView_RunModal_ValueFirst_Handler')]
    procedure LostLine_Delayed_Error_EmptyView_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/v' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine Delayed", Line);
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=A/v T.Ins; | value=A/V  | rows=');
    end;

    [ModalPageHandler]
    procedure Delayed_Error_EmptyView_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine Delayed")
    begin
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Delayed_Error_OneRow_RunModal_ValueFirst_Handler')]
    procedure LostLine_Delayed_Error_OneRow_RunModal_ValueFirst()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error: the page then shows 'A/v' and the table holds 'B1/;'.
    var
        Line: Record "PAG LostLine Line";
    begin
        Initialize('E', 1);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"PAG LostLine Delayed", Line);
        Verify('new=/ New(/);AGCR(/); | value first=/v  | name=A/v T.Ins; | value=A/V  | rows=B1/;');
    end;

    [ModalPageHandler]
    procedure Delayed_Error_OneRow_RunModal_ValueFirst_Handler(var P: TestPage "PAG LostLine Delayed")
    begin
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('v');
        See('value first', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenNewNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'rows=');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_EmptyView_ThenNewNameAgainValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=/ T.Ins;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_ThenNewNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'rows=B1/;B2/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdateFalse_TwoRows_ThenNewNameAgainValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(false): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EF', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=B2/ T.Ins;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_EmptyView_ThenNewNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds ''.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=/ T.Ins;Mod(Z/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'rows=');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_EmptyView_ThenNewNameAgainValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows '/' and the table holds '/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 0);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=/ T.Ins;Mod(A/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=/ T.Ins;Mod(Z/);T.Mod;New(/);AGCR(/);New(/);AGCR(/); | ' +
            'value=/V  | ' +
            'rows=/V; Ins(/V);T.Ins;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows_ThenNewNameAgain()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=B2/ T.Ins;Mod(Z/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'rows=B1/;B2/;');
    end;

    [Test]
    procedure LostLine_List_ErrorUpdate_TwoRows_ThenNewNameAgainValue()
    // CLAIM: the table field inserts the new line, the control's OnValidate runs a caught error, Update(): the page then shows 'B2/' and the table holds 'B1/;B2/V;'.
    var
        Line: Record "PAG LostLine Line";
        P: TestPage "PAG LostLine List";
    begin
        Initialize('EU', 2);
        Line.SetRange("Group Code", 'G1');
        P.Trap();
        Page.Run(Page::"PAG LostLine List", Line);
        P.First();
        Log.Take();
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('A');
        See('name', P.Name.Value() + '/' + P.Value.Value());
        P.New();
        See('new', P.Name.Value() + '/' + P.Value.Value());
        P.Name.SetValue('Z');
        See('name again', P.Name.Value() + '/' + P.Value.Value());
        P.Value.SetValue('V');
        See('value', P.Name.Value() + '/' + P.Value.Value());
        P.Close();
        Verify(
            'new=/ New(/);AGCR(/); | ' +
            'name=B2/ T.Ins;Mod(A/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'new=/ New(/);AGCR(/); | ' +
            'name again=B2/ T.Ins;Mod(Z/);T.Mod;AGR(B2/);AGR(B1/);AGR(B2/);AGR(B2/);AGCR(B2/); | ' +
            'value=B2/V  | ' +
            'rows=B1/;B2/V; Mod(B2/V);T.Mod;');
    end;

    local procedure Initialize(Steps: Text; Rows: Integer)
    var
        Line: Record "PAG LostLine Line";
        KeyLine: Record "PAG LostLine Key Line";
        Single: Record "PAG LostLine Single";
        I: Integer;
    begin
        Line.DeleteAll();
        KeyLine.DeleteAll();
        Single.DeleteAll();
        Line."Group Code" := 'G0';
        Line.Name := 'Other';
        Line.Insert();
        for I := 1 to Rows do begin
            Line.Init();
            Line."Group Code" := 'G1';
            Line."Entry No." := I * 10;
            Line.Name := 'B' + Format(I);
            Line.Insert();
            KeyLine.TransferFields(Line);
            KeyLine.Insert();
            Single.TransferFields(Line);
            Single.Insert();
        end;
        Commit();
        Log.Start(Steps);
        Trace := '';
    end;

    /// <summary>What a step showed, and the triggers that ran since the step before.</summary>
    local procedure See(Step: Text; Shown: Text)
    begin
        if Trace <> '' then
            Trace += ' | ';
        Trace += Step + '=' + Shown + ' ' + Log.Take();
    end;

    local procedure Verify(Expected: Text)
    begin
        See('rows', StoredRows());
        Assert.AreEqual(Expected, Trace.TrimEnd(), 'what the page showed, raised and stored');
    end;

    local procedure StoredRows() Result: Text
    var
        Line: Record "PAG LostLine Line";
        KeyLine: Record "PAG LostLine Key Line";
        Single: Record "PAG LostLine Single";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.Count() > 10 then begin
            Line.SetFilter(Name, '<>B*');
            Result := Format(Line.Count()) + ' not B, ';
            Line.SetRange(Name);
            Line.SetFilter(Value, '<>%1', '');
        end;
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Value + ';';
            until Line.Next() = 0;
        KeyLine.SetRange("Group Code", 'G1');
        KeyLine.SetFilter("Entry No.", '>30');
        if KeyLine.FindSet() then
            repeat
                Result += '#' + KeyLine.Name + '/' + KeyLine.Value + ';';
            until KeyLine.Next() = 0;
        Single.SetFilter(Value, '<>%1', '');
        if Single.FindSet() then
            repeat
                Result += '*' + Single.Name + '/' + Single.Value + ';';
            until Single.Next() = 0;
    end;
}
