// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76880 to 76882, codeunits 76880 (walker) and 76881 (tests), pages 76880 to
//   76899 and 76949
// local object: what a part reads, and what its host's close reads, after the test's calls on the host and on the part, when
//   the part's OnOpenPage left Rec on a row other than the first of its view.
// Probe (al-runner issue 10534, review of runner PR 10543, round 5, HIGH 1, 2, 3, 4, 6 and 7): PartOpenOnMovedRecCloses.al
//   measured the host's Next and GoToRecord on a ListPlus host the test's OpenEdit opened, a part over a temporary source
//   without a link, and the part's moves as its first call. This file measures, with a ListPart over rows 1 to 30 whose
//   OnOpenPage gets row 2 (or row 25), on host rows A, B and C, each with a host that asks nothing (NoAsk) and one whose
//   OnAfterGetRecord asks the part's Update(false) (UpdateFalse):
//   - the host's Last, Next then Previous, Next then First, and GoToKey to row C (HIGH 2);
//   - the host's Next on a Card, a Document and a Worksheet host opened by OpenEdit, and on the ListPlus host opened by
//     OpenView (HIGH 2);
//   - the host's Next on a host with two such parts (HIGH 2; the second logs Q<n> and R<n> where its OnOpenPage left Rec);
//   - a ListPart over stored lines linked to the host's Code, whose OnOpenPage gets line 12 of A (lines 11 to 15 of A, 21 to
//     25 of B): the host's Next and GoToRecord to B (HIGH 1);
//   - the part's First from row 25 of 30, and its Next then Last from row 2 (HIGH 3);
//   - a CardPart's Last over the stored linked lines, and a CardPart's Next, Previous then Last (HIGH 4);
//   - a value typed into a host field whose OnValidate moves the part's Rec to row 4 through a procedure of the part, calls
//     CurrPage.Update(false), or asks the part's Update(false) (HIGH 6);
//   - a value typed into an editable part, a custom host action, the part's GoToKey to row 4, the host's GoToKey to a row it
//     does not have, and the host's Cancel action (HIGH 7);
//   each followed by the host's Close (or its Cancel).
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, U(<who>) when the part's
//   procedure asks its Update, G<n> when a procedure of the part gets row n, A for the custom action. Each test opens the host
//   once and closes it (a warm open), then observes the part's row and the log of the second open, the result, the host's and
//   the part's row and the log of each call, and the log of Close.
// Result: asserted. BC 27.5, 28.5 and 29.0 gave the same values (observe round, run 48854318583).
//   - Every host move that lands (Next, Last, First and Previous after Next, GoToKey), on a ListPlus, Card, Document or
//     Worksheet host opened by OpenEdit or OpenView: the unlinked part keeps its row. With no ask it reads nothing; with the
//     host's Update(false) it reads again as at the open's second read, once per ask (GoToKey asks three times). A GoToKey
//     to a missing key answers No and reads nothing. The close reads the row the part stands on (P2;); on the Worksheet
//     with the ask, the move reads nothing and the close reads P2;U(G);. With two moved parts the close reads Q2;P2;.
//   - The part linked to the host: the host's Next and GoToRecord read it for row B (P21..P25;P21;), the close reads
//     nothing. With the ask, GoToRecord asks and reads A's lines again, then asks and reads B's.
//   - Other calls: the host's action reads the row, runs, then reads the part again from its row; Cancel raises
//     TestActionNotFound; an OnValidate that asks the part's Update(false) reads it again, one that gets row 4 of the part
//     reads nothing, one that calls CurrPage.Update(false) of the host reads the part again; the part's GoToKey lands on
//     row 4 and reads nothing; a SetValue in the part reads nothing. The close then reads the row the part's page stands on
//     (P4; after the part's GoToKey, P2; otherwise, also after the OnValidate got row 4 into the part's Rec).
//   - The part's moves: a CardPart's Last answers No and stays, also after Next then Previous and when linked over a stored
//     table; a ListPart's Last after Next reads row 3 first, then rows 21 to 30; its First from row 25 reads row 25 first,
//     then rows 5 down to 1.
// Round 11 (review of runner PR 10543): the host that asks nothing, with a value typed into the field whose OnValidate calls
//   CurrPage.Update(false), asks the part's Update(false) or gets row 4 of the part (cells OpenEdit_N<rows>R<row>_HostValidate*)
//   with the part on rows 1, 2, 3, the middle and the last of 10, 30 and 60 rows, without (30, 2), measured above. Fixed: one
//   ListPart over a temporary source without a link, a ListPlus host, OpenEdit, primary key ascending. These
//   writes are not in a TryFunction: they change a stored row, and these containers refuse a write inside one.
// Result of round 11 (the same on 27.5, 28.5 and 29.0): with the part on row R, CurrPage.Update(false) reads P<R> and the
//   window from R and the close reads P<R>; asking the part reads U(V), P<R> and the window, and the close P<R>. On row 1 P1 is
//   not read first and the close reads nothing. The OnValidate that gets row 4 reads nothing and the close reads P<R>, on row 1
//   too (P1).
//   "The window from R" is P<R> to P<R + 19> (or the last row), then P<R> back to P<R - 20> (or row 1); on the last row of the
//   table it is P<R> back to P<R - 20> alone.
// Open log (round 11 cells): the part's OnOpenPage is sometimes logged twice at the second open, so these cells strip one
//   repeated leading O<n>; (OpenLog).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.) and a note.
table 76880 "LT OPR Seq Row"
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

