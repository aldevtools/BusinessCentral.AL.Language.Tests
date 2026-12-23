// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57500 to 57502, codeunits 57550 (walker) and 57551 (tests), pages 57500 to 57503
// local object: what a moved-Rec ListPart reads and logs after a call on its host or on itself at other positions and row counts
//   than 2 of 30, and what a stored linked part reads when its host returns to its first row over other line counts.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8d): round 8 measured a host action, a part action, a host
//   action that calls CurrPage.Update(false) and a validated write only with Rec on row 2 of 30, and the host's return to a
//   stored linked part only with 5 lines and the part on line 2. This file measures the same calls, with a ListPart over a
//   temporary source without a link (rows 1 to N, Seq = No., an editable Note) on a ListPlus host opened by OpenEdit (host
//   rows A, B, C) whose part's OnOpenPage gets row R, at (N, R) = (10, 2), (60, 25) and (60, 58):
//   - A1 a host action that only logs A;
//   - A2 an action of the part that only logs B;
//   - A3 a host action that logs A and calls CurrPage.Update(false);
//   - A4 a value typed (SetValue) into the part's Note, whose OnValidate logs V<n>, at (10, 2) and (60, 25) only;
//   and the host's Next then Previous on a ListPlus host whose OnAfterGetRecord asks the part's Update(false), over a ListPart
//   over stored lines linked to the host's Code (SubPageLink; lines 11 to 10 + L of A and 21 to 20 + L of B, the part's
//   OnOpenPage gets line 10 + K of A):
//   - B1 L = 3, K = 2; B2 L = 8, K = 2; B3 L = 8, K = 7.
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, A for the host's action, B for
//   the part's action, V<n> for the part's OnValidate, U(G) when the host asks the part's Update. Each test opens the host
//   once and closes it (a warm open), then observes the part's row and the log of the second open, the part's row and the log
//   of each call ("<part row>|<log>"; the host's moves add their result and the host's row), and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): the open reads the part's window from R on to R + 19 (or the last row), then R and
//   back to R - 20 (or row 1), at each of (N, R) = (10, 2), (60, 25) and (60, 58). A host action that only logs reads P<R>, runs
//   (A), then reads the window again as the open did; the same with CurrPage.Update(false) after the log. A part action reads
//   P<R> twice, runs (B), reads P<R>, then the window again. The close reads P<R> after each action. A validated write on the
//   part's field reads P<R>, runs OnValidate (V<R>), and the close reads nothing, at (10, 2) and (60, 25). With the stored linked part on the asking host
//   (lines 3 or 8 of host A, Rec on line 2 or 7), the open reads the ask, A's lines from Rec's on and back to the first, then
//   Rec's line and the same lines again; the host's Next reads the ask
//   and B's lines from the first, then the first again; the host's Previous reads the ask and A's lines from the last down to
//   the first, and the part stays on A's last line, which the close reads.
// Not measured by the cells of this file: a CardPart, a part with a link over a temporary source, a sort order other than the
//   primary key ascending, other host types, OpenView, other (N, R) or (L, K) than those above and below, the part's own moves,
//   a page or table extension, a host with two parts.
// Open log: on 29.0 the part's OnOpenPage is sometimes logged twice at the second open (O<n>;O<n>;), so the count of O<n>;
//   there is not measured: each cell strips one repeated leading O<n>; (OpenLog, which says where it was seen) and asserts the
//   rest of the log in full.
// Round 11 (review of runner PR 10543): A1 to A3 with Rec on the last of 10, 30 and 60 rows; A4 with Rec on the last of 10, 30
//   and 60 rows, on row 2 of 30 and row 1 of 60, and at (60, 58), which round 8d left out because its open logged the part's
//   OnOpenPage once in one run and twice in another.
// Result of round 11 (the same on 27.5, 28.5 and 29.0): on the last row R, A1 and A3 read P<R>, A and P<R> back to P<R - 20>
//   (or row 1), A2 reads P<R>, P<R>, B, P<R> and the same rows, and the close reads P<R>. A4 reads P<R>, V<R> and the close
//   nothing; on row 1 it reads V1 alone. At (60, 58) five runs of the same cell, on each of the three versions, gave one value
//   in the observe run 51208471528, so it is one cell (OpenEdit_N60R58_PartField_ValidatedWrite). Its open goes through
//   OpenLog, so the number of O58 at the open is not asserted.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.) and a Note.
table 57500 "LT PP Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// The host's rows.
table 57501 "LT PP Host Row"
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

