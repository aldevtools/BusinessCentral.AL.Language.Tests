// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 56930 to 56932, codeunits 97618 (walker) and 97619 (tests), pages 56930 to 56941
// local object: what a moved-Rec part reads, and what its host's close reads, after a call that runs code on the host or on the
//   part (an action, a field's OnValidate) and after the host's moves on a part linked over stored lines.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8, HIGH 4): PartOpenOnMovedRecCalls.al measured a custom host
//   action, validations and the host's moves on a ListPlus host the test's OpenEdit opened. This file measures, with a ListPart
//   over a temporary source without a link (rows 1 to 30, OnOpenPage gets row 2, an editable Note) unless stated:
//   - E1 a custom host action that does nothing but log A (control, measured in PartOpenOnMovedRecCalls.al);
//   - E2 a custom action of the part that logs B;
//   - E3 the host action on a host whose OnAfterGetRecord asks the part's Update(false);
//   - E4 a host action that logs A and asks the part's Update(false) through a procedure of the part;
//   - E5 a value typed into a host field whose OnValidate is declared and has no statements, and (control) into one with no
//     OnValidate;
//   - E6 a value typed into a part field whose OnValidate is declared and has no statements, and (control) into one with no
//     OnValidate;
//   - E7 a value typed into a part field whose OnValidate calls CurrPage.Update(false);
//   - E8 a ListPart over stored lines linked to the host's Code (its OnOpenPage gets line 12 of A; lines 11 to 15 of A, 21 to 25
//     of B), on a host whose OnAfterGetRecord asks the part's Update(false): the host's Last, its Next then Previous, and its First
//     after Next.
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, U(<who>) when a procedure of the
//   part asks its Update, A for the host's action, B for the part's action. Each test opens the host once and closes it (a warm
//   open), then observes the part's row and the log of the second open, the result and log of the call, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): a host action reads the part's row, then A, then the part's window again
//   (P2;A;P2;...;P21;P2;P1;); the part's action reads P2;P2;B; and then the window; on an asking host U(G) comes before A,
//   after A and before the window; a host action that asks the part reads the window after U(Z). A value typed into a host
//   field (with or without an empty OnValidate) reads nothing. In a part field: with an empty OnValidate the part reads its row
//   (P2;) and the close nothing; without an OnValidate nothing, and the close P2;; with an OnValidate that calls
//   CurrPage.Update(false) the window again, and the close P2;. A stored linked part of an asking host: the host's Last to C
//   (no lines) reads nothing and the close nothing; its Next to B reads lines 21 to 25 and 21; its Previous or First back to A
//   reads 15 down to 11, and the close P15;.
// Not measured by the cells of this file: a CardPart, the part's custom action on a linked part, a field of the host or part
//   with a table trigger, a page or table extension, OpenView, a host with two parts, a Cancel action, row counts or targets without a test in this file.
// Round 11 (review of runner PR 10543), cells OpenEdit_N<rows>R<row>_*. Fixed: one ListPart over a temporary source without a
//   link, a ListPlus host, OpenEdit, primary key ascending.
//   - _HostActionAsksPart: the action of OpenEdit_HostActionAsksPart_ThenClose with the part on rows 1, 2, 3, the middle and
//     the last of 10, 30 and 60 rows, without the (30, 2) measured above.
//   - _HostEmptyOnValidate, _PartEmptyOnValidate and _PartValidateOnlyUpdateFalse: the writes of cells E5, E6 and E7 at
//     rows 1, 2, 3, the middle and the last of 10, 30 and 60 rows, without (30, 2), measured above. The host's write is not in a
//     TryFunction: it changes a stored row, and these containers refuse a write inside one.
// Result of round 11 (the same on 27.5, 28.5 and 29.0): of the positions measured, only row 1 changes what a call reads.
//   "The window from R" is P<R> to P<R + 19> (or the last row), then P<R> back to P<R - 20> (or row 1); on the last row of the
//   table it is P<R> back to P<R - 20> alone.
//   With the part on row R other than 1 the asking action reads P<R>, A, U(Z), P<R> and the window from R, and the close reads
//   P<R>; on row 1 it reads A, U(Z), P1 and the window, and the close nothing. A host field with an empty OnValidate reads nothing;
//   the close reads P<R>, on row 1 nothing. A part field with an empty OnValidate reads P<R> (on row 1 nothing), and the close
//   nothing. A part field whose OnValidate only calls CurrPage.Update(false) reads P<R> and the window, and the close P<R>; on
//   row 1 the window alone, and the close nothing.
// Open log (round 11 cells): the part's OnOpenPage is sometimes logged twice at the second open, so these cells strip one
//   repeated leading O<n>; (OpenLog).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 56930 "LT PE Seq Row"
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

