// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 56890 to 56892, codeunits 97616 (walker) and 97617 (tests), pages 56890 to 56921
// local object: what moved-Rec parts read, and what their host's close reads, after the host's Next, with one to four parts, on
//   four host types, with a host that asks nothing and one that asks each part's Update, with ListParts, CardParts and stored
//   linked ListParts.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8, HIGH 5): PartOpenOnMovedRecCalls.al measured the host's Next
//   with one ListPart and with two ListParts (a ListPlus host, OpenEdit). This file measures, on host rows A, B and C (the test's
//   host Next goes from A to B), with every part's OnOpenPage getting row 2 of rows 1 to 30 (a stored linked part gets line 12 of
//   A; lines 11 to 15 of A and 21 to 25 of B):
//   - D1 a ListPlus host with 1, 2, 3 and 4 ListParts over temporary sources, asking nothing and asking each part's Update(false)
//     from its OnAfterGetRecord;
//   - D2 a Card, a Document and a Worksheet host with 2 ListParts, asking nothing and asking both parts' Update(false);
//   - D3 a ListPlus host with two parts that ask, one fact at a time from two ListParts asking Update(false): one ListPart and one
//     CardPart, two CardParts, one stored linked part and one temporary part, two stored linked parts, both asking Update(true),
//     the first asking Update(false) and the second Update(true);
//   - D4 the part kinds and links of D3 asking nothing.
//   Log: the first part logs O<n> where its OnOpenPage left Rec and P<n> for each OnAfterGetRecord; the second R<n> and Q<n>; the
//   third T<n> and S<n>; the fourth W<n> and V<n>; U(G<j>) when a procedure of part j asks its Update. Each test opens the host
//   once and closes it (a warm open), then observes the parts' rows (joined by /) and the log of the second open, the host's Next
//   (result, host Code, the parts' rows) with its log, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): on the host's Next, parts of a host that asks nothing read nothing; when the host
//   asks, each part reads its row and its window again, in part order. The close reads the row of each ListPart over a
//   temporary source, the last part first (Q2;P2; ... V2;S2;Q2;P2;), on ListPlus, Card, Document and Worksheet hosts; a
//   CardPart and a stored linked part read nothing there. A stored linked part follows the host's row (lines 21 to 25 of B,
//   then 21). A Worksheet host that asks asks four times at the open, not at its Next, and twice at the close.
// Not measured by the cells of this file: other row counts or targets, a stored part linked on another field, a part with an
//   OnAfterGetCurrRecord, a host GoToKey, OpenView, parts of other kinds mixed with a Document or Worksheet host.
// Round 11 (review of runner PR 10543): D1's ListPlus hosts with 1, 2 and 3 ListParts, asking nothing and asking, with the
//   moves of part 1 (PartNext, PartPrevious) and of the host (HostNext, HostPrevious, HostFirst, HostLast, HostGoToRecord to
//   row B). Sequences: PartNext; PartPrevious; HostPrevious; HostFirst (those two from the first host row); PartNext twice;
//   PartNext/HostNext in both orders; HostNext twice; HostNext/HostPrevious; PartNext/HostPrevious; HostPrevious/PartNext
//   and HostPrevious/HostNext (that HostPrevious does not move); PartPrevious/HostNext in both orders; PartNext/PartPrevious
//   in both orders; HostNext/HostPrevious/HostNext; HostNext twice then HostPrevious twice; HostNext followed by
//   PartNext/HostPrevious in both orders; PartNext/HostGoToRecord/HostNext. With 2 and 3 ListParts also: HostLast;
//   HostGoToRecord; HostNext/HostFirst; part 2's Next alone, before the host's Next, and before and after part 1's Next.
//   Not repeated here: the host's Next alone (above); PartNext/HostNext and HostNext twice with 1 ListPart
//   (PartOpenMovedRecSequences.al C1 to C4); the host's Last, Next then First and GoToRecord with 1 ListPart
//   (PartOpenOnMovedRecCalls.al, PartOpenOnMovedRecCloses.al). Fixed: rows 1 to 30, Rec on row 2, OpenEdit, ListParts over
//   temporary sources. Not measured: part 3's own Next, part 2's or 3's Previous, a part's First or Last in a sequence, a
//   value typed between moves, a landed host Previous as the first call, a host GoToRecord to another row than B.
// Result of round 11 (the same on 27.5, 28.5 and 29.0): in every one of these sequences each step gives the same, whatever
//   came before it. A part's Next or Previous moves that part by one row and reads nothing. A host move that lands (Next,
//   Previous, Last, GoToRecord, and First also on the first row) reads nothing on a host that asks nothing; on an asking host
//   it asks every part, then each part in part order reads its row R (not on row 1) and its rows R to R + 19 and R back to
//   R - 20, within 1 to 30; GoToRecord does the whole round twice. HostPrevious on the first host row answers No and reads
//   nothing. The close reads each part's row, the last part first, and nothing for a part on row 1.
// Open log (round 11 cells): the part's OnOpenPage is sometimes logged twice at the second open, so these cells strip one
//   repeated leading O<n>; (OpenLog).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 56890 "LT PD Seq Row"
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
table 56891 "LT PD Host Row"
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
table 56892 "LT PD Line"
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
codeunit 97616 "LT PD Walker"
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
    procedure Fill(var Row: Record "LT PD Seq Row"; Prefix: Text)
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

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target; logs O and P.
page 56890 "LT PD List Part 1"
{
    PageType = ListPart;
    SourceTable = "LT PD Seq Row";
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
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target; logs R and Q.
page 56891 "LT PD List Part 2"
{
    PageType = ListPart;
    SourceTable = "LT PD Seq Row";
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
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target; logs T and S.
page 56892 "LT PD List Part 3"
{
    PageType = ListPart;
    SourceTable = "LT PD Seq Row";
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
        Walker.Fill(Rec, 'T');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('S' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target; logs W and V.
page 56893 "LT PD List Part 4"
{
    PageType = ListPart;
    SourceTable = "LT PD Seq Row";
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
        Walker.Fill(Rec, 'W');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('V' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A CardPart whose OnOpenPage fills rows 1 to Rows and gets row Target; logs O and P.
page 56894 "LT PD Card Part 1"
{
    PageType = CardPart;
    SourceTable = "LT PD Seq Row";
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
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A CardPart whose OnOpenPage fills rows 1 to Rows and gets row Target; logs R and Q.
page 56895 "LT PD Card Part 2"
{
    PageType = CardPart;
    SourceTable = "LT PD Seq Row";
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
        Walker.Fill(Rec, 'R');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('Q' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart over the stored lines whose OnOpenPage gets line 12 of A; logs O and P.
page 56896 "LT PD Linked Part 1"
{
    PageType = ListPart;
    SourceTable = "LT PD Line";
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
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// A ListPart over the stored lines whose OnOpenPage gets line 12 of A; logs R and Q.
page 56897 "LT PD Linked Part 2"
{
    PageType = ListPart;
    SourceTable = "LT PD Line";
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
        Walker.Add('R' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('Q' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PD Walker";

    procedure Ask(Who: Text; Save: Boolean)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(Save);
    end;
}

// Cell D1: a ListPlus host with 1 moved-Rec ListPart, asking nothing.
page 56898 "LT PD Host 01"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
        }
    }
}

// Cell D1: a ListPlus host with 1 moved-Rec ListPart, its OnAfterGetRecord asks every part's Update(false).
page 56899 "LT PD Host 02"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
    end;
}

// Cell D1: a ListPlus host with 2 moved-Rec ListParts, asking nothing.
page 56900 "LT PD Host 03"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D1: a ListPlus host with 2 moved-Rec ListParts, its OnAfterGetRecord asks every part's Update(false).
page 56901 "LT PD Host 04"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D1: a ListPlus host with 3 moved-Rec ListParts, asking nothing.
page 56902 "LT PD Host 05"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
            part(Lines3; "LT PD List Part 3") { ApplicationArea = All; }
        }
    }
}

// Cell D1: a ListPlus host with 3 moved-Rec ListParts, its OnAfterGetRecord asks every part's Update(false).
page 56903 "LT PD Host 06"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
            part(Lines3; "LT PD List Part 3") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
        CurrPage.Lines3.Page.Ask('G3', false);
    end;
}

// Cell D1: a ListPlus host with 4 moved-Rec ListParts, asking nothing.
page 56904 "LT PD Host 07"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
            part(Lines3; "LT PD List Part 3") { ApplicationArea = All; }
            part(Lines4; "LT PD List Part 4") { ApplicationArea = All; }
        }
    }
}

// Cell D1: a ListPlus host with 4 moved-Rec ListParts, its OnAfterGetRecord asks every part's Update(false).
page 56905 "LT PD Host 08"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
            part(Lines3; "LT PD List Part 3") { ApplicationArea = All; }
            part(Lines4; "LT PD List Part 4") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
        CurrPage.Lines3.Page.Ask('G3', false);
        CurrPage.Lines4.Page.Ask('G4', false);
    end;
}

