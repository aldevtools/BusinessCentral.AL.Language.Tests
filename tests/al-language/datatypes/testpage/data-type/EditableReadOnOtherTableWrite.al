// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope (Cloud)
// local object: the page shapes (with and without an Editable expression) and what their OnAfterGetRecord writes or reads are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own tables 54365 to 54367, codeunits 54368 and 54369, pages 54370 to 54379,
//   test codeunit 54381
// Probe (al-runner issue 5808): a TestPage opens a Worksheet over a stored table whose repeater has a control with
//   Editable = Rec.Kind = Rec.Kind::Order, so the client reads past its window of 20 rows (EditableExpressionReadOnEdges.al).
//   OnAfterGetRecord works on ANOTHER table than the source table. For which rows, and how often, has the trigger run after
//   OpenEdit, after Last() and after Close()?
//   Source rows (table 54365): row i of N has Line No. i and Kind (i - 1) mod 3 (Header, Order, Comment), so Order on row 2, 5, ...
//   The cells, each with 60 rows (the open leaves rows unread, so Last() has rows to read), once with the write in the trigger
//   and once in a codeunit procedure the trigger calls, all writes without RunTrigger:
//     Insert    a row into table 54366 (AutoIncrement key) holding Rec's Line No.: the log shows every run, in order;
//     Modify    Get, then add 1 to Runs on the marker row of Rec's Line No. (one marker per source row, seeded with 0);
//     Delete    delete the marker row of Rec's Line No. (if Delete() then, a row read twice is deleted once);
//     DeleteAll SetRange on Rec's Line No., then DeleteAll on the marker table.
//   Also: the direct Insert with 30 rows; the direct Insert on the page without the Editable expression, 30 and 60 rows;
//   and, with 30 rows and a marker for every row, a page whose OnAfterGetRecord only reads another table (Get on the marker
//   table; the rows the trigger ran for are kept in memory there, codeunit 54369).
//   Reading the observations: a list of numbers is Line No. values, a-b is a run of following values. <name> log = <count>|<runs
//   logged since the previous step>; marks = <marker rows left>|<those rows>; runs = <marker rows>|<rows>x<Runs value>.
//   A page read is <Line No. of the row the page stands on>/<Editable of Quantity>.
//   OpenEdit, Last() and Close() are called bare in the write cells: the corpus host disables writes inside TryFunctions.
// Result (observed on 27.5, 28.5 and 29.0, the values alike on the three):
//   - with the expression, the open leaves the page on row 1 (Quantity not editable) after the trigger ran for rows 1-20, row 1
//     again, then rows 20 to 40 of 60, or 20 to 30 of 30; Last() moves to the last row, after row 1 and rows 40-60 of 60, and
//     after no further row of 30; Close() runs it for none;
//   - without the expression, the open runs it for rows 1-20 and row 1 again (Quantity editable), Last() for rows 20 to the last;
//   - what the trigger wrote to the other table is there after the open and after Last(): every run's inserted row, the added Runs
//     of each run, the deleted markers (rows 41-60 left after the open, none after Last()); the writes through a codeunit
//     procedure show the same as the direct ones;
//   - the page whose trigger only reads another table runs it for the same rows as the Insert cell of 30 rows.
// Not measured: a Commit between seeding the rows and OpenEdit (every open here runs inside an uncommitted write
//   transaction); a page with InsertAllowed = true.
// Not measured: any move other than Last(); OpenView, OpenNew, TestPage.Trap, RunModal and Page.Run; writes from page
//   extensions or event subscribers; several writes per trigger; OnAfterGetCurrRecord on the page; Rename and ModifyAll;
//   RunTrigger = true and subscribers of the written table; a Delete() whose result is not read; a temporary source table, a
//   tree, a List page or another page type; other Editable expressions; filters; other row counts than 30 and 60 (the
//   codeunit, Modify, Delete and DeleteAll cells have 60 rows only); without the expression any write but the direct Insert;
//   a write that raises. A Get that finds no record in OnAfterGetRecord (marker of row 25 missing, 30 rows, with and without the
//   expression) has no test: the test stopped with an uncatchable FormAbortException (observe round) "Page <page name> has to close." on 27.5,
//   28.5 and 29.0.
// BC versions: 27, 28, 29

