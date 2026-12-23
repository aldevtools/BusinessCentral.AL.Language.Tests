// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57510 to 57512, codeunits 57552 (walker) and 57553 (tests), pages 57510 to 57516
// local object: what a moved-Rec ListPart reads and logs after the host's and the part's own moves in a sequence, after a host
//   action that calls CurrPage.Update(true) or CurrPage.Update() on an asking host, and when a host update comes from outside an
//   action.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8d): round 8 and 8c measured single moves and single host
//   actions. This file measures, with a ListPart over a temporary source without a link (rows 1 to 30, Seq = No., its OnOpenPage
//   gets row 2) on a ListPlus host opened by OpenEdit (host rows A, B, C), unless stated:
//   - C1 on a plain host the host's Next, Next, then Previous; C2 on a plain host the part's Next, then the host's Next;
//   - C3 and C4 the same two sequences on a host whose OnAfterGetRecord asks the part's Update(false) through a procedure of
//     the part (log U(G));
//   - D1 on the asking host an action that logs A and calls CurrPage.Update(true); D2 the same with CurrPage.Update() (no
//     argument);
//   - F1 rows 1 to 10, Rec on row 2: a stored ListPart linked to the host's Code (SubPageLink; lines 1 to 10 of A, its
//     OnOpenPage gets line 2 of A), on a host whose Note field has an OnValidate that calls CurrPage.Update(true): a value
//     typed into the Note, then Close;
//   - F2 the same with the temporary unlinked ListPart (rows 1 to 10, Rec on row 2);
//   - F3 the temporary unlinked ListPart (rows 1 to 10, Rec on row 2) on a host whose action logs A and calls
//     CurrPage.Update(false) twice, then Close.
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, A for the host's action, U(G)
//   for the host's ask. Each test opens the host once and closes it (a warm open), then observes the part's row and the log of
//   the second open, the result, the host's row, the part's row and the log of each call, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): on the plain host the host's moves read nothing of the part, a part Next moves it
//   to row 3 and reads nothing, and the close reads the part's row (P2, or P3 after the part's Next). On the asking host each
//   host move reads the ask, P<row>, then the part's window again from its row (P2 to P21 and back to P1, or from P3 after the
//   part's Next, which itself reads nothing); the close reads the part's row. A host action on the asking host with
//   CurrPage.Update(true) or CurrPage.Update() logs P2;U(G);A;U(G);P2;U(G); then the window again from row 2, as with
//   Update(false); the close reads P2. With 10 rows and Rec on row 2, a host field whose OnValidate calls CurrPage.Update(true)
//   reads P2, then the window again (P2 to P10, then P2, P1), for the stored linked part and for the temporary unlinked part
//   alike; a host action that calls CurrPage.Update(false) twice reads P2, A, then the window once. The close reads P2.
// Not measured: a CardPart, a part with a link over a temporary source, row counts or targets without a test in this file, a sort order other than the
//   primary key ascending, other host types, OpenView, a host with two parts, a host field with an OnValidate that calls
//   CurrPage.Update(false), a page or table extension.
// Open log: on 29.0 the part's OnOpenPage is sometimes logged twice at the second open (O<n>;O<n>;), so the count of O<n>;
//   there is not measured: each cell strips one repeated leading O<n>; (OpenLog, which says where it was seen) and asserts the
//   rest of the log in full.
// Round 11 (review of runner PR 10543): D1 (_AskHost_UpdateTrue), D2 (_AskHost_UpdateNoArg), F3 (_HostActionUpdateTwice), F2
//   (_HostNoteUpdateTrue) and F1 (_LinkedHostNoteUpdateTrue) with the part on rows 1, 2, 3, the middle and the last of 10, 30
//   and 60 rows, without the positions measured above (cells OpenEdit_N<rows>R<row>_*; F1's rows are lines of A). Fixed: one
//   ListPart, a ListPlus host, OpenEdit, primary key ascending; the part is over a temporary source without a link, in F1 over
//   stored lines linked to the host's Code; D1 and D2 on the asking host, F1 to F3 on a host that asks nothing. The writes of
//   F1 and F2 are not in a TryFunction: CurrPage.Update(true) saves the host's row, and these containers refuse a write inside
//   one.
// Result of round 11 (the same on 27.5, 28.5 and 29.0): of the positions measured, only row 1 changes what a call reads.
//   "The window from R" is P<R> to P<R + 19> (or the last row), then P<R> back to P<R - 20> (or row 1); on the last row of the
//   table it is P<R> back to P<R - 20> alone.
//   With the part on row R other than 1: D1 and D2 read P<R>, U(G), A, U(G), P<R>, U(G) and the window from R; F3 reads P<R>,
//   A and the window; F1 and F2 read P<R> and the window; the close reads P<R>. On row 1 none of them reads P1 first (D1 and D2
//   read U(G), A, U(G), P1, U(G) and the window) and the close reads nothing.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 57510 "LT PS Seq Row"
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