// The host's rows; Note has no OnValidate, the page's controls of Move, Upd and AskPart have one.
table 76881 "LT OPR Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Note; Text[30]) { }
        field(3; Move; Text[30]) { }
        field(4; Upd; Text[30]) { }
        field(5; AskPart; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// Stored lines of a host row.
table 76882 "LT OPR Line"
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

// The log (Add, Take) and the setup a test sets for its parts: Rows (N), Target (K) and AskKind (1 asks Update(false)).
codeunit 76880 "LT OPR Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        Kind: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewKind: Integer)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        Kind := NewKind;
    end;

    // Fills rows 1 to Rows and gets row Target; logs Prefix and the row.
    procedure Fill(var Row: Record "LT OPR Seq Row"; Prefix: Text)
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

    // Whether the walker's AskKind asks an Update.
    procedure Asks(): Boolean
    begin
        exit(Kind <> 0);
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target.
page 76880 "LT OPR List Part"
{
    PageType = ListPart;
    SourceTable = "LT OPR Seq Row";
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
        Walker: Codeunit "LT OPR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Asks() then
            CurrPage.Update(false);
    end;

    procedure GoToRow(No: Integer)
    begin
        if Rec.Get(No) then
            Walker.Add('G' + Format(Rec."No."));
    end;
}

// Part 76880 as a CardPart.
page 76881 "LT OPR Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPR Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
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
        Walker: Codeunit "LT OPR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Asks() then
            CurrPage.Update(false);
    end;

    procedure GoToRow(No: Integer)
    begin
        if Rec.Get(No) then
            Walker.Add('G' + Format(Rec."No."));
    end;
}

// Part 76880 with an editable Note.
page 76882 "LT OPR Edit Part"
{
    PageType = ListPart;
    SourceTable = "LT OPR Seq Row";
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
        Walker: Codeunit "LT OPR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Asks() then
            CurrPage.Update(false);
    end;

    procedure GoToRow(No: Integer)
    begin
        if Rec.Get(No) then
            Walker.Add('G' + Format(Rec."No."));
    end;
}

// A second ListPart as part 76880 that logs R<n> and Q<n>.
page 76883 "LT OPR Second Part"
{
    PageType = ListPart;
    SourceTable = "LT OPR Seq Row";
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
        Walker.Fill(Rec, 'R');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('Q' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Asks() then
            CurrPage.Update(false);
    end;

    procedure GoToRow(No: Integer)
    begin
        if Rec.Get(No) then
            Walker.Add('G' + Format(Rec."No."));
    end;
}

// A ListPart over the stored lines whose OnOpenPage gets line 12 of A.
page 76884 "LT OPR Linked Part"
{
    PageType = ListPart;
    SourceTable = "LT OPR Line";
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
        Walker: Codeunit "LT OPR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Asks() then
            CurrPage.Update(false);
    end;

    procedure GoToRow(No: Integer)
    begin
        if Rec.Get(Rec.Code, No) then
            Walker.Add('G' + Format(Rec."No."));
    end;
}

// Part 76884 as a CardPart.
page 76885 "LT OPR Linked Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPR Line";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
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
        Walker: Codeunit "LT OPR Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        if Walker.Asks() then
            CurrPage.Update(false);
    end;

    procedure GoToRow(No: Integer)
    begin
        if Rec.Get(Rec.Code, No) then
            Walker.Add('G' + Format(Rec."No."));
    end;
}

