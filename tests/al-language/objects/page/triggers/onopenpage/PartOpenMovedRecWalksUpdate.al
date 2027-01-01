// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 56950 and 56951, codeunits 97190 (walker) and 97191 (tests), pages 56950 to 56954
// local object: what a moved-Rec ListPart reads and logs after its First and Last with 22 to 100 unread rows past the open's
//   window, and after a host action that calls CurrPage.Update.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8c): the cells of round 8 measured the part's First and Last with 0
//   to 21 unread rows past the open's window and a custom host action that only logs. This file measures, with a ListPart over a
//   temporary source without a link (rows 1 to N, Seq = No.) on a ListPlus host opened by OpenEdit whose OnOpenPage-left Rec is
//   row R (host rows A, B, C):
//   - F1 the part's Last, R = 2, N = 22 + U (U = 22, 40, 100);
//   - F2 the part's First, R = 21 + U, N = R + 5 (U = 22, 40, 100);
//   - G1 a host action that logs A and calls CurrPage.Update(false), then Close (rows 1 to 30, R = 2);
//   - G2 the same with CurrPage.Update(true);
//   - G3 the same with CurrPage.Update() (no argument);
//   - G4 and G5 (controls) the Update(false) and Update(true) actions on a host whose part's OnOpenPage does not move Rec (it
//     stays on row 1);
//   - G6 the Update(false) action on a host whose OnAfterGetRecord asks the part's Update(false) through a procedure of the part.
//   G1, G2, G3 and G6 are new to PartOpenOnMovedRecCalls.al (probe PR 2173): its host action (OpenEdit_NoAsk_HostAction_ThenClose)
//   only logs, and its CurrPage.Update(false) runs in a host OnValidate or OnAfterGetRecord, not in an action. Here the action
//   calls CurrPage.Update(false), (true) or () itself (G1 to G3), and on the asking host (G6) the action follows the ask.
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, A for the host's action, U(<who>)
//   when a procedure of the part asks its Update. Each test opens the host once and closes it (a warm open), then observes the
//   part's row and the log of the second open, the result, the row and the log of the call, and the log of Close ("<part row>|<log>"
//   for the actions).
// Result (the same on 27.5, 28.5 and 29.0): the part's Last reads its row, then every row from row 21 (the last row of the open's
//   window) to the last row, one at a time, for 22, 40 and 100 unread rows; its First reads its row, then every row from row
//   R - 20 (the first row of the window) down to row 1. The close reads nothing after either. A host action that calls
//   CurrPage.Update(false), CurrPage.Update(true) or CurrPage.Update() reads the part's row, runs the action, then reads the
//   part's window again from its row (on from row 2, then back to row 1); the part stays on row 2 and the close reads it. With a
//   part that stays on row 1 the action reads the window again from row 1 and the close reads nothing. On the asking host the
//   action logs P2;U(G);A;U(G);P2;U(G); and then the window again from row 2; the close reads the part's row.
// Not measured: a CardPart, a part with a link or a stored source, a sort order other than the primary key ascending, other host
//   types, OpenView, row counts or targets without a test in this file, the part's own Update, a host action that calls CurrPage.Lines.Page procedures,
//   a page or table extension.
// Round 11 (review of runner PR 10543): the host actions with CurrPage.Update(true) and CurrPage.Update() on a host that asks
//   nothing, with the part on rows 1, 2, 3, the middle and the last of 10, 30 and 60 rows, without (30, 2), measured above
//   (cells OpenEdit_N<rows>R<row>_PlainHost_*).
// Result of round 11 (the same on 27.5, 28.5 and 29.0): with the part on row R other than 1 both read P<R>, A and the window
//   from R, and the close reads P<R>; on row 1 they read A and the window, and the close nothing.
//   "The window from R" is P<R> to P<R + 19> (or the last row), then P<R> back to P<R - 20> (or row 1); on the last row of the
//   table it is P<R> back to P<R - 20> alone.
// Open log (round 11 cells): the part's OnOpenPage is sometimes logged twice at the second open, so these cells strip one
//   repeated leading O<n>; (OpenLog).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 56950 "LT PL Seq Row"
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
table 56951 "LT PL Host Row"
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