// Cell D2: a Card host with 2 moved-Rec ListParts, asking nothing.
page 56906 "LT PD Host 09"
{
    PageType = Card;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D2: a Card host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(false).
page 56907 "LT PD Host 10"
{
    PageType = Card;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D2: a Document host with 2 moved-Rec ListParts, asking nothing.
page 56908 "LT PD Host 11"
{
    PageType = Document;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D2: a Document host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(false).
page 56909 "LT PD Host 12"
{
    PageType = Document;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D2: a Worksheet host with 2 moved-Rec ListParts, asking nothing.
page 56910 "LT PD Host 13"
{
    PageType = Worksheet;
    SourceTable = "LT PD Host Row";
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
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D2: a Worksheet host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(false).
page 56911 "LT PD Host 14"
{
    PageType = Worksheet;
    SourceTable = "LT PD Host Row";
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
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D3: a ListPlus host with one ListPart and one CardPart, its OnAfterGetRecord asks both parts' Update(false).
page 56912 "LT PD Host 15"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD Card Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D3: a ListPlus host with two CardParts, its OnAfterGetRecord asks both parts' Update(false).
page 56913 "LT PD Host 16"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD Card Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD Card Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D3: a ListPlus host with one stored linked ListPart (lines linked to the host Code, OnOpenPage gets line 12 of A) and one temporary ListPart, its OnAfterGetRecord asks both parts' Update(false).
page 56914 "LT PD Host 17"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD Linked Part 1") { ApplicationArea = All; SubPageLink = Code = field(Code); }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D3: a ListPlus host with two stored linked ListParts, its OnAfterGetRecord asks both parts' Update(false).
page 56915 "LT PD Host 18"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD Linked Part 1") { ApplicationArea = All; SubPageLink = Code = field(Code); }
            part(Lines2; "LT PD Linked Part 2") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', false);
    end;
}

// Cell D3: a ListPlus host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(true).
page 56916 "LT PD Host 19"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', true);
        CurrPage.Lines2.Page.Ask('G2', true);
    end;
}

// Cell D3: a ListPlus host with 2 moved-Rec ListParts, its OnAfterGetRecord asks the first part's Update(false) and the second part's Update(true).
page 56917 "LT PD Host 20"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G1', false);
        CurrPage.Lines2.Page.Ask('G2', true);
    end;
}

// Cell D4: a ListPlus host with one ListPart and one CardPart, asking nothing.
page 56918 "LT PD Host 21"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD List Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD Card Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D4: a ListPlus host with two CardParts, asking nothing.
page 56919 "LT PD Host 22"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD Card Part 1") { ApplicationArea = All; }
            part(Lines2; "LT PD Card Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D4: a ListPlus host with one stored linked ListPart (lines linked to the host Code, OnOpenPage gets line 12 of A) and one temporary ListPart, asking nothing.
page 56920 "LT PD Host 23"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD Linked Part 1") { ApplicationArea = All; SubPageLink = Code = field(Code); }
            part(Lines2; "LT PD List Part 2") { ApplicationArea = All; }
        }
    }
}

// Cell D4: a ListPlus host with two stored linked ListParts, asking nothing.
page 56921 "LT PD Host 24"
{
    PageType = ListPlus;
    SourceTable = "LT PD Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PD Linked Part 1") { ApplicationArea = All; SubPageLink = Code = field(Code); }
            part(Lines2; "LT PD Linked Part 2") { ApplicationArea = All; SubPageLink = Code = field(Code); }
        }
    }
}