table 54365 "TP RW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Kind; Option) { OptionMembers = Header,Order,Comment; }
        field(3; Quantity; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 54366 "TP RW Insert Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 54367 "TP RW Mark"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Runs; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

codeunit 54368 "TP RW Writer"
{
    procedure InsertLog(LineNo: Integer)
    var
        InsertLog: Record "TP RW Insert Log";
    begin
        InsertLog."Line No." := LineNo;
        InsertLog.Insert();
    end;

    procedure ModifyMark(LineNo: Integer)
    var
        Mark: Record "TP RW Mark";
    begin
        Mark.Get(LineNo);
        Mark.Runs += 1;
        Mark.Modify();
    end;

    procedure DeleteMark(LineNo: Integer)
    var
        Mark: Record "TP RW Mark";
    begin
        Mark."Line No." := LineNo;
        if Mark.Delete() then;
    end;

    procedure DeleteAllMark(LineNo: Integer)
    var
        Mark: Record "TP RW Mark";
    begin
        Mark.SetRange("Line No.", LineNo);
        Mark.DeleteAll();
    end;
}

// The rows OnAfterGetRecord of the Get page ran for, in order, without a database write.
// Not the shared "SH Trace": that codeunit can insert into its own table, a write these cells must not have in their trigger.
codeunit 54369 "TP RW Trace"
{
    SingleInstance = true;

    var
        Lines: List of [Integer];

    procedure Add(LineNo: Integer)
    begin
        Lines.Add(LineNo);
    end;

    procedure Reset()
    begin
        Clear(Lines);
    end;

    // The entries since the last Take or Reset.
    procedure Take(var Taken: List of [Integer])
    var
        LineNo: Integer;
    begin
        Clear(Taken);
        foreach LineNo in Lines do
            Taken.Add(LineNo);
        Clear(Lines);
    end;
}

page 54370 "TP RW Insert"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        InsertLog."Entry No." := 0;
        InsertLog."Line No." := Rec."Line No.";
        InsertLog.Insert();
    end;

    var
        InsertLog: Record "TP RW Insert Log";
}

page 54371 "TP RW Insert Callee"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Writer.InsertLog(Rec."Line No.");
    end;

    var
        Writer: Codeunit "TP RW Writer";
}

page 54372 "TP RW Modify"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        MarkRow.Get(Rec."Line No.");
        MarkRow.Runs += 1;
        MarkRow.Modify();
    end;

    var
        MarkRow: Record "TP RW Mark";
}

page 54373 "TP RW Modify Callee"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Writer.ModifyMark(Rec."Line No.");
    end;

    var
        Writer: Codeunit "TP RW Writer";
}

page 54374 "TP RW Delete"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        MarkRow."Line No." := Rec."Line No.";
        if MarkRow.Delete() then;
    end;

    var
        MarkRow: Record "TP RW Mark";
}

page 54375 "TP RW Delete Callee"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Writer.DeleteMark(Rec."Line No.");
    end;

    var
        Writer: Codeunit "TP RW Writer";
}

page 54376 "TP RW DeleteAll"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        MarkRow.SetRange("Line No.", Rec."Line No.");
        MarkRow.DeleteAll();
    end;

    var
        MarkRow: Record "TP RW Mark";
}

page 54377 "TP RW DeleteAll Callee"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Writer.DeleteAllMark(Rec."Line No.");
    end;

    var
        Writer: Codeunit "TP RW Writer";
}

page 54378 "TP RW Insert NoExpr"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        InsertLog."Entry No." := 0;
        InsertLog."Line No." := Rec."Line No.";
        InsertLog.Insert();
    end;

    var
        InsertLog: Record "TP RW Insert Log";
}

page 54379 "TP RW Get"
{
    PageType = Worksheet;
    SourceTable = "TP RW Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = Rec.Kind = Rec.Kind::Order;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Trace.Add(Rec."Line No.");
        MarkRow.Get(Rec."Line No.");
    end;

    var
        Trace: Codeunit "TP RW Trace";
        MarkRow: Record "TP RW Mark";
}

