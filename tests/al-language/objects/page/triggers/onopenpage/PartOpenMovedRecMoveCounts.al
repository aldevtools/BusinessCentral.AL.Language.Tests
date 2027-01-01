// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 56860 and 56861, codeunits 97614 (walker) and 97615 (tests), pages 56860 to 56862
// local object: what a moved-Rec ListPart reads and what its host's close reads after the part's First and Last (alone and
//   after a Next or Previous) and the host's Next, with 0 to 21 rows beyond the part's open window.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8, HIGH 3): PartOpenOnMovedRecCalls.al measured the part's First
//   and Last with 30 rows and the asking host's moves with the part's window fixed from row 2. This file measures, with a
//   ListPart over a temporary source without a link (rows 1 to N, Seq = No.) on a ListPlus host opened by OpenEdit whose
//   OnOpenPage-left Rec is row R, the part's moves with 0, 1, 2, 10, 19, 20 and 21 unread rows at the edge of the open's
//   window. U is the number of rows the open's window does not reach (the open reads 20 rows on and 20 rows back from R):
//   - C1 the part's Last, R = 2, N = 22 + U (U = 0, 1, 2, 10, 19, 20, 21);
//   - C2 the part's First, R = 21 + U, N = R + 5 (U = 0, 1, 2, 10, 19, 20, 21);
//   - C3 the part's Next and then Last, R = 2, N = 22 + U (U = 0, 1, 10, 21);
//   - C4 the part's Previous and then First, R = 21 + U, N = R + 5 (U = 0, 1, 10, 21);
//   - C5 the host's Next (A to B) on a host whose OnAfterGetRecord asks the part's Update(false), with B rows before R (B = 1, 2,
//     10, 19, 20, 21) and 5 rows after R (R = B + 1, N = R + 5);
//   - C6 the same host Next with 1 row before R and A rows after it (A = 1, 2, 10, 19, 20, 21; R = 2, N = 2 + A).
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, U(<who>) when a procedure of the
//   part asks its Update. Each test opens the host once and closes it (a warm open), then observes the part's row and the log of
//   the second open, the result, the rows and the log of each call, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): the part's Last reads its row, then from row 21 (the last row of the open's window)
//   to the last row; its First reads its row, then from row R - 20 (the first row of the window) down to row 1, and nothing
//   when the window reached row 1. After the part's Next or Previous the read starts at the row it moved to. The asking host's
//   Next reads the part's row, then the window again as the open's second read (on from R, then back to row 1). The close reads
//   nothing after the part's First or Last and the part's row after the host's Next.
// Not measured: a CardPart, a part with a link or a stored source, a sort order other than the primary key ascending, other host
//   types, OpenView, the part's moves in other call sequences, an asking host with Update(true).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 56860 "LT PC Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// The host's rows.
table 56861 "LT PC Host Row"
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