// The host's rows; Note has an OnValidate on the update hosts.
table 57511 "LT PS Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// Stored lines of a host row.
table 57512 "LT PS Line"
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

// The log (Add, Take) and the setup a test sets for its parts: Rows (N) and Target (R).
codeunit 57552 "LT PS Walker"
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
    procedure Fill(var Row: Record "LT PS Seq Row"; Prefix: Text)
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
page 57510 "LT PS Moving Part"
{
    PageType = ListPart;
    SourceTable = "LT PS Seq Row";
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
        Walker: Codeunit "LT PS Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart over the stored lines whose OnOpenPage gets line Target of A.
page 57511 "LT PS Linked Part"
{
    PageType = ListPart;
    SourceTable = "LT PS Line";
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
        Rec.Get('A', Walker.Target());
        Walker.Add('O' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PS Walker";
}

// A ListPlus host of the moving part that asks nothing.
page 57512 "LT PS Plain Host"
{
    PageType = ListPlus;
    SourceTable = "LT PS Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PS Moving Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the moving part whose OnAfterGetRecord asks the part's Update(false); the actions UpdTrue and UpdNone log A and
// call CurrPage.Update(true) and CurrPage.Update().
page 57513 "LT PS Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT PS Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PS Moving Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PS Walker";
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
                    Walker: Codeunit "LT PS Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G', false);
    end;
}

// A ListPlus host of the stored linked part (SubPageLink Code = field(Code)) whose Note's OnValidate calls CurrPage.Update(true).
page 57514 "LT PS Linked Update Host"
{
    PageType = ListPlus;
    SourceTable = "LT PS Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Update(true);
                end;
            }
            part(Lines; "LT PS Linked Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }
}

// A ListPlus host of the moving part (no link) whose Note's OnValidate calls CurrPage.Update(true).
page 57515 "LT PS Moving Update Host"
{
    PageType = ListPlus;
    SourceTable = "LT PS Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Update(true);
                end;
            }
            part(Lines; "LT PS Moving Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of the moving part whose action UpdTwice logs A and calls CurrPage.Update(false) twice.
page 57516 "LT PS Twice Host"
{
    PageType = ListPlus;
    SourceTable = "LT PS Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PS Moving Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdTwice)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walker: Codeunit "LT PS Walker";
                begin
                    Walker.Add('A');
                    CurrPage.Update(false);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

codeunit 57553 "LT PS Sequence Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PS Walker";

    // Host rows A, B and C; lines 1 to Rows of A; rows 1 to Rows, the parts' OnOpenPage gets row Target; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer)
    var
        HostRow: Record "LT PS Host Row";
        Line: Record "LT PS Line";
        No: Integer;
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.Code := 'C';
        HostRow.Insert();
        for No := 1 to Rows do begin
            Line.Code := 'A';
            Line."No." := No;
            Line.Insert();
        end;
        Walker.Setup(Rows, Target);
        Walker.Take();
    end;

    // No host row or line stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PS Host Row";
        Line: Record "LT PS Line";
    begin
        HostRow.DeleteAll();
        Line.DeleteAll();
    end;

    // One call of the test on the plain host (1 Next, 2 Previous, 3 the part's Next); false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryPlainHost(var Host: TestPage "LT PS Plain Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObservePlainHost(var Host: TestPage "LT PS Plain Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryPlainHost(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the asking host (1 Next, 2 Previous, 3 the part's Next, 4 UpdTrue, 5 UpdNone); false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryAskingHost(var Host: TestPage "LT PS Ask Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            4:
                begin
                    Host.UpdTrue.Invoke();
                    Result := Host.Code.Value() + '|' + Host.Lines."No.".Value();
                end;
            5:
                begin
                    Host.UpdNone.Invoke();
                    Result := Host.Code.Value() + '|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveAskingHost(var Host: TestPage "LT PS Ask Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryAskingHost(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // The UpdTwice action of the twice host.
    [TryFunction]
    local procedure TryTwice(var Host: TestPage "LT PS Twice Host"; var Result: Text)
    begin
        Host.UpdTwice.Invoke();
        Result := Host.Code.Value() + '|' + Host.Lines."No.".Value();
    end;

    local procedure ObserveTwice(var Host: TestPage "LT PS Twice Host"; Name: Text)
    var
        Result: Text;
    begin
        if TryTwice(Host, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell C1: the plain host's Next twice, then its Previous (rows 1 to 30, Rec on row 2); then Close.
    [Test]
    procedure OpenEdit_PlainHost_NextNextPrevious()
    var
        Host: TestPage "LT PS Plain Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObservePlainHost(Host, 'next1', 1);
        ObservePlainHost(Host, 'next2', 1);
        ObservePlainHost(Host, 'previous', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next1', 'Yes|B|2|');
        Observer.Expect('next2', 'Yes|C|2|');
        Observer.Expect('previous', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C2: the plain host: the part's Next, then the host's Next (rows 1 to 30, Rec on row 2); then Close.
    [Test]
    procedure OpenEdit_PlainHost_PartNextHostNext()
    var
        Host: TestPage "LT PS Plain Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObservePlainHost(Host, 'partnext', 3);
        ObservePlainHost(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('partnext', 'Yes|A|3|');
        Observer.Expect('hostnext', 'Yes|B|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell C3: the asking host's Next twice, then its Previous (rows 1 to 30, Rec on row 2); then Close.
    [Test]
    procedure OpenEdit_AskHost_NextNextPrevious()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'next1', 1);
        ObserveAskingHost(Host, 'next2', 1);
        ObserveAskingHost(Host, 'previous', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next1', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next2', 'Yes|C|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('previous', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell C4: the asking host: the part's Next, then the host's Next (rows 1 to 30, Rec on row 2); then Close.
    [Test]
    procedure OpenEdit_AskHost_PartNextHostNext()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'partnext', 3);
        ObserveAskingHost(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('partnext', 'Yes|A|3|');
        Observer.Expect('hostnext', 'Yes|B|3|U(G);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell D1: the asking host's action that logs A and calls CurrPage.Update(true) (rows 1 to 30, Rec on row 2); then Close.
    [Test]
    procedure OpenEdit_AskHost_Action_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell D2: the asking host's action that logs A and calls CurrPage.Update() (rows 1 to 30, Rec on row 2); then Close.
    [Test]
    procedure OpenEdit_AskHost_Action_UpdateNoArgument()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell F1: the stored linked ListPart (lines 1 to 10 of A, Rec on line 2) under a host whose Note's OnValidate calls CurrPage.Update(true): a value typed into the Note; then Close.
    [Test]
    procedure OpenEdit_LinkedStoredPart_HostNoteValidateUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell F2: the temporary unlinked ListPart (rows 1 to 10, Rec on row 2) under a host whose Note's OnValidate calls CurrPage.Update(true): a value typed into the Note; then Close.
    [Test]
    procedure OpenEdit_MovingPart_HostNoteValidateUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell F3: the temporary unlinked ListPart (rows 1 to 10, Rec on row 2) on a host whose action logs A and calls CurrPage.Update(false) twice; then Close.
    [Test]
    procedure OpenEdit_MovingPart_HostActionUpdateFalseTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;A;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;U(G);P1;..P10;P1;P1;..P10;P1; -- action gives A|1 and reads or logs
    //   U(G);A;U(G);P1;U(G);P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;U(G);' + Reads('P', 1, 10) + 'P1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('action', 'A|1|U(G);A;U(G);P1;U(G);' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;U(G);P1;..P10;P1;P1;..P10;P1; -- action gives A|1 and reads or logs
    //   U(G);A;U(G);P1;U(G);P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;U(G);' + Reads('P', 1, 10) + 'P1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('action', 'A|1|U(G);A;U(G);P1;U(G);' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- action gives A|1 and reads or logs A;P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('action', 'A|1|A;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;U(G);P2;..P10;P2;P1;P2;P2;..P10;P2;P1; -- action gives A|2 and reads or logs
    //   P2;U(G);A;U(G);P2;U(G);P2;..P10;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_N10R2_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 10) + 'P2;P1;P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;U(G);P2;..P10;P2;P1;P2;P2;..P10;P2;P1; -- action gives A|2 and reads or logs
    //   P2;U(G);A;U(G);P2;U(G);P2;..P10;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_N10R2_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 10) + 'P2;P1;P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;U(G);P3;..P10;P3;P2;P1;P3;P3;..P10;P3;P2;P1; -- action gives A|3 and reads or logs
    //   P3;U(G);A;U(G);P3;U(G);P3;..P10;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 10) + 'P3;P2;P1;P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;U(G);A;U(G);P3;U(G);' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;U(G);P3;..P10;P3;P2;P1;P3;P3;..P10;P3;P2;P1; -- action gives A|3 and reads or logs
    //   P3;U(G);A;U(G);P3;U(G);P3;..P10;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 10) + 'P3;P2;P1;P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;U(G);A;U(G);P3;U(G);' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- action gives A|3 and reads or logs P3;A;P3;..P10;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;A;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P10;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;U(G);P5;..P10;P5;..P1;P5;P5;..P10;P5;..P1; -- action gives A|5 and reads or logs
    //   P5;U(G);A;U(G);P5;U(G);P5;..P10;P5;..P1; -- Close reads P5;
    [Test]
    procedure OpenEdit_N10R5_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);' + Reads('P', 5, 10) + Reads('P', 5, 1) + 'P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('action', 'A|5|P5;U(G);A;U(G);P5;U(G);' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;U(G);P5;..P10;P5;..P1;P5;P5;..P10;P5;..P1; -- action gives A|5 and reads or logs
    //   P5;U(G);A;U(G);P5;U(G);P5;..P10;P5;..P1; -- Close reads P5;
    [Test]
    procedure OpenEdit_N10R5_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);' + Reads('P', 5, 10) + Reads('P', 5, 1) + 'P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('action', 'A|5|P5;U(G);A;U(G);P5;U(G);' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- action gives A|5 and reads or logs P5;A;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('action', 'A|5|P5;A;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs P5;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;U(G);P10;..P1;P10;P10;..P1; -- action gives A|10 and reads or logs
    //   P10;U(G);A;U(G);P10;U(G);P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;U(G);' + Reads('P', 10, 1) + 'P10;' + Reads('P', 10, 1));
        Observer.Expect('action', 'A|10|P10;U(G);A;U(G);P10;U(G);' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;U(G);P10;..P1;P10;P10;..P1; -- action gives A|10 and reads or logs
    //   P10;U(G);A;U(G);P10;U(G);P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;U(G);' + Reads('P', 10, 1) + 'P10;' + Reads('P', 10, 1));
        Observer.Expect('action', 'A|10|P10;U(G);A;U(G);P10;U(G);' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- action gives A|10 and reads or logs P10;A;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('action', 'A|10|P10;A;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs P10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;U(G);P1;..P20;P1;P1;..P20;P1; -- action gives A|1 and reads or logs
    //   U(G);A;U(G);P1;U(G);P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;U(G);' + Reads('P', 1, 20) + 'P1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'A|1|U(G);A;U(G);P1;U(G);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;U(G);P1;..P20;P1;P1;..P20;P1; -- action gives A|1 and reads or logs
    //   U(G);A;U(G);P1;U(G);P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;U(G);' + Reads('P', 1, 20) + 'P1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'A|1|U(G);A;U(G);P1;U(G);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives A|1 and reads or logs A;P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'A|1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 30, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- action gives A|2 and reads or logs P2;A;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N30R2_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 30, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N30R2_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;U(G);P3;..P22;P3;P2;P1;P3;P3;..P22;P3;P2;P1; -- action gives A|3 and reads or logs
    //   P3;U(G);A;U(G);P3;U(G);P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;U(G);A;U(G);P3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;U(G);P3;..P22;P3;P2;P1;P3;P3;..P22;P3;P2;P1; -- action gives A|3 and reads or logs
    //   P3;U(G);A;U(G);P3;U(G);P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;U(G);A;U(G);P3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives A|3 and reads or logs P3;A;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;A;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;U(G);P15;..P30;P15;..P1;P15;P15;..P30;P15;..P1; -- action gives A|15 and reads or logs
    //   P15;U(G);A;U(G);P15;U(G);P15;..P30;P15;..P1; -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;U(G);' + Reads('P', 15, 30) + Reads('P', 15, 1) + 'P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('action', 'A|15|P15;U(G);A;U(G);P15;U(G);' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;U(G);P15;..P30;P15;..P1;P15;P15;..P30;P15;..P1; -- action gives A|15 and reads or logs
    //   P15;U(G);A;U(G);P15;U(G);P15;..P30;P15;..P1; -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;U(G);' + Reads('P', 15, 30) + Reads('P', 15, 1) + 'P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('action', 'A|15|P15;U(G);A;U(G);P15;U(G);' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- action gives A|15 and reads or logs P15;A;P15;..P30;P15;..P1;
    //   -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('action', 'A|15|P15;A;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs P15;P15;..P30;P15;..P1;
    //   -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;U(G);P30;..P10;P30;P30;..P10; -- action gives A|30 and reads or logs
    //   P30;U(G);A;U(G);P30;U(G);P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;U(G);' + Reads('P', 30, 10) + 'P30;' + Reads('P', 30, 10));
        Observer.Expect('action', 'A|30|P30;U(G);A;U(G);P30;U(G);' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;U(G);P30;..P10;P30;P30;..P10; -- action gives A|30 and reads or logs
    //   P30;U(G);A;U(G);P30;U(G);P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;U(G);' + Reads('P', 30, 10) + 'P30;' + Reads('P', 30, 10));
        Observer.Expect('action', 'A|30|P30;U(G);A;U(G);P30;U(G);' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- action gives A|30 and reads or logs P30;A;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('action', 'A|30|P30;A;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;U(G);P1;..P20;P1;P1;..P20;P1; -- action gives A|1 and reads or logs
    //   U(G);A;U(G);P1;U(G);P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;U(G);' + Reads('P', 1, 20) + 'P1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'A|1|U(G);A;U(G);P1;U(G);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;U(G);P1;..P20;P1;P1;..P20;P1; -- action gives A|1 and reads or logs
    //   U(G);A;U(G);P1;U(G);P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;U(G);' + Reads('P', 1, 20) + 'P1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'A|1|U(G);A;U(G);P1;U(G);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- action gives A|1 and reads or logs A;P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('action', 'A|1|A;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;U(G);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- action gives A|2 and reads or logs
    //   P2;U(G);A;U(G);P2;U(G);P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_N60R2_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;U(G);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- action gives A|2 and reads or logs
    //   P2;U(G);A;U(G);P2;U(G);P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_N60R2_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;U(G);A;U(G);P2;U(G);' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- action gives A|2 and reads or logs P2;A;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', 'A|2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;U(G);P3;..P22;P3;P2;P1;P3;P3;..P22;P3;P2;P1; -- action gives A|3 and reads or logs
    //   P3;U(G);A;U(G);P3;U(G);P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;U(G);A;U(G);P3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;U(G);P3;..P22;P3;P2;P1;P3;P3;..P22;P3;P2;P1; -- action gives A|3 and reads or logs
    //   P3;U(G);A;U(G);P3;U(G);P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;U(G);A;U(G);P3;U(G);' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- action gives A|3 and reads or logs P3;A;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('action', 'A|3|P3;A;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;U(G);P30;..P49;P30;..P10;P30;P30;..P49;P30;..P10; -- action gives A|30 and reads or
    //   logs P30;U(G);A;U(G);P30;U(G);P30;..P49;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;U(G);' + Reads('P', 30, 49) + Reads('P', 30, 10) + 'P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('action', 'A|30|P30;U(G);A;U(G);P30;U(G);' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;U(G);P30;..P49;P30;..P10;P30;P30;..P49;P30;..P10; -- action gives A|30 and reads or
    //   logs P30;U(G);A;U(G);P30;U(G);P30;..P49;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;U(G);' + Reads('P', 30, 49) + Reads('P', 30, 10) + 'P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('action', 'A|30|P30;U(G);A;U(G);P30;U(G);' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- action gives A|30 and reads or logs P30;A;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('action', 'A|30|P30;A;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(true), rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;U(G);P60;..P40;P60;P60;..P40; -- action gives A|60 and reads or logs
    //   P60;U(G);A;U(G);P60;U(G);P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_AskHost_UpdateTrue()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;U(G);' + Reads('P', 60, 40) + 'P60;' + Reads('P', 60, 40));
        Observer.Expect('action', 'A|60|P60;U(G);A;U(G);P60;U(G);' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: the asking host's action that logs A and calls CurrPage.Update(), rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;U(G);P60;..P40;P60;P60;..P40; -- action gives A|60 and reads or logs
    //   P60;U(G);A;U(G);P60;U(G);P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_AskHost_UpdateNoArg()
    var
        Host: TestPage "LT PS Ask Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveAskingHost(Host, 'action', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;U(G);' + Reads('P', 60, 40) + 'P60;' + Reads('P', 60, 40));
        Observer.Expect('action', 'A|60|P60;U(G);A;U(G);P60;U(G);' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: the host action that logs A and calls CurrPage.Update(false) twice, rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- action gives A|60 and reads or logs P60;A;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostActionUpdateTwice()
    var
        Host: TestPage "LT PS Twice Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveTwice(Host, 'action');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('action', 'A|60|P60;A;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host's Note, whose OnValidate calls CurrPage.Update(true), rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs P60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Moving Update Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 10 of A, Rec on line 1; a value typed into the host's Note.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 10 of A, Rec on line 3; a value typed into the host's Note.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P10;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(10, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 10 of A, Rec on line 5; a value typed into the host's Note.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs P5;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(10, 5);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 10 of A, Rec on line 10; a value typed into the host's Note.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs P10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(10, 10);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 30 of A, Rec on line 1; a value typed into the host's Note.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 30 of A, Rec on line 2; a value typed into the host's Note.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N30R2_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(30, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 30 of A, Rec on line 3; a value typed into the host's Note.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(30, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 30 of A, Rec on line 15; a value typed into the host's Note.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs P15;P15;..P30;P15;..P1;
    //   -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(30, 15);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 30 of A, Rec on line 30; a value typed into the host's Note.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(30, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 60 of A, Rec on line 1; a value typed into the host's Note.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 60 of A, Rec on line 2; a value typed into the host's Note.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N60R2_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(60, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 60 of A, Rec on line 3; a value typed into the host's Note.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(60, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 60 of A, Rec on line 30; a value typed into the host's Note.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(60, 30);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: F1's stored linked part, lines 1 to 60 of A, Rec on line 60; a value typed into the host's Note.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs P60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_LinkedHostNoteUpdateTrue()
    var
        Host: TestPage "LT PS Linked Update Host";
    begin
        Initialize(60, 60);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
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