codeunit 54381 "TP RW Other Table Write"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "TP RW Trace";
        SeenEntryNo: Integer;

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "TP RW Row";
        InsertLog: Record "TP RW Insert Log";
        Mark: Record "TP RW Mark";
        i: Integer;
    begin
        Row.DeleteAll();
        InsertLog.DeleteAll();
        Mark.DeleteAll();
        Trace.Reset();
        SeenEntryNo := 0;
        for i := 1 to RowCount do begin
            Row."Line No." := i;
            Row.Kind := (i - 1) mod 3;
            Row.Quantity := i;
            Row.Insert();
            Mark."Line No." := i;
            Mark.Insert();
        end;
    end;

    // The numbers in order, a run of following values as a-b.
    local procedure Runs(Numbers: List of [Integer]) Result: Text
    var
        i: Integer;
        First: Integer;
        Last: Integer;
    begin
        i := 1;
        while i <= Numbers.Count() do begin
            First := Numbers.Get(i);
            Last := First;
            i += 1;
            while Follows(Numbers, i, Last) do begin
                Last += 1;
                i += 1;
            end;
            if Result <> '' then
                Result += ',';
            if Last = First then
                Result += Format(First, 0, 9)
            else
                Result += Format(First, 0, 9) + '-' + Format(Last, 0, 9);
        end;
    end;

    local procedure Follows(Numbers: List of [Integer]; i: Integer; Last: Integer): Boolean
    begin
        if i > Numbers.Count() then
            exit(false);
        exit(Numbers.Get(i) = Last + 1);
    end;

    // The rows logged since the previous call.
    local procedure Logged(): Text
    var
        InsertLog: Record "TP RW Insert Log";
        Numbers: List of [Integer];
    begin
        InsertLog.SetFilter("Entry No.", '>%1', SeenEntryNo);
        if InsertLog.FindSet() then
            repeat
                Numbers.Add(InsertLog."Line No.");
                SeenEntryNo := InsertLog."Entry No.";
            until InsertLog.Next() = 0;
        exit(Format(Numbers.Count(), 0, 9) + '|' + Runs(Numbers));
    end;

    local procedure MarksLeft(): Text
    var
        Mark: Record "TP RW Mark";
        Numbers: List of [Integer];
    begin
        if Mark.FindSet() then
            repeat
                Numbers.Add(Mark."Line No.");
            until Mark.Next() = 0;
        exit(Format(Numbers.Count(), 0, 9) + '|' + Runs(Numbers));
    end;

    // The marker rows grouped by following rows with the same Runs value.
    local procedure MarkRuns() Result: Text
    var
        Mark: Record "TP RW Mark";
        Numbers: List of [Integer];
        Value: Integer;
    begin
        Result := Format(Mark.Count(), 0, 9) + '|';
        if not Mark.FindSet() then
            exit;
        Value := Mark.Runs;
        repeat
            if Mark.Runs <> Value then begin
                Result += Runs(Numbers) + 'x' + Format(Value, 0, 9) + ';';
                Clear(Numbers);
                Value := Mark.Runs;
            end;
            Numbers.Add(Mark."Line No.");
        until Mark.Next() = 0;
        Result += Runs(Numbers) + 'x' + Format(Value, 0, 9) + ';';
    end;

    local procedure Traced(): Text
    var
        Numbers: List of [Integer];
    begin
        Trace.Take(Numbers);
        exit(Format(Numbers.Count(), 0, 9) + '|' + Runs(Numbers));
    end;

    [TryFunction]
    local procedure TryOpen(var P: TestPage "TP RW Get")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "TP RW Get")
    var
        Value: Text;
    begin
        Value := P.LineCtl.Value();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "TP RW Get")
    begin
        P.Last();
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "TP RW Get")
    begin
        P.Close();
    end;

    [Test]
    procedure OtherTable_Insert_Direct30()
    var
        P: TestPage "TP RW Insert";
    begin
        Initialize(30);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log open', Logged());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log last', Logged());
        P.Close();
        Observer.Observe('log close', Logged());
        Observer.Expect('open', '1/No');
        Observer.Expect('log open', '32|1-20,1,20-30');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '30/No');
        Observer.Expect('log last', '0|');
        Observer.Expect('log close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Insert_Callee60()
    var
        P: TestPage "TP RW Insert Callee";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log open', Logged());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log last', Logged());
        P.Close();
        Observer.Observe('log close', Logged());
        Observer.Expect('open', '1/No');
        Observer.Expect('log open', '42|1-20,1,20-40');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('log last', '22|1,40-60');
        Observer.Expect('log close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Modify_Direct60()
    var
        P: TestPage "TP RW Modify";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('runs open', MarkRuns());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('runs last', MarkRuns());
        P.Close();
        Observer.Observe('runs close', MarkRuns());
        Observer.Expect('open', '1/No');
        Observer.Expect('runs open', '60|1x2;2-19x1;20x2;21-40x1;41-60x0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('runs last', '60|1x3;2-19x1;20x2;21-39x1;40x2;41-60x1;');
        Observer.Expect('runs close', '60|1x3;2-19x1;20x2;21-39x1;40x2;41-60x1;');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Modify_Callee60()
    var
        P: TestPage "TP RW Modify Callee";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('runs open', MarkRuns());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('runs last', MarkRuns());
        P.Close();
        Observer.Observe('runs close', MarkRuns());
        Observer.Expect('open', '1/No');
        Observer.Expect('runs open', '60|1x2;2-19x1;20x2;21-40x1;41-60x0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('runs last', '60|1x3;2-19x1;20x2;21-39x1;40x2;41-60x1;');
        Observer.Expect('runs close', '60|1x3;2-19x1;20x2;21-39x1;40x2;41-60x1;');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Delete_Direct60()
    var
        P: TestPage "TP RW Delete";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks open', MarksLeft());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks last', MarksLeft());
        P.Close();
        Observer.Observe('marks close', MarksLeft());
        Observer.Expect('open', '1/No');
        Observer.Expect('marks open', '20|41-60');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('marks last', '0|');
        Observer.Expect('marks close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Delete_Callee60()
    var
        P: TestPage "TP RW Delete Callee";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks open', MarksLeft());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks last', MarksLeft());
        P.Close();
        Observer.Observe('marks close', MarksLeft());
        Observer.Expect('open', '1/No');
        Observer.Expect('marks open', '20|41-60');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('marks last', '0|');
        Observer.Expect('marks close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_DeleteAll_Direct60()
    var
        P: TestPage "TP RW DeleteAll";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks open', MarksLeft());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks last', MarksLeft());
        P.Close();
        Observer.Observe('marks close', MarksLeft());
        Observer.Expect('open', '1/No');
        Observer.Expect('marks open', '20|41-60');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('marks last', '0|');
        Observer.Expect('marks close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_DeleteAll_Callee60()
    var
        P: TestPage "TP RW DeleteAll Callee";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks open', MarksLeft());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('marks last', MarksLeft());
        P.Close();
        Observer.Observe('marks close', MarksLeft());
        Observer.Expect('open', '1/No');
        Observer.Expect('marks open', '20|41-60');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('marks last', '0|');
        Observer.Expect('marks close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Insert_Direct60()
    var
        P: TestPage "TP RW Insert";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log open', Logged());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log last', Logged());
        P.Close();
        Observer.Observe('log close', Logged());
        Observer.Expect('open', '1/No');
        Observer.Expect('log open', '42|1-20,1,20-40');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/No');
        Observer.Expect('log last', '22|1,40-60');
        Observer.Expect('log close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Insert_NoExpression30()
    var
        P: TestPage "TP RW Insert NoExpr";
    begin
        Initialize(30);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log open', Logged());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log last', Logged());
        P.Close();
        Observer.Observe('log close', Logged());
        Observer.Expect('open', '1/Yes');
        Observer.Expect('log open', '21|1-20,1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '30/Yes');
        Observer.Expect('log last', '11|20-30');
        Observer.Expect('log close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Insert_NoExpression60()
    var
        P: TestPage "TP RW Insert NoExpr";
    begin
        Initialize(60);
        Clear(Observer);
        P.OpenEdit();
        Observer.Observe('open', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log open', Logged());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('on last', P.LineCtl.Value() + '/' + Format(P.QtyCtl.Editable()));
        Observer.Observe('log last', Logged());
        P.Close();
        Observer.Observe('log close', Logged());
        Observer.Expect('open', '1/Yes');
        Observer.Expect('log open', '21|1-20,1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('on last', '60/Yes');
        Observer.Expect('log last', '41|20-60');
        Observer.Expect('log close', '0|');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTable_Get_NoneMissing()
    var
        P: TestPage "TP RW Get";
    begin
        Initialize(30);
        Clear(Observer);
        ClearLastError();
        if TryOpen(P) then
            Observer.Observe('open', 'no error')
        else
            Observer.ObserveError('open');
        Observer.Observe('ran open', Traced());
        if TryRead(P) then
            Observer.Observe('on open', P.LineCtl.Value())
        else
            Observer.ObserveError('on open');
        if TryLast(P) then
            Observer.Observe('last', 'no error')
        else
            Observer.ObserveError('last');
        Observer.Observe('ran last', Traced());
        if TryRead(P) then
            Observer.Observe('on last', P.LineCtl.Value())
        else
            Observer.ObserveError('on last');
        if TryClose(P) then
            Observer.Observe('close', 'no error')
        else
            Observer.ObserveError('close');
        Observer.Expect('open', 'no error');
        Observer.Expect('ran open', '32|1-20,1,20-30');
        Observer.Expect('on open', '1');
        Observer.Expect('last', 'no error');
        Observer.Expect('ran last', '0|');
        Observer.Expect('on last', '30');
        Observer.Expect('close', 'no error');
        Observer.Verify();
    end;
}
