// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76800 and 76801, codeunits 76800 (walker) and 76801 (tests), pages 76800 to
//   76805
// local object: where a part opens and what its host's close reads when the part's OnOpenPage leaves Rec on a row other than the
//   first of its view, after calls before the close and in sort orders other than the primary key ascending.
// Probe (al-runner issue 10534, review of runner PR 10543, round 4): PartOpenOnGetRowShapes.al and PartOpenOnMovedRecLimits.al
//   measured such a part on the primary key ascending, and its host's close after no call, the part's First or Next, and the
//   host's Next that answers No. This file measures:
//   - the host's close after other calls: the host's Next and GoToRecord that land on its second row, the part's Last then Next
//     (No), the part's First then Previous (No), a SetValue of a host field, and the host's OK action in place of Close; with a
//     ListPart on a host that asks nothing, a ListPart on a host that asks Update(false), and a CardPart;
//   - a CardPart whose OnOpenPage sets a second key ascending, the same key descending, or MarkedOnly on the primary key, then
//     gets row 5 of rows 1 to 7, on a host that asks nothing and on one that asks Update(false);
//   - a ListPart in the same way: the second key ascending (both hosts), the second key descending on the asking host,
//     MarkedOnly and the primary key descending.
//   The host is a ListPlus page over rows A and B, on row A. Log: O<n> where the OnOpenPage left Rec, U(G) for the part's
//   procedure, P<n> for each OnAfterGetRecord of the part. Each test opens the host once and closes it (a warm open), then
//   observes the part's row and the log of the second open, the result and log of each call after it, and the log of Close (or
//   of the OK action).
// Result: asserted. BC 27.5, 28.5 and 29.0 gave the same values (observe round, run 48811171728).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 76800 "LT OPC Seq Row"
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

// The host's rows, with a field the test sets.
table 76801 "LT OPC Host Row"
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

// The log (Add, Take) and the setup a test sets for its part: Rows (N), Target (K), AskKind (1 asks Update(false)) and Order
// (0 the primary key, 1 Seq ascending, 2 Seq descending, 3 MarkedOnly on rows 2, 4, 5 and 6, 4 the primary key descending).
codeunit 76800 "LT OPC Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        Kind: Integer;
        OrderKind: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewKind: Integer; NewOrder: Integer)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        Kind := NewKind;
        OrderKind := NewOrder;
    end;

    // Sets the order on Rec, fills rows 1 to Rows, marks them for MarkedOnly, and gets row Target.
    procedure Fill(var Row: Record "LT OPC Seq Row")
    var
        No: Integer;
    begin
        case OrderKind of
            1:
                Row.SetCurrentKey(Seq);
            2:
                begin
                    Row.SetCurrentKey(Seq);
                    Row.Ascending(false);
                end;
            4:
                Row.Ascending(false);
        end;
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
            if (OrderKind = 3) and (No in [2, 4, 5, 6]) then
                Row.Mark(true);
        end;
        if OrderKind = 3 then
            Row.MarkedOnly(true);
        Row.Get(TargetNo);
        Add('O' + Format(Row."No."));
    end;

    // The Update the walker's AskKind asks of a part.
    procedure Ask(var Save: Boolean): Boolean
    begin
        Save := Kind = 2;
        exit(Kind <> 0);
    end;
}

// A ListPart whose OnOpenPage sets the walker's order, fills rows 1 to Rows and gets row Target.
page 76800 "LT OPC List Part"
{
    PageType = ListPart;
    SourceTable = "LT OPC Seq Row";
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
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPC Walker";

    procedure Ask(Who: Text)
    var
        Save: Boolean;
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Ask(Save) then
            CurrPage.Update(Save);
    end;
}

// Part 76800 as a CardPart.
page 76801 "LT OPC Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPC Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPC Walker";

    procedure Ask(Who: Text)
    var
        Save: Boolean;
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Ask(Save) then
            CurrPage.Update(Save);
    end;
}