// The log (Add, Take) and the setup a test sets for its parts: Rows (N) and Target (R).
codeunit 97190 "LT PL Walker"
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
    procedure Fill(var Row: Record "LT PL Seq Row"; Prefix: Text)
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

    // Fills rows 1 to Rows and finds the first row (Rec stays on row 1); logs Prefix and the row.
    procedure FillStay(var Row: Record "LT PL Seq Row"; Prefix: Text)
    var
        No: Integer;
    begin
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
        Row.FindFirst();
        Add(Prefix + Format(Row."No."));
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target.
page 56950 "LT PL Moving Part"
{
    PageType = ListPart;
    SourceTable = "LT PL Seq Row";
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
        Walker: Codeunit "LT PL Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and finds row 1 (Rec does not move).
page 56951 "LT PL Staying Part"
{
    PageType = ListPart;
    SourceTable = "LT PL Seq Row";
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
        Walker.FillStay(Rec, 'O');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PL Walker";
}

// A ListPlus host of the moving part with the actions UpdFalse, UpdTrue and UpdNone, each logs A and calls CurrPage.Update.
page 56952 "LT PL Moving Host"
{
    PageType = ListPlus;
    SourceTable = "LT PL Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PL Moving Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PL Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(false);
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PL Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(true);
                end;
            }
            action(UpdNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PL Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update();
                end;
            }
        }
    }
}

// A ListPlus host of the staying part with the actions UpdFalse and UpdTrue.
page 56953 "LT PL Staying Host"
{
    PageType = ListPlus;
    SourceTable = "LT PL Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PL Staying Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PL Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(false);
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PL Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

// A ListPlus host of the moving part whose OnAfterGetRecord asks the part's Update(false); the action UpdFalse logs A and calls
// CurrPage.Update(false).
page 56954 "LT PL Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT PL Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PL Moving Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PL Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G', false);
    end;
}