// The log (Add, Take) and the setup a test sets for its parts: Rows (N) and Target (K).
codeunit 97614 "LT PC Walker"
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
    procedure Fill(var Row: Record "LT PC Seq Row"; Prefix: Text)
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

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target.
page 56860 "LT PC List Part"
{
    PageType = ListPart;
    SourceTable = "LT PC Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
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
        Walker: Codeunit "LT PC Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPlus host of the part that asks nothing.
page 56861 "LT PC List Host"
{
    PageType = ListPlus;
    SourceTable = "LT PC Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PC List Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the part whose OnAfterGetRecord asks the part's Update(false).
page 56862 "LT PC Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT PC Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PC List Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G', false);
    end;
}

codeunit 97615 "LT PC Move Count Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PC Walker";

    // Host rows A, B and C; rows 1 to Rows, the part's OnOpenPage gets row Target; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer)
    var
        HostRow: Record "LT PC Host Row";
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.Code := 'C';
        HostRow.Insert();
        Walker.Setup(Rows, Target);
        Walker.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PC Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp1(var Host: TestPage "LT PC List Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            5:
                Result := Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value();
            6:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value();
            7:
                Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
            8:
                Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp1(var Host: TestPage "LT PC List Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp1(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp2(var Host: TestPage "LT PC Ask Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp2(var Host: TestPage "LT PC Ask Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp2(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell C1: the part's Last with 0 unread rows below the open's window (Rec on row 2 of 22); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread0Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(22, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|22|P2;P21;P22;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C1: the part's Last with 1 unread rows below the open's window (Rec on row 2 of 23); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread1Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(23, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|23|P2;P21;P22;P23;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C1: the part's Last with 2 unread rows below the open's window (Rec on row 2 of 24); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread2Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(24, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|24|P2;' + Reads('P', 21, 24));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C1: the part's Last with 10 unread rows below the open's window (Rec on row 2 of 32); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread10Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(32, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|32|P2;' + Reads('P', 21, 32));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C1: the part's Last with 19 unread rows below the open's window (Rec on row 2 of 41); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread19Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(41, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|41|P2;' + Reads('P', 21, 41));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C1: the part's Last with 20 unread rows below the open's window (Rec on row 2 of 42); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread20Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(42, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|42|P2;' + Reads('P', 21, 42));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C1: the part's Last with 21 unread rows below the open's window (Rec on row 2 of 43); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_Unread21Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(43, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|43|P2;' + Reads('P', 21, 43));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 0 unread rows above the open's window (Rec on row 21 of 26); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread0Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(26, 21);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '21|O21;' + Reads('P', 21, 26) + Reads('P', 21, 1));
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 1 unread rows above the open's window (Rec on row 22 of 27); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread1Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(27, 22);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '22|O22;' + Reads('P', 22, 27) + Reads('P', 22, 2));
        Observer.Expect('first', 'Yes|1|P22;P2;P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 2 unread rows above the open's window (Rec on row 23 of 28); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread2Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(28, 23);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '23|O23;' + Reads('P', 23, 28) + Reads('P', 23, 3));
        Observer.Expect('first', 'Yes|1|P23;P3;P2;P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 10 unread rows above the open's window (Rec on row 31 of 36); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread10Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(36, 31);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '31|O31;' + Reads('P', 31, 36) + Reads('P', 31, 11));
        Observer.Expect('first', 'Yes|1|P31;' + Reads('P', 11, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 19 unread rows above the open's window (Rec on row 40 of 45); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread19Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(45, 40);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '40|O40;' + Reads('P', 40, 45) + Reads('P', 40, 20));
        Observer.Expect('first', 'Yes|1|P40;' + Reads('P', 20, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 20 unread rows above the open's window (Rec on row 41 of 46); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread20Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(46, 41);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '41|O41;' + Reads('P', 41, 46) + Reads('P', 41, 21));
        Observer.Expect('first', 'Yes|1|P41;' + Reads('P', 21, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C2: the part's First with 21 unread rows above the open's window (Rec on row 42 of 47); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_Unread21Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(47, 42);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '42|O42;' + Reads('P', 42, 47) + Reads('P', 42, 22));
        Observer.Expect('first', 'Yes|1|P42;' + Reads('P', 22, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C3: the part's Next, then its Last, with 0 unread rows below the open's window (Rec on row 2 of 22); then Close.
    [Test]
    procedure OpenEdit_ListPart_NextThenLast_Unread0Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(22, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'next', 5);
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('last', 'Yes|22|P3;P21;P22;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C3: the part's Next, then its Last, with 1 unread rows below the open's window (Rec on row 2 of 23); then Close.
    [Test]
    procedure OpenEdit_ListPart_NextThenLast_Unread1Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(23, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'next', 5);
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('last', 'Yes|23|P3;P21;P22;P23;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C3: the part's Next, then its Last, with 10 unread rows below the open's window (Rec on row 2 of 32); then Close.
    [Test]
    procedure OpenEdit_ListPart_NextThenLast_Unread10Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(32, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'next', 5);
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('last', 'Yes|32|P3;' + Reads('P', 21, 32));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C3: the part's Next, then its Last, with 21 unread rows below the open's window (Rec on row 2 of 43); then Close.
    [Test]
    procedure OpenEdit_ListPart_NextThenLast_Unread21Below()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(43, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'next', 5);
        ObserveOp1(Host, 'last', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('last', 'Yes|43|P3;' + Reads('P', 21, 43));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C4: the part's Previous, then its First, with 0 unread rows above the open's window (Rec on row 21 of 26); then Close.
    [Test]
    procedure OpenEdit_ListPart_PreviousThenFirst_Unread0Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(26, 21);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'previous', 6);
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '21|O21;' + Reads('P', 21, 26) + Reads('P', 21, 1));
        Observer.Expect('previous', 'Yes|20|');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C4: the part's Previous, then its First, with 1 unread rows above the open's window (Rec on row 22 of 27); then Close.
    [Test]
    procedure OpenEdit_ListPart_PreviousThenFirst_Unread1Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(27, 22);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'previous', 6);
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '22|O22;' + Reads('P', 22, 27) + Reads('P', 22, 2));
        Observer.Expect('previous', 'Yes|21|');
        Observer.Expect('first', 'Yes|1|P21;P2;P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C4: the part's Previous, then its First, with 10 unread rows above the open's window (Rec on row 31 of 36); then Close.
    [Test]
    procedure OpenEdit_ListPart_PreviousThenFirst_Unread10Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(36, 31);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'previous', 6);
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '31|O31;' + Reads('P', 31, 36) + Reads('P', 31, 11));
        Observer.Expect('previous', 'Yes|30|');
        Observer.Expect('first', 'Yes|1|P30;' + Reads('P', 11, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C4: the part's Previous, then its First, with 21 unread rows above the open's window (Rec on row 42 of 47); then Close.
    [Test]
    procedure OpenEdit_ListPart_PreviousThenFirst_Unread21Above()
    var
        Host: TestPage "LT PC List Host";
    begin
        Initialize(47, 42);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'previous', 6);
        ObserveOp1(Host, 'first', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '42|O42;' + Reads('P', 42, 47) + Reads('P', 42, 22));
        Observer.Expect('previous', 'Yes|41|');
        Observer.Expect('first', 'Yes|1|P41;' + Reads('P', 22, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell C5: the asking host's Next (A to B) with 1 part rows before Rec (row 2 of 7) and 5 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After5()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(7, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 7) + 'P2;P1;P2;' + Reads('P', 2, 7) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 7) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C5: the asking host's Next (A to B) with 2 part rows before Rec (row 3 of 8) and 5 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before2_After5()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(8, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 8) + 'P3;P2;P1;P3;' + Reads('P', 3, 8) + 'P3;P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|3|U(G);P3;' + Reads('P', 3, 8) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell C5: the asking host's Next (A to B) with 10 part rows before Rec (row 11 of 16) and 5 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before10_After5()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(16, 11);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '11|O11;U(G);' + Reads('P', 11, 16) + Reads('P', 11, 1) + 'P11;' + Reads('P', 11, 16)
            + Reads('P', 11, 1));
        Observer.Expect('hostnext', 'Yes|B|11|U(G);P11;' + Reads('P', 11, 16) + Reads('P', 11, 1));
        Observer.Expect('close', 'P11;');
        Observer.Verify();
    end;

    // Cell C5: the asking host's Next (A to B) with 19 part rows before Rec (row 20 of 25) and 5 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before19_After5()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(25, 20);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '20|O20;U(G);' + Reads('P', 20, 25) + Reads('P', 20, 1) + 'P20;' + Reads('P', 20, 25)
            + Reads('P', 20, 1));
        Observer.Expect('hostnext', 'Yes|B|20|U(G);P20;' + Reads('P', 20, 25) + Reads('P', 20, 1));
        Observer.Expect('close', 'P20;');
        Observer.Verify();
    end;

    // Cell C5: the asking host's Next (A to B) with 20 part rows before Rec (row 21 of 26) and 5 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before20_After5()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(26, 21);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '21|O21;U(G);' + Reads('P', 21, 26) + Reads('P', 21, 1) + 'P21;' + Reads('P', 21, 26)
            + Reads('P', 21, 1));
        Observer.Expect('hostnext', 'Yes|B|21|U(G);P21;' + Reads('P', 21, 26) + Reads('P', 21, 1));
        Observer.Expect('close', 'P21;');
        Observer.Verify();
    end;

    // Cell C5: the asking host's Next (A to B) with 21 part rows before Rec (row 22 of 27) and 5 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before21_After5()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(27, 22);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '22|O22;U(G);' + Reads('P', 22, 27) + Reads('P', 22, 2) + 'P22;' + Reads('P', 22, 27)
            + Reads('P', 22, 2));
        Observer.Expect('hostnext', 'Yes|B|22|U(G);P22;' + Reads('P', 22, 27) + Reads('P', 22, 2));
        Observer.Expect('close', 'P22;');
        Observer.Verify();
    end;

    // Cell C6: the asking host's Next (A to B) with 1 part row before Rec (row 2 of 3) and 1 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After1()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(3, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);P2;P3;P2;P1;P2;P2;P3;P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;P2;P3;P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C6: the asking host's Next (A to B) with 1 part row before Rec (row 2 of 4) and 2 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After2()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(4, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);P2;P3;P4;P2;P1;P2;P2;P3;P4;P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;P2;P3;P4;P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C6: the asking host's Next (A to B) with 1 part row before Rec (row 2 of 12) and 10 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After10()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(12, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 12) + 'P2;P1;P2;' + Reads('P', 2, 12) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 12) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C6: the asking host's Next (A to B) with 1 part row before Rec (row 2 of 21) and 19 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After19()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(21, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C6: the asking host's Next (A to B) with 1 part row before Rec (row 2 of 22) and 20 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After20()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(22, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C6: the asking host's Next (A to B) with 1 part row before Rec (row 2 of 23) and 21 after it; then Close.
    [Test]
    procedure OpenEdit_AskHost_HostNext_Before1_After21()
    var
        Host: TestPage "LT PC Ask Host";
    begin
        Initialize(23, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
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