// The host's rows; Note has no OnValidate on the page, Decl has an empty one.
table 56931 "LT PE Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Note; Text[30]) { }
        field(3; Decl; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// Stored lines of a host row.
table 56932 "LT PE Line"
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

// The log (Add, Take) and the setup a test sets for its parts: Rows (N) and Target (K).
codeunit 97618 "LT PE Walker"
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
    procedure Fill(var Row: Record "LT PE Seq Row"; Prefix: Text)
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

// A ListPart with an editable Note without OnValidate.
page 56930 "LT PE Plain Part"
{
    PageType = ListPart;
    SourceTable = "LT PE Seq Row";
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
                field(Note; Rec.Note) { ApplicationArea = All; }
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
        Walker: Codeunit "LT PE Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// Part 56930 with a custom action that logs B.
page 56931 "LT PE Action Part"
{
    PageType = ListPart;
    SourceTable = "LT PE Seq Row";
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
                field(Note; Rec.Note) { ApplicationArea = All; }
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
        Walker: Codeunit "LT PE Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// Part 56930 whose Note has an OnValidate with no statements.
page 56932 "LT PE Empty Part"
{
    PageType = ListPart;
    SourceTable = "LT PE Seq Row";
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
                    end;
                }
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
        Walker: Codeunit "LT PE Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// Part 56930 whose Note's OnValidate calls CurrPage.Update(false).
page 56933 "LT PE Update Part"
{
    PageType = ListPart;
    SourceTable = "LT PE Seq Row";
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
                        CurrPage.Update(false);
                    end;
                }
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
        Walker: Codeunit "LT PE Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart over the stored lines whose OnOpenPage gets line 12 of A.
page 56934 "LT PE Linked Part"
{
    PageType = ListPart;
    SourceTable = "LT PE Line";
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
        Rec.Get('A', 12);
        Walker.Add('O' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PE Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPlus host of the plain part: Note, Decl (an empty OnValidate) and the action Ping, which logs A.
page 56935 "LT PE Host Plain"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Decl; Rec.Decl)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                end;
            }
            part(Lines; "LT PE Plain Part") { ApplicationArea = All; }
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
                    Walker: Codeunit "LT PE Walker";
                begin
                    Walker.Add('A');
                end;
            }
        }
    }
}

// A ListPlus host of the part with an action.
page 56936 "LT PE Host Action"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PE Action Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the plain part whose OnAfterGetRecord asks the part's Update(false); the action Ping logs A.
page 56937 "LT PE Host Ask"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PE Plain Part") { ApplicationArea = All; }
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
                    Walker: Codeunit "LT PE Walker";
                begin
                    Walker.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G', false);
    end;
}

// A ListPlus host of the plain part whose action Ping logs A and asks the part's Update(false).
page 56938 "LT PE Host PingAsks"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PE Plain Part") { ApplicationArea = All; }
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
                    Walker: Codeunit "LT PE Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Lines.Page.Ask('Z', false);
                end;
            }
        }
    }
}