codeunit 97617 "LT PD Part Count Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PD Walker";

    // Host rows A, B and C; lines 11 to 15 of A and 21 to 25 of B; rows 1 to 30, the parts' OnOpenPage gets row 2; an empty log.
    local procedure Initialize()
    var
        HostRow: Record "LT PD Host Row";
        Line: Record "LT PD Line";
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
        HostRow: Record "LT PD Host Row";
        Line: Record "LT PD Line";
    begin
        HostRow.DeleteAll();
        Line.DeleteAll();
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp1(var Host: TestPage "LT PD Host 01"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp1(var Host: TestPage "LT PD Host 01"; Name: Text; Op: Integer)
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
    local procedure TryOp2(var Host: TestPage "LT PD Host 02"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveOp2(var Host: TestPage "LT PD Host 02"; Name: Text; Op: Integer)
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
    local procedure TryOp3(var Host: TestPage "LT PD Host 03"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp3(var Host: TestPage "LT PD Host 03"; Name: Text; Op: Integer)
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
    local procedure TryOp4(var Host: TestPage "LT PD Host 04"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp4(var Host: TestPage "LT PD Host 04"; Name: Text; Op: Integer)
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
    local procedure TryOp5(var Host: TestPage "LT PD Host 05"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
        end;
    end;

    local procedure ObserveOp5(var Host: TestPage "LT PD Host 05"; Name: Text; Op: Integer)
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
    local procedure TryOp6(var Host: TestPage "LT PD Host 06"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
        end;
    end;

    local procedure ObserveOp6(var Host: TestPage "LT PD Host 06"; Name: Text; Op: Integer)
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
    local procedure TryOp7(var Host: TestPage "LT PD Host 07"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '/' + Host.Lines4."No.".Value();
        end;
    end;

    local procedure ObserveOp7(var Host: TestPage "LT PD Host 07"; Name: Text; Op: Integer)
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

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp8(var Host: TestPage "LT PD Host 08"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '/' + Host.Lines4."No.".Value();
        end;
    end;

    local procedure ObserveOp8(var Host: TestPage "LT PD Host 08"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp8(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp9(var Host: TestPage "LT PD Host 09"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp9(var Host: TestPage "LT PD Host 09"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp9(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp10(var Host: TestPage "LT PD Host 10"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp10(var Host: TestPage "LT PD Host 10"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp10(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp11(var Host: TestPage "LT PD Host 11"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp11(var Host: TestPage "LT PD Host 11"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp11(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp12(var Host: TestPage "LT PD Host 12"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp12(var Host: TestPage "LT PD Host 12"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp12(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp13(var Host: TestPage "LT PD Host 13"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp13(var Host: TestPage "LT PD Host 13"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp13(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp14(var Host: TestPage "LT PD Host 14"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp14(var Host: TestPage "LT PD Host 14"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp14(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp15(var Host: TestPage "LT PD Host 15"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp15(var Host: TestPage "LT PD Host 15"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp15(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp16(var Host: TestPage "LT PD Host 16"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp16(var Host: TestPage "LT PD Host 16"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp16(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp17(var Host: TestPage "LT PD Host 17"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp17(var Host: TestPage "LT PD Host 17"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp17(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp18(var Host: TestPage "LT PD Host 18"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp18(var Host: TestPage "LT PD Host 18"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp18(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp19(var Host: TestPage "LT PD Host 19"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp19(var Host: TestPage "LT PD Host 19"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp19(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp20(var Host: TestPage "LT PD Host 20"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp20(var Host: TestPage "LT PD Host 20"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp20(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp21(var Host: TestPage "LT PD Host 21"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp21(var Host: TestPage "LT PD Host 21"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp21(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp22(var Host: TestPage "LT PD Host 22"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp22(var Host: TestPage "LT PD Host 22"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp22(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp23(var Host: TestPage "LT PD Host 23"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp23(var Host: TestPage "LT PD Host 23"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp23(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // One call of the test on the host; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryOp24(var Host: TestPage "LT PD Host 24"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
        end;
    end;

    local procedure ObserveOp24(var Host: TestPage "LT PD Host 24"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryOp24(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell D1: a ListPlus host with 1 moved-Rec ListPart, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp1(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell D1: a ListPlus host with 1 moved-Rec ListPart, its OnAfterGetRecord asks every part's Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveOp2(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('hostnext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell D1: a ListPlus host with 2 moved-Rec ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp3(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D1: a ListPlus host with 2 moved-Rec ListParts, its OnAfterGetRecord asks every part's Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp4(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;'
            + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D1: a ListPlus host with 3 moved-Rec ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + Walker.Take());
        ObserveOp5(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;'
            + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('hostnext', 'Yes|B|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell D1: a ListPlus host with 3 moved-Rec ListParts, its OnAfterGetRecord asks every part's Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + Walker.Take());
        ObserveOp6(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21)
            + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;'
            + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('hostnext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21)
            + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // The rest of the observation of the test above (it is cut at 1800 characters).

    // Cell D1: a ListPlus host with 4 moved-Rec ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_4ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 07";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '/' + Host.Lines4."No.".Value() + '|' + Walker.Take());
        ObserveOp7(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2/2|O2;R2;T2;W2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;'
            + Reads('S', 2, 21) + 'S2;S1;' + Reads('V', 2, 21) + 'V2;V1;');
        Observer.Expect('hostnext', 'Yes|B|2/2/2/2|');
        Observer.Expect('close', 'V2;S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell D1: a ListPlus host with 4 moved-Rec ListParts, its OnAfterGetRecord asks every part's Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_4ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 08";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '/' + Host.Lines4."No.".Value() + '|' + Walker.Take());
        ObserveOp8(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2/2|O2;R2;T2;W2;U(G1);U(G2);U(G3);U(G4);' + Reads('P', 2, 21) + 'P2;P1;'
            + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;' + Reads('V', 2, 21) + 'V2;V1;P2;' + Reads('P', 2, 21)
            + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;V2;' + Reads('V', 2, 21) + 'V2;V1;');
        Observer.Expect('hostnext', 'Yes|B|2/2/2/2|U(G1);U(G2);U(G3);U(G4);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;'
            + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;V2;' + Reads('V', 2, 21) + 'V2;V1;');
        Observer.Expect('close', 'V2;S2;Q2;P2;');
        Observer.Verify();
    end;

    // The rest of the observation of the test above (it is cut at 1800 characters).

    // Cell D2: a Card host with 2 moved-Rec ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Card_2ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 09";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp9(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D2: a Card host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Card_2ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 10";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp10(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;'
            + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D2: a Document host with 2 moved-Rec ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Document_2ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 11";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp11(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D2: a Document host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Document_2ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 12";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp12(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;'
            + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D2: a Worksheet host with 2 moved-Rec ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Worksheet_2ListParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 13";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp13(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D2: a Worksheet host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_Worksheet_2ListParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 14";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp14(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);U(G1);U(G2);U(G1);U(G2);U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;'
            + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;U(G1);U(G2);');
        Observer.Verify();
    end;

    // Cell D3: a ListPlus host with one ListPart and one CardPart, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_ListPartAndCardPart_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 15";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp15(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;Q2;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell D3: a ListPlus host with two CardParts, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_TwoCardParts_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 16";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp16(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);P2;Q2;P2;Q2;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;Q2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell D3: a ListPlus host with one stored linked ListPart (lines linked to the host Code, OnOpenPage gets line 12 of A) and one temporary ListPart, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_LinkedAndTemporary_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 17";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp17(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12/2|O12;R2;U(G1);U(G2);' + Reads('P', 12, 15) + 'P12;P11;' + Reads('Q', 2, 21) + 'Q2;Q1;P12;'
            + Reads('P', 12, 15) + 'P12;P11;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|21/2|U(G1);U(G2);' + Reads('P', 21, 25) + 'P21;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell D3: a ListPlus host with two stored linked ListParts, its OnAfterGetRecord asks both parts' Update(false); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_TwoLinked_AskUpdateFalse_HostNext()
    var
        Host: TestPage "LT PD Host 18";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp18(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12/12|O12;R12;U(G1);U(G2);' + Reads('P', 12, 15) + 'P12;P11;' + Reads('Q', 12, 15)
            + 'Q12;Q11;P12;' + Reads('P', 12, 15) + 'P12;P11;Q12;' + Reads('Q', 12, 15) + 'Q12;Q11;');
        Observer.Expect('hostnext', 'Yes|B|21/21|U(G1);U(G2);' + Reads('P', 21, 25) + 'P21;' + Reads('Q', 21, 25) + 'Q21;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell D3: a ListPlus host with 2 moved-Rec ListParts, its OnAfterGetRecord asks both parts' Update(true); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateTrue_HostNext()
    var
        Host: TestPage "LT PD Host 19";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp19(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;'
            + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D3: a ListPlus host with 2 moved-Rec ListParts, its OnAfterGetRecord asks the first part's Update(false) and the second part's Update(true); the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskFT_HostNext()
    var
        Host: TestPage "LT PD Host 20";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp20(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;'
            + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell D4: a ListPlus host with one ListPart and one CardPart, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_ListPartAndCardPart_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 21";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp21(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;Q2;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell D4: a ListPlus host with two CardParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_TwoCardParts_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 22";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp22(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;P2;Q2;');
        Observer.Expect('hostnext', 'Yes|B|2/2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell D4: a ListPlus host with one stored linked ListPart (lines linked to the host Code, OnOpenPage gets line 12 of A) and one temporary ListPart, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_LinkedAndTemporary_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 23";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp23(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12/2|O12;R2;' + Reads('P', 12, 15) + 'P12;P11;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('hostnext', 'Yes|B|21/2|P21;' + Reads('P', 22, 25) + 'P21;');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell D4: a ListPlus host with two stored linked ListParts, asking nothing; the host's Next (A to B), then Close.
    [Test]
    procedure OpenEdit_ListPlus_TwoLinked_NoAsk_HostNext()
    var
        Host: TestPage "LT PD Host 24";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + Walker.Take());
        ObserveOp24(Host, 'hostnext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '12/12|O12;R12;' + Reads('P', 12, 15) + 'P12;P11;' + Reads('Q', 12, 15) + 'Q12;Q11;');
        Observer.Expect('hostnext', 'Yes|B|21/21|P21;' + Reads('P', 22, 25) + 'P21;' + Reads('Q', 21, 25) + 'Q21;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // One move on host 01 (6 host First, 7 host Last, 8 host GoToRecord to row B, 5 part 1 Previous, 1 host Next, 2 host Previous, 3 part 1 Next).
    [TryFunction]
    local procedure TryMove01(var Host: TestPage "LT PD Host 01"; Op: Integer; var Result: Text)
    var
        HostRow: Record "LT PD Host Row";
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            5:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            6:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            7:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            8:
                begin
                    HostRow.Get('B');
                    Result := Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveMove01(var Host: TestPage "LT PD Host 01"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove01(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostPrevious gives No|A|2 and reads or logs nothing -- Close reads
    //   P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartNext, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs nothing -- PartNext gives
    //   Yes|A|4 and reads or logs nothing -- Close reads P4;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartNext_PartNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartNext', 3);
        ObserveMove01(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 PartNext', 'Yes|A|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- PartNext gives
    //   Yes|B|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_PartNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 PartNext', 'Yes|B|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- HostPrevious
    //   gives Yes|A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, HostNext, HostPrevious, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- HostNext gives
    //   Yes|C|2 and reads or logs nothing -- HostPrevious gives Yes|B|2 and reads or logs nothing -- HostPrevious gives Yes|A|2
    //   and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_HostNext_HostPrevious_HostPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 HostNext', 1);
        ObserveMove01(Host, 'step3 HostPrevious', 2);
        ObserveMove01(Host, 'step4 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 HostNext', 'Yes|C|2|');
        Observer.Expect('step3 HostPrevious', 'Yes|B|2|');
        Observer.Expect('step4 HostPrevious', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- PartNext gives
    //   Yes|B|3 and reads or logs nothing -- HostPrevious gives Yes|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 PartNext', 3);
        ObserveMove01(Host, 'step3 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 PartNext', 'Yes|B|3|');
        Observer.Expect('step3 HostPrevious', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- HostPrevious
    //   gives Yes|A|2 and reads or logs nothing -- PartNext gives Yes|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 HostPrevious', 2);
        ObserveMove01(Host, 'step3 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2|');
        Observer.Expect('step3 PartNext', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // One move on host 02 (6 host First, 7 host Last, 8 host GoToRecord to row B, 5 part 1 Previous, 1 host Next, 2 host Previous, 3 part 1 Next).
    [TryFunction]
    local procedure TryMove02(var Host: TestPage "LT PD Host 02"; Op: Integer; var Result: Text)
    var
        HostRow: Record "LT PD Host Row";
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            5:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            6:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            7:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
            8:
                begin
                    HostRow.Get('B');
                    Result := Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value();
                end;
        end;
    end;

    local procedure ObserveMove02(var Host: TestPage "LT PD Host 02"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove02(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs
    //   nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostPrevious gives No|A|2 and reads or logs
    //   nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartNext, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs
    //   nothing -- PartNext gives Yes|A|4 and reads or logs nothing -- Close reads P4;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartNext_PartNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartNext', 3);
        ObserveMove02(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 PartNext', 'Yes|A|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- PartNext gives Yes|B|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_PartNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 PartNext', 'Yes|B|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- HostPrevious gives Yes|A|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, HostNext, HostPrevious, HostPrevious; then
    //   Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- HostNext gives Yes|C|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- HostPrevious gives
    //   Yes|B|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- HostPrevious gives Yes|A|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_HostNext_HostPrevious_HostPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 HostNext', 1);
        ObserveMove02(Host, 'step3 HostPrevious', 2);
        ObserveMove02(Host, 'step4 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 HostNext', 'Yes|C|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step3 HostPrevious', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step4 HostPrevious', 'Yes|A|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- PartNext gives Yes|B|3 and reads or logs nothing -- HostPrevious gives Yes|A|3 and reads or
    //   logs U(G1);P3;P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 PartNext', 3);
        ObserveMove02(Host, 'step3 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 PartNext', 'Yes|B|3|');
        Observer.Expect('step3 HostPrevious', 'Yes|A|3|U(G1);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- HostPrevious gives Yes|A|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- PartNext gives
    //   Yes|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 HostPrevious', 2);
        ObserveMove02(Host, 'step3 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step3 PartNext', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // One move on host 03 (6 host First, 7 host Last, 8 host GoToRecord to row B, 5 part 1 Previous, 1 host Next, 2 host Previous, 3 part 1 Next, 4 part 2 Next).
    [TryFunction]
    local procedure TryMove03(var Host: TestPage "LT PD Host 03"; Op: Integer; var Result: Text)
    var
        HostRow: Record "LT PD Host Row";
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            4:
                Result := Format(Host.Lines2.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            5:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            6:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            7:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            8:
                begin
                    HostRow.Get('B');
                    Result := Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
                end;
        end;
    end;

    local procedure ObserveMove03(var Host: TestPage "LT PD Host 03"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove03(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostPrevious gives No|A|2/2 and reads or logs
    //   nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- PartNext gives Yes|A|4/2 and reads or logs nothing -- Close reads Q2;P4;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        ObserveMove03(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|4/2|');
        Observer.Expect('close', 'Q2;P4;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- HostNext gives Yes|B|3/2 and reads or logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        ObserveMove03(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- PartNext gives Yes|B|3/2 and reads or logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- HostNext gives Yes|C|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- HostPrevious gives Yes|A|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, HostNext, HostPrevious, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- HostNext gives Yes|C|2/2 and reads or logs nothing -- HostPrevious gives Yes|B|2/2 and reads or logs nothing
    //   -- HostPrevious gives Yes|A|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_HostNext_HostPrevious_HostPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 HostNext', 1);
        ObserveMove03(Host, 'step3 HostPrevious', 2);
        ObserveMove03(Host, 'step4 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2|');
        Observer.Expect('step3 HostPrevious', 'Yes|B|2/2|');
        Observer.Expect('step4 HostPrevious', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- PartNext gives Yes|B|3/2 and reads or logs nothing -- HostPrevious gives Yes|A|3/2 and reads or logs nothing
    //   -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 PartNext', 3);
        ObserveMove03(Host, 'step3 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2|');
        Observer.Expect('step3 HostPrevious', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- HostPrevious gives Yes|A|2/2 and reads or logs nothing -- PartNext gives Yes|A|3/2 and reads or logs nothing
    //   -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 HostPrevious', 2);
        ObserveMove03(Host, 'step3 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2|');
        Observer.Expect('step3 PartNext', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; Part2Next; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- Part2Next gives Yes|A|2/3 and reads or logs
    //   nothing -- Close reads Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_Part2Next()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3|');
        Observer.Expect('close', 'Q3;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; Part2Next, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- Part2Next gives Yes|A|2/3 and reads or logs
    //   nothing -- HostNext gives Yes|B|2/3 and reads or logs nothing -- Close reads Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_Part2Next_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 Part2Next', 4);
        ObserveMove03(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/3|');
        Observer.Expect('close', 'Q3;P2;');
        Observer.Verify();
    end;

    // One move on host 04 (6 host First, 7 host Last, 8 host GoToRecord to row B, 5 part 1 Previous, 1 host Next, 2 host Previous, 3 part 1 Next, 4 part 2 Next).
    [TryFunction]
    local procedure TryMove04(var Host: TestPage "LT PD Host 04"; Op: Integer; var Result: Text)
    var
        HostRow: Record "LT PD Host Row";
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            4:
                Result := Format(Host.Lines2.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            5:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            6:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            7:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
            8:
                begin
                    HostRow.Get('B');
                    Result := Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value();
                end;
        end;
    end;

    local procedure ObserveMove04(var Host: TestPage "LT PD Host 04"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove04(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostPrevious gives No|A|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- PartNext gives Yes|A|4/2 and reads or logs nothing -- Close reads
    //   Q2;P4;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        ObserveMove04(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|4/2|');
        Observer.Expect('close', 'Q2;P4;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- HostNext gives Yes|B|3/2 and reads or logs
    //   U(G1);U(G2);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        ObserveMove04(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|3/2|U(G1);U(G2);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|B|3/2
    //   and reads or logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|C|2/2
    //   and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostPrevious gives
    //   Yes|A|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, HostNext, HostPrevious, HostPrevious; then
    //   Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|C|2/2
    //   and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostPrevious gives Yes|B|2/2 and reads or logs
    //   U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostPrevious gives Yes|A|2/2 and reads or logs
    //   U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_HostNext_HostPrevious_HostPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 HostNext', 1);
        ObserveMove04(Host, 'step3 HostPrevious', 2);
        ObserveMove04(Host, 'step4 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step3 HostPrevious', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step4 HostPrevious', 'Yes|A|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|B|3/2
    //   and reads or logs nothing -- HostPrevious gives Yes|A|3/2 and reads or logs
    //   U(G1);U(G2);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 PartNext', 3);
        ObserveMove04(Host, 'step3 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2|');
        Observer.Expect('step3 HostPrevious', 'Yes|A|3/2|U(G1);U(G2);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostPrevious gives
    //   Yes|A|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or
    //   logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 HostPrevious', 2);
        ObserveMove04(Host, 'step3 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step3 PartNext', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); Part2Next; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   Part2Next gives Yes|A|2/3 and reads or logs nothing -- Close reads Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_Part2Next()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3|');
        Observer.Expect('close', 'Q3;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); Part2Next, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   Part2Next gives Yes|A|2/3 and reads or logs nothing -- HostNext gives Yes|B|2/3 and reads or logs
    //   U(G1);U(G2);P2;P2;..P21;P2;P1;Q3;Q3;..Q22;Q3;Q2;Q1; -- Close reads Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_Part2Next_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 Part2Next', 4);
        ObserveMove04(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/3|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q3;' + Reads('Q', 3, 22) + 'Q3;Q2;Q1;');
        Observer.Expect('close', 'Q3;P2;');
        Observer.Verify();
    end;

    // One move on host 05 (6 host First, 7 host Last, 8 host GoToRecord to row B, 5 part 1 Previous, 1 host Next, 2 host Previous, 3 part 1 Next, 4 part 2 Next).
    [TryFunction]
    local procedure TryMove05(var Host: TestPage "LT PD Host 05"; Op: Integer; var Result: Text)
    var
        HostRow: Record "LT PD Host Row";
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            4:
                Result := Format(Host.Lines2.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            5:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            6:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            7:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            8:
                begin
                    HostRow.Get('B');
                    Result := Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
                end;
        end;
    end;

    local procedure ObserveMove05(var Host: TestPage "LT PD Host 05"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove05(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostPrevious gives No|A|2/2/2
    //   and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- PartNext gives Yes|A|4/2/2 and reads or logs nothing -- Close reads S2;Q2;P4;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        ObserveMove05(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|4/2/2|');
        Observer.Expect('close', 'S2;Q2;P4;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- HostNext gives Yes|B|3/2/2 and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        ObserveMove05(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- PartNext gives Yes|B|3/2/2 and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- HostNext gives Yes|C|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- HostPrevious gives Yes|A|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, HostNext, HostPrevious, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- HostNext gives Yes|C|2/2/2 and reads or logs nothing -- HostPrevious gives Yes|B|2/2/2 and
    //   reads or logs nothing -- HostPrevious gives Yes|A|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_HostNext_HostPrevious_HostPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 HostNext', 1);
        ObserveMove05(Host, 'step3 HostPrevious', 2);
        ObserveMove05(Host, 'step4 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2/2|');
        Observer.Expect('step3 HostPrevious', 'Yes|B|2/2/2|');
        Observer.Expect('step4 HostPrevious', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- PartNext gives Yes|B|3/2/2 and reads or logs nothing -- HostPrevious gives Yes|A|3/2/2 and
    //   reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 PartNext', 3);
        ObserveMove05(Host, 'step3 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2/2|');
        Observer.Expect('step3 HostPrevious', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- HostPrevious gives Yes|A|2/2/2 and reads or logs nothing -- PartNext gives Yes|A|3/2/2 and
    //   reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 HostPrevious', 2);
        ObserveMove05(Host, 'step3 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2/2|');
        Observer.Expect('step3 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // One move on host 06 (6 host First, 7 host Last, 8 host GoToRecord to row B, 5 part 1 Previous, 1 host Next, 2 host Previous, 3 part 1 Next, 4 part 2 Next).
    [TryFunction]
    local procedure TryMove06(var Host: TestPage "LT PD Host 06"; Op: Integer; var Result: Text)
    var
        HostRow: Record "LT PD Host Row";
    begin
        case Op of
            1:
                Result := Format(Host.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            2:
                Result := Format(Host.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            3:
                Result := Format(Host.Lines.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            4:
                Result := Format(Host.Lines2.Next()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            5:
                Result := Format(Host.Lines.Previous()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            6:
                Result := Format(Host.First()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            7:
                Result := Format(Host.Last()) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
            8:
                begin
                    HostRow.Get('B');
                    Result := Format(Host.GoToRecord(HostRow)) + '|' + Host.Code.Value() + '|' + Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value();
                end;
        end;
    end;

    local procedure ObserveMove06(var Host: TestPage "LT PD Host 06"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove06(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostPrevious gives No|A|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- PartNext gives Yes|A|4/2/2 and reads or logs nothing --
    //   Close reads S2;Q2;P4;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        ObserveMove06(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|4/2/2|');
        Observer.Expect('close', 'S2;Q2;P4;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- HostNext gives Yes|B|3/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        ObserveMove06(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|3/2/2|U(G1);U(G2);U(G3);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- PartNext gives Yes|B|3/2/2 and reads or
    //   logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostNext gives Yes|C|2/2/2 and reads or
    //   logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostPrevious gives Yes|A|2/2/2 and reads or
    //   logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, HostNext, HostPrevious, HostPrevious; then
    //   Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostNext gives Yes|C|2/2/2 and reads or
    //   logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostPrevious gives Yes|B|2/2/2 and
    //   reads or logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostPrevious gives
    //   Yes|A|2/2/2 and reads or logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads
    //   S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_HostNext_HostPrevious_HostPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 HostNext', 1);
        ObserveMove06(Host, 'step3 HostPrevious', 2);
        ObserveMove06(Host, 'step4 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 HostNext', 'Yes|C|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step3 HostPrevious', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step4 HostPrevious', 'Yes|A|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- PartNext gives Yes|B|3/2/2 and reads or
    //   logs nothing -- HostPrevious gives Yes|A|3/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 PartNext', 3);
        ObserveMove06(Host, 'step3 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 PartNext', 'Yes|B|3/2/2|');
        Observer.Expect('step3 HostPrevious', 'Yes|A|3/2/2|U(G1);U(G2);U(G3);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostPrevious gives Yes|A|2/2/2 and reads or
    //   logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2 and reads
    //   or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 HostPrevious', 2);
        ObserveMove06(Host, 'step3 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step3 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs nothing -- HostPrevious
    //   gives No|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartNext', 3);
        ObserveMove01(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 HostPrevious', 'No|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostPrevious gives No|A|2 and reads or logs nothing -- PartNext gives
    //   Yes|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostPrevious', 2);
        ObserveMove01(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostPrevious gives No|A|2 and reads or logs nothing -- HostNext gives
    //   Yes|B|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostPrevious', 2);
        ObserveMove01(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- HostPrevious
    //   gives Yes|A|2 and reads or logs nothing -- HostNext gives Yes|B|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 HostPrevious', 2);
        ObserveMove01(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2|');
        Observer.Expect('step3 HostNext', 'Yes|B|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartPrevious gives Yes|A|1 and reads or logs nothing -- Close reads
    //   nothing
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartPrevious gives Yes|A|1 and reads or logs nothing -- HostNext
    //   gives Yes|B|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartPrevious', 5);
        ObserveMove01(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1|');
        Observer.Expect('step2 HostNext', 'Yes|B|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs
    //   nothing -- HostPrevious gives No|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartNext', 3);
        ObserveMove02(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 HostPrevious', 'No|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostPrevious gives No|A|2 and reads or logs
    //   nothing -- PartNext gives Yes|A|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostPrevious', 2);
        ObserveMove02(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostPrevious gives No|A|2 and reads or logs
    //   nothing -- HostNext gives Yes|B|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostPrevious', 2);
        ObserveMove02(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- HostPrevious gives Yes|A|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- HostNext gives
    //   Yes|B|2 and reads or logs U(G1);P2;P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 HostPrevious', 2);
        ObserveMove02(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step3 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartPrevious gives Yes|A|1 and reads or logs
    //   nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartPrevious gives Yes|A|1 and reads or logs
    //   nothing -- HostNext gives Yes|B|1 and reads or logs U(G1);P1;..P20;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartPrevious', 5);
        ObserveMove02(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1|');
        Observer.Expect('step2 HostNext', 'Yes|B|1|U(G1);' + Reads('P', 1, 20) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- HostPrevious gives No|A|3/2 and reads or logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        ObserveMove03(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 HostPrevious', 'No|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostPrevious gives No|A|2/2 and reads or logs
    //   nothing -- PartNext gives Yes|A|3/2 and reads or logs nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostPrevious', 2);
        ObserveMove03(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostPrevious gives No|A|2/2 and reads or logs
    //   nothing -- HostNext gives Yes|B|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostPrevious', 2);
        ObserveMove03(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- HostPrevious gives Yes|A|2/2 and reads or logs nothing -- HostNext gives Yes|B|2/2 and reads or logs nothing
    //   -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 HostPrevious', 2);
        ObserveMove03(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2|');
        Observer.Expect('step3 HostNext', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartPrevious gives Yes|A|1/2 and reads or logs
    //   nothing -- Close reads Q2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2|');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartPrevious gives Yes|A|1/2 and reads or logs
    //   nothing -- HostNext gives Yes|B|1/2 and reads or logs nothing -- Close reads Q2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartPrevious', 5);
        ObserveMove03(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|1/2|');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- HostPrevious gives No|A|3/2 and reads or logs nothing -- Close
    //   reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        ObserveMove04(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 HostPrevious', 'No|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostPrevious gives No|A|2/2 and reads or logs nothing -- PartNext gives Yes|A|3/2 and reads or logs nothing -- Close
    //   reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostPrevious', 2);
        ObserveMove04(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostPrevious gives No|A|2/2 and reads or logs nothing -- HostNext gives Yes|B|2/2 and reads or logs
    //   U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostPrevious', 2);
        ObserveMove04(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostPrevious gives
    //   Yes|A|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or
    //   logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 HostPrevious', 2);
        ObserveMove04(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step3 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartPrevious gives Yes|A|1/2 and reads or logs nothing -- Close reads Q2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2|');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartPrevious gives Yes|A|1/2 and reads or logs nothing -- HostNext gives Yes|B|1/2 and reads or logs
    //   U(G1);U(G2);P1;..P20;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartPrevious', 5);
        ObserveMove04(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|1/2|U(G1);U(G2);' + Reads('P', 1, 20) + 'P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- HostPrevious gives No|A|3/2/2 and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        ObserveMove05(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 HostPrevious', 'No|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostPrevious gives No|A|2/2/2
    //   and reads or logs nothing -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostPrevious', 2);
        ObserveMove05(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostPrevious gives No|A|2/2/2
    //   and reads or logs nothing -- HostNext gives Yes|B|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostPrevious', 2);
        ObserveMove05(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- HostPrevious gives Yes|A|2/2/2 and reads or logs nothing -- HostNext gives Yes|B|2/2/2 and
    //   reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 HostPrevious', 2);
        ObserveMove05(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2/2|');
        Observer.Expect('step3 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartPrevious gives
    //   Yes|A|1/2/2 and reads or logs nothing -- Close reads S2;Q2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2/2|');
        Observer.Expect('close', 'S2;Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartPrevious gives
    //   Yes|A|1/2/2 and reads or logs nothing -- HostNext gives Yes|B|1/2/2 and reads or logs nothing -- Close reads S2;Q2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartPrevious', 5);
        ObserveMove05(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|1/2/2|');
        Observer.Expect('close', 'S2;Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; Part2Next; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- Part2Next gives Yes|A|2/3/2
    //   and reads or logs nothing -- Close reads S2;Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_Part2Next()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3/2|');
        Observer.Expect('close', 'S2;Q3;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; Part2Next, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- Part2Next gives Yes|A|2/3/2
    //   and reads or logs nothing -- HostNext gives Yes|B|2/3/2 and reads or logs nothing -- Close reads S2;Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_Part2Next_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 Part2Next', 4);
        ObserveMove05(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/3/2|');
        Observer.Expect('close', 'S2;Q3;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext, HostPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- HostPrevious gives No|A|3/2/2 and reads or logs nothing --
    //   Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext_HostPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        ObserveMove06(Host, 'step2 HostPrevious', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 HostPrevious', 'No|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostPrevious gives No|A|2/2/2 and reads or logs nothing -- PartNext gives Yes|A|3/2/2 and reads or logs nothing --
    //   Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostPrevious', 2);
        ObserveMove06(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostPrevious gives No|A|2/2/2 and reads or logs nothing -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostPrevious', 2);
        ObserveMove06(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostPrevious', 'No|A|2/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, HostPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostPrevious gives Yes|A|2/2/2 and reads or
    //   logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2 and reads
    //   or logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_HostPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 HostPrevious', 2);
        ObserveMove06(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 HostPrevious', 'Yes|A|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step3 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartPrevious gives Yes|A|1/2/2 and reads or logs nothing -- Close reads S2;Q2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2/2|');
        Observer.Expect('close', 'S2;Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartPrevious, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartPrevious gives Yes|A|1/2/2 and reads or logs nothing -- HostNext gives Yes|B|1/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P1;..P20;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartPrevious_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartPrevious', 5);
        ObserveMove06(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|1/2/2|U(G1);U(G2);U(G3);' + Reads('P', 1, 20) + 'P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); Part2Next; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- Part2Next gives Yes|A|2/3/2 and reads or logs nothing -- Close reads S2;Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_Part2Next()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3/2|');
        Observer.Expect('close', 'S2;Q3;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); Part2Next, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- Part2Next gives Yes|A|2/3/2 and reads or logs nothing -- HostNext gives Yes|B|2/3/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q3;Q3;..Q22;Q3;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q3;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_Part2Next_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 Part2Next', 4);
        ObserveMove06(Host, 'step2 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3/2|');
        Observer.Expect('step2 HostNext', 'Yes|B|2/3/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q3;' + Reads('Q', 3, 22) + 'Q3;Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q3;P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostFirst; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostFirst gives Yes|A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostFirst()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostFirst', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; HostNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs nothing -- PartPrevious
    //   gives Yes|B|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_HostNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 HostNext', 1);
        ObserveMove01(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|');
        Observer.Expect('step2 PartPrevious', 'Yes|B|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs nothing -- PartPrevious
    //   gives Yes|A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartNext', 3);
        ObserveMove01(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 PartPrevious', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartPrevious gives Yes|A|1 and reads or logs nothing -- PartNext
    //   gives Yes|A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartPrevious', 5);
        ObserveMove01(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1|');
        Observer.Expect('step2 PartNext', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks nothing; PartNext, HostGoToRecordB, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs nothing -- HostGoToRecordB
    //   gives Yes|B|3 and reads or logs nothing -- HostNext gives Yes|C|3 and reads or logs nothing -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_NoAsk_PartNext_HostGoToRecordB_HostNext()
    var
        Host: TestPage "LT PD Host 01";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove01(Host, 'step1 PartNext', 3);
        ObserveMove01(Host, 'step2 HostGoToRecordB', 8);
        ObserveMove01(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 HostGoToRecordB', 'Yes|B|3|');
        Observer.Expect('step3 HostNext', 'Yes|C|3|');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostFirst; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostFirst gives Yes|A|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostFirst()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostFirst', 'Yes|A|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); HostNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- HostNext gives Yes|B|2 and reads or logs
    //   U(G1);P2;P2;..P21;P2;P1; -- PartPrevious gives Yes|B|1 and reads or logs nothing -- Close reads nothing
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_HostNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 HostNext', 1);
        ObserveMove02(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2|U(G1);P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step2 PartPrevious', 'Yes|B|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs
    //   nothing -- PartPrevious gives Yes|A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartNext', 3);
        ObserveMove02(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 PartPrevious', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartPrevious gives Yes|A|1 and reads or logs
    //   nothing -- PartNext gives Yes|A|2 and reads or logs nothing -- Close reads P2;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartPrevious', 5);
        ObserveMove02(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1|');
        Observer.Expect('step2 PartNext', 'Yes|A|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell: 1 ListParts, a host that asks each part's Update(false); PartNext, HostGoToRecordB, HostNext; then Close.
    // CLAIM: BC opens on row 2 with O2;U(G1);P2;..P21;P2;P1;P2;P2;..P21;P2;P1; -- PartNext gives Yes|A|3 and reads or logs
    //   nothing -- HostGoToRecordB gives Yes|B|3 and reads or logs U(G1);P3;P3;..P22;P3;P2;P1;U(G1);P3;P3;..P22;P3;P2;P1; --
    //   HostNext gives Yes|C|3 and reads or logs U(G1);P3;P3;..P22;P3;P2;P1; -- Close reads P3;
    [Test]
    procedure OpenEdit_ListPlus_1ListParts_AskUpdateFalse_PartNext_HostGoToRecordB_HostNext()
    var
        Host: TestPage "LT PD Host 02";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove02(Host, 'step1 PartNext', 3);
        ObserveMove02(Host, 'step2 HostGoToRecordB', 8);
        ObserveMove02(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G1);' + Reads('P', 2, 21) + 'P2;P1;P2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3|');
        Observer.Expect('step2 HostGoToRecordB', 'Yes|B|3|U(G1);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;U(G1);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('step3 HostNext', 'Yes|C|3|U(G1);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;');
        Observer.Expect('close', 'P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostFirst; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostFirst gives Yes|A|2/2 and reads or logs
    //   nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostFirst()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostFirst', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- PartPrevious gives Yes|B|1/2 and reads or logs nothing -- Close reads Q2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 PartPrevious', 'Yes|B|1/2|');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- PartPrevious gives Yes|A|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        ObserveMove03(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 PartPrevious', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartPrevious gives Yes|A|1/2 and reads or logs
    //   nothing -- PartNext gives Yes|A|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartPrevious', 5);
        ObserveMove03(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext, HostGoToRecordB, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- HostGoToRecordB gives Yes|B|3/2 and reads or logs nothing -- HostNext gives Yes|C|3/2 and reads or logs
    //   nothing -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext_HostGoToRecordB_HostNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        ObserveMove03(Host, 'step2 HostGoToRecordB', 8);
        ObserveMove03(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 HostGoToRecordB', 'Yes|B|3/2|');
        Observer.Expect('step3 HostNext', 'Yes|C|3/2|');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostLast; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostLast gives Yes|C|2/2 and reads or logs
    //   nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostLast()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostLast', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostLast', 'Yes|C|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostNext, HostFirst; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostNext gives Yes|B|2/2 and reads or logs
    //   nothing -- HostFirst gives Yes|A|2/2 and reads or logs nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostNext_HostFirst()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostNext', 1);
        ObserveMove03(Host, 'step2 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|');
        Observer.Expect('step2 HostFirst', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; HostGoToRecordB; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- HostGoToRecordB gives Yes|B|2/2 and reads or logs
    //   nothing -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_HostGoToRecordB()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 HostGoToRecordB', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostGoToRecordB', 'Yes|B|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; PartNext, Part2Next; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- PartNext gives Yes|A|3/2 and reads or logs
    //   nothing -- Part2Next gives Yes|A|3/3 and reads or logs nothing -- Close reads Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_PartNext_Part2Next()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 PartNext', 3);
        ObserveMove03(Host, 'step2 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 Part2Next', 'Yes|A|3/3|');
        Observer.Expect('close', 'Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks nothing; Part2Next, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1; -- Part2Next gives Yes|A|2/3 and reads or logs
    //   nothing -- PartNext gives Yes|A|3/3 and reads or logs nothing -- Close reads Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_NoAsk_Part2Next_PartNext()
    var
        Host: TestPage "LT PD Host 03";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove03(Host, 'step1 Part2Next', 4);
        ObserveMove03(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/3|');
        Observer.Expect('close', 'Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostFirst; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostFirst gives Yes|A|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostFirst()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostFirst', 'Yes|A|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- PartPrevious gives
    //   Yes|B|1/2 and reads or logs nothing -- Close reads Q2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 PartPrevious', 'Yes|B|1/2|');
        Observer.Expect('close', 'Q2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- PartPrevious gives Yes|A|2/2 and reads or logs nothing -- Close
    //   reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        ObserveMove04(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 PartPrevious', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartPrevious gives Yes|A|1/2 and reads or logs nothing -- PartNext gives Yes|A|2/2 and reads or logs nothing -- Close
    //   reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartPrevious', 5);
        ObserveMove04(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|2/2|');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext, HostGoToRecordB, HostNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- HostGoToRecordB gives Yes|B|3/2 and reads or logs
    //   U(G1);U(G2);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1;U(G1);U(G2);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostNext
    //   gives Yes|C|3/2 and reads or logs U(G1);U(G2);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext_HostGoToRecordB_HostNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        ObserveMove04(Host, 'step2 HostGoToRecordB', 8);
        ObserveMove04(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 HostGoToRecordB', 'Yes|B|3/2|U(G1);U(G2);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;U(G1);U(G2);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step3 HostNext', 'Yes|C|3/2|U(G1);U(G2);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostLast; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostLast gives Yes|C|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostLast()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostLast', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostLast', 'Yes|C|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostNext, HostFirst; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostNext gives Yes|B|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- HostFirst gives
    //   Yes|A|2/2 and reads or logs U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostNext_HostFirst()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostNext', 1);
        ObserveMove04(Host, 'step2 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step2 HostFirst', 'Yes|A|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); HostGoToRecordB; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   HostGoToRecordB gives Yes|B|2/2 and reads or logs
    //   U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;U(G1);U(G2);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; -- Close reads Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_HostGoToRecordB()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 HostGoToRecordB', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 HostGoToRecordB', 'Yes|B|2/2|U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;U(G1);U(G2);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('close', 'Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); PartNext, Part2Next; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   PartNext gives Yes|A|3/2 and reads or logs nothing -- Part2Next gives Yes|A|3/3 and reads or logs nothing -- Close
    //   reads Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_PartNext_Part2Next()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 PartNext', 3);
        ObserveMove04(Host, 'step2 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2|');
        Observer.Expect('step2 Part2Next', 'Yes|A|3/3|');
        Observer.Expect('close', 'Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 2 ListParts, a host that asks each part's Update(false); Part2Next, PartNext; then Close.
    // CLAIM: BC opens on row 2/2 with O2;R2;U(G1);U(G2);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1; --
    //   Part2Next gives Yes|A|2/3 and reads or logs nothing -- PartNext gives Yes|A|3/3 and reads or logs nothing -- Close
    //   reads Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_2ListParts_AskUpdateFalse_Part2Next_PartNext()
    var
        Host: TestPage "LT PD Host 04";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove04(Host, 'step1 Part2Next', 4);
        ObserveMove04(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2|O2;R2;U(G1);U(G2);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/3|');
        Observer.Expect('close', 'Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostFirst; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostFirst gives Yes|A|2/2/2
    //   and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostFirst()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostFirst', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- PartPrevious gives Yes|B|1/2/2 and reads or logs nothing -- Close reads S2;Q2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 PartPrevious', 'Yes|B|1/2/2|');
        Observer.Expect('close', 'S2;Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- PartPrevious gives Yes|A|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        ObserveMove05(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 PartPrevious', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartPrevious gives
    //   Yes|A|1/2/2 and reads or logs nothing -- PartNext gives Yes|A|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartPrevious', 5);
        ObserveMove05(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext, HostGoToRecordB, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- HostGoToRecordB gives Yes|B|3/2/2 and reads or logs nothing -- HostNext gives Yes|C|3/2/2
    //   and reads or logs nothing -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext_HostGoToRecordB_HostNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        ObserveMove05(Host, 'step2 HostGoToRecordB', 8);
        ObserveMove05(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 HostGoToRecordB', 'Yes|B|3/2/2|');
        Observer.Expect('step3 HostNext', 'Yes|C|3/2/2|');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostLast; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostLast gives Yes|C|2/2/2
    //   and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostLast()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostLast', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostLast', 'Yes|C|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostNext, HostFirst; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostNext gives Yes|B|2/2/2
    //   and reads or logs nothing -- HostFirst gives Yes|A|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostNext_HostFirst()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostNext', 1);
        ObserveMove05(Host, 'step2 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|');
        Observer.Expect('step2 HostFirst', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; HostGoToRecordB; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- HostGoToRecordB gives
    //   Yes|B|2/2/2 and reads or logs nothing -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_HostGoToRecordB()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 HostGoToRecordB', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostGoToRecordB', 'Yes|B|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; PartNext, Part2Next; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- PartNext gives Yes|A|3/2/2
    //   and reads or logs nothing -- Part2Next gives Yes|A|3/3/2 and reads or logs nothing -- Close reads S2;Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_PartNext_Part2Next()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 PartNext', 3);
        ObserveMove05(Host, 'step2 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 Part2Next', 'Yes|A|3/3/2|');
        Observer.Expect('close', 'S2;Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks nothing; Part2Next, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with O2;R2;T2;P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1; -- Part2Next gives Yes|A|2/3/2
    //   and reads or logs nothing -- PartNext gives Yes|A|3/3/2 and reads or logs nothing -- Close reads S2;Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_NoAsk_Part2Next_PartNext()
    var
        Host: TestPage "LT PD Host 05";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove05(Host, 'step1 Part2Next', 4);
        ObserveMove05(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/3/2|');
        Observer.Expect('close', 'S2;Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostFirst; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostFirst gives Yes|A|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostFirst()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostFirst', 'Yes|A|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- PartPrevious gives Yes|B|1/2/2 and reads or
    //   logs nothing -- Close reads S2;Q2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 PartPrevious', 'Yes|B|1/2/2|');
        Observer.Expect('close', 'S2;Q2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext, PartPrevious; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- PartPrevious gives Yes|A|2/2/2 and reads or logs nothing --
    //   Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext_PartPrevious()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        ObserveMove06(Host, 'step2 PartPrevious', 5);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 PartPrevious', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartPrevious, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartPrevious gives Yes|A|1/2/2 and reads or logs nothing -- PartNext gives Yes|A|2/2/2 and reads or logs nothing --
    //   Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartPrevious_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartPrevious', 5);
        ObserveMove06(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartPrevious', 'Yes|A|1/2/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|2/2/2|');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext, HostGoToRecordB, HostNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- HostGoToRecordB gives Yes|B|3/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;U(G1);U(G2);U(G3);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|C|3/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P3;P3;..P22;P3;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext_HostGoToRecordB_HostNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        ObserveMove06(Host, 'step2 HostGoToRecordB', 8);
        ObserveMove06(Host, 'step3 HostNext', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 HostGoToRecordB', 'Yes|B|3/2/2|U(G1);U(G2);U(G3);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;U(G1);U(G2);U(G3);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step3 HostNext', 'Yes|C|3/2/2|U(G1);U(G2);U(G3);P3;' + Reads('P', 3, 22) + 'P3;P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostLast; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostLast gives Yes|C|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostLast()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostLast', 7);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostLast', 'Yes|C|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostNext, HostFirst; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostNext gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- HostFirst gives Yes|A|2/2/2 and reads or
    //   logs U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1; -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostNext_HostFirst()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostNext', 1);
        ObserveMove06(Host, 'step2 HostFirst', 6);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostNext', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step2 HostFirst', 'Yes|A|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); HostGoToRecordB; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- HostGoToRecordB gives Yes|B|2/2/2 and reads or logs
    //   U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;U(G1);U(G2);U(G3);P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- Close reads S2;Q2;P2;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_HostGoToRecordB()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 HostGoToRecordB', 8);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 HostGoToRecordB', 'Yes|B|2/2/2|U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;U(G1);U(G2);U(G3);P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('close', 'S2;Q2;P2;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); PartNext, Part2Next; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- PartNext gives Yes|A|3/2/2 and reads or logs nothing -- Part2Next gives Yes|A|3/3/2 and reads or logs nothing --
    //   Close reads S2;Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_PartNext_Part2Next()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 PartNext', 3);
        ObserveMove06(Host, 'step2 Part2Next', 4);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 PartNext', 'Yes|A|3/2/2|');
        Observer.Expect('step2 Part2Next', 'Yes|A|3/3/2|');
        Observer.Expect('close', 'S2;Q3;P3;');
        Observer.Verify();
    end;

    // Cell: 3 ListParts, a host that asks each part's Update(false); Part2Next, PartNext; then Close.
    // CLAIM: BC opens on row 2/2/2 with
    //   O2;R2;T2;U(G1);U(G2);U(G3);P2;..P21;P2;P1;Q2;..Q21;Q2;Q1;S2;..S21;S2;S1;P2;P2;..P21;P2;P1;Q2;Q2;..Q21;Q2;Q1;S2;S2;..S21;S2;S1;
    //   -- Part2Next gives Yes|A|2/3/2 and reads or logs nothing -- PartNext gives Yes|A|3/3/2 and reads or logs nothing --
    //   Close reads S2;Q3;P3;
    [Test]
    procedure OpenEdit_ListPlus_3ListParts_AskUpdateFalse_Part2Next_PartNext()
    var
        Host: TestPage "LT PD Host 06";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '/' + Host.Lines2."No.".Value() + '/' + Host.Lines3."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove06(Host, 'step1 Part2Next', 4);
        ObserveMove06(Host, 'step2 PartNext', 3);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2/2/2|O2;R2;T2;U(G1);U(G2);U(G3);' + Reads('P', 2, 21) + 'P2;P1;' + Reads('Q', 2, 21) + 'Q2;Q1;' + Reads('S', 2, 21) + 'S2;S1;P2;' + Reads('P', 2, 21) + 'P2;P1;Q2;' + Reads('Q', 2, 21) + 'Q2;Q1;S2;' + Reads('S', 2, 21) + 'S2;S1;');
        Observer.Expect('step1 Part2Next', 'Yes|A|2/3/2|');
        Observer.Expect('step2 PartNext', 'Yes|A|3/3/2|');
        Observer.Expect('close', 'S2;Q3;P3;');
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
