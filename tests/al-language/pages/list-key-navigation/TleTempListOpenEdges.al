// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160); own table 68982, codeunits 68983 and 68984, pages 68985 and 68986,
//   test codeunit 68987
// Probe (al-runner issue 12438): a list over a temporary table whose OnOpenPage leaves Rec on a row, with and without
//   OnFindRecord: what First(), Next(), Previous(), Last() and GoToRecord read after the open when rows are left
//   unread above or below the row (5 to 80 rows), and Previous() past the top row held and
//   Next() onto the bottom row held with 1, 20, 21 and 40 rows left unread past it; 10 and 19 above;
//   First() and Last() after a block read past an edge.
// Round 2 (al-runner issue 12535): Rec left on row 1 of 21 and 45, the *Rows_RecOnRow1_* cells: with and without OnFindRecord
//   the open reads rows 1 to 20, and the moves past them read the same rows on both pages. Last() there reads no current row
//   first (R20..21 of 21, R20..45 of 45).
// Log: F<row Rec stood on>(<which>)<1 or 0>@<row after> for OnFindRecord; R<from>..<to> for a run of OnAfterGetRecord.
// Result (BC 27.5, 28.5, 29.0 alike): First() and Last() past the rows held read the current row, then from the edge of
//   them to that end of the view; Previous() on the top row held with rows above reads up to 20 of them, and answers
//   false after 1, 4, 9, 10 or 19 rows and true, moving one up, after 20 (of 20, 21 or 40 unread); the Next() onto the bottom
//   row held with rows below reads from the row before it and up to 20 rows below, and again after a full block of 20;
//   after a block, First() and Last() read the current row and then from the edge.
//   GoToRecord and GoToKey to a row above read the current row, then the rows above.
// Not measured: a part, a modal page, a filtered or descending view, OnNextRecord.
// Round 3 (al-runner issue 12770), the Call_* cells: Rec on row 1 of 21, 45 and 65, with and without 20 Next() calls first,
//   then a GoToKey, GoToRecord, an action that does nothing or a read of the column's Visible, and two moves. The same on
//   27.5, 28.5 and 29.0. GoTo to row 10, read before the last row read, reads nothing; to a row not read it reads on in blocks until the row is
//   read. The property read changes nothing. The action reads the list again from the current row. Each cell pins its rows.
// Round 4 (al-runner issue 12770), the Forget_* cells: 45 and 65 rows, Next() 20 times, then GoToKey, GoToRecord, a read of
//   the column's Visible or an action with a body, then Last() or Next() past the rows held. The same on 27.5, 28.5 and 29.0.
//   None of these calls ends the reading on past the rows held: Last() reads the current row and then from the edge, and the
//   Next() onto the bottom row held reads on. The action that does Rec.Get of row 30 reads the list again from row 30.
//   At 45 rows that read reaches row 45, so no row is left past the held ones and the moves after it read nothing.
// Round 5 (al-runner issue 12770), the Edge_* cells: GoToKey or GoToRecord onto the last row read with rows left below,
//   then Next() twice. The same on 27.5, 28.5 and 29.0: the GoTo reads on, as the Next() onto that row does, and the two
//   Next() calls after it read nothing.
// local object: the page's own trigger calls are what the test checks
// BC versions: 27, 28, 29

table 68982 "LT TE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 68983 "LT TE Setup"
{
    SingleInstance = true;

    var
        Total: Integer;
        StandNo: Integer;

    procedure Setup(NewTotal: Integer; NewStandNo: Integer)
    begin
        Total := NewTotal;
        StandNo := NewStandNo;
    end;

    procedure Rows(): Integer
    begin
        exit(Total);
    end;

    procedure StandsOn(): Integer
    begin
        exit(StandNo);
    end;
}

codeunit 68984 "LT TE Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        First: Integer;
        Last: Integer;
        Dir: Integer;
        Running: Boolean;

    procedure Read(No: Integer)
    begin
        if Running then
            if (Abs(No - Last) = 1) and ((Dir = 0) or (No - Last = Dir)) then begin
                Dir := No - Last;
                Last := No;
                exit;
            end;
        Close();
        Running := true;
        First := No;
        Last := No;
        Dir := 0;
    end;

    procedure Find(Entry: Text)
    begin
        Close();
        Log += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Close();
        Result := Log;
        Log := '';
    end;

    local procedure Close()
    begin
        if not Running then
            exit;
        Running := false;
        if First = Last then
            Log += 'R' + Format(First) + ';'
        else
            Log += 'R' + Format(First) + '..' + Format(Last) + ';';
    end;
}

page 68985 "LT TE Find List"
{
    PageType = List;
    SourceTable = "LT TE Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        Rec.Get(Setup.StandsOn());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Before: Integer;
        Found: Boolean;
    begin
        Before := Rec."No.";
        Found := Rec.Find(Which);
        Trace.Find('F' + Format(Before) + '(' + Which + ')' + CopyStr(Format(Found, 0, 2), 1, 1) + '@' + Format(Rec."No."));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Read(Rec."No.");
    end;

    var
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";
}

