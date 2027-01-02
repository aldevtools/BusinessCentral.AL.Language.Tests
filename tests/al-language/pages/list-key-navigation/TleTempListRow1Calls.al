// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage, MessageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 69442 and 69443, codeunits 69444 to 69447, page 69448,
//   test codeunit 69449
// Probe (al-runner issue 12770): a list over a temporary table without OnFindRecord whose OnOpenPage leaves Rec on row 1.
//   Which rows later moves read after a property read, an action or a GoToKey that finds nothing (A_*), after an action
//   that does Rec.Get (B_*), after GoTo calls that follow such an action (C_*), after an action calling a codeunit that
//   raises a Message or changes SingleInstance state (D_*), after GoToKey onto the last row read (E_*), and on the Next()
//   onto the last row read after a property read (F_*). Sibling of TleTempListOpenEdges.al, same page shape.
// Log: R<from>..<to> for a run of OnAfterGetRecord, H for the MessageHandler. A Steps observation is
//   <last answer>|<last row>|<step>:<row>:<log> for each step that read.
// Sizes: the A_* and D_* cells after the open, 65 rows only (45 and 65 rows both leave more than a block unread there); after 20 Next(), 45 rows
//   (less than a block unread) and 65. Rec.Get of rows 1 to 22 on 65 rows only (a block from there ends before row 45 on
//   both sizes); GoTo after Rec.Get on 65 rows only (45 rows leave no row unread below).
// Not measured: a part, a modal page, a filtered or descending view, an editable list, OnNextRecord, Rec.Get or a GoTo
//   after it following 20 Next().
// Results, the same on 27.5, 28.5 and 29.0: a property read keeps the unread rows (a Caption read right after the open
//   reads the next block); the six measured actions that leave Rec on its row read the list again the same way (a Message
//   only adds its handler); after an action that does Rec.Get, the list is read from the row it found, in a pattern that
//   depends on that row; after an action that raises, the next move reads the list again; after an action's Rec.Get of
//   row 30, a GoTo reads the unread rows above first.
// local object: the cells count the page's own trigger calls over tables and actions of their own
// BC versions: 27, 28, 29

table 69442 "LT TE Call Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Amount; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 69443 "LT TE Call Write"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Amount; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 69444 "LT TE Call Setup"
{
    SingleInstance = true;

    var
        Total: Integer;

    procedure Setup(NewTotal: Integer)
    begin
        Total := NewTotal;
    end;

    procedure Rows(): Integer
    begin
        exit(Total);
    end;
}

codeunit 69445 "LT TE Call Trace"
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

    procedure Note(Entry: Text)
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

codeunit 69446 "LT TE Call State"
{
    SingleInstance = true;

    var
        Bumps: Integer;

    procedure Bump()
    begin
        Bumps += 1;
    end;

    procedure Reset()
    begin
        Bumps := 0;
    end;

    procedure Value(): Integer
    begin
        exit(Bumps);
    end;
}

codeunit 69447 "LT TE Call Ops"
{
    procedure Write()
    var
        Row: Record "LT TE Call Write";
    begin
        if Row.Get(1) then begin
            Row.Amount += 1;
            Row.Modify();
        end else begin
            Row."No." := 1;
            Row.Insert();
        end;
    end;

    procedure CommitNow()
    begin
        Commit();
    end;

    procedure Fail()
    begin
        Error('LT TE Call fail');
    end;

    procedure Tell()
    begin
        Message('LT TE Call tell');
    end;

    procedure Bump()
    var
        State: Codeunit "LT TE Call State";
    begin
        State.Bump();
    end;
}