// A ListPlus host of part 76880 that asks nothing; the OnValidate of Move, Upd and AskPart, and the action Ping.
page 76886 "LT OPR List Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Move; Rec.Move)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.GoToRow(4);
                end;
            }
            field(Upd; Rec.Upd)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Update(false);
                end;
            }
            field(AskPart; Rec.AskPart)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.Ask('V');
                end;
            }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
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
                    Walker: Codeunit "LT OPR Walker";
                begin
                    Walker.Add('A');
                end;
            }
        }
    }
}

// A ListPlus host of part 76880 whose OnAfterGetRecord asks the part's Update(false).
page 76887 "LT OPR List Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPlus host of part 76881 that asks nothing.
page 76888 "LT OPR Card Part Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR Card Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76882 that asks nothing.
page 76889 "LT OPR Edit Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR Edit Part") { ApplicationArea = All; }
        }
    }
}

// A Card host of part 76880 that asks nothing.
page 76890 "LT OPR Card Host"
{
    PageType = Card;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }
}

// Host 76890 that asks the part's Update(false).
page 76891 "LT OPR Card Ask Host"
{
    PageType = Card;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A Document host of part 76880 that asks nothing.
page 76892 "LT OPR Doc Host"
{
    PageType = Document;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }
}

// Host 76892 that asks the part's Update(false).
page 76893 "LT OPR Doc Ask Host"
{
    PageType = Document;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A Worksheet host of part 76880 that asks nothing.
page 76894 "LT OPR Sheet Host"
{
    PageType = Worksheet;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }
}

// Host 76894 that asks the part's Update(false).
page 76895 "LT OPR Sheet Ask Host"
{
    PageType = Worksheet;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPlus host of parts 76880 and 76883 that asks nothing.
page 76896 "LT OPR Two Part Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
            part(Lines2; "LT OPR Second Part") { ApplicationArea = All; }
        }
    }
}

// Host 76896 that asks both parts' Update(false).
page 76897 "LT OPR Two Part Ask Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR List Part") { ApplicationArea = All; }
            part(Lines2; "LT OPR Second Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
        CurrPage.Lines2.Page.Ask('G');
    end;
}

// A Document host of part 76884 linked by Code that asks nothing.
page 76898 "LT OPR Linked Host"
{
    PageType = Document;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR Linked Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }
}

// Host 76898 that asks the part's Update(false).
page 76899 "LT OPR Linked Ask Host"
{
    PageType = Document;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR Linked Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A Document host of part 76885 linked by Code that asks nothing.
page 76949 "LT OPR Linked Card Host"
{
    PageType = Document;
    SourceTable = "LT OPR Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPR Linked Card Part") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }
}