codeunit 97191 "LT PL Walk Update Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PL Walker";

    // Host rows A, B and C; rows 1 to Rows, the part's OnOpenPage gets row Target; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer)
    var
        HostRow: Record "LT PL Host Row";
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
        HostRow: Record "LT PL Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // One move of the part (1 First, 2 Last); false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryMove(var Host: TestPage "LT PL Moving Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveMove(var Host: TestPage "LT PL Moving Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One action of the moving host (1 UpdFalse, 2 UpdTrue, 3 UpdNone).
    [TryFunction]
    local procedure TryAction(var Host: TestPage "LT PL Moving Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Host.UpdFalse.Invoke();
            2:
                Host.UpdTrue.Invoke();
            3:
                Host.UpdNone.Invoke();
        end;
        Result := Host.Lines."No.".Value();
    end;

    local procedure ObserveAction(var Host: TestPage "LT PL Moving Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryAction(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One action of the staying host (1 UpdFalse, 2 UpdTrue).
    [TryFunction]
    local procedure TryStayAction(var Host: TestPage "LT PL Staying Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Host.UpdFalse.Invoke();
            2:
                Host.UpdTrue.Invoke();
        end;
        Result := Host.Lines."No.".Value();
    end;

    local procedure ObserveStayAction(var Host: TestPage "LT PL Staying Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryStayAction(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // The UpdFalse action of the asking host.
    [TryFunction]
    local procedure TryAskAction(var Host: TestPage "LT PL Ask Host"; var Result: Text)
    begin
        Host.UpdFalse.Invoke();
        Result := Host.Lines."No.".Value();
    end;

    local procedure ObserveAskAction(var Host: TestPage "LT PL Ask Host"; Name: Text)
    var
        Result: Text;
    begin
        if TryAskAction(Host, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell F1: the part's Last with 22 unread rows below the open's window (Rec on row 2 of 44); then Close.
    // CLAIM: the part's Last with 22 unread rows below its window reads its row, then rows 21 to 44 one at a time; the close reads nothing.
    [Test]
    procedure ListPart_Last_MovedRecUnread22Below_ReadsEveryRowToEnd()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(44, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|44|P2;' + Reads('P', 21, 44));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell F1: the part's Last with 40 unread rows below the open's window (Rec on row 2 of 62); then Close.
    // CLAIM: the part's Last with 40 unread rows below its window reads its row, then rows 21 to 62 one at a time; the close reads nothing.
    [Test]
    procedure ListPart_Last_MovedRecUnread40Below_ReadsEveryRowToEnd()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(62, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|62|P2;' + Reads('P', 21, 62));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell F1: the part's Last with 100 unread rows below the open's window (Rec on row 2 of 122); then Close.
    // CLAIM: the part's Last with 100 unread rows below its window reads its row, then rows 21 to 122 one at a time; the close reads nothing.
    [Test]
    procedure ListPart_Last_MovedRecUnread100Below_ReadsEveryRowToEnd()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(122, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|122|P2;' + Reads('P', 21, 122));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell F2: the part's First with 22 unread rows above the open's window (Rec on row 43 of 48); then Close.
    // CLAIM: the part's First with 22 unread rows above its window reads its row, then rows 23 down to 1 one at a time; the close reads nothing.
    [Test]
    procedure ListPart_First_MovedRecUnread22Above_ReadsEveryRowToStart()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(48, 43);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '43|O43;' + Reads('P', 43, 48) + Reads('P', 43, 23));
        Observer.Expect('first', 'Yes|1|P43;' + Reads('P', 23, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell F2: the part's First with 40 unread rows above the open's window (Rec on row 61 of 66); then Close.
    // CLAIM: the part's First with 40 unread rows above its window reads its row, then rows 41 down to 1 one at a time; the close reads nothing.
    [Test]
    procedure ListPart_First_MovedRecUnread40Above_ReadsEveryRowToStart()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(66, 61);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '61|O61;' + Reads('P', 61, 66) + Reads('P', 61, 41));
        Observer.Expect('first', 'Yes|1|P61;' + Reads('P', 41, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell F2: the part's First with 100 unread rows above the open's window (Rec on row 121 of 126); then Close.
    // CLAIM: the part's First with 100 unread rows above its window reads its row, then rows 101 down to 1 one at a time; the close reads nothing.
    [Test]
    procedure ListPart_First_MovedRecUnread100Above_ReadsEveryRowToStart()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(126, 121);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '121|O121;' + Reads('P', 121, 126) + Reads('P', 121, 101));
        Observer.Expect('first', 'Yes|1|P121;' + Reads('P', 101, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell G1_HostAction_UpdateFalse: the host action that logs A and calls CurrPage.Update(false) (rows 1 to 30, Rec on row 2); then Close.
    // CLAIM: a host action that logs and calls CurrPage.Update(false) reads the moved part's row, runs, then its window again from that row; the close reads the row.
    [Test]
    procedure HostAction_UpdateFalse_MovedRecPart_RereadsWindowFromItsRow()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveAction(Host, 'action', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell G2_HostAction_UpdateTrue: the host action that logs A and calls CurrPage.Update(true) (rows 1 to 30, Rec on row 2); then Close.
    // CLAIM: a host action that logs and calls CurrPage.Update(true) reads the moved part's row, runs, then its window again from that row; the close reads the row.
    [Test]
    procedure HostAction_UpdateTrue_MovedRecPart_RereadsWindowFromItsRow()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell G3_HostAction_UpdateNoArgument: the host action that logs A and calls CurrPage.Update() (rows 1 to 30, Rec on row 2); then Close.
    // CLAIM: a host action that logs and calls CurrPage.Update() reads the moved part's row, runs, then its window again from that row; the close reads the row.
    [Test]
    procedure HostAction_UpdateNoArgument_MovedRecPart_RereadsWindowFromItsRow()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell G4_StayingPart_UpdateFalse: control, the Update(false) action on a host whose part stays on row 1 (rows 1 to 30, Rec on row 1); then Close.
    // CLAIM: with a part that stays on row 1, the Update(false) action rereads the window from row 1; the close reads nothing.
    [Test]
    procedure HostAction_UpdateFalse_PartOnRow1_RereadsWindowFromRow1()
    var
        Host: TestPage "LT PL Staying Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveStayAction(Host, 'action', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell G5_StayingPart_UpdateTrue: control, the Update(true) action on a host whose part stays on row 1 (rows 1 to 30, Rec on row 1); then Close.
    // CLAIM: with a part that stays on row 1, the Update(true) action rereads the window from row 1; the close reads nothing.
    [Test]
    procedure HostAction_UpdateTrue_PartOnRow1_RereadsWindowFromRow1()
    var
        Host: TestPage "LT PL Staying Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveStayAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell G6_AskingHost_UpdateFalse: the Update(false) action on a host whose OnAfterGetRecord asks the part's Update(false) (rows 1 to 30, Rec on row 2); then Close.
    // CLAIM: on a host whose OnAfterGetRecord asks the part's Update(false), the Update(false) action logs P2;U(G);A;U(G);P2;U(G); and then the window from row 2; the close reads the row.
    [Test]
    procedure HostAction_UpdateFalse_AskingHost_AsksThenRereadsWindow()
    var
        Host: TestPage "LT PL Ask Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveAskAction(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 30, Rec on row
    //   30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- action gives 30 and reads or logs P30;A;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('action', '30|P30;A;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- action gives 30 and reads or logs P30;A;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('action', '30|P30;A;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 60, Rec on row
    //   30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- action gives 30 and reads or logs P30;A;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('action', '30|P30;A;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- action gives 30 and reads or logs P30;A;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('action', '30|P30;A;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 10, Rec on row
    //   2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- action gives 2 and reads or logs P2;A;P2;..P10;P2;P1; -- Close reads
    //   P2;
    [Test]
    procedure OpenEdit_N10R2_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- action gives 2 and reads or logs P2;A;P2;..P10;P2;P1; -- Close reads
    //   P2;
    [Test]
    procedure OpenEdit_N10R2_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 10, Rec on row
    //   10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- action gives 10 and reads or logs P10;A;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('action', '10|P10;A;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- action gives 10 and reads or logs P10;A;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('action', '10|P10;A;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 10, Rec on row
    //   1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- action gives 1 and reads or logs A;P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- action gives 1 and reads or logs A;P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 10, Rec on row
    //   3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- action gives 3 and reads or logs P3;A;P3;..P10;P3;P2;P1; -- Close
    //   reads P3;
    [Test]
    procedure OpenEdit_N10R3_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('action', '3|P3;A;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- action gives 3 and reads or logs P3;A;P3;..P10;P3;P2;P1; -- Close
    //   reads P3;
    [Test]
    procedure OpenEdit_N10R3_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('action', '3|P3;A;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 10, Rec on row
    //   5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- action gives 5 and reads or logs P5;A;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('action', '5|P5;A;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- action gives 5 and reads or logs P5;A;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('action', '5|P5;A;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 30, Rec on row
    //   1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives 1 and reads or logs A;P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives 1 and reads or logs A;P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 30, Rec on row
    //   3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives 3 and reads or logs P3;A;P3;..P22;P3;P2;P1; -- Close
    //   reads P3;
    [Test]
    procedure OpenEdit_N30R3_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', '3|P3;A;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives 3 and reads or logs P3;A;P3;..P22;P3;P2;P1; -- Close
    //   reads P3;
    [Test]
    procedure OpenEdit_N30R3_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', '3|P3;A;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 30, Rec on row
    //   15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- action gives 15 and reads or logs P15;A;P15;..P30;P15;..P1; --
    //   Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('action', '15|P15;A;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- action gives 15 and reads or logs P15;A;P15;..P30;P15;..P1; --
    //   Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('action', '15|P15;A;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 60, Rec on row
    //   1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives 1 and reads or logs A;P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives 1 and reads or logs A;P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', '1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 60, Rec on row
    //   2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- action gives 2 and reads or logs P2;A;P2;..P21;P2;P1; -- Close reads
    //   P2;
    [Test]
    procedure OpenEdit_N60R2_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- action gives 2 and reads or logs P2;A;P2;..P21;P2;P1; -- Close reads
    //   P2;
    [Test]
    procedure OpenEdit_N60R2_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 60, Rec on row
    //   3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives 3 and reads or logs P3;A;P3;..P22;P3;P2;P1; -- Close
    //   reads P3;
    [Test]
    procedure OpenEdit_N60R3_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', '3|P3;A;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives 3 and reads or logs P3;A;P3;..P22;P3;P2;P1; -- Close
    //   reads P3;
    [Test]
    procedure OpenEdit_N60R3_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', '3|P3;A;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(true) on a host that asks nothing, rows 1 to 60, Rec on row
    //   60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- action gives 60 and reads or logs P60;A;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_PlainHost_UpdateTrue()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('action', '60|P60;A;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update() on a host that asks nothing, rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- action gives 60 and reads or logs P60;A;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_PlainHost_UpdateNoArg()
    var
        Host: TestPage "LT PL Moving Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'action', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('action', '60|P60;A;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // The log of the second open without a repeated leading O<n>;. BC 29.0.54011.55816 sometimes logs the part's OnOpenPage
    // twice at the second open of a warm open, so the count of O<n>; there is not measured.
    local procedure OpenLog(Log: Text): Text
    var
        Pos: Integer;
    begin
        if not Log.StartsWith('O') then
            exit(Log);
        Pos := Log.IndexOf(';');
        if (Pos = 0) or (Pos >= StrLen(Log)) then
            exit(Log);
        if Log.Substring(Pos + 1).StartsWith(Log.Substring(1, Pos)) then
            exit(Log.Substring(Pos + 1));
        exit(Log);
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