page 69448 "LT TE Call List"
{
    PageType = List;
    SourceTable = "LT TE Call Row";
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
            action(ActAssign)
            {
                trigger OnAction()
                var
                    Assigned: Integer;
                begin
                    Assigned := 1;
                end;
            }
            action(ActModify)
            {
                trigger OnAction()
                begin
                    Rec.Amount += 1;
                    Rec.Modify();
                end;
            }
            action(ActWrite)
            {
                trigger OnAction()
                begin
                    Ops.Write();
                end;
            }
            action(ActCommit)
            {
                trigger OnAction()
                begin
                    Ops.CommitNow();
                end;
            }
            action(ActError)
            {
                trigger OnAction()
                begin
                    Ops.Fail();
                end;
            }
            action(ActMessage)
            {
                trigger OnAction()
                begin
                    Ops.Tell();
                end;
            }
            action(ActState)
            {
                trigger OnAction()
                begin
                    Ops.Bump();
                end;
            }
            action(Get1)
            {
                trigger OnAction()
                begin
                    Rec.Get(1);
                end;
            }
            action(Get20)
            {
                trigger OnAction()
                begin
                    Rec.Get(20);
                end;
            }
            action(Get21)
            {
                trigger OnAction()
                begin
                    Rec.Get(21);
                end;
            }
            action(Get22)
            {
                trigger OnAction()
                begin
                    Rec.Get(22);
                end;
            }
            action(Get30)
            {
                trigger OnAction()
                begin
                    Rec.Get(30);
                end;
            }
            action(Get45)
            {
                trigger OnAction()
                begin
                    Rec.Get(45);
                end;
            }
            action(Get65)
            {
                trigger OnAction()
                begin
                    Rec.Get(65);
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
        Rec.Get(1);
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Read(Rec."No.");
    end;

    var
        Setup: Codeunit "LT TE Call Setup";
        Trace: Codeunit "LT TE Call Trace";
        Ops: Codeunit "LT TE Call Ops";
}

codeunit 69449 "LT TE Temp List Call Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Setup: Codeunit "LT TE Call Setup";
        Trace: Codeunit "LT TE Call Trace";
        State: Codeunit "LT TE Call State";

    [Test]
    procedure A_65_Opened_Enabled_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Enabled, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|1|');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Enabled_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Enabled, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|1|');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Enabled_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then a read of the column's Enabled, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|21|');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Enabled_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then a read of the column's Enabled, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|21|');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Enabled_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then a read of the column's Enabled, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|21|');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Enabled_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then a read of the column's Enabled, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '1|21|');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Caption_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Caption, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', P."No.".Caption() + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', 'No.|1|R20..40;');
        Observer.Expect('4move', '1|65|R1;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Caption_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Caption, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', P."No.".Caption() + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', 'No.|1|R20..40;');
        Observer.Expect('4move', '0|65|39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Caption_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then a read of the column's Caption, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', P."No.".Caption() + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'No.|21|');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Caption_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then a read of the column's Caption, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', P."No.".Caption() + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'No.|21|');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Caption_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then a read of the column's Caption, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', P."No.".Caption() + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'No.|21|');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Caption_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then a read of the column's Caption, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', P."No.".Caption() + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', 'No.|21|');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Editable_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Editable, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', Format(P."No.".Editable(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '0|1|');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Editable_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Editable, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', Format(P."No.".Editable(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '0|1|');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Editable_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then a read of the column's Editable, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Editable(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Editable_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then a read of the column's Editable, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Editable(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Editable_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then a read of the column's Editable, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Editable(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Editable_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then a read of the column's Editable, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        Observer.Observe('3call', Format(P."No.".Editable(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Assign_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that assigns a local variable, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActAssign.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Assign_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that assigns a local variable, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActAssign.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Assign_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action that assigns a local variable, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActAssign.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Assign_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action that assigns a local variable, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActAssign.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Assign_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action that assigns a local variable, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActAssign.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Assign_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action that assigns a local variable, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActAssign.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Modify_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that modifies the current row of Rec, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActModify.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Modify_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that modifies the current row of Rec, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActModify.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Modify_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action that modifies the current row of Rec, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActModify.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Modify_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action that modifies the current row of Rec, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActModify.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Modify_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action that modifies the current row of Rec, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActModify.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Modify_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action that modifies the current row of Rec, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActModify.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Write_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action calling a codeunit that writes a database table, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActWrite.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Write_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action calling a codeunit that writes a database table, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActWrite.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Write_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that writes a database table, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActWrite.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Write_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that writes a database table, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActWrite.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Write_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that writes a database table, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActWrite.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Write_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that writes a database table, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActWrite.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Commit_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action calling a codeunit that calls Commit, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActCommit.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Commit_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action calling a codeunit that calls Commit, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActCommit.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Commit_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that calls Commit, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActCommit.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Commit_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that calls Commit, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActCommit.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|45|19:40:R39..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Commit_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that calls Commit, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActCommit.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Commit_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that calls Commit, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActCommit.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Error_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that raises, under asserterror, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        asserterror P.ActError.Invoke();
        Observer.ObserveError('3error');
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3error|text', 'LT TE Call fail');
        Observer.Expect('3error|code', 'TestWrapped:Dialog');
        Observer.Expect('3call', '1|R1;');
        Observer.Expect('4move', '1|65|R20..65;R65..45;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_Error_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that raises, under asserterror, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        asserterror P.ActError.Invoke();
        Observer.ObserveError('3error');
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3error|text', 'LT TE Call fail');
        Observer.Expect('3error|code', 'TestWrapped:Dialog');
        Observer.Expect('3call', '1|R1;');
        Observer.Expect('4move', '0|65|1:2:R2;R2..21;R2..1;20:21:R20..41;40:41:R40..61;60:61:R60..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Error_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action that raises, under asserterror, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        asserterror P.ActError.Invoke();
        Observer.ObserveError('3error');
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3error|text', 'LT TE Call fail');
        Observer.Expect('3error|code', 'TestWrapped:Dialog');
        Observer.Expect('3call', '21|R21;R21;');
        Observer.Expect('4move', '1|45|R40..45;R45..25;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_Error_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action that raises, under asserterror, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        asserterror P.ActError.Invoke();
        Observer.ObserveError('3error');
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3error|text', 'LT TE Call fail');
        Observer.Expect('3error|code', 'TestWrapped:Dialog');
        Observer.Expect('3call', '21|R21;R21;');
        Observer.Expect('4move', '0|45|1:22:R22;R22..41;R22..2;20:41:R40..45;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Error_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action that raises, under asserterror, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        asserterror P.ActError.Invoke();
        Observer.ObserveError('3error');
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3error|text', 'LT TE Call fail');
        Observer.Expect('3error|code', 'TestWrapped:Dialog');
        Observer.Expect('3call', '21|R21;R21;');
        Observer.Expect('4move', '1|65|R40..65;R65..45;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_Error_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action that raises, under asserterror, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        asserterror P.ActError.Invoke();
        Observer.ObserveError('3error');
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3error|text', 'LT TE Call fail');
        Observer.Expect('3error|code', 'TestWrapped:Dialog');
        Observer.Expect('3call', '21|R21;R21;');
        Observer.Expect('4move', '0|65|1:22:R22;R22..41;R22..2;20:41:R40..61;40:61:R60..65;');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_GoToKeyMiss_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open GoToKey to a key no row has, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKey(P, 999, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '0|1|R19..40;R39..60;R59..65;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Opened_GoToKeyMiss_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open GoToKey to a key no row has, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKey(P, 999, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '0|1|R19..40;R39..60;R59..65;');
        Observer.Expect('4move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_GoToKeyMiss_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then GoToKey to a key no row has, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        GoToKey(P, 999, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|R39..45;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure A_45_Walked_GoToKeyMiss_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then GoToKey to a key no row has, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        GoToKey(P, 999, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|R39..45;');
        Observer.Expect('4move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_GoToKeyMiss_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then GoToKey to a key no row has, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        GoToKey(P, 999, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|R39..60;R59..65;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure A_65_Walked_GoToKeyMiss_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then GoToKey to a key no row has, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        GoToKey(P, 999, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '0|21|R39..60;R59..65;');
        Observer.Expect('4move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get1_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 1, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get1.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get1_First()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 1, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get1.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '1|1|');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get1_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 1, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get1.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('4move', '0|65|19:20:R19..40;39:40:R39..60;59:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get20_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 20, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get20.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '20|R1;R20;R20..39;R20..1;');
        Observer.Expect('4move', '1|65|R20;R39..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get20_First()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 20, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get20.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '20|R1;R20;R20..39;R20..1;');
        Observer.Expect('4move', '1|1|');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get20_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 20, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get20.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '20|R1;R20;R20..39;R20..1;');
        Observer.Expect('4move', '0|65|19:39:R38..59;39:59:R58..65;');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get21_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 21, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get21.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '21|R1;R21;R21..40;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get21_First()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 21, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get21.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '21|R1;R21;R21..40;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|1|');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get21_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 21, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get21.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '21|R1;R21;R21..40;R21;R21..40;R21..1;');
        Observer.Expect('4move', '0|65|19:40:R39..60;39:60:R59..65;');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get22_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 22, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get22.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '22|R1;R22;R22..41;R22;R22..41;R22..2;');
        Observer.Expect('4move', '1|65|R22;R41..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get22_First()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 22, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get22.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '22|R1;R22;R22..41;R22;R22..41;R22..2;');
        Observer.Expect('4move', '1|1|R22;R2..1;');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get22_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 22, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get22.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '22|R1;R22;R22..41;R22;R22..41;R22..2;');
        Observer.Expect('4move', '0|65|19:41:R40..61;39:61:R60..65;');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get30_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4move', '1|65|R30;R49..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get30_First()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4move', '1|1|R30;R10..1;');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get30_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4move', '0|65|19:49:R48..65;');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get65_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 65, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get65.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '65|R1;R65;R65;R65..45;');
        Observer.Expect('4move', '1|65|');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get65_First()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 65, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get65.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '65|R1;R65;R65;R65..45;');
        Observer.Expect('4move', '1|1|R65;R45..1;');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_65_Get65_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 65, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get65.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 66, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '65|R1;R65;R65;R65..45;');
        Observer.Expect('4move', '0|65|');
        Observer.Verify();
    end;

    [Test]
    procedure B_45_Get30_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..45;R30;R30..45;R30..10;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure B_45_Get30_First()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..45;R30;R30..45;R30..10;');
        Observer.Expect('4move', '1|1|R30;R10..1;');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_45_Get30_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..45;R30;R30..45;R30..10;');
        Observer.Expect('4move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure B_45_Get45_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open an action that does Rec.Get of row 45, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get45.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '45|R1;R45;R45;R45..25;');
        Observer.Expect('4move', '1|45|');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure B_45_Get45_First()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open an action that does Rec.Get of row 45, then First() and Next()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get45.Invoke();
        Here(P, '3call');
        Move(P, 'First', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '45|R1;R45;R45;R45..25;');
        Observer.Expect('4move', '1|1|R45;R25..1;');
        Observer.Expect('5move', '1|2|');
        Observer.Verify();
    end;

    [Test]
    procedure B_45_Get45_NextPast()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open an action that does Rec.Get of row 45, then Next() past the last row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get45.Invoke();
        Here(P, '3call');
        Steps(P, 'Next', 46, '4move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '45|R1;R45;R45;R45..25;');
        Observer.Expect('4move', '0|45|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToKey_HeldAbove()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToKey to row 15, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToKey(P, 15, '4goto');
        Steps(P, 'Previous', 16, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|15|R30;R10..1;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToRecord_HeldAbove()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToRecord to row 15, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToRec(P, 15, '4goto');
        Steps(P, 'Previous', 16, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|15|R30;R10..1;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToKey_HeldBelow()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToKey to row 45, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToKey(P, 45, '4goto');
        Steps(P, 'Previous', 46, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|45|R30;R10..1;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToRecord_HeldBelow()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToRecord to row 45, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToRec(P, 45, '4goto');
        Steps(P, 'Previous', 46, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|45|R30;R10..1;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToKey_UnreadAbove()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToKey to row 5, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToKey(P, 5, '4goto');
        Steps(P, 'Previous', 6, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|5|R30;R10..1;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToRecord_UnreadAbove()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToRecord to row 5, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToRec(P, 5, '4goto');
        Steps(P, 'Previous', 6, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|5|R30;R10..1;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToKey_UnreadBelow()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToKey to row 60, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToKey(P, 60, '4goto');
        Steps(P, 'Previous', 61, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|60|R30;R10..1;R48..65;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    procedure C_65_Get30_GoToRecord_UnreadBelow()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action that does Rec.Get of row 30, then GoToRecord to row 60, then Previous() past the first row, each one that reads noted
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.Get30.Invoke();
        Here(P, '3call');
        GoToRec(P, 60, '4goto');
        Steps(P, 'Previous', 61, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '30|R1;R30;R30..49;R30;R30..49;R30..10;');
        Observer.Expect('4goto', '1|60|R30;R10..1;R48..65;');
        Observer.Expect('5move', '0|1|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TellHandler')]
    procedure D_65_Opened_Message_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action calling a codeunit that raises a Message, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActMessage.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;H;R1;R1..20;R1;');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TellHandler')]
    procedure D_45_Walked_Message_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that raises a Message, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActMessage.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;H;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TellHandler')]
    procedure D_65_Walked_Message_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that raises a Message, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActMessage.Invoke();
        Here(P, '3call');
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;H;R21;R21..40;R21..1;');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure D_65_Opened_State_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open an action calling a codeunit that changes SingleInstance state, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        P.ActState.Invoke();
        Here(P, '3call');
        Observer.Observe('3state', Format(State.Value()));
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|R1;R1;R1..20;R1;');
        Observer.Expect('3state', '1');
        Observer.Expect('4move', '1|65|R20..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure D_45_Walked_State_Last()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that changes SingleInstance state, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActState.Invoke();
        Here(P, '3call');
        Observer.Observe('3state', Format(State.Value()));
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('3state', '1');
        Observer.Expect('4move', '1|45|R21;R40..45;');
        Observer.Expect('5move', '0|45|');
        Observer.Expect('6move', '1|44|');
        Observer.Verify();
    end;

    [Test]
    procedure D_65_Walked_State_Last()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, Next() 20 times, then an action calling a codeunit that changes SingleInstance state, then Last(), Next() and Previous()
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 20, '2walk');
        P.ActState.Invoke();
        Here(P, '3call');
        Observer.Observe('3state', Format(State.Value()));
        Move(P, 'Last', 1, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Previous', 1, '6move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('2walk', '1|21|R19..40;');
        Observer.Expect('3call', '21|R21;R21;R21;R21..40;R21..1;');
        Observer.Expect('3state', '1');
        Observer.Expect('4move', '1|65|R21;R40..65;');
        Observer.Expect('5move', '0|65|');
        Observer.Expect('6move', '1|64|');
        Observer.Verify();
    end;

    [Test]
    procedure E_21_Opened_GoToKeyLastRead_Next()
    // CLAIM: on a temporary list without OnFindRecord, 21 rows and Rec left on row 1, after the open GoToKey to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKey(P, 20, '3goto');
        Move(P, 'Next', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..21;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '0|21|');
        Observer.Verify();
    end;

    [Test]
    procedure E_40_Opened_GoToKeyLastRead_Next()
    // CLAIM: on a temporary list without OnFindRecord, 40 rows and Rec left on row 1, after the open GoToKey to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKey(P, 20, '3goto');
        Move(P, 'Next', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..40;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure E_41_Opened_GoToKeyLastRead_Next()
    // CLAIM: on a temporary list without OnFindRecord, 41 rows and Rec left on row 1, after the open GoToKey to row 20, the last row read, then Next() twice
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKey(P, 20, '3goto');
        Move(P, 'Next', 1, '4move');
        Move(P, 'Next', 1, '5move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3goto', '1|20|R19..40;');
        Observer.Expect('4move', '1|21|');
        Observer.Expect('5move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure F_45_Opened_Enabled_NextOntoLastRead()
    // CLAIM: on a temporary list without OnFindRecord, 45 rows and Rec left on row 1, after the open a read of the column's Enabled, then Next() 18 times, once more onto row 20, the last row read, and twice more
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 18, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Next', 1, '6move');
        Move(P, 'Next', 1, '7move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|1|');
        Observer.Expect('4move', '1|19|');
        Observer.Expect('5move', '1|20|R19..40;');
        Observer.Expect('6move', '1|21|');
        Observer.Expect('7move', '1|22|');
        Observer.Verify();
    end;

    [Test]
    procedure F_65_Opened_Enabled_NextOntoLastRead()
    // CLAIM: on a temporary list without OnFindRecord, 65 rows and Rec left on row 1, after the open a read of the column's Enabled, then Next() 18 times, once more onto row 20, the last row read, and twice more
    var
        P: TestPage "LT TE Call List";
    begin
        Initialize(65);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3call', Format(P."No.".Enabled(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Move(P, 'Next', 18, '4move');
        Move(P, 'Next', 1, '5move');
        Move(P, 'Next', 1, '6move');
        Move(P, 'Next', 1, '7move');
        P.Close();
        Observer.Expect('open', '1|R1..20;R1;');
        Observer.Expect('3call', '1|1|');
        Observer.Expect('4move', '1|19|');
        Observer.Expect('5move', '1|20|R19..40;');
        Observer.Expect('6move', '1|21|');
        Observer.Expect('7move', '1|22|');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure TellHandler(Msg: Text[1024])
    begin
        Trace.Note('H');
    end;

    local procedure Here(var P: TestPage "LT TE Call List"; Cell: Text)
    begin
        Observer.Observe(Cell, P."No.".Value() + '|' + Trace.Take());
    end;

    [TryFunction]
    local procedure TryMove(var P: TestPage "LT TE Call List"; How: Text; var Moved: Boolean)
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

    local procedure Move(var P: TestPage "LT TE Call List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMove(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    local procedure Steps(var P: TestPage "LT TE Call List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        Read: Text;
        Noted: Text;
        i: Integer;
    begin
        for i := 1 to Times do begin
            if not TryMove(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
            Read := Trace.Take();
            if Read <> '' then
                Noted += Format(i) + ':' + P."No.".Value() + ':' + Read;
        end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Noted);
    end;

    [TryFunction]
    local procedure TryGoToKey(var P: TestPage "LT TE Call List"; No: Integer; var Found: Boolean)
    begin
        Found := P.GoToKey(No);
    end;

    local procedure GoToKey(var P: TestPage "LT TE Call List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToKey(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryGoToRec(var P: TestPage "LT TE Call List"; No: Integer; var Found: Boolean)
    var
        Row: Record "LT TE Call Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToRec(var P: TestPage "LT TE Call List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToRec(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    local procedure Initialize(Total: Integer)
    var
        CallWrite: Record "LT TE Call Write";
    begin
        Observer.Discard();
        Trace.Take();
        State.Reset();
        CallWrite.DeleteAll();
        Setup.Setup(Total);
    end;
}