codeunit 76881 "LT OPR Call Tests"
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

    // Host rows A, B and C; lines 11 to 15 of A and 21 to 25 of B; the parts' setup; an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer; AskKind: Integer)
    var
        HostRow: Record "LT OPR Host Row";
        Line: Record "LT OPR Line";
        Walker: Codeunit "LT OPR Walker";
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
        Walker.Setup(Rows, Target, AskKind);
        Walker.Take();
    end;

    // No host row or line stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT OPR Host Row";
        Line: Record "LT OPR Line";
    begin
        HostRow.DeleteAll();
        Line.DeleteAll();
    end;

    // The host that asks nothing: its Last (A to C), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostLast_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('last', Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|C|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks nothing: its Next (A to B), its Previous (B to A), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostNextThenPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('previous', Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('previous', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks nothing: its Next (A to B), its First (B to A), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostNextThenFirst_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('first', Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('first', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks nothing: its GoToKey('C'), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostGoToKeyC_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('gotokey', Format(Host.GoToKey('C')) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('gotokey', 'Yes|C|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks the part's Update(false): its Last (A to C), then Close.
    [Test]
    procedure OpenEdit_UpdateFalse_HostLast_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('last', Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('last', 'Yes|C|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks the part's Update(false): its Next (A to B), its Previous (B to A), then Close.
    [Test]
    procedure OpenEdit_UpdateFalse_HostNextThenPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('previous', Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('previous', 'Yes|A|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks the part's Update(false): its Next (A to B), its First (B to A), then Close.
    [Test]
    procedure OpenEdit_UpdateFalse_HostNextThenFirst_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('first', Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('first', 'Yes|A|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host that asks the part's Update(false): its GoToKey('C'), then Close.
    [Test]
    procedure OpenEdit_UpdateFalse_HostGoToKeyC_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('gotokey', Format(Host.GoToKey('C')) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('gotokey', 'Yes|C|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Card Host: its Next (A to B), then Close.
    [Test]
    procedure OpenEdit_CardHost_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Card Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Card Ask Host: its Next (A to B), then Close.
    [Test]
    procedure OpenEdit_CardHost_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Card Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Doc Host: its Next (A to B), then Close.
    [Test]
    procedure OpenEdit_DocHost_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Doc Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Doc Ask Host: its Next (A to B), then Close.
    [Test]
    procedure OpenEdit_DocHost_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Doc Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Sheet Host: its Next (A to B), then Close.
    [Test]
    procedure OpenEdit_SheetHost_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Sheet Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Sheet Ask Host: its Next (A to B), then Close.
    [Test]
    procedure OpenEdit_SheetHost_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Sheet Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);U(G);U(G);U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('close', 'P2;U(G);');
        Observer.Verify();
    end;

    // LT OPR List Host opened by OpenView: its Next, then Close.
    [Test]
    procedure OpenView_ListPlus_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR List Ask Host opened by OpenView: its Next, then Close.
    [Test]
    procedure OpenView_ListPlus_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenView();
        Host.Close();
        Walker.Take();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|B|2|U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // LT OPR Two Part Host, two parts each on row 2: the host's Next, then Close.
    [Test]
    procedure OpenEdit_TwoParts_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Two Part Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('second', Host.Lines2."No.".Value());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('second after next', Host.Lines2."No.".Value());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('second', '2');
        Observer.Expect('next', 'Yes|B|2|');
        Observer.Expect('second after next', '2');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // LT OPR Two Part Ask Host, two parts each on row 2: the host's Next, then Close.
    [Test]
    procedure OpenEdit_TwoParts_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Two Part Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('second', Host.Lines2."No.".Value());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('second after next', Host.Lines2."No.".Value());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;R2;U(G);U(G);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('second', '2');
        Observer.Expect('next', 'Yes|B|2|U(G);U(G);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('second after next', '2');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // LT OPR Linked Host, the part on line 12 of A: the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Linked_NoAsk_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Linked Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('next', 'Yes|B|21|P21;' + Reads('P', 22, 25) + 'P21;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // LT OPR Linked Host, the part on line 12 of A: the host's GoToRecord to B, then Close.
    [Test]
    procedure OpenEdit_Linked_NoAsk_HostGoToRecordB_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Linked Host";
        HostRow: Record "LT OPR Host Row";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        HostRow.Get('B');
        Observer.Observe('gotorecord', Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('gotorecord', 'Yes|B|21|P21;' + Reads('P', 22, 25) + 'P21;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // LT OPR Linked Ask Host, the part on line 12 of A: the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Linked_UpdateFalse_HostNext_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Linked Ask Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);' + Reads('P', 12, 15) + 'P12;P11;P12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('next', 'Yes|B|21|U(G);' + Reads('P', 21, 25) + 'P21;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // LT OPR Linked Ask Host, the part on line 12 of A: the host's GoToRecord to B, then Close.
    [Test]
    procedure OpenEdit_Linked_UpdateFalse_HostGoToRecordB_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Linked Ask Host";
        HostRow: Record "LT OPR Host Row";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        HostRow.Get('B');
        Observer.Observe('gotorecord', Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;U(G);' + Reads('P', 12, 15) + 'P12;P11;P12;' + Reads('P', 12, 15) + 'P12;P11;');
        Observer.Expect('gotorecord', 'Yes|B|21|U(G);P12;' + Reads('P', 12, 15) + 'P12;P11;U(G);' + Reads('P', 21, 25) + 'P21;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // LT OPR List Host, the part on row 25 of 30: its First, then Close.
    [Test]
    procedure OpenEdit_NoAsk_Row25_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 25, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('first', Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;' + Reads('P', 25, 30) + Reads('P', 25, 5));
        Observer.Expect('first', 'Yes|1|P25;' + Reads('P', 5, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // LT OPR List Ask Host, the part on row 25 of 30: its First, then Close.
    [Test]
    procedure OpenEdit_UpdateFalse_Row25_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Ask Host";
    begin
        Initialize(30, 25, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('first', Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;U(G);' + Reads('P', 25, 30) + Reads('P', 25, 5) + 'P25;' + Reads('P', 25, 30) + Reads('P', 25, 5));
        Observer.Expect('first', 'Yes|1|P25;' + Reads('P', 5, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host that asks nothing: the part's Next, its Last, then Close.
    [Test]
    procedure OpenEdit_NoAsk_PartNextThenLast_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('last', Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('next', 'Yes|3|');
        Observer.Expect('last', 'Yes|30|P3;' + Reads('P', 21, 30));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over the stored lines linked to A, on line 12: its Last, then Close.
    [Test]
    procedure OpenEdit_LinkedCardPart_NoAsk_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Linked Card Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('last', Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12|O12;P12;');
        Observer.Expect('last', 'No|12|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart on row 2 of 30: its Next, Previous and Last, then Close.
    [Test]
    procedure OpenEdit_CardPart_NoAsk_PartNextPreviousLast_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Card Part Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('next', Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('previous', Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('last', Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;P2;');
        Observer.Expect('next', 'Yes|3|P3;');
        Observer.Expect('previous', 'Yes|2|P2;');
        Observer.Expect('last', 'No|2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A value typed into the host field whose OnValidate moves the part's Rec to row 4, then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostValidateMovesPart_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', '2|G4;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A value typed into the host field whose OnValidate calls CurrPage.Update(false), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostValidateUpdatesHost_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', '2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A value typed into the host field whose OnValidate asks the part's Update(false), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostValidateAsksPart_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', '2|U(V);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A value typed into the editable part's Note, then Close.
    [Test]
    procedure OpenEdit_NoAsk_PartSetValue_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR Edit Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Lines.Note.SetValue('X');
        Observer.Observe('setvalue', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', '2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host's custom action, then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostAction_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Ping.Invoke();
        Observer.Observe('action', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('action', '2|P2;A;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The part's GoToKey(4), then Close.
    [Test]
    procedure OpenEdit_NoAsk_PartGoToKey4_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('gotokey', Format(Host.Lines.GoToKey(4)) + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('gotokey', 'Yes|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // The host's Cancel action (an error is observed), then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostCancel_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        asserterror Host.Cancel().Invoke();
        Observer.ObserveError('cancel error');
        Observer.Observe('cancel', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('cancel error|text', 'The built-in action = Cancel is not found on the page.');
        Observer.Expect('cancel error|code', 'TestActionNotFound');
        Observer.Expect('cancel', '2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // The host's GoToKey('Z'), a row it does not have, then Close.
    [Test]
    procedure OpenEdit_NoAsk_HostGoToKeyMissing_ThenClose()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Observer.Observe('gotokey', Format(Host.GoToKey('Z')) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('gotokey', 'No|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs P1;..P10;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N10R1_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs U(V);P1;..P10;P1; -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_N10R1_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|U(V);' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 10, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P10;P1; -- setvalue gives A|1 and reads or logs G4; -- Close reads P1;
    [Test]
    procedure OpenEdit_N10R1_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('setvalue', 'A|1|G4;');
        Observer.Expect('close', 'P1;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs P10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs U(V);P10;P10;..P1; -- Close reads
    //   P10;
    [Test]
    procedure OpenEdit_N10R10_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|U(V);P10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 10, Rec on row 10.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- setvalue gives A|10 and reads or logs G4; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 10, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('setvalue', 'A|10|G4;');
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N30R1_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs U(V);P1;..P20;P1; -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_N30R1_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|U(V);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 30, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs G4; -- Close reads P1;
    [Test]
    procedure OpenEdit_N30R1_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|G4;');
        Observer.Expect('close', 'P1;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs U(V);P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|U(V);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 30, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs G4; -- Close reads P3;
    [Test]
    procedure OpenEdit_N30R3_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|G4;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs P15;P15;..P30;P15;..P1;
    //   -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 15, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs
    //   U(V);P15;P15;..P30;P15;..P1; -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 15, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|U(V);P15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 30, Rec on row 15.
    // CLAIM: BC opens on row 15 with O15;P15;..P30;P15;..P1; -- setvalue gives A|15 and reads or logs G4; -- Close reads P15;
    [Test]
    procedure OpenEdit_N30R15_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 15, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '15|O15;' + Reads('P', 15, 30) + Reads('P', 15, 1));
        Observer.Expect('setvalue', 'A|15|G4;');
        Observer.Expect('close', 'P15;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs U(V);P30;P30;..P10; -- Close reads
    //   P30;
    [Test]
    procedure OpenEdit_N30R30_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|U(V);P30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 30, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- setvalue gives A|30 and reads or logs G4; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(30, 30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|G4;');
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs U(V);P2;P2;..P21;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|U(V);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 60, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- setvalue gives A|2 and reads or logs G4; -- Close reads P2;
    [Test]
    procedure OpenEdit_N60R2_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|G4;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs P30;P30;..P49;P30;..P10;
    //   -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs
    //   U(V);P30;P30;..P49;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|U(V);P30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 60, Rec on row 30.
    // CLAIM: BC opens on row 30 with O30;P30;..P49;P30;..P10; -- setvalue gives A|30 and reads or logs G4; -- Close reads P30;
    [Test]
    procedure OpenEdit_N60R30_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 30, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 49) + Reads('P', 30, 10));
        Observer.Expect('setvalue', 'A|30|G4;');
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs P60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs U(V);P60;P60;..P40; -- Close reads
    //   P60;
    [Test]
    procedure OpenEdit_N60R60_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|U(V);P60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 60, Rec on row 60.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- setvalue gives A|60 and reads or logs G4; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 60, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('setvalue', 'A|60|G4;');
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- setvalue gives A|2 and reads or logs P2;P2;..P10;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N10R2_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- setvalue gives A|2 and reads or logs U(V);P2;P2;..P10;P2;P1; -- Close
    //   reads P2;
    [Test]
    procedure OpenEdit_N10R2_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|U(V);P2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 10, Rec on row 2.
    // CLAIM: BC opens on row 2 with O2;P2;..P10;P2;P1; -- setvalue gives A|2 and reads or logs G4; -- Close reads P2;
    [Test]
    procedure OpenEdit_N10R2_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 2, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('setvalue', 'A|2|G4;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P10;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs U(V);P3;P3;..P10;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|U(V);P3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 10, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P10;P3;P2;P1; -- setvalue gives A|3 and reads or logs G4; -- Close reads P3;
    [Test]
    procedure OpenEdit_N10R3_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 10) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|G4;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs P5;P5;..P10;P5;..P1; -- Close
    //   reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 5, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs U(V);P5;P5;..P10;P5;..P1; --
    //   Close reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 5, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|U(V);P5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 10, Rec on row 5.
    // CLAIM: BC opens on row 5 with O5;P5;..P10;P5;..P1; -- setvalue gives A|5 and reads or logs G4; -- Close reads P5;
    [Test]
    procedure OpenEdit_N10R5_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(10, 5, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 10) + Reads('P', 5, 1));
        Observer.Expect('setvalue', 'A|5|G4;');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_N60R1_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs U(V);P1;..P20;P1; -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_N60R1_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|U(V);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 60, Rec on row 1.
    // CLAIM: BC opens on row 1 with O1;P1;..P20;P1; -- setvalue gives A|1 and reads or logs G4; -- Close reads P1;
    [Test]
    procedure OpenEdit_N60R1_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('setvalue', 'A|1|G4;');
        Observer.Expect('close', 'P1;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate calls CurrPage.Update(false), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostValidateUpdatesHost()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Upd.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate asks the part's Update(false), rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs U(V);P3;P3;..P22;P3;P2;P1; --
    //   Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostValidateAsksPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.AskPart.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|U(V);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: a value typed into the host field whose OnValidate gets row 4 of the part's Rec, rows 1 to 60, Rec on row 3.
    // CLAIM: BC opens on row 3 with O3;P3;..P22;P3;P2;P1; -- setvalue gives A|3 and reads or logs G4; -- Close reads P3;
    [Test]
    procedure OpenEdit_N60R3_HostValidateMovesPart()
    var
        Walker: Codeunit "LT OPR Walker";
        Host: TestPage "LT OPR List Host";
    begin
        Initialize(60, 3, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Move.SetValue('X');
        Observer.Observe('setvalue', Host.Code.Value() + '|' + Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '3|O3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('setvalue', 'A|3|G4;');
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
}