// A ListPlus host of part 76800 that asks nothing.
page 76802 "LT OPC List Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPC Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "LT OPC List Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76800 whose OnAfterGetRecord calls the part's procedure.
page 76803 "LT OPC List Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPC Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "LT OPC List Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPlus host of part 76801 that asks nothing.
page 76804 "LT OPC Card Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPC Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "LT OPC Card Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76801 whose OnAfterGetRecord calls the part's procedure.
page 76805 "LT OPC Card Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPC Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "LT OPC Card Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 76801 "LT OPC Close Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The log of OnAfterGetRecord (P<n>) from row FromNo to row ToNo, either way.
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

    // Host rows A and B; the part's setup; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer; AskKind: Integer; OrderKind: Integer)
    var
        HostRow: Record "LT OPC Host Row";
        Walker: Codeunit "LT OPC Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        Walker.Setup(Rows, Target, AskKind, OrderKind);
        Walker.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT OPC Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // The host's Next to row B, then Close; a ListPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryHostnextListHost(Host, Result) then
            Observer.Observe('hostnext', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('hostnext error');
            Observer.Observe('hostnext', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host's GoToRecord of row B, then Close; a ListPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_HostGoToRecord_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryGotorecordListHost(Host, Result) then
            Observer.Observe('gotorecord', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('gotorecord error');
            Observer.Observe('gotorecord', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('gotorecord', 'Yes|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The part's Last, then its Next (No), then Close; a ListPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_PartLastThenNext_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastListHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        if TryNextListHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|30|P2;' + Reads('P', 21, 30));
        Observer.Expect('next', 'No|30|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's First, then its Previous (No), then Close; a ListPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_PartFirstThenPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstListHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        if TryPreviousListHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('previous', 'No|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A SetValue of the host's Note, then Close; a ListPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_HostSetValue_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TrySetvalueListHost(Host, Result) then
            Observer.Observe('setvalue', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('setvalue error');
            Observer.Observe('setvalue', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'X|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host's OK action in place of Close; a ListPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_HostOK()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryOkListHost(Host) then
            Observer.Observe('ok', Walker.Take())
        else begin
            Observer.ObserveError('ok error');
            Observer.Observe('ok', Walker.Take());
        end;
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('ok', 'P2;');
        Observer.Verify();
    end;

    // The host's Next to row B, then Close; a ListPart on a host that asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryHostnextListAskHost(Host, Result) then
            Observer.Observe('hostnext', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('hostnext error');
            Observer.Observe('hostnext', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host's GoToRecord of row B, then Close; a ListPart on a host that asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_HostGoToRecord_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryGotorecordListAskHost(Host, Result) then
            Observer.Observe('gotorecord', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('gotorecord error');
            Observer.Observe('gotorecord', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('gotorecord', 'Yes|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The part's Last, then its Next (No), then Close; a ListPart on a host that asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_PartLastThenNext_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastListAskHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        if TryNextListAskHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|30|P2;' + Reads('P', 21, 30));
        Observer.Expect('next', 'No|30|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's First, then its Previous (No), then Close; a ListPart on a host that asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_PartFirstThenPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstListAskHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        if TryPreviousListAskHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('previous', 'No|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A SetValue of the host's Note, then Close; a ListPart on a host that asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_HostSetValue_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
        Result: Text;
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TrySetvalueListAskHost(Host, Result) then
            Observer.Observe('setvalue', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('setvalue error');
            Observer.Observe('setvalue', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'X|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host's OK action in place of Close; a ListPart on a host that asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_HostOK()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryOkListAskHost(Host) then
            Observer.Observe('ok', Walker.Take())
        else begin
            Observer.ObserveError('ok error');
            Observer.Observe('ok', Walker.Take());
        end;
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('ok', 'P2;');
        Observer.Verify();
    end;

    // The host's Next to row B, then Close; a CardPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryHostnextCardHost(Host, Result) then
            Observer.Observe('hostnext', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('hostnext error');
            Observer.Observe('hostnext', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('hostnext', 'Yes|2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host's GoToRecord of row B, then Close; a CardPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_HostGoToRecord_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryGotorecordCardHost(Host, Result) then
            Observer.Observe('gotorecord', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('gotorecord error');
            Observer.Observe('gotorecord', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('gotorecord', 'Yes|2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's Last, then its Next (No), then Close; a CardPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_PartLastThenNext_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastCardHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        if TryNextCardHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('last', 'No|2|');
        Observer.Expect('next', 'Yes|3|P3;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's First, then its Previous (No), then Close; a CardPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_PartFirstThenPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstCardHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        if TryPreviousCardHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('first', 'Yes|1|P1;');
        Observer.Expect('previous', 'No|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A SetValue of the host's Note, then Close; a CardPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_HostSetValue_ThenClose()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
        Result: Text;
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TrySetvalueCardHost(Host, Result) then
            Observer.Observe('setvalue', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('setvalue error');
            Observer.Observe('setvalue', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('setvalue', 'X|2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host's OK action in place of Close; a CardPart on a host that asks nothing.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_HostOK()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryOkCardHost(Host) then
            Observer.Observe('ok', Walker.Take())
        else begin
            Observer.ObserveError('ok error');
            Observer.Observe('ok', Walker.Take());
        end;
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('ok', '');
        Observer.Verify();
    end;

    // A CardPart over Seq ascending, row 5 of rows 1 to 7; nothing asks.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_SecondKeyAsc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
    begin
        Initialize(7, 5, 0, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq ascending, row 5 of rows 1 to 7; the host asks Update(false).
    [Test]
    procedure OpenEdit_CardPart_UpdateFalse_SecondKeyAsc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Ask Host";
    begin
        Initialize(7, 5, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);P5;P5;P5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq descending, row 5 of rows 1 to 7; nothing asks.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
    begin
        Initialize(7, 5, 0, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq descending, row 5 of rows 1 to 7; the host asks Update(false).
    [Test]
    procedure OpenEdit_CardPart_UpdateFalse_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Ask Host";
    begin
        Initialize(7, 5, 1, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);P5;P5;P5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7; nothing asks.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_MarkedOnly_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Host";
    begin
        Initialize(7, 5, 0, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7; the host asks Update(false).
    [Test]
    procedure OpenEdit_CardPart_UpdateFalse_MarkedOnly_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC Card Ask Host";
    begin
        Initialize(7, 5, 1, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);P5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart over Seq ascending, row 5 of rows 1 to 7; nothing asks.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_SecondKeyAsc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
    begin
        Initialize(7, 5, 0, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A ListPart over Seq ascending, row 5 of rows 1 to 7; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_SecondKeyAsc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
    begin
        Initialize(7, 5, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);P5;P5;P6;P7;' + Reads('P', 5, 1) + 'P5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A ListPart over Seq descending, row 5 of rows 1 to 7; the host asks Update(false).
    [Test]
    procedure OpenEdit_ListPart_UpdateFalse_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Ask Host";
    begin
        Initialize(7, 5, 1, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;U(G);P5;' + Reads('P', 5, 1) + 'P5;P6;P7;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A ListPart with MarkedOnly on rows 2, 4, 5 and 6, row 5; nothing asks.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_MarkedOnly_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
    begin
        Initialize(7, 5, 0, 3);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P6;P5;P4;P2;');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A ListPart over the primary key descending, row 5 of rows 1 to 7; nothing asks.
    [Test]
    procedure OpenEdit_ListPart_NoAsk_PrimaryKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPC Walker";
        Host: TestPage "LT OPC List Host";
    begin
        Initialize(7, 5, 0, 4);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryHostnextListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Result := Format(Host.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryGotorecordListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Result := Format(GoToBListHost(Host)) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryLastListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryPreviousListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TrySetvalueListHost(var Host: TestPage "LT OPC List Host"; var Result: Text)
    begin
        Host.Note.SetValue('X');
        Result := 'X|' + Host.Lines."No.".Value();
    end;

    // The host's OK action; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOkListHost(var Host: TestPage "LT OPC List Host")
    begin
        Host.OK().Invoke();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryHostnextListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryGotorecordListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Result := Format(GoToBListAskHost(Host)) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryLastListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryPreviousListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TrySetvalueListAskHost(var Host: TestPage "LT OPC List Ask Host"; var Result: Text)
    begin
        Host.Note.SetValue('X');
        Result := 'X|' + Host.Lines."No.".Value();
    end;

    // The host's OK action; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOkListAskHost(var Host: TestPage "LT OPC List Ask Host")
    begin
        Host.OK().Invoke();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryHostnextCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Result := Format(Host.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryGotorecordCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Result := Format(GoToBCardHost(Host)) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryLastCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryPreviousCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value();
    end;

    // A call after the open; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TrySetvalueCardHost(var Host: TestPage "LT OPC Card Host"; var Result: Text)
    begin
        Host.Note.SetValue('X');
        Result := 'X|' + Host.Lines."No.".Value();
    end;

    // The host's OK action; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOkCardHost(var Host: TestPage "LT OPC Card Host")
    begin
        Host.OK().Invoke();
    end;

    // The host's GoToRecord of row B.
    local procedure GoToBCardHost(var Host: TestPage "LT OPC Card Host"): Boolean
    var
        HostRow: Record "LT OPC Host Row";
    begin
        HostRow.Get('B');
        exit(Host.GoToRecord(HostRow));
    end;

    // The host's GoToRecord of row B.
    local procedure GoToBListAskHost(var Host: TestPage "LT OPC List Ask Host"): Boolean
    var
        HostRow: Record "LT OPC Host Row";
    begin
        HostRow.Get('B');
        exit(Host.GoToRecord(HostRow));
    end;

    // The host's GoToRecord of row B.
    local procedure GoToBListHost(var Host: TestPage "LT OPC List Host"): Boolean
    var
        HostRow: Record "LT OPC Host Row";
    begin
        HostRow.Get('B');
        exit(Host.GoToRecord(HostRow));
    end;
}