// A ListPlus host of the part whose Note has an empty OnValidate.
page 56939 "LT PE Host EmptyVal"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PE Empty Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the part whose Note's OnValidate calls CurrPage.Update(false).
page 56940 "LT PE Host UpdVal"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PE Update Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the stored linked part (SubPageLink Code = field(Code)) whose OnAfterGetRecord asks the part's Update(false).
page 56941 "LT PE Host Linked"
{
    PageType = ListPlus;
    SourceTable = "LT PE Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PE Linked Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G', false);
    end;
}

codeunit 97619 "LT PE Call Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PE Walker";

    // Host rows A, B and C; lines 11 to 15 of A and 21 to 25 of B; rows 1 to 30, the part's OnOpenPage gets row 2; an empty log.
    local procedure Initialize()
    var
        HostRow: Record "LT PE Host Row";
        Line: Record "LT PE Line";
        No: Integer;
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.Code := 'C';
        HostRow.Insert();
        for No := 1 to 5 do begin
            Line.Code := 'A';
            Line."No." := 10 + No;
            Line.Insert();
            Line.Code := 'B';
            Line."No." := 20 + No;
            Line.Insert();
        end;
        Walker.Setup(30, 2);
        Walker.Take();
    end;

    // No host row or line stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PE Host Row";
        Line: Record "LT PE Line";
    begin
        HostRow.DeleteAll();
        Line.DeleteAll();
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp1(var Host: TestPage "LT PE Host Plain"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            9:
                begin
                    Host.Ping.Invoke();
                    Result := 'Ping|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveOp1(var Host: TestPage "LT PE Host Plain"; Name: Text; Op: Integer)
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
    local procedure TryOp2(var Host: TestPage "LT PE Host Action"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            10:
                begin
                    Host.Lines.PartPing.Invoke();
                    Result := 'PartPing|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveOp2(var Host: TestPage "LT PE Host Action"; Name: Text; Op: Integer)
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

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp3(var Host: TestPage "LT PE Host Ask"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            9:
                begin
                    Host.Ping.Invoke();
                    Result := 'Ping|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveOp3(var Host: TestPage "LT PE Host Ask"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp3(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp4(var Host: TestPage "LT PE Host PingAsks"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            9:
                begin
                    Host.Ping.Invoke();
                    Result := 'Ping|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveOp4(var Host: TestPage "LT PE Host PingAsks"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp4(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp5(var Host: TestPage "LT PE Host EmptyVal"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp5(var Host: TestPage "LT PE Host EmptyVal"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp5(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp6(var Host: TestPage "LT PE Host UpdVal"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp6(var Host: TestPage "LT PE Host UpdVal"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp6(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp7(var Host: TestPage "LT PE Host Linked"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp7(var Host: TestPage "LT PE Host Linked"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp7(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell E1 (control): the host's custom action that logs A; then Close.
    [Test]
    procedure OpenEdit_HostAction_DoesNothing_ThenClose()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'Ping|2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E2: the part's custom action that logs B; then Close.
    [Test]
    procedure OpenEdit_PartAction_DoesNothing_ThenClose()
    var
        Host: TestPage "LT PE Host Action";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'partaction', 10);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('partaction', 'PartPing|2|P2;P2;B;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E3: the host's custom action on a host whose OnAfterGetRecord asks the part's Update(false); then Close.
    [Test]
    procedure OpenEdit_HostReadAsks_HostAction_ThenClose()
    var
        Host: TestPage "LT PE Host Ask";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp3(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'Ping|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E4: a host action that asks the part's Update(false) through a procedure of the part; then Close.
    [Test]
    procedure OpenEdit_HostActionAsksPart_ThenClose()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'Ping|2|P2;A;U(Z);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E5: a value typed into a host field whose OnValidate is declared with no statements; then Close.
    [Test]
    procedure OpenEdit_HostFieldEmptyOnValidate_ThenClose()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E5 (control): a value typed into a host field with no OnValidate; then Close.
    [Test]
    procedure OpenEdit_HostFieldNoOnValidate_ThenClose()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E6: a value typed into a part field whose OnValidate is declared with no statements; then Close.
    [Test]
    procedure OpenEdit_PartFieldEmptyOnValidate_ThenClose()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell E6 (control, measured in PartOpenOnMovedRecCalls.al): a value typed into a part field with no OnValidate; then Close.
    [Test]
    procedure OpenEdit_PartFieldNoOnValidate_ThenClose()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E7: a value typed into a part field whose OnValidate calls CurrPage.Update(false); then Close.
    [Test]
    procedure OpenEdit_PartFieldOnValidateUpdates_ThenClose()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell E8: the stored linked part (Rec on line 12 of A) on a host that asks its Update(false): the host's Last; then Close.
    [Test]
    procedure OpenEdit_LinkedAsk_HostLast_ThenClose()
    var
        Host: TestPage "LT PE Host Linked";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp7(Host, 'hostlast', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);' + Reads('P', 12, 15) + 'P12;P11;P12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('hostlast', 'Yes|C||U(G);');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell E8: as above: the host's Next, then its Previous; then Close.
    [Test]
    procedure OpenEdit_LinkedAsk_HostNextThenPrevious_ThenClose()
    var
        Host: TestPage "LT PE Host Linked";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp7(Host, 'hostnext', 1);
        ObserveOp7(Host, 'hostprevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);' + Reads('P', 12, 15) + 'P12;P11;P12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('hostnext', 'Yes|B|21|U(G);' + Reads('P', 21, 25) + 'P21;');
        Observer.Expect('hostprevious', 'Yes|A|15|U(G);' + Reads('P', 15, 11));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell E8: as above: the host's Next, then its First; then Close.
    [Test]
    procedure OpenEdit_LinkedAsk_HostNextThenFirst_ThenClose()
    var
        Host: TestPage "LT PE Host Linked";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp7(Host, 'hostnext', 1);
        ObserveOp7(Host, 'hostfirst', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);' + Reads('P', 12, 15) + 'P12;P11;P12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('hostnext', 'Yes|B|21|U(G);' + Reads('P', 21, 25) + 'P21;');
        Observer.Expect('hostfirst', 'Yes|A|15|U(G);' + Reads('P', 15, 11));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- action gives Ping|1 and reads or logs A;U(Z);P1;P1;..P10;P1; -- Close
    //   reads nothing
    [Test]
    procedure OpenEdit_N10R1_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('action', 'Ping|1|A;U(Z);P1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- action gives Ping|2 and reads or logs P2;A;U(Z);P2;P2;..P10;P2;P1; --
    //   Close reads P2;
    [Test]
    procedure OpenEdit_N10R2_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('action', 'Ping|2|P2;A;U(Z);P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- action gives Ping|3 and reads or logs
    //   P3;A;U(Z);P3;P3;..P10;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('action', 'Ping|3|P3;A;U(Z);P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- action gives Ping|5 and reads or logs
    //   P5;A;U(Z);P5;P5;..P10;P5;..P1; -- Close reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('action', 'Ping|5|P5;A;U(Z);P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- action gives Ping|10 and reads or logs P10;A;U(Z);P10;P10;..P1; -- Close
    //   reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('action', 'Ping|10|P10;A;U(Z);P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives Ping|1 and reads or logs A;U(Z);P1;P1;..P20;P1; -- Close
    //   reads nothing
    [Test]
    procedure OpenEdit_N30R1_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'Ping|1|A;U(Z);P1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives Ping|3 and reads or logs
    //   P3;A;U(Z);P3;P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'Ping|3|P3;A;U(Z);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- action gives Ping|15 and reads or logs
    //   P15;A;U(Z);P15;P15;..P30;P15;..P1; -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('action', 'Ping|15|P15;A;U(Z);P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- action gives Ping|30 and reads or logs P30;A;U(Z);P30;P30;..P10; --
    //   Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('action', 'Ping|30|P30;A;U(Z);P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives Ping|1 and reads or logs A;U(Z);P1;P1;..P20;P1; -- Close
    //   reads nothing
    [Test]
    procedure OpenEdit_N60R1_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'Ping|1|A;U(Z);P1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- action gives Ping|2 and reads or logs P2;A;U(Z);P2;P2;..P21;P2;P1; --
    //   Close reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'Ping|2|P2;A;U(Z);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives Ping|3 and reads or logs
    //   P3;A;U(Z);P3;P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'Ping|3|P3;A;U(Z);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- action gives Ping|30 and reads or logs
    //   P30;A;U(Z);P30;P30;..P49;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('action', 'Ping|30|P30;A;U(Z);P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and asks the part's Update(false), rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- action gives Ping|60 and reads or logs P60;A;U(Z);P60;P60;..P40; --
    //   Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostActionAsksPart()
    var
        Host: TestPage "LT PE Host PingAsks";
    begin
        Initialize();
        Walker.Setup(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveOp4(Host, 'action', 9);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('action', 'Ping|60|P60;A;U(Z);P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // A value typed into the part's Note; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNoteEmptyVal(var Host: TestPage "LT PE Host EmptyVal"; var Result: Text)
    begin
        Host.Lines.Note.SetValue('X');
        Result := Host.Code.Value() + '|' + Host.Lines."No.".Value();
    end;

    local procedure ObserveNoteEmptyVal(var Host: TestPage "LT PE Host EmptyVal"; Name: Text)
    var
        Result: Text;
    begin
        if TryNoteEmptyVal(Host, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // A value typed into the part's Note; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNoteUpdVal(var Host: TestPage "LT PE Host UpdVal"; var Result: Text)
    begin
        Host.Lines.Note.SetValue('X');
        Result := Host.Code.Value() + '|' + Host.Lines."No.".Value();
    end;

    local procedure ObserveNoteUpdVal(var Host: TestPage "LT PE Host UpdVal"; Name: Text)
    var
        Result: Text;
    begin
        if TryNoteUpdVal(Host, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs nothing -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|');
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs P10; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R10_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|P10;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 10, Rec on row
    //   10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs P10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R3_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs nothing -- Close reads
    //   P15;
    [Test]
    procedure OpenEdit_N30R15_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|');
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs P15; -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_N30R15_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|P15;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 30, Rec on row
    //   15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs P15;P15;..P30;P15;..P1;
    //   -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs nothing -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|');
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs P30; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R30_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 30, Rec on row
    //   30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R2_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N60R2_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs nothing -- Close reads
    //   P30;
    [Test]
    procedure OpenEdit_N60R30_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|');
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs P30; -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_N60R30_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 60, Rec on row
    //   30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs nothing -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|');
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs P60; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R60_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|P60;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 60, Rec on row
    //   60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs P60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- setvalue gives A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_N10R2_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- setvalue gives A|2 and reads or logs P2; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R2_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P10;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N10R2_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R3_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P10;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs nothing -- Close reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs P5; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R5_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs P5;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate has no statements, rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostEmptyOnValidate()
    var
        Host: TestPage "LT PE Host Plain";
    begin
        Initialize();
        Walker.Setup(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Decl.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate has no statements, rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R3_PartEmptyOnValidate()
    var
        Host: TestPage "LT PE Host EmptyVal";
    begin
        Initialize();
        Walker.Setup(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteEmptyVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the part's field whose OnValidate only calls CurrPage.Update(false), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_PartValidateOnlyUpdateFalse()
    var
        Host: TestPage "LT PE Host UpdVal";
    begin
        Initialize();
        Walker.Setup(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveNoteUpdVal(Host, 'setvalue');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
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