page 68986 "LT TE Plain List"
{
    PageType = List;
    SourceTable = "LT TE Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Noop)
            {
                trigger OnAction()
                begin
                end;
            }
            action(Mark)
            {
                trigger OnAction()
                begin
                    Trace.Find('A');
                end;
            }
            action(GetRow30)
            {
                trigger OnAction()
                begin
                    Rec.Get(30);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        Rec.Get(Setup.StandsOn());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Read(Rec."No.");
    end;

    var
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";
}

codeunit 68987 "LT TE Temp List Edge Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";

    [Test]
    procedure Find_5Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 1, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..5;R1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 1, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..5;R1;');
        Observer.Expect('1last', '1|5|');
        Observer.Expect('2prev', '1|4|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow1_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 1, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..5;R1;');
        Observer.Expect('1next', '1|2|');
        Observer.Expect('2prev', '1|1|');
        Observer.Expect('3prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow5_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 5, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow5_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 5, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..1;');
        Observer.Expect('1last', '1|5|');
        Observer.Expect('2prev', '1|4|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow5_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 5, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..1;');
        Observer.Expect('1next', '0|5|');
        Observer.Expect('2prev', '1|4|');
        Observer.Expect('3prev', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow6_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 24 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..24;R6..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 24 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..24;R6..1;');
        Observer.Expect('1last', '1|24|');
        Observer.Expect('2prev', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 24 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..24;R6..1;');
        Observer.Expect('1next', '1|7|');
        Observer.Expect('2prev', '1|6|');
        Observer.Expect('3prev', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow6_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..25;R6..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..25;R6..1;');
        Observer.Expect('1last', '1|25|');
        Observer.Expect('2prev', '1|24|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..25;R6..1;');
        Observer.Expect('1next', '1|7|');
        Observer.Expect('2prev', '1|6|');
        Observer.Expect('3prev', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow6_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 26 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..25;R6..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 26 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..25;R6..1;');
        Observer.Expect('1last', '1|26|R6;R25..26;');
        Observer.Expect('2prev', '1|25|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 26 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '6|F6(=>)1@6;R6..25;R6..1;');
        Observer.Expect('1next', '1|7|');
        Observer.Expect('2prev', '1|6|');
        Observer.Expect('3prev', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow20_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 24 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '20|F20(=>)1@20;R20..24;R20..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 24 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '20|F20(=>)1@20;R20..24;R20..1;');
        Observer.Expect('1last', '1|24|');
        Observer.Expect('2prev', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 24 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '20|F20(=>)1@20;R20..24;R20..1;');
        Observer.Expect('1next', '1|21|');
        Observer.Expect('2prev', '1|20|');
        Observer.Expect('3prev', '1|19|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow21_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..25;R21..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..25;R21..1;');
        Observer.Expect('1last', '1|25|');
        Observer.Expect('2prev', '1|24|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..25;R21..1;');
        Observer.Expect('1next', '1|22|');
        Observer.Expect('2prev', '1|21|');
        Observer.Expect('3prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow22_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 26 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..26;R22..2;');
        Observer.Expect('1first', '1|1|R22;R2..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 26 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..26;R22..2;');
        Observer.Expect('1last', '1|26|');
        Observer.Expect('2prev', '1|25|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 26 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..26;R22..2;');
        Observer.Expect('1next', '1|23|');
        Observer.Expect('2prev', '1|22|');
        Observer.Expect('3prev', '1|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1first', '1|1|R30;R10..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1last', '1|60|R30;R49..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1next', '1|31|');
        Observer.Expect('2prev', '1|30|');
        Observer.Expect('3prev', '1|29|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow40_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 40, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '40|F40(=>)1@40;R40..59;R40..20;');
        Observer.Expect('1first', '1|1|R40;R20..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow40_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 40, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '40|F40(=>)1@40;R40..59;R40..20;');
        Observer.Expect('1last', '1|60|R40;R59..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow40_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 40, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '40|F40(=>)1@40;R40..59;R40..20;');
        Observer.Expect('1next', '1|41|');
        Observer.Expect('2prev', '1|40|');
        Observer.Expect('3prev', '1|39|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow41_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 41, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '41|F41(=>)1@41;R41..60;R41..21;');
        Observer.Expect('1first', '1|1|R41;R21..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow41_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 41, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '41|F41(=>)1@41;R41..60;R41..21;');
        Observer.Expect('1last', '1|60|');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow41_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 41, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '41|F41(=>)1@41;R41..60;R41..21;');
        Observer.Expect('1next', '1|42|');
        Observer.Expect('2prev', '1|41|');
        Observer.Expect('3prev', '1|40|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow42_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 42, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '42|F42(=>)1@42;R42..60;R42..22;');
        Observer.Expect('1first', '1|1|R42;R22..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow42_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 42, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '42|F42(=>)1@42;R42..60;R42..22;');
        Observer.Expect('1last', '1|60|');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow42_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 42, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '42|F42(=>)1@42;R42..60;R42..22;');
        Observer.Expect('1next', '1|43|');
        Observer.Expect('2prev', '1|42|');
        Observer.Expect('3prev', '1|41|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow22_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..41;R22..2;');
        Observer.Expect('1first', '1|1|R22;R2..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..41;R22..2;');
        Observer.Expect('1last', '1|60|R22;R41..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..41;R22..2;');
        Observer.Expect('1next', '1|23|');
        Observer.Expect('2prev', '1|22|');
        Observer.Expect('3prev', '1|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow21_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..40;R21..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..40;R21..1;');
        Observer.Expect('1last', '1|60|R21;R40..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..40;R21..1;');
        Observer.Expect('1next', '1|22|');
        Observer.Expect('2prev', '1|21|');
        Observer.Expect('3prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow20_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '20|F20(=>)1@20;R20..39;R20..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '20|F20(=>)1@20;R20..39;R20..1;');
        Observer.Expect('1last', '1|60|R20;R39..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '20|F20(=>)1@20;R20..39;R20..1;');
        Observer.Expect('1next', '1|21|');
        Observer.Expect('2prev', '1|20|');
        Observer.Expect('3prev', '1|19|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow61_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 80 rows and Rec left on row 61, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '61|F61(=>)1@61;R61..80;R61..41;');
        Observer.Expect('1first', '1|1|R61;R41..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow61_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 80 rows and Rec left on row 61, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '61|F61(=>)1@61;R61..80;R61..41;');
        Observer.Expect('1last', '1|80|');
        Observer.Expect('2prev', '1|79|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow61_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 80 rows and Rec left on row 61, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '61|F61(=>)1@61;R61..80;R61..41;');
        Observer.Expect('1next', '1|62|');
        Observer.Expect('2prev', '1|61|');
        Observer.Expect('3prev', '1|60|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow21_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 80 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..40;R21..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 80 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..40;R21..1;');
        Observer.Expect('1last', '1|80|R21;R40..80;');
        Observer.Expect('2prev', '1|79|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 80 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '21|F21(=>)1@21;R21..40;R21..1;');
        Observer.Expect('1next', '1|22|');
        Observer.Expect('2prev', '1|21|');
        Observer.Expect('3prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_PreviousPastTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Previous() 19 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 19, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1up', '1|11|');
        Observer.Expect('2prev', '1|10|');
        Observer.Expect('3prev', '0|10|R9..1;');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_NextPastTheBottomRow()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Next() 19 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 19, '1down');
        MoveFind(P, 'Next', 1, '2next');
        MoveFind(P, 'Next', 1, '3next');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1down', '1|49|R48..60;');
        Observer.Expect('2next', '1|50|');
        Observer.Expect('3next', '1|51|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_PreviousPastTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, Previous() 20 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1up', '1|5|');
        Observer.Expect('2prev', '0|5|R4..1;');
        Observer.Expect('3prev', '1|4|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_NextPastTheBottomRow()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, Next() 5 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 5, '1down');
        MoveFind(P, 'Next', 1, '2next');
        MoveFind(P, 'Next', 1, '3next');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1down', '1|30|');
        Observer.Expect('2next', '0|30|');
        Observer.Expect('3next', '0|30|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo1_ThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo1_ThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '0|1|');
        Observer.Expect('3move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo3_ThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 3, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1goto', '1|3|R25;R5..1;');
        Observer.Expect('2move', '1|4|');
        Observer.Expect('3move', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo3_ThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 3, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1goto', '1|3|R25;R5..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo1_ThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1goto', '1|1|R30;R10..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo1_ThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1goto', '1|1|R30;R10..1;');
        Observer.Expect('2move', '0|1|');
        Observer.Expect('3move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo60_ThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 60, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1goto', '1|60|R30;R10..1;R48..60;');
        Observer.Expect('2move', '0|60|');
        Observer.Expect('3move', '0|60|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo60_ThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 60, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1goto', '1|60|R30;R10..1;R48..60;');
        Observer.Expect('2move', '1|59|');
        Observer.Expect('3move', '1|58|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo50_ThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 50, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1goto', '1|50|R30;R10..1;R48..60;');
        Observer.Expect('2move', '1|51|');
        Observer.Expect('3move', '1|52|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo50_ThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 50, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|F30(=>)1@30;R30..49;R30..10;');
        Observer.Expect('1goto', '1|50|R30;R10..1;R48..60;');
        Observer.Expect('2move', '1|49|');
        Observer.Expect('3move', '1|48|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow3_NextToTheEnd()
    // CLAIM: on a temporary list with OnFindRecord, 5 rows and Rec left on row 3, Next() three times
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 3);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Next', 1, '2next');
        MoveFind(P, 'Next', 1, '3next');
        P.Close();
        Observer.Expect('open', '3|F3(=>)1@3;R3..5;R3..1;');
        Observer.Expect('1next', '1|4|');
        Observer.Expect('2next', '1|5|');
        Observer.Expect('3next', '0|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoToKey1_ThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyFind(P, 1, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoToKey1_ThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyFind(P, 1, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|F25(=>)1@25;R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '0|1|');
        Observer.Expect('3move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 1, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '1|R1..5;R1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 1, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '1|R1..5;R1;');
        Observer.Expect('1last', '1|5|');
        Observer.Expect('2prev', '1|4|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow1_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 1, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '1|R1..5;R1;');
        Observer.Expect('1next', '1|2|');
        Observer.Expect('2prev', '1|1|');
        Observer.Expect('3prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow5_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 5, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '5|R5..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow5_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 5, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '5|R5..1;');
        Observer.Expect('1last', '1|5|');
        Observer.Expect('2prev', '1|4|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow5_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 5, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '5|R5..1;');
        Observer.Expect('1next', '0|5|');
        Observer.Expect('2prev', '1|4|');
        Observer.Expect('3prev', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow6_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 24 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '6|R6..24;R6..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 24 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '6|R6..24;R6..1;');
        Observer.Expect('1last', '1|24|');
        Observer.Expect('2prev', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 24 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '6|R6..24;R6..1;');
        Observer.Expect('1next', '1|7|');
        Observer.Expect('2prev', '1|6|');
        Observer.Expect('3prev', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow6_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '6|R6..25;R6..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '6|R6..25;R6..1;');
        Observer.Expect('1last', '1|25|');
        Observer.Expect('2prev', '1|24|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '6|R6..25;R6..1;');
        Observer.Expect('1next', '1|7|');
        Observer.Expect('2prev', '1|6|');
        Observer.Expect('3prev', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow6_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 26 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '6|R6..25;R6..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 26 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '6|R6..25;R6..1;');
        Observer.Expect('1last', '1|26|R6;R25..26;');
        Observer.Expect('2prev', '1|25|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 26 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '6|R6..25;R6..1;');
        Observer.Expect('1next', '1|7|');
        Observer.Expect('2prev', '1|6|');
        Observer.Expect('3prev', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow20_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 24 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '20|R20..24;R20..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 24 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '20|R20..24;R20..1;');
        Observer.Expect('1last', '1|24|');
        Observer.Expect('2prev', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 24 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '20|R20..24;R20..1;');
        Observer.Expect('1next', '1|21|');
        Observer.Expect('2prev', '1|20|');
        Observer.Expect('3prev', '1|19|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow21_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '21|R21..25;R21..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '21|R21..25;R21..1;');
        Observer.Expect('1last', '1|25|');
        Observer.Expect('2prev', '1|24|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '21|R21..25;R21..1;');
        Observer.Expect('1next', '1|22|');
        Observer.Expect('2prev', '1|21|');
        Observer.Expect('3prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow22_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 26 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '22|R22..26;R22..2;');
        Observer.Expect('1first', '1|1|R22;R2..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 26 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '22|R22..26;R22..2;');
        Observer.Expect('1last', '1|26|');
        Observer.Expect('2prev', '1|25|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 26 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '22|R22..26;R22..2;');
        Observer.Expect('1next', '1|23|');
        Observer.Expect('2prev', '1|22|');
        Observer.Expect('3prev', '1|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1first', '1|1|R30;R10..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1last', '1|60|R30;R49..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1next', '1|31|');
        Observer.Expect('2prev', '1|30|');
        Observer.Expect('3prev', '1|29|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow40_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 40, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '40|R40..59;R40..20;');
        Observer.Expect('1first', '1|1|R40;R20..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow40_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 40, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '40|R40..59;R40..20;');
        Observer.Expect('1last', '1|60|R40;R59..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow40_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 40, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '40|R40..59;R40..20;');
        Observer.Expect('1next', '1|41|');
        Observer.Expect('2prev', '1|40|');
        Observer.Expect('3prev', '1|39|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow41_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 41, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '41|R41..60;R41..21;');
        Observer.Expect('1first', '1|1|R41;R21..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow41_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 41, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '41|R41..60;R41..21;');
        Observer.Expect('1last', '1|60|');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow41_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 41, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '41|R41..60;R41..21;');
        Observer.Expect('1next', '1|42|');
        Observer.Expect('2prev', '1|41|');
        Observer.Expect('3prev', '1|40|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow42_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 42, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '42|R42..60;R42..22;');
        Observer.Expect('1first', '1|1|R42;R22..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow42_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 42, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '42|R42..60;R42..22;');
        Observer.Expect('1last', '1|60|');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow42_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 42, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '42|R42..60;R42..22;');
        Observer.Expect('1next', '1|43|');
        Observer.Expect('2prev', '1|42|');
        Observer.Expect('3prev', '1|41|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow22_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '22|R22..41;R22..2;');
        Observer.Expect('1first', '1|1|R22;R2..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '22|R22..41;R22..2;');
        Observer.Expect('1last', '1|60|R22;R41..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '22|R22..41;R22..2;');
        Observer.Expect('1next', '1|23|');
        Observer.Expect('2prev', '1|22|');
        Observer.Expect('3prev', '1|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow21_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '21|R21..40;R21..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '21|R21..40;R21..1;');
        Observer.Expect('1last', '1|60|R21;R40..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '21|R21..40;R21..1;');
        Observer.Expect('1next', '1|22|');
        Observer.Expect('2prev', '1|21|');
        Observer.Expect('3prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow20_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '20|R20..39;R20..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '20|R20..39;R20..1;');
        Observer.Expect('1last', '1|60|R20;R39..60;');
        Observer.Expect('2prev', '1|59|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '20|R20..39;R20..1;');
        Observer.Expect('1next', '1|21|');
        Observer.Expect('2prev', '1|20|');
        Observer.Expect('3prev', '1|19|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow61_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 80 rows and Rec left on row 61, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '61|R61..80;R61..41;');
        Observer.Expect('1first', '1|1|R61;R41..1;');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow61_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 80 rows and Rec left on row 61, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '61|R61..80;R61..41;');
        Observer.Expect('1last', '1|80|');
        Observer.Expect('2prev', '1|79|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow61_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 80 rows and Rec left on row 61, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '61|R61..80;R61..41;');
        Observer.Expect('1next', '1|62|');
        Observer.Expect('2prev', '1|61|');
        Observer.Expect('3prev', '1|60|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow21_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 80 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '21|R21..40;R21..1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 80 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '21|R21..40;R21..1;');
        Observer.Expect('1last', '1|80|R21;R40..80;');
        Observer.Expect('2prev', '1|79|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 80 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '21|R21..40;R21..1;');
        Observer.Expect('1next', '1|22|');
        Observer.Expect('2prev', '1|21|');
        Observer.Expect('3prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_PreviousPastTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Previous() 19 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 19, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1up', '1|11|');
        Observer.Expect('2prev', '1|10|');
        Observer.Expect('3prev', '0|10|R9..1;');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_NextPastTheBottomRow()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Next() 19 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 19, '1down');
        MovePlain(P, 'Next', 1, '2next');
        MovePlain(P, 'Next', 1, '3next');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1down', '1|49|R48..60;');
        Observer.Expect('2next', '1|50|');
        Observer.Expect('3next', '1|51|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_PreviousPastTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, Previous() 20 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1up', '1|5|');
        Observer.Expect('2prev', '0|5|R4..1;');
        Observer.Expect('3prev', '1|4|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_NextPastTheBottomRow()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, Next() 5 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 5, '1down');
        MovePlain(P, 'Next', 1, '2next');
        MovePlain(P, 'Next', 1, '3next');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1down', '1|30|');
        Observer.Expect('2next', '0|30|');
        Observer.Expect('3next', '0|30|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo1_ThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo1_ThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '0|1|');
        Observer.Expect('3move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo3_ThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 3, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1goto', '1|3|R25;R5..1;');
        Observer.Expect('2move', '1|4|');
        Observer.Expect('3move', '1|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo3_ThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 3, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1goto', '1|3|R25;R5..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo1_ThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1goto', '1|1|R30;R10..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo1_ThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1goto', '1|1|R30;R10..1;');
        Observer.Expect('2move', '0|1|');
        Observer.Expect('3move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo60_ThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 60, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1goto', '1|60|R30;R10..1;R48..60;');
        Observer.Expect('2move', '0|60|');
        Observer.Expect('3move', '0|60|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo60_ThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 60, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1goto', '1|60|R30;R10..1;R48..60;');
        Observer.Expect('2move', '1|59|');
        Observer.Expect('3move', '1|58|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo50_ThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 50, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1goto', '1|50|R30;R10..1;R48..60;');
        Observer.Expect('2move', '1|51|');
        Observer.Expect('3move', '1|52|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo50_ThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 50, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '30|R30..49;R30..10;');
        Observer.Expect('1goto', '1|50|R30;R10..1;R48..60;');
        Observer.Expect('2move', '1|49|');
        Observer.Expect('3move', '1|48|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow3_NextToTheEnd()
    // CLAIM: on a temporary list without OnFindRecord, 5 rows and Rec left on row 3, Next() three times
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 3);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Next', 1, '2next');
        MovePlain(P, 'Next', 1, '3next');
        P.Close();
        Observer.Expect('open', '3|R3..5;R3..1;');
        Observer.Expect('1next', '1|4|');
        Observer.Expect('2next', '1|5|');
        Observer.Expect('3next', '0|5|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoToKey1_ThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 1, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '1|2|');
        Observer.Expect('3move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoToKey1_ThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 1, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Expect('open', '25|R25..30;R25..5;');
        Observer.Expect('1goto', '1|1|R25;R5..1;');
        Observer.Expect('2move', '0|1|');
        Observer.Expect('3move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_1Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 27 rows and Rec left on row 22, Previous() up to the top row held, then past it with 1 row unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(27, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '22|F22(=>)1@22;R22..27;R22..2;');
        Observer.Expect('1up', '1|2|');
        Observer.Expect('2prev', '0|2|R1;');
        Observer.Expect('3prev', '1|1|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_1Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list with OnFindRecord, 25 rows and Rec left on row 5, Next() onto the bottom row held with 1 row unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..25;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '0|25|');
        Observer.Expect('5next', '0|25|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_20Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 46 rows and Rec left on row 41, Previous() up to the top row held, then past it with 20 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(46, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '41|F41(=>)1@41;R41..46;R41..21;');
        Observer.Expect('1up', '1|21|');
        Observer.Expect('2prev', '1|20|R20..1;');
        Observer.Expect('3prev', '1|19|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_20Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list with OnFindRecord, 44 rows and Rec left on row 5, Next() onto the bottom row held with 20 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(44, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '0|44|R43..44;');
        Observer.Expect('5next', '0|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_21Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 47 rows and Rec left on row 42, Previous() up to the top row held, then past it with 21 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(47, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '42|F42(=>)1@42;R42..47;R42..22;');
        Observer.Expect('1up', '1|22|');
        Observer.Expect('2prev', '1|21|R21..2;');
        Observer.Expect('3prev', '1|20|');
        Observer.Expect('4up', '1|1|R1;');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_21Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list with OnFindRecord, 45 rows and Rec left on row 5, Next() onto the bottom row held with 21 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(45, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '1|45|R43..45;');
        Observer.Expect('5next', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_40Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 66 rows and Rec left on row 61, Previous() up to the top row held, then past it with 40 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(66, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '61|F61(=>)1@61;R61..66;R61..41;');
        Observer.Expect('1up', '1|41|');
        Observer.Expect('2prev', '1|40|R40..21;');
        Observer.Expect('3prev', '1|39|');
        Observer.Expect('4up', '1|20|R20..1;');
        Observer.Expect('5prev', '1|19|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_40Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list with OnFindRecord, 64 rows and Rec left on row 5, Next() onto the bottom row held with 40 rows unread below, then on
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(64, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Next', 1, '3next');
        MoveFind(P, 'Next', 20, '4down');
        MoveFind(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '1|45|R43..64;');
        Observer.Expect('5next', '1|46|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_1Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 27 rows and Rec left on row 22, Previous() up to the top row held, then past it with 1 row unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(27, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '22|R22..27;R22..2;');
        Observer.Expect('1up', '1|2|');
        Observer.Expect('2prev', '0|2|R1;');
        Observer.Expect('3prev', '1|1|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_1Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list without OnFindRecord, 25 rows and Rec left on row 5, Next() onto the bottom row held with 1 row unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..25;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '0|25|');
        Observer.Expect('5next', '0|25|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 46 rows and Rec left on row 41, Previous() up to the top row held, then past it with 20 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(46, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '41|R41..46;R41..21;');
        Observer.Expect('1up', '1|21|');
        Observer.Expect('2prev', '1|20|R20..1;');
        Observer.Expect('3prev', '1|19|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list without OnFindRecord, 44 rows and Rec left on row 5, Next() onto the bottom row held with 20 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(44, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '0|44|R43..44;');
        Observer.Expect('5next', '0|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 47 rows and Rec left on row 42, Previous() up to the top row held, then past it with 21 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(47, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '42|R42..47;R42..22;');
        Observer.Expect('1up', '1|22|');
        Observer.Expect('2prev', '1|21|R21..2;');
        Observer.Expect('3prev', '1|20|');
        Observer.Expect('4up', '1|1|R1;');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 5, Next() onto the bottom row held with 21 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '1|45|R43..45;');
        Observer.Expect('5next', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 66 rows and Rec left on row 61, Previous() up to the top row held, then past it with 40 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(66, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '61|R61..66;R61..41;');
        Observer.Expect('1up', '1|41|');
        Observer.Expect('2prev', '1|40|R40..21;');
        Observer.Expect('3prev', '1|39|');
        Observer.Expect('4up', '1|20|R20..1;');
        Observer.Expect('5prev', '1|19|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Below_NextAtTheBottomRow()
    // CLAIM: on a temporary list without OnFindRecord, 64 rows and Rec left on row 5, Next() onto the bottom row held with 40 rows unread below, then on
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(64, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Next', 1, '3next');
        MovePlain(P, 'Next', 20, '4down');
        MovePlain(P, 'Next', 1, '5next');
        P.Close();
        Observer.Expect('open', '5|R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3next', '1|25|');
        Observer.Expect('4down', '1|45|R43..64;');
        Observer.Expect('5next', '1|46|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_10Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 36 rows and Rec left on row 31, Previous() up to the top row held, then past it with 10 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(36, 31);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '31|F31(=>)1@31;R31..36;R31..11;');
        Observer.Expect('1up', '1|11|');
        Observer.Expect('2prev', '0|11|R10..1;');
        Observer.Expect('3prev', '1|10|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_19Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list with OnFindRecord, 45 rows and Rec left on row 40, Previous() up to the top row held, then past it with 19 rows unread above
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(45, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        MoveFind(P, 'Previous', 20, '4up');
        MoveFind(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '40|F40(=>)1@40;R40..45;R40..20;');
        Observer.Expect('1up', '1|20|');
        Observer.Expect('2prev', '0|20|R19..1;');
        Observer.Expect('3prev', '1|19|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_20Above_FirstAfterTheBlock()
    // CLAIM: on a temporary list with OnFindRecord, 46 rows and Rec left on row 41, Previous() up to the top row held, past it with 20 rows unread above, then First() and Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(46, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'First', 1, '3first');
        MoveFind(P, 'Next', 1, '4next');
        P.Close();
        Observer.Expect('open', '41|F41(=>)1@41;R41..46;R41..21;');
        Observer.Expect('1up', '1|21|');
        Observer.Expect('2prev', '1|20|R20..1;');
        Observer.Expect('3first', '1|1|R20;R1;');
        Observer.Expect('4next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_40Above_FirstAfterTheBlock()
    // CLAIM: on a temporary list with OnFindRecord, 66 rows and Rec left on row 61, Previous() up to the top row held, past it with 40 rows unread above, then First() and Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(66, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'First', 1, '3first');
        MoveFind(P, 'Next', 1, '4next');
        P.Close();
        Observer.Expect('open', '61|F61(=>)1@61;R61..66;R61..41;');
        Observer.Expect('1up', '1|41|');
        Observer.Expect('2prev', '1|40|R40..21;');
        Observer.Expect('3first', '1|1|R40;R21..1;');
        Observer.Expect('4next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_20Below_LastAfterTheBlock()
    // CLAIM: on a temporary list with OnFindRecord, 44 rows and Rec left on row 5, Next() onto the bottom row held with 20 rows unread below, then Last() and Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(44, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Last', 1, '3last');
        MoveFind(P, 'Previous', 1, '4prev');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3last', '1|44|R24;R44;');
        Observer.Expect('4prev', '1|43|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_40Below_LastAfterTheBlock()
    // CLAIM: on a temporary list with OnFindRecord, 64 rows and Rec left on row 5, Next() onto the bottom row held with 40 rows unread below, then Last() and Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(64, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 18, '1down');
        MoveFind(P, 'Next', 1, '2arrive');
        MoveFind(P, 'Last', 1, '3last');
        MoveFind(P, 'Previous', 1, '4prev');
        P.Close();
        Observer.Expect('open', '5|F5(=>)1@5;R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3last', '1|64|R24;R44..64;');
        Observer.Expect('4prev', '1|63|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_10Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 36 rows and Rec left on row 31, Previous() up to the top row held, then past it with 10 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(36, 31);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '31|R31..36;R31..11;');
        Observer.Expect('1up', '1|11|');
        Observer.Expect('2prev', '0|11|R10..1;');
        Observer.Expect('3prev', '1|10|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_19Above_PreviousAtTheTopRow()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 40, Previous() up to the top row held, then past it with 19 rows unread above
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        MovePlain(P, 'Previous', 20, '4up');
        MovePlain(P, 'Previous', 1, '5prev');
        P.Close();
        Observer.Expect('open', '40|R40..45;R40..20;');
        Observer.Expect('1up', '1|20|');
        Observer.Expect('2prev', '0|20|R19..1;');
        Observer.Expect('3prev', '1|19|');
        Observer.Expect('4up', '0|1|');
        Observer.Expect('5prev', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Above_FirstAfterTheBlock()
    // CLAIM: on a temporary list without OnFindRecord, 46 rows and Rec left on row 41, Previous() up to the top row held, past it with 20 rows unread above, then First() and Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(46, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'First', 1, '3first');
        MovePlain(P, 'Next', 1, '4next');
        P.Close();
        Observer.Expect('open', '41|R41..46;R41..21;');
        Observer.Expect('1up', '1|21|');
        Observer.Expect('2prev', '1|20|R20..1;');
        Observer.Expect('3first', '1|1|R20;R1;');
        Observer.Expect('4next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Above_FirstAfterTheBlock()
    // CLAIM: on a temporary list without OnFindRecord, 66 rows and Rec left on row 61, Previous() up to the top row held, past it with 40 rows unread above, then First() and Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(66, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'First', 1, '3first');
        MovePlain(P, 'Next', 1, '4next');
        P.Close();
        Observer.Expect('open', '61|R61..66;R61..41;');
        Observer.Expect('1up', '1|41|');
        Observer.Expect('2prev', '1|40|R40..21;');
        Observer.Expect('3first', '1|1|R40;R21..1;');
        Observer.Expect('4next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_20Below_LastAfterTheBlock()
    // CLAIM: on a temporary list without OnFindRecord, 44 rows and Rec left on row 5, Next() onto the bottom row held with 20 rows unread below, then Last() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(44, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Last', 1, '3last');
        MovePlain(P, 'Previous', 1, '4prev');
        P.Close();
        Observer.Expect('open', '5|R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3last', '1|44|R24;R44;');
        Observer.Expect('4prev', '1|43|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Below_LastAfterTheBlock()
    // CLAIM: on a temporary list without OnFindRecord, 64 rows and Rec left on row 5, Next() onto the bottom row held with 40 rows unread below, then Last() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(64, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 18, '1down');
        MovePlain(P, 'Next', 1, '2arrive');
        MovePlain(P, 'Last', 1, '3last');
        MovePlain(P, 'Previous', 1, '4prev');
        P.Close();
        Observer.Expect('open', '5|R5..24;R5..1;');
        Observer.Expect('1down', '1|23|');
        Observer.Expect('2arrive', '1|24|R23..44;');
        Observer.Expect('3last', '1|64|R24;R44..64;');
        Observer.Expect('4prev', '1|63|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_21Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 21 rows and Rec left on row 1, First() then Next(): the open stands on 1 and reads 1..20, 1; First() shows 1 and reads nothing; Next() shows 2 and reads nothing
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..20;R1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_21Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 21 rows and Rec left on row 1, Last() then Previous(): the open stands on 1 and reads 1..20, 1; Last() shows 21 and reads 20..21; Previous() shows 20 and reads nothing
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..20;R1;');
        Observer.Expect('1last', '1|21|R20..21;');
        Observer.Expect('2prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_21Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on a temporary list with OnFindRecord, 21 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on 1 and reads 1..20, 1; the walk shows 20 and reads 19..21; the next move shows 21 and reads nothing; the one after answers false, shows 21 and reads nothing
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 19, '1walk');
        MoveFind(P, 'Next', 1, '2past');
        MoveFind(P, 'Next', 1, '3past');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..20;R1;');
        Observer.Expect('1walk', '1|20|R19..21;');
        Observer.Expect('2past', '1|21|');
        Observer.Expect('3past', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_45Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on a temporary list with OnFindRecord, 45 rows and Rec left on row 1, First() then Next(): the open stands on 1 and reads 1..20, 1; First() shows 1 and reads nothing; Next() shows 2 and reads nothing
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..20;R1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_45Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on a temporary list with OnFindRecord, 45 rows and Rec left on row 1, Last() then Previous(): the open stands on 1 and reads 1..20, 1; Last() shows 45 and reads 20..45; Previous() shows 44 and reads nothing
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..20;R1;');
        Observer.Expect('1last', '1|45|R20..45;');
        Observer.Expect('2prev', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Find_45Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on a temporary list with OnFindRecord, 45 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on 1 and reads 1..20, 1; the walk shows 20 and reads 19..40; the next move shows 21 and reads nothing; the one after shows 22 and reads nothing
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 19, '1walk');
        MoveFind(P, 'Next', 1, '2past');
        MoveFind(P, 'Next', 1, '3past');
        P.Close();
        Observer.Expect('open', '1|F1(=>)1@1;R1..20;R1;');
        Observer.Expect('1walk', '1|20|R19..40;');
        Observer.Expect('2past', '1|21|');
        Observer.Expect('3past', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, First() then Next(): the open stands on 1 and reads 1..20, 1; First() shows 1 and reads nothing; Next() shows 2 and reads nothing
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Last() then Previous(): the open stands on 1 and reads 1..20, 1; Last() shows 21 and reads 20..21; Previous() shows 20 and reads nothing
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('1last', '1|21|R20..21;');
        Observer.Expect('2prev', '1|20|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on 1 and reads 1..20, 1; the walk shows 20 and reads 19..21; the next move shows 21 and reads nothing; the one after answers false, shows 21 and reads nothing
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 19, '1walk');
        MovePlain(P, 'Next', 1, '2past');
        MovePlain(P, 'Next', 1, '3past');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('1walk', '1|20|R19..21;');
        Observer.Expect('2past', '1|21|');
        Observer.Expect('3past', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_45Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, First() then Next(): the open stands on 1 and reads 1..20, 1; First() shows 1 and reads nothing; Next() shows 2 and reads nothing
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('1first', '1|1|');
        Observer.Expect('2next', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_45Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Last() then Previous(): the open stands on 1 and reads 1..20, 1; Last() shows 45 and reads 20..45; Previous() shows 44 and reads nothing
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('1last', '1|45|R20..45;');
        Observer.Expect('2prev', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_45Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on 1 and reads 1..20, 1; the walk shows 20 and reads 19..40; the next move shows 21 and reads nothing; the one after shows 22 and reads nothing
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 19, '1walk');
        MovePlain(P, 'Next', 1, '2past');
        MovePlain(P, 'Next', 1, '3past');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('1walk', '1|20|R19..40;');
        Observer.Expect('2past', '1|21|');
        Observer.Expect('3past', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_GoToKeyHeld()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, GoToKey to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_GoToRecordHeld()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, GoToRecord to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_ActionNext()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, an action that does nothing, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3act', 'R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|2|');
        Observer.Expect('5move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_ActionLast()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, an action that does nothing, then Last()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Last', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3act', 'R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|21|R20..21;');
        Observer.Expect('5move', '1|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_PropertyNext()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, reading the column Visible, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3prop', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3prop', '1|');
        Observer.Expect('4move', '1|2|');
        Observer.Expect('5move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_GoToKeyUnread()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, GoToKey to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 21, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|21|R19..21;');
        Observer.Expect('4move', '0|21|');
        Observer.Expect('5move', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Opened_GoToRecordUnread()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, GoToRecord to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 21, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|21|R19..21;');
        Observer.Expect('4move', '0|21|');
        Observer.Expect('5move', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Walked_GoToKeyHeld()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..21;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Walked_GoToRecordHeld()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..21;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Walked_ActionNext()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Next() 20 times, an action that does nothing, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..21;');
        Observer.Expect('3act', 'R21;R21;R21..1;');
        Observer.Expect('4move', '0|21|');
        Observer.Expect('5move', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Walked_ActionLast()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Next() 20 times, an action that does nothing, then Last()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Last', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..21;');
        Observer.Expect('3act', 'R21;R21;R21..1;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_21Rows_Walked_PropertyNext()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(21, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3prop', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..21;');
        Observer.Expect('3prop', '1|');
        Observer.Expect('4move', '0|21|');
        Observer.Expect('5move', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_GoToKeyHeld()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, GoToKey to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_GoToRecordHeld()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, GoToRecord to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_ActionNext()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, an action that does nothing, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3act', 'R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|2|');
        Observer.Expect('5move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_ActionLast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, an action that does nothing, then Last()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Last', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3act', 'R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|45|R20..45;');
        Observer.Expect('5move', '1|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_PropertyNext()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, reading the column Visible, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3prop', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3prop', '1|');
        Observer.Expect('4move', '1|2|');
        Observer.Expect('5move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_GoToKeyUnread()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, GoToKey to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 44, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|44|R19..40;R39..45;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Opened_GoToRecordUnread()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, GoToRecord to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 44, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|44|R19..40;R39..45;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_GoToKeyHeld()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_GoToRecordHeld()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_ActionNext()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, an action that does nothing, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3act', 'R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|22|');
        Observer.Expect('5move', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_ActionLast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, an action that does nothing, then Last()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Last', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3act', 'R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '1|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_PropertyNext()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3prop', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3prop', '1|');
        Observer.Expect('4move', '1|22|');
        Observer.Expect('5move', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_GoToKeyUnread()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToKey to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 44, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|44|R39..45;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_Walked_GoToRecordUnread()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToRecord to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 44, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|44|R39..45;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_GoToKeyHeld()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, GoToKey to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_GoToRecordHeld()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, GoToRecord to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_ActionNext()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, an action that does nothing, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3act', 'R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|2|');
        Observer.Expect('5move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_ActionLast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, an action that does nothing, then Last()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Last', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3act', 'R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '1|65|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_PropertyNext()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, reading the column Visible, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3prop', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3prop', '1|');
        Observer.Expect('4move', '1|2|');
        Observer.Expect('5move', '1|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_GoToKeyUnread()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, GoToKey to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 64, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|64|R19..40;R39..60;R59..65;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Opened_GoToRecordUnread()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, GoToRecord to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 64, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|64|R19..40;R39..60;R59..65;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_GoToKeyHeld()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_GoToRecordHeld()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|10|');
        Observer.Expect('4move', '1|11|');
        Observer.Expect('5move', '1|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_ActionNext()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, an action that does nothing, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3act', 'R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|22|');
        Observer.Expect('5move', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_ActionLast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, an action that does nothing, then Last()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Noop.Invoke();
        Observer.Observe('3act', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Last', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3act', 'R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '1|65|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_PropertyNext()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3prop', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3prop', '1|');
        Observer.Expect('4move', '1|22|');
        Observer.Expect('5move', '1|23|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_GoToKeyUnread()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 64, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|64|R39..60;R59..65;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_65Rows_Walked_GoToRecordUnread()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to a row not read, then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 64, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|64|R39..60;R59..65;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_GoToKeyHeld_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3call');
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '1|45|R10;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_GoToKeyHeld_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then 37 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3call');
        StepPlain(P, 37, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '0|45|30:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_GoToRecordHeld_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3call');
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '1|45|R10;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_GoToRecordHeld_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then 37 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3call');
        StepPlain(P, 37, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '0|45|30:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_Property_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_Property_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then 26 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        StepPlain(P, 26, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_ActionMark_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, an action that only logs, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Mark.Invoke();
        Observer.Observe('3call', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'R21;R21;A;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_ActionMark_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, an action that only logs, then 26 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Mark.Invoke();
        Observer.Observe('3call', Trace.Take());
        StepPlain(P, 26, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'R21;R21;A;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_ActionGet_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, an action that does Rec.Get of row 30, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.GetRow30.Invoke();
        Observer.Observe('3call', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '30|R21;R21;R30;R30..45;R30..10;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_45Rows_Walked_ActionGet_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, an action that does Rec.Get of row 30, then 26 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.GetRow30.Invoke();
        Observer.Observe('3call', P."No.".Value() + '|' + Trace.Take());
        StepPlain(P, 26, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '30|R21;R21;R30;R30..45;R30..10;');
        Observer.Expect('4move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToKeyHeld_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3call');
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '1|65|R10;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToKeyHeld_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to a held row, then 54 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 10, '3call');
        StepPlain(P, 54, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '1|64|30:40:R39..60;50:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToRecordHeld_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3call');
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '1|65|R10;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToRecordHeld_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to a held row, then 54 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 10, '3call');
        StepPlain(P, 54, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|10|');
        Observer.Expect('4move', '1|64|30:40:R39..60;50:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_Property_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_Property_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, reading the column Visible, then 43 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Visible(), 0, 2) + '|' + Trace.Take());
        StepPlain(P, 43, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|');
        Observer.Expect('4move', '1|64|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_ActionMark_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, an action that only logs, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Mark.Invoke();
        Observer.Observe('3call', Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'R21;R21;A;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_ActionMark_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, an action that only logs, then 43 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.Mark.Invoke();
        Observer.Observe('3call', Trace.Take());
        StepPlain(P, 43, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'R21;R21;A;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|64|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_ActionGet_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, an action that does Rec.Get of row 30, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.GetRow30.Invoke();
        Observer.Observe('3call', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '30|R21;R21;R30;R30..49;R30..10;');
        Observer.Expect('4move', '1|65|R30;R49..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_ActionGet_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, an action that does Rec.Get of row 30, then 43 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        P.GetRow30.Invoke();
        Observer.Observe('3call', P."No.".Value() + '|' + Trace.Take());
        StepPlain(P, 43, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '30|R21;R21;R30;R30..49;R30..10;');
        Observer.Expect('4move', '0|65|19:49:R48..65;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToKeyUnread_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to row 44, not yet read, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 44, '3call');
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|44|R39..60;');
        Observer.Expect('4move', '1|65|R44;R60..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToKeyUnread_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to row 44, not yet read, then 20 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 44, '3call');
        StepPlain(P, 20, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|44|R39..60;');
        Observer.Expect('4move', '1|64|16:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToRecordUnread_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to row 44, not yet read, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 44, '3call');
        MovePlain(P, 'Last', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        MovePlain(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|44|R39..60;');
        Observer.Expect('4move', '1|65|R44;R60..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure Forget_65Rows_Walked_GoToRecordUnread_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to row 44, not yet read, then 20 Next(), each one that reads noted
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 44, '3call');
        StepPlain(P, 20, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|44|R39..60;');
        Observer.Expect('4move', '1|64|16:60:R59..65;');
        Observer.Verify();
    end;

    local procedure StepPlain(var P: TestPage "LT TE Plain List"; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        Read: Text;
        Steps: Text;
        i: Integer;
    begin
        for i := 1 to Times do begin
            if not TryMovePlain(P, 'Next', Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
            Read := Trace.Take();
            if Read <> '' then
                Steps += Format(i) + ':' + P."No.".Value() + ':' + Read;
        end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Steps);
    end;

    [Test]
    procedure Edge_45Rows_Opened_GoToKeyLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, GoToKey to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 20, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..40;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_45Rows_Opened_GoToRecordLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, GoToRecord to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 20, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..40;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_45Rows_Walked_GoToKeyLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToKey to row 40, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 40, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|40|R39..45;');
        Observer.Expect('4move', '1|41|');
        Observer.Expect('5move', '1|42|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_45Rows_Walked_GoToRecordLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, GoToRecord to row 40, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(45, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 40, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|40|R39..45;');
        Observer.Expect('4move', '1|41|');
        Observer.Expect('5move', '1|42|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_65Rows_Opened_GoToKeyLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, GoToKey to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 20, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..40;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_65Rows_Opened_GoToRecordLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, GoToRecord to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 20, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..40;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_65Rows_Walked_GoToKeyLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToKey to row 40, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToKeyPlain(P, 40, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|40|R39..60;');
        Observer.Expect('4move', '1|41|');
        Observer.Expect('5move', '1|42|');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_65Rows_Walked_GoToRecordLastHeld_Next()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, GoToRecord to row 40, the last row read, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(65, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 20, '2walk');
        GoToPlain(P, 40, '3goto');
        MovePlain(P, 'Next', 1, '4move');
        MovePlain(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3goto', '1|40|R39..60;');
        Observer.Expect('4move', '1|41|');
        Observer.Expect('5move', '1|42|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryGoToKeyFind(var P: TestPage "LT TE Find List"; No: Integer; var Found: Boolean)
    begin
        Found := P.GoToKey(No);
    end;

    local procedure GoToKeyFind(var P: TestPage "LT TE Find List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToKeyFind(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryMoveFind(var P: TestPage "LT TE Find List"; How: Text; var Moved: Boolean)
    begin
        case How of
            'First':
                Moved := P.First();
            'Last':
                Moved := P.Last();
            'Next':
                Moved := P.Next();
            'Previous':
                Moved := P.Previous();
        end;
    end;

    local procedure MoveFind(var P: TestPage "LT TE Find List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMoveFind(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    [TryFunction]
    local procedure TryGoToFind(var P: TestPage "LT TE Find List"; No: Integer; var Found: Boolean)
    var
        Row: Record "LT TE Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToFind(var P: TestPage "LT TE Find List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToFind(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryGoToKeyPlain(var P: TestPage "LT TE Plain List"; No: Integer; var Found: Boolean)
    begin
        Found := P.GoToKey(No);
    end;

    local procedure GoToKeyPlain(var P: TestPage "LT TE Plain List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToKeyPlain(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryMovePlain(var P: TestPage "LT TE Plain List"; How: Text; var Moved: Boolean)
    begin
        case How of
            'First':
                Moved := P.First();
            'Last':
                Moved := P.Last();
            'Next':
                Moved := P.Next();
            'Previous':
                Moved := P.Previous();
        end;
    end;

    local procedure MovePlain(var P: TestPage "LT TE Plain List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMovePlain(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    [TryFunction]
    local procedure TryGoToPlain(var P: TestPage "LT TE Plain List"; No: Integer; var Found: Boolean)
    var
        Row: Record "LT TE Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToPlain(var P: TestPage "LT TE Plain List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToPlain(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    local procedure Initialize(Total: Integer; StandNo: Integer)
    begin
        Observer.Discard();
        Trace.Take();
        Setup.Setup(Total, StandNo);
    end;
}