// Stored lines of a host row.
table 57502 "LT PP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; "No."; Integer) { }
    }

    keys
    {
        key(PK; Code, "No.") { Clustered = true; }
    }
}

// The log (Add, Take) and the setup a test sets for its parts: Rows (N) and Target (R, or K for the linked part).
codeunit 57550 "LT PP Walker"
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

    procedure Target(): Integer
    begin
        exit(TargetNo);
    end;

    // Fills rows 1 to Rows and gets row Target; logs Prefix and the row.
    procedure Fill(var Row: Record "LT PP Seq Row"; Prefix: Text)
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

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target; an editable Note whose OnValidate logs V<n>, and an
// action that logs B.
page 57500 "LT PP Moving Part"
{
    PageType = ListPart;
    SourceTable = "LT PP Seq Row";
    SourceTableTemporary = true;
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Walker.Add('V' + Format(Rec."No."));
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartPing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Walker.Add('B');
                end;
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
        Walker: Codeunit "LT PP Walker";
}

// A ListPlus host of the moving part with the actions Ping (logs A) and PingUpdate (logs A, calls CurrPage.Update(false)).
page 57501 "LT PP Moving Host"
{
    PageType = ListPlus;
    SourceTable = "LT PP Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PP Moving Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PP Walker";
                begin
                    Walker.Add('A');
                end;
            }
            action(PingUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PP Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

// A ListPart over the stored lines whose OnOpenPage gets line 10 + Target of A.
page 57502 "LT PP Linked Part"
{
    PageType = ListPart;
    SourceTable = "LT PP Line";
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
        Rec.Get('A', 10 + Walker.Target());
        Walker.Add('O' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PP Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPlus host of the stored linked part (SubPageLink Code = field(Code)) whose OnAfterGetRecord asks the part's Update(false).
page 57503 "LT PP Linked Host"
{
    PageType = ListPlus;
    SourceTable = "LT PP Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PP Linked Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G', false);
    end;
}

codeunit 57551 "LT PP Position Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PP Walker";

    // Host rows A, B and C; rows 1 to Rows, the part's OnOpenPage gets row Target; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer)
    var
        HostRow: Record "LT PP Host Row";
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

    // Host rows A, B and C; Lines lines of A (11 up) and of B (21 up); the linked part's OnOpenPage gets line 10 + Target of A.
    local procedure InitializeLinked(Lines: Integer; Target: Integer)
    var
        HostRow: Record "LT PP Host Row";
        Line: Record "LT PP Line";
        No: Integer;
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.Code := 'C';
        HostRow.Insert();
        for No := 1 to Lines do begin
            Line.Code := 'A';
            Line."No." := 10 + No;
            Line.Insert();
            Line.Code := 'B';
            Line."No." := 20 + No;
            Line.Insert();
        end;
        Walker.Setup(Lines, Target);
        Walker.Take();
    end;

    // No host row or line stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PP Host Row";
        Line: Record "LT PP Line";
    begin
        HostRow.DeleteAll();
        Line.DeleteAll();
    end;

    // One action (1 Ping, 2 the part's PartPing, 3 PingUpdate); false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryAction(var Host: TestPage "LT PP Moving Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Host.Ping.Invoke();
            2:
                Host.Lines.PartPing.Invoke();
            3:
                Host.PingUpdate.Invoke();
        end;
        Result := Host.Lines."No.".Value();
    end;

    local procedure ObserveAction(var Host: TestPage "LT PP Moving Host"; Name: Text; Op: Integer)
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

    // One move of the linked host (1 Next, 2 Previous).
    [TryFunction]
    local procedure TryMove(var Host: TestPage "LT PP Linked Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveMove(var Host: TestPage "LT PP Linked Host"; Name: Text; Op: Integer)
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

    // Cell A1: a host action that only logs A, rows 1 to 10, Rec on row 2; then Close.
    [Test]
    procedure OpenEdit_N10R2_HostAction_LogsA()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;A;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell A2: an action of the part that only logs B, rows 1 to 10, Rec on row 2; then Close.
    [Test]
    procedure OpenEdit_N10R2_PartAction_LogsB()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;P2;B;P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell A3: a host action that logs A and calls CurrPage.Update(false), rows 1 to 10, Rec on row 2; then Close.
    [Test]
    procedure OpenEdit_N10R2_HostAction_LogsAThenUpdateFalse()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;A;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell A4: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 10, Rec on row 2; then Close.
    [Test]
    procedure OpenEdit_N10R2_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Lines.Note.SetValue('X');
        Observer.Observe('call', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell A1: a host action that only logs A, rows 1 to 60, Rec on row 25; then Close.
    [Test]
    procedure OpenEdit_N60R25_HostAction_LogsA()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 25);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('call', '25|P25;A;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('close', 'P25;');
        Observer.Verify();
    end;

    // Cell A2: an action of the part that only logs B, rows 1 to 60, Rec on row 25; then Close.
    [Test]
    procedure OpenEdit_N60R25_PartAction_LogsB()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 25);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('call', '25|P25;P25;B;P25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('close', 'P25;');
        Observer.Verify();
    end;

    // Cell A3: a host action that logs A and calls CurrPage.Update(false), rows 1 to 60, Rec on row 25; then Close.
    [Test]
    procedure OpenEdit_N60R25_HostAction_LogsAThenUpdateFalse()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 25);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('call', '25|P25;A;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('close', 'P25;');
        Observer.Verify();
    end;

    // Cell A4: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 60, Rec on row 25; then Close.
    [Test]
    procedure OpenEdit_N60R25_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 25);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Lines.Note.SetValue('X');
        Observer.Observe('call', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('call', '25|P25;V25;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell A1: a host action that only logs A, rows 1 to 60, Rec on row 58; then Close.
    [Test]
    procedure OpenEdit_N60R58_HostAction_LogsA()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 58);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '58|O58;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('call', '58|P58;A;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('close', 'P58;');
        Observer.Verify();
    end;

    // Cell A2: an action of the part that only logs B, rows 1 to 60, Rec on row 58; then Close.
    [Test]
    procedure OpenEdit_N60R58_PartAction_LogsB()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 58);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '58|O58;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('call', '58|P58;P58;B;P58;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('close', 'P58;');
        Observer.Verify();
    end;

    // Cell A3: a host action that logs A and calls CurrPage.Update(false), rows 1 to 60, Rec on row 58; then Close.
    [Test]
    procedure OpenEdit_N60R58_HostAction_LogsAThenUpdateFalse()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 58);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '58|O58;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('call', '58|P58;A;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('close', 'P58;');
        Observer.Verify();
    end;

    // Cell B1: the stored linked part over 3 lines of A, Rec on line 12 (the line 2); the asking host's Next, then its Previous; then Close.
    [Test]
    procedure OpenEdit_LinkedAsk_Lines3_Part2_NextThenPrevious()
    var
        Host: TestPage "LT PP Linked Host";
    begin
        InitializeLinked(3, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'hostnext', 1);
        ObserveMove(Host, 'hostprevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);P12;P13;P12;P11;P12;P12;P13;P12;P11;');
        Observer.Expect('hostnext', 'Yes|B|21|U(G);P21;P22;P23;P21;');
        Observer.Expect('hostprevious', 'Yes|A|13|U(G);P13;P12;P11;');
        Observer.Expect('close', 'P13;');
        Observer.Verify();
    end;

    // Cell B2: the stored linked part over 8 lines of A, Rec on line 12 (the line 2); the asking host's Next, then its Previous; then Close.
    [Test]
    procedure OpenEdit_LinkedAsk_Lines8_Part2_NextThenPrevious()
    var
        Host: TestPage "LT PP Linked Host";
    begin
        InitializeLinked(8, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'hostnext', 1);
        ObserveMove(Host, 'hostprevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);' + Reads('P', 12, 18) + 'P12;P11;P12;' + Reads('P', 12, 18) + 'P12;P11;');
        Observer.Expect('hostnext', 'Yes|B|21|U(G);' + Reads('P', 21, 28) + 'P21;');
        Observer.Expect('hostprevious', 'Yes|A|18|U(G);' + Reads('P', 18, 11));
        Observer.Expect('close', 'P18;');
        Observer.Verify();
    end;

    // Cell B3: the stored linked part over 8 lines of A, Rec on line 17 (the line 7); the asking host's Next, then its Previous; then Close.
    [Test]
    procedure OpenEdit_LinkedAsk_Lines8_Part7_NextThenPrevious()
    var
        Host: TestPage "LT PP Linked Host";
    begin
        InitializeLinked(8, 7);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'hostnext', 1);
        ObserveMove(Host, 'hostprevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '17|O17;U(G);P17;' + Reads('P', 18, 11) + 'P17;P17;' + Reads('P', 18, 11));
        Observer.Expect('hostnext', 'Yes|B|21|U(G);' + Reads('P', 21, 28) + 'P21;');
        Observer.Expect('hostprevious', 'Yes|A|18|U(G);' + Reads('P', 18, 11));
        Observer.Expect('close', 'P18;');
        Observer.Verify();
    end;

    // A value typed into the part's Note; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNote(var Host: TestPage "LT PP Moving Host"; var Result: Text)
    begin
        Host.Lines.Note.SetValue('X');
        Result := Host.Lines."No.".Value();
    end;

    local procedure ObserveNote(var Host: TestPage "LT PP Moving Host"; Name: Text)
    var
        Result: Text;
    begin
        if TryNote(Host, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: a host action that only logs A, rows 1 to 10, Rec on the last row.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;A;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostAction_LogsA()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;A;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: an action of the part that only logs B, rows 1 to 10, Rec on the last row.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;P10;B;P10;P10;..P1; -- Close reads
    //   P10;
    [Test]
    procedure OpenEdit_N10R10_PartAction_LogsB()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;P10;B;P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a host action that logs A and calls CurrPage.Update(false), rows 1 to 10, Rec on the last row.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;A;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostAction_LogsAThenUpdateFalse()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;A;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a host action that only logs A, rows 1 to 30, Rec on the last row.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;A;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostAction_LogsA()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;A;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: an action of the part that only logs B, rows 1 to 30, Rec on the last row.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;P30;B;P30;P30;..P10; -- Close reads
    //   P30;
    [Test]
    procedure OpenEdit_N30R30_PartAction_LogsB()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;P30;B;P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a host action that logs A and calls CurrPage.Update(false), rows 1 to 30, Rec on the last row.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;A;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostAction_LogsAThenUpdateFalse()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;A;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a host action that only logs A, rows 1 to 60, Rec on the last row.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;A;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostAction_LogsA()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;A;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: an action of the part that only logs B, rows 1 to 60, Rec on the last row.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;P60;B;P60;P60;..P40; -- Close reads
    //   P60;
    [Test]
    procedure OpenEdit_N60R60_PartAction_LogsB()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;P60;B;P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a host action that logs A and calls CurrPage.Update(false), rows 1 to 60, Rec on the last row.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;A;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostAction_LogsAThenUpdateFalse()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAction(Host, 'call', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;A;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;V10; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R10_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNote(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;V10;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;V30; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R30_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNote(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;V30;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;V60; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R60_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNote(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;V60;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 30, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- call gives 2 and reads or logs P2;V2; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R2_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNote(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's Note, whose OnValidate logs V<n>, rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- call gives 1 and reads or logs V1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNote(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('call', '1|V1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the logging write with rows unread above only (row 58 of 60).
    // CLAIM: BC opens on row 58 with O58;P58;P59;P60;P58;..P38; -- call gives 58 and reads or logs P58;V58; -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_N60R58_PartField_ValidatedWrite()
    var
        Host: TestPage "LT PP Moving Host";
    begin
        Initialize(60, 58);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNote(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '58|O58;P58;P59;P60;' + Reads('P', 58, 38));
        Observer.Expect('call', '58|P58;V58;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The log of the second open without a repeated leading O<n>;. On BC 29.0.54011.55816 the part's OnOpenPage is sometimes
    // logged twice at the second open of a warm open (O2;O2; where other tries of the same cell give O2;): cell
    // OpenEdit_N10R2_PartAction_LogsB gave it in job 154386814834 and passed in jobs 151370854271 and 152339785664; cell
    // OpenEdit_N60R58_PartField_ValidatedWrite gave it in job 152313134531 and passed in job 151370854271. BC gives that
    // count two ways, so the cells assert the log with one O<n>; and everything after it in full.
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

    // The log of reads of the rows FromNo to ToNo, in that order (P<n>; for each).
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
