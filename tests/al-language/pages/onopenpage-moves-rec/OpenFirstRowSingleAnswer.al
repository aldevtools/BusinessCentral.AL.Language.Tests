// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 70600 and 70601, codeunit 70600 (log), pages 70650 - 70697,
//   test codeunit 70601 (writer OFT)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; the log must be a
//   SingleInstance codeunit of its own; the tables carry the FlowFields and the counted key under test
// Probe: al-runner issue 11156 (PR 11346, review round 2).
// Facts: the pages are unfiltered, hold R1 to R3 and are opened with OpenView (the ListPart as the only part of a Card). They are
//   temporary, except the one of RealList_Stored_GetNone, over a normal table. On the temporary pages OnOpenPage leaves Rec on
//   R1 and then changes one thing (SysId: an assigned SystemId; SetCount: LinesAlt := 7;
//   CalcCount: CalcFields(LinesAlt), 2; DateFilter: a "Date Filter" of 2030-01-01; KeyCount: CalcFields(LinesKey), 3, a count whose
//   condition column is the counted table's first key field). Each page holds one literal OnFindRecord body (the comment above it).
//   It logs V:<No.>/<SystemId>[/<value>] before and F:<Which>=<answer>:<No.>/<SystemId>[/<value>] after each answer;
//   OnNextRecord logs N:<steps>=<moved>, OnAfterGetRecord R:<No.>/<SystemId>[/<value>]. 'asks' is the log before the first R:,
//   'reads' the rest, 'current' the row shown. The control cells also record 'shows' (the count control on the current row and
//   after two Next calls) and 'moves' (the log of those calls).
//   The test names spell the bodies and then the outcome. Letters as in OpenFirstRowCombos.al: FindFalse (C), TrueNone (D),
//   LastTrue (E), LastFalse (F), SetTrue (G1), PlusTrue (G2), CompareR1 (H1), CompareR2 (H2), NoneTrue (I), NoneFalse (J),
//   FalseFind (B), Plain (A: each Which answered by Rec.Find(Which)). New here: SetFalse (Rec.FindSet(), then false), PlusFalse
//   (Rec.Find('+'), then false) and GetNone ('=>' false; '=><' a Rec.Get that finds no row, then true).
// Cells: KeyCount with FindFalse, SetFalse, LastFalse, PlusFalse, LastTrue, NoneTrue, NoneFalse on a List and on the ListPart;
//   SysId, SetCount, CalcCount and DateFilter on the ListPart with Plain, SetTrue, LastTrue, PlusTrue, TrueNone, CompareR1,
//   FalseFind, CompareR2, FindFalse, LastFalse, NoneTrue, NoneFalse; CalcCount and KeyCount with a repeater control bound to the
//   count (field(CountCtl; Rec.<count>)) or to an expression of it (Format(Rec.<count>)), on the ListPart with Plain and on the
//   List with TrueNone; RealList_Stored_GetNone, a List over a normal table with no change. KeyCount on the ListPart with
//   SetTrue, FalseFind and Plain is in OpenFirstRowSecondAsk.al (Part_CalcKey_FindSet, _False, _Find) and not repeated.
// Result (27.5, 28.5 and 29.0 gave the same values), for the cells above:
//   The first OnFindRecord of the open gets '=>'. An answer of true is not followed by a second ask; an answer of false to '=>' is
//   followed by '=><', and at that ask Rec is on R1 with the changed value as OnOpenPage left it, also when the '=>' body moved
//   Rec. LastTrue and PlusTrue show R3 and read downwards from it; NoneFalse (false to both asks) reads no row and 'current' is
//   blank; each other cell shows R1, also LastFalse and PlusFalse.
//   On the temporary pages without a control on the count: where the answer that ends the asks follows a find, Rec and the rows
//   read hold a null SystemId, count 0 or a blank Date Filter. Where it is true with no find (TrueNone, CompareR1, NoneTrue),
//   Rec keeps the changed value and so does the first read of R1; R2 and R3 do not; the second read of R1 has the assigned
//   SystemId and the Date Filter again, but count 0. After NoneFalse, Rec keeps the changed value.
//   With a field control on the count: Rec holds R1's own count (2, or 3) after the answer, both reads of R1 hold it, R2 and R3
//   read 0, and the control shows 2 (or 3), 0, 0; ListPart with Plain and List with TrueNone alike.
//   With an expression control: on the ListPart with Plain the count is 0 after the answer and in each read and shown value; on
//   the List with TrueNone Rec keeps 2 (or 3), the first read of R1 holds it and the current row shows it, the second read of R1
//   has 0, and R2 and R3 read and show 0.
//   GetNone asks '=>' and '=><' and reads R1 to R3 and shows R1.
//   These pairs log the same in each of the four states, so the log alone cannot tell them apart: SetTrue and Plain, LastTrue and
//   PlusTrue, TrueNone and CompareR1, FalseFind and CompareR2. For KeyCount the same holds for FindFalse and SetFalse, and for
//   LastFalse and PlusFalse.
// Not measured: rows other than R1 to R3, or a count above 0 on R2 or R3; a start row other than R1; a filtered view; OpenEdit,
//   OpenNew, Page.Run, RunModal; a later part; page types other than List and a ListPart on a Card; OnNextRecord bodies other
//   than Rec.Next(Steps); a normal (not temporary) table beyond GetNone, and GetNone on a ListPart (a Get that finds no row over
//   a temporary table is in OpenFirstRowSecondAsk.al); on the List without a control, states other than KeyCount; a control on
//   the count with other bodies, with an assigned count, or bound to another changed field; other OnFindRecord bodies.
// BC versions: 27, 28, 29

table 70600 "LT OFT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; LinesAlt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFT Other" where("Alt No." = field("No.")));
        }
        field(4; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        // A count whose condition column is the counted table's first key field.
        field(5; LinesKey; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFT Other" where("Row No." = field("No.")));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 70601 "LT OFT Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Alt No."; Code[10]) { }
    }
    keys
    {
        key(PK; "Row No.", "Line No.") { Clustered = true; }
    }
}

codeunit 70600 "LT OFT Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        AssignedId: Guid;
        State: Code[10];

    procedure Setup(NewState: Code[10])
    begin
        State := NewState;
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    // <No.>/<SystemId kind>, then /<value> of the field the state changes.
    local procedure Shape(var Row: Record "LT OFT Row"): Text
    var
        Kind: Text;
    begin
        Kind := 'other';
        if IsNullGuid(Row.SystemId) then
            Kind := 'null'
        else
            if Row.SystemId = AssignedId then
                Kind := 'assigned';
        case State of
            'SETALT', 'CALCALT':
                exit(Row."No." + '/' + Kind + '/' + Format(Row.LinesAlt));
            'CALCKEY':
                exit(Row."No." + '/' + Kind + '/' + Format(Row.LinesKey));
            'DATE':
                exit(Row."No." + '/' + Kind + '/' + Format(Row."Date Filter", 0, 9));
        end;
        exit(Row."No." + '/' + Kind);
    end;

    // The temporary page's own rows R1 to R3; Rec on the first of them, then the state's change.
    procedure FillPositioned(var Row: Record "LT OFT Row")
    var
        Index: Integer;
    begin
        for Index := 1 to 3 do begin
            Row.Init();
            Row."No." := 'R' + Format(Index);
            Row.Name := 'name';
            Row.Insert();
        end;
        Row.FindFirst();
        case State of
            'SYSID':
                begin
                    AssignedId := CreateGuid();
                    Row.SystemId := AssignedId;
                end;
            'SETALT':
                Row.LinesAlt := 7;
            'CALCALT':
                Row.CalcFields(LinesAlt);
            'DATE':
                Row."Date Filter" := DMY2Date(1, 1, 2030);
            'CALCKEY':
                Row.CalcFields(LinesKey);
        end;
    end;

    procedure Seen(var Row: Record "LT OFT Row")
    begin
        Add('V:' + Shape(Row));
    end;

    // Logs the answer and Rec as the body leaves it (the answer expression runs before this procedure reads Rec).
    procedure Answered(var Row: Record "LT OFT Row"; Which: Text; Found: Boolean): Boolean
    begin
        Add('F:' + Which + '=' + Format(Found) + ':' + Shape(Row));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT OFT Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;

    procedure AfterGet(var Row: Record "LT OFT Row")
    begin
        Add('R:' + Shape(Row));
    end;
}

page 70650 "LT OFT List FindFalse"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.Find(Which);
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70651 "LT OFT List SetFalse"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindSet(), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.FindSet();
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70652 "LT OFT List LastFalse"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.FindLast();
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70653 "LT OFT List PlusFalse"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.Find('+'), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.Find('+');
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70654 "LT OFT List LastTrue"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, Rec.FindLast()));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70655 "LT OFT List NoneTrue"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': false; '=><': true with no find.
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, false));
        if Which = '=><' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70656 "LT OFT List NoneFalse"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': false; '=><': false.
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, false));
        if Which = '=><' then
            exit(Log.Answered(Rec, Which, false));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70657 "LT OFT Part FindFalse"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.Find(Which);
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70658 "LT OFT Host FindFalse"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part FindFalse") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70659 "LT OFT Part SetFalse"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindSet(), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.FindSet();
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70660 "LT OFT Host SetFalse"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part SetFalse") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70661 "LT OFT Part LastFalse"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.FindLast();
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70662 "LT OFT Host LastFalse"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part LastFalse") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70663 "LT OFT Part PlusFalse"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.Find('+'), then false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then begin
            Rec.Find('+');
            exit(Log.Answered(Rec, Which, false));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70664 "LT OFT Host PlusFalse"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part PlusFalse") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70665 "LT OFT Part LastTrue"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, Rec.FindLast()));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70666 "LT OFT Host LastTrue"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part LastTrue") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70667 "LT OFT Part NoneTrue"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': false; '=><': true with no find.
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, false));
        if Which = '=><' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70668 "LT OFT Host NoneTrue"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part NoneTrue") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70669 "LT OFT Part NoneFalse"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': false; '=><': false.
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, false));
        if Which = '=><' then
            exit(Log.Answered(Rec, Which, false));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70670 "LT OFT Host NoneFalse"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part NoneFalse") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70671 "LT OFT Part SetTrue"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.FindSet() is the answer; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, Rec.FindSet()));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70672 "LT OFT Host SetTrue"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part SetTrue") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70673 "LT OFT Part FalseFind"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': false; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, false));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70674 "LT OFT Host FalseFind"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part FalseFind") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70675 "LT OFT Part AF Plain"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Rec.LinesAlt) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // every Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70676 "LT OFT Host AF Plain"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part AF Plain") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70677 "LT OFT Part AX Plain"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Format(Rec.LinesAlt)) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // every Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70678 "LT OFT Host AX Plain"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part AX Plain") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70679 "LT OFT Part KF Plain"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Rec.LinesKey) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // every Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70680 "LT OFT Host KF Plain"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part KF Plain") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70681 "LT OFT Part KX Plain"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Format(Rec.LinesKey)) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // every Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70682 "LT OFT Host KX Plain"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part KX Plain") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70683 "LT OFT List AF TrueNone"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Rec.LinesAlt) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': true with no find; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70684 "LT OFT List AX TrueNone"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Format(Rec.LinesAlt)) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': true with no find; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70685 "LT OFT List KF TrueNone"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Rec.LinesKey) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': true with no find; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70686 "LT OFT List KX TrueNone"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(CountCtl; Format(Rec.LinesKey)) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': true with no find; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70687 "LT OFT Part Plain"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // every Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70688 "LT OFT Host Plain"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part Plain") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70689 "LT OFT Part TrueNone"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': true with no find; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, true));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70690 "LT OFT Host TrueNone"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part TrueNone") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70691 "LT OFT Part PlusTrue"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': Rec.Find('+') is the answer; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, Rec.Find('+')));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70692 "LT OFT Host PlusTrue"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part PlusTrue") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70693 "LT OFT Part CompareR1"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': the answer is the comparison of No. with R1; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, Rec."No." = 'R1'));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70694 "LT OFT Host CompareR1"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part CompareR1") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70695 "LT OFT Part CompareR2"
{
    PageType = ListPart;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.FillPositioned(Rec);
    end;

    // '=>': the answer is the comparison of No. with R2; other Which: Rec.Find(Which).
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, Rec."No." = 'R2'));
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 70696 "LT OFT Host CompareR2"
{
    PageType = Card;
    SourceTable = "LT OFT Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFT Part CompareR2") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

page 70697 "LT OFT Real List GetNone"
{
    PageType = List;
    SourceTable = "LT OFT Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FindFirst();
    end;

    // '=>': false; '=><': Rec.Get of a row that does not exist, then true.
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.Seen(Rec);
        if Which = '=>' then
            exit(Log.Answered(Rec, Which, false));
        if Which = '=><' then begin
            if Rec.Get('ZZ') then;
            exit(Log.Answered(Rec, Which, true));
        end;
        exit(Log.Answered(Rec, Which, Rec.Find(Which)));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFT Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFT Log";
    begin
        Log.AfterGet(Rec);
    end;
}

codeunit 70601 "LT OFT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFT Log";

    local procedure Initialize()
    var
        Row: Record "LT OFT Row";
        Other: Record "LT OFT Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Log.Clear();
        Clear(Observer);
    end;

    // Two rows of the other table count for R1 by "Alt No.", three by their first key field.
    local procedure Arrange(State: Code[10])
    var
        Index: Integer;
    begin
        Log.Setup(State);
        InsertOther('X', 10, 'R1');
        InsertOther('X', 20, 'R1');
        if State = 'CALCKEY' then
            for Index := 1 to 3 do
                InsertOther('R1', Index, '');
    end;

    local procedure InsertOther(RowNo: Code[10]; LineNo: Integer; AltNo: Code[10])
    var
        Other: Record "LT OFT Other";
    begin
        Other.Init();
        Other."Row No." := RowNo;
        Other."Line No." := LineNo;
        Other."Alt No." := AltNo;
        Other.Insert();
    end;

    // The rows of the normal table (the temporary pages fill their own).
    local procedure InsertRows()
    var
        Row: Record "LT OFT Row";
        Index: Integer;
    begin
        for Index := 1 to 3 do begin
            Row.Init();
            Row."No." := 'R' + Format(Index);
            Row.Name := 'name';
            Row.Insert();
        end;
    end;

    local procedure StartLog()
    begin
        Log.Clear();
        ClearLastError();
    end;

    // 'asks': the log before the first row read; 'reads': from the first R: on.
    local procedure ObserveLog()
    var
        Entries: Text;
        At: Integer;
    begin
        Entries := Log.Dump();
        At := StrPos(Entries, ';R:');
        if At = 0 then begin
            Observer.Observe('asks', Entries);
            Observer.Observe('reads', '');
        end else begin
            Observer.Observe('asks', CopyStr(Entries, 1, At));
            Observer.Observe('reads', CopyStr(Entries, At + 1));
        end;
    end;

    [TryFunction]
    local procedure TryOpenP70650(var P: TestPage "LT OFT List FindFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70650(var P: TestPage "LT OFT List FindFalse"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70650(var P: TestPage "LT OFT List FindFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70650()
    var
        P: TestPage "LT OFT List FindFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70650(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70650(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70650(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70650(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70650(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70651(var P: TestPage "LT OFT List SetFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70651(var P: TestPage "LT OFT List SetFalse"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70651(var P: TestPage "LT OFT List SetFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70651()
    var
        P: TestPage "LT OFT List SetFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70651(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70651(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70651(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70651(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70651(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70652(var P: TestPage "LT OFT List LastFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70652(var P: TestPage "LT OFT List LastFalse"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70652(var P: TestPage "LT OFT List LastFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70652()
    var
        P: TestPage "LT OFT List LastFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70652(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70652(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70652(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70652(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70652(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70653(var P: TestPage "LT OFT List PlusFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70653(var P: TestPage "LT OFT List PlusFalse"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70653(var P: TestPage "LT OFT List PlusFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70653()
    var
        P: TestPage "LT OFT List PlusFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70653(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70653(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70653(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70653(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70653(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70654(var P: TestPage "LT OFT List LastTrue")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70654(var P: TestPage "LT OFT List LastTrue"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70654(var P: TestPage "LT OFT List LastTrue")
    begin
        P.Close();
    end;

    local procedure ObserveP70654()
    var
        P: TestPage "LT OFT List LastTrue";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70654(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70654(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70654(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70654(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70654(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70655(var P: TestPage "LT OFT List NoneTrue")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70655(var P: TestPage "LT OFT List NoneTrue"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70655(var P: TestPage "LT OFT List NoneTrue")
    begin
        P.Close();
    end;

    local procedure ObserveP70655()
    var
        P: TestPage "LT OFT List NoneTrue";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70655(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70655(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70655(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70655(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70655(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70656(var P: TestPage "LT OFT List NoneFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70656(var P: TestPage "LT OFT List NoneFalse"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70656(var P: TestPage "LT OFT List NoneFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70656()
    var
        P: TestPage "LT OFT List NoneFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70656(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70656(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70656(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70656(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70656(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70657(var P: TestPage "LT OFT Host FindFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70657(var P: TestPage "LT OFT Host FindFalse"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70657(var P: TestPage "LT OFT Host FindFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70657()
    var
        P: TestPage "LT OFT Host FindFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70657(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70657(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70657(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70657(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70657(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70659(var P: TestPage "LT OFT Host SetFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70659(var P: TestPage "LT OFT Host SetFalse"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70659(var P: TestPage "LT OFT Host SetFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70659()
    var
        P: TestPage "LT OFT Host SetFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70659(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70659(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70659(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70659(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70659(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70661(var P: TestPage "LT OFT Host LastFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70661(var P: TestPage "LT OFT Host LastFalse"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70661(var P: TestPage "LT OFT Host LastFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70661()
    var
        P: TestPage "LT OFT Host LastFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70661(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70661(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70661(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70661(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70661(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70663(var P: TestPage "LT OFT Host PlusFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70663(var P: TestPage "LT OFT Host PlusFalse"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70663(var P: TestPage "LT OFT Host PlusFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70663()
    var
        P: TestPage "LT OFT Host PlusFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70663(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70663(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70663(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70663(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70663(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70665(var P: TestPage "LT OFT Host LastTrue")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70665(var P: TestPage "LT OFT Host LastTrue"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70665(var P: TestPage "LT OFT Host LastTrue")
    begin
        P.Close();
    end;

    local procedure ObserveP70665()
    var
        P: TestPage "LT OFT Host LastTrue";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70665(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70665(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70665(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70665(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70665(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70667(var P: TestPage "LT OFT Host NoneTrue")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70667(var P: TestPage "LT OFT Host NoneTrue"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70667(var P: TestPage "LT OFT Host NoneTrue")
    begin
        P.Close();
    end;

    local procedure ObserveP70667()
    var
        P: TestPage "LT OFT Host NoneTrue";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70667(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70667(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70667(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70667(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70667(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70669(var P: TestPage "LT OFT Host NoneFalse")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70669(var P: TestPage "LT OFT Host NoneFalse"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70669(var P: TestPage "LT OFT Host NoneFalse")
    begin
        P.Close();
    end;

    local procedure ObserveP70669()
    var
        P: TestPage "LT OFT Host NoneFalse";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70669(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70669(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70669(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70669(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70669(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70671(var P: TestPage "LT OFT Host SetTrue")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70671(var P: TestPage "LT OFT Host SetTrue"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70671(var P: TestPage "LT OFT Host SetTrue")
    begin
        P.Close();
    end;

    local procedure ObserveP70671()
    var
        P: TestPage "LT OFT Host SetTrue";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70671(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70671(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70671(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70671(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70671(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70673(var P: TestPage "LT OFT Host FalseFind")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70673(var P: TestPage "LT OFT Host FalseFind"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70673(var P: TestPage "LT OFT Host FalseFind")
    begin
        P.Close();
    end;

    local procedure ObserveP70673()
    var
        P: TestPage "LT OFT Host FalseFind";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70673(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70673(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70673(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70673(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70673(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70675(var P: TestPage "LT OFT Host AF Plain")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70675(var P: TestPage "LT OFT Host AF Plain"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70675(var P: TestPage "LT OFT Host AF Plain")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70675(var P: TestPage "LT OFT Host AF Plain"; var Value: Text)
    begin
        Value := P.Lines.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70675(var P: TestPage "LT OFT Host AF Plain"; var Moved: Boolean)
    begin
        Moved := P.Lines.Next();
    end;

    local procedure ObserveP70675()
    var
        P: TestPage "LT OFT Host AF Plain";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70675(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70675(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70675(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70675(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70675(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70675(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70675(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70677(var P: TestPage "LT OFT Host AX Plain")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70677(var P: TestPage "LT OFT Host AX Plain"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70677(var P: TestPage "LT OFT Host AX Plain")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70677(var P: TestPage "LT OFT Host AX Plain"; var Value: Text)
    begin
        Value := P.Lines.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70677(var P: TestPage "LT OFT Host AX Plain"; var Moved: Boolean)
    begin
        Moved := P.Lines.Next();
    end;

    local procedure ObserveP70677()
    var
        P: TestPage "LT OFT Host AX Plain";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70677(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70677(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70677(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70677(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70677(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70677(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70677(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70679(var P: TestPage "LT OFT Host KF Plain")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70679(var P: TestPage "LT OFT Host KF Plain"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70679(var P: TestPage "LT OFT Host KF Plain")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70679(var P: TestPage "LT OFT Host KF Plain"; var Value: Text)
    begin
        Value := P.Lines.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70679(var P: TestPage "LT OFT Host KF Plain"; var Moved: Boolean)
    begin
        Moved := P.Lines.Next();
    end;

    local procedure ObserveP70679()
    var
        P: TestPage "LT OFT Host KF Plain";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70679(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70679(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70679(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70679(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70679(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70679(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70679(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70681(var P: TestPage "LT OFT Host KX Plain")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70681(var P: TestPage "LT OFT Host KX Plain"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70681(var P: TestPage "LT OFT Host KX Plain")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70681(var P: TestPage "LT OFT Host KX Plain"; var Value: Text)
    begin
        Value := P.Lines.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70681(var P: TestPage "LT OFT Host KX Plain"; var Moved: Boolean)
    begin
        Moved := P.Lines.Next();
    end;

    local procedure ObserveP70681()
    var
        P: TestPage "LT OFT Host KX Plain";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70681(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70681(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70681(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70681(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70681(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70681(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70681(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70683(var P: TestPage "LT OFT List AF TrueNone")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70683(var P: TestPage "LT OFT List AF TrueNone"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70683(var P: TestPage "LT OFT List AF TrueNone")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70683(var P: TestPage "LT OFT List AF TrueNone"; var Value: Text)
    begin
        Value := P.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70683(var P: TestPage "LT OFT List AF TrueNone"; var Moved: Boolean)
    begin
        Moved := P.Next();
    end;

    local procedure ObserveP70683()
    var
        P: TestPage "LT OFT List AF TrueNone";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70683(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70683(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70683(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70683(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70683(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70683(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70683(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70684(var P: TestPage "LT OFT List AX TrueNone")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70684(var P: TestPage "LT OFT List AX TrueNone"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70684(var P: TestPage "LT OFT List AX TrueNone")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70684(var P: TestPage "LT OFT List AX TrueNone"; var Value: Text)
    begin
        Value := P.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70684(var P: TestPage "LT OFT List AX TrueNone"; var Moved: Boolean)
    begin
        Moved := P.Next();
    end;

    local procedure ObserveP70684()
    var
        P: TestPage "LT OFT List AX TrueNone";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70684(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70684(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70684(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70684(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70684(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70684(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70684(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70685(var P: TestPage "LT OFT List KF TrueNone")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70685(var P: TestPage "LT OFT List KF TrueNone"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70685(var P: TestPage "LT OFT List KF TrueNone")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70685(var P: TestPage "LT OFT List KF TrueNone"; var Value: Text)
    begin
        Value := P.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70685(var P: TestPage "LT OFT List KF TrueNone"; var Moved: Boolean)
    begin
        Moved := P.Next();
    end;

    local procedure ObserveP70685()
    var
        P: TestPage "LT OFT List KF TrueNone";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70685(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70685(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70685(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70685(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70685(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70685(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70685(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70686(var P: TestPage "LT OFT List KX TrueNone")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70686(var P: TestPage "LT OFT List KX TrueNone"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70686(var P: TestPage "LT OFT List KX TrueNone")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryShowsP70686(var P: TestPage "LT OFT List KX TrueNone"; var Value: Text)
    begin
        Value := P.CountCtl.Value();
    end;

    [TryFunction]
    local procedure TryNextP70686(var P: TestPage "LT OFT List KX TrueNone"; var Moved: Boolean)
    begin
        Moved := P.Next();
    end;

    local procedure ObserveP70686()
    var
        P: TestPage "LT OFT List KX TrueNone";
        Value: Text;
        Shown: Text;
        Moved: Boolean;
        Step: Integer;
    begin
        ClearLastError();
        if not TryOpenP70686(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70686(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70686(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70686(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        // What the count control shows on the current row and on up to two rows after it, and what those moves log.
        Log.Clear();
        for Step := 0 to 2 do begin
            Moved := true;
            if Step > 0 then
                if not TryNextP70686(P, Moved) then begin
                    Observer.ObserveError('next');
                    Moved := false;
                end;
            if Moved then
                if TryShowsP70686(P, Value) then
                    Shown += Value + '|'
                else
                    Observer.ObserveError('shows');
        end;
        Observer.Observe('shows', Shown);
        Observer.Observe('moves', Log.Dump());
        if not TryCloseP70686(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70687(var P: TestPage "LT OFT Host Plain")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70687(var P: TestPage "LT OFT Host Plain"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70687(var P: TestPage "LT OFT Host Plain")
    begin
        P.Close();
    end;

    local procedure ObserveP70687()
    var
        P: TestPage "LT OFT Host Plain";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70687(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70687(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70687(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70687(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70687(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70689(var P: TestPage "LT OFT Host TrueNone")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70689(var P: TestPage "LT OFT Host TrueNone"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70689(var P: TestPage "LT OFT Host TrueNone")
    begin
        P.Close();
    end;

    local procedure ObserveP70689()
    var
        P: TestPage "LT OFT Host TrueNone";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70689(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70689(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70689(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70689(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70689(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70691(var P: TestPage "LT OFT Host PlusTrue")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70691(var P: TestPage "LT OFT Host PlusTrue"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70691(var P: TestPage "LT OFT Host PlusTrue")
    begin
        P.Close();
    end;

    local procedure ObserveP70691()
    var
        P: TestPage "LT OFT Host PlusTrue";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70691(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70691(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70691(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70691(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70691(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70693(var P: TestPage "LT OFT Host CompareR1")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70693(var P: TestPage "LT OFT Host CompareR1"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70693(var P: TestPage "LT OFT Host CompareR1")
    begin
        P.Close();
    end;

    local procedure ObserveP70693()
    var
        P: TestPage "LT OFT Host CompareR1";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70693(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70693(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70693(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70693(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70693(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70695(var P: TestPage "LT OFT Host CompareR2")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70695(var P: TestPage "LT OFT Host CompareR2"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70695(var P: TestPage "LT OFT Host CompareR2")
    begin
        P.Close();
    end;

    local procedure ObserveP70695()
    var
        P: TestPage "LT OFT Host CompareR2";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70695(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70695(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70695(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70695(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70695(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenP70697(var P: TestPage "LT OFT Real List GetNone")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentP70697(var P: TestPage "LT OFT Real List GetNone"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseP70697(var P: TestPage "LT OFT Real List GetNone")
    begin
        P.Close();
    end;

    local procedure ObserveP70697()
    var
        P: TestPage "LT OFT Real List GetNone";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenP70697(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseP70697(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenP70697(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentP70697(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseP70697(P) then
            Observer.ObserveError('close');
    end;

    [Test]
    procedure List_KeyCount_FindFalse_AsksAgainShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70650();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_SetFalse_AsksAgainShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.FindSet(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70651();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_LastFalse_AsksAgainShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70652();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R3/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_PlusFalse_AsksAgainShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.Find('+'), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70653();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R3/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_LastTrue_OneAskShowsLastRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70654();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_NoneTrue_AsksAgainShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': false; '=><': true with no find. BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/3.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70655();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/3;V:R1/null/3;F:=><=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_NoneFalse_AsksAgainShowsNoRow()
    // CLAIM: On a temporary List opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': false; '=><': false. BC asks with '=>' and again with '=><', shows no row, reads no row.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70656();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/3;V:R1/null/3;F:=><=No:R1/null/3;');
        Observer.Expect('reads', '');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_FindFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70657();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_SetFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.FindSet(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70659();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_LastFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70661();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R3/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_PlusFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.Find('+'), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70663();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R3/null/0;V:R1/null/3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_LastTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70665();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_NoneTrue_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': false; '=><': true with no find. BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/3.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70667();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/3;V:R1/null/3;F:=><=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_NoneFalse_AsksAgainShowsNoRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': false; '=><': false. BC asks with '=>' and again with '=><', shows no row, reads no row.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70669();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=No:R1/null/3;V:R1/null/3;F:=><=No:R1/null/3;');
        Observer.Expect('reads', '');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_SetTrue_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': Rec.FindSet() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70671();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_LastTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70665();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=Yes:R3/null;');
        Observer.Expect('reads', 'R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_FalseFind_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70673();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_NoneTrue_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': false; '=><': true with no find. BC asks with '=>' and again with '=><', shows the first row, first row read R1/assigned.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70667();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R1/assigned;');
        Observer.Expect('reads', 'R:R1/assigned;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/assigned;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_SetTrue_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': Rec.FindSet() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70671();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_LastTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70665();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_FalseFind_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70673();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=No:R1/null/7;V:R1/null/7;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_NoneTrue_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': false; '=><': true with no find. BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/7.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70667();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=No:R1/null/7;V:R1/null/7;F:=><=Yes:R1/null/7;');
        Observer.Expect('reads', 'R:R1/null/7;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_SetTrue_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': Rec.FindSet() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70671();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_LastTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70665();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_FalseFind_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70673();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=No:R1/null/2;V:R1/null/2;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_NoneTrue_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': false; '=><': true with no find. BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/2.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70667();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=No:R1/null/2;V:R1/null/2;F:=><=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_SetTrue_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': Rec.FindSet() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70671();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=Yes:R1/null/;');
        Observer.Expect('reads', 'R:R1/null/;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_LastTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': Rec.FindLast() is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70665();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=Yes:R3/null/;');
        Observer.Expect('reads', 'R:R3/null/;N:1=0;N:-1=-1;R:R2/null/;N:-1=-1;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_FalseFind_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70673();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null/2030-01-01;F:=><=Yes:R1/null/;');
        Observer.Expect('reads', 'R:R1/null/;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_NoneTrue_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': false; '=><': true with no find. BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/2030-01-01.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70667();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null/2030-01-01;F:=><=Yes:R1/null/2030-01-01;');
        Observer.Expect('reads', 'R:R1/null/2030-01-01;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/2030-01-01;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70687();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70687();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70687();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70687();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=Yes:R1/null/;');
        Observer.Expect('reads', 'R:R1/null/;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_FindFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70657();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/null;V:R1/assigned;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/assigned.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70689();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=Yes:R1/assigned;');
        Observer.Expect('reads', 'R:R1/assigned;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/assigned;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_LastFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70661();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R3/null;V:R1/assigned;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_PlusTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': Rec.Find('+') is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70691();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=Yes:R3/null;');
        Observer.Expect('reads', 'R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_CompareR1_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': the answer is the comparison of No. with R1; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/assigned.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70693();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=Yes:R1/assigned;');
        Observer.Expect('reads', 'R:R1/assigned;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/assigned;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_CompareR2_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': the answer is the comparison of No. with R2; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70695();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_NoneFalse_AsksAgainShowsNoRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned SystemId; OnFindRecord: '=>': false; '=><': false. BC asks with '=>' and again with '=><', shows no row, reads no row.
    begin
        Initialize();
        Arrange('SYSID');
        ObserveP70669();
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=No:R1/assigned;');
        Observer.Expect('reads', '');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_FindFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70657();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=No:R1/null/0;V:R1/null/7;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/7.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70689();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=Yes:R1/null/7;');
        Observer.Expect('reads', 'R:R1/null/7;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_LastFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70661();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=No:R3/null/0;V:R1/null/7;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_PlusTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': Rec.Find('+') is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70691();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_CompareR1_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': the answer is the comparison of No. with R1; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/7.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70693();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=Yes:R1/null/7;');
        Observer.Expect('reads', 'R:R1/null/7;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_CompareR2_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': the answer is the comparison of No. with R2; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70695();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=No:R1/null/7;V:R1/null/7;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetCount_NoneFalse_AsksAgainShowsNoRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with an assigned count over a non-key field; OnFindRecord: '=>': false; '=><': false. BC asks with '=>' and again with '=><', shows no row, reads no row.
    begin
        Initialize();
        Arrange('SETALT');
        ObserveP70669();
        Observer.Expect('asks', 'V:R1/null/7;F:=>=No:R1/null/7;V:R1/null/7;F:=><=No:R1/null/7;');
        Observer.Expect('reads', '');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_FindFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70657();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=No:R1/null/0;V:R1/null/2;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70689();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_LastFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70661();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=No:R3/null/0;V:R1/null/2;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_PlusTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': Rec.Find('+') is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70691();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_CompareR1_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': the answer is the comparison of No. with R1; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70693();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_CompareR2_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': the answer is the comparison of No. with R2; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70695();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=No:R1/null/2;V:R1/null/2;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_NoneFalse_AsksAgainShowsNoRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': false; '=><': false. BC asks with '=>' and again with '=><', shows no row, reads no row.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70669();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=No:R1/null/2;V:R1/null/2;F:=><=No:R1/null/2;');
        Observer.Expect('reads', '');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_FindFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': Rec.Find(Which), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70657();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=No:R1/null/;V:R1/null/2030-01-01;F:=><=Yes:R1/null/;');
        Observer.Expect('reads', 'R:R1/null/;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2030-01-01.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70689();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=Yes:R1/null/2030-01-01;');
        Observer.Expect('reads', 'R:R1/null/2030-01-01;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/2030-01-01;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_LastFalse_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': Rec.FindLast(), then false; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70661();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=No:R3/null/;V:R1/null/2030-01-01;F:=><=Yes:R1/null/;');
        Observer.Expect('reads', 'R:R1/null/;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_PlusTrue_OneAskShowsLastRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': Rec.Find('+') is the answer; other Which: Rec.Find(Which). BC asks once with '=>', shows the last row, first row read R3/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70691();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=Yes:R3/null/;');
        Observer.Expect('reads', 'R:R3/null/;N:1=0;N:-1=-1;R:R2/null/;N:-1=-1;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_CompareR1_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': the answer is the comparison of No. with R1; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2030-01-01.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70693();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=Yes:R1/null/2030-01-01;');
        Observer.Expect('reads', 'R:R1/null/2030-01-01;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/2030-01-01;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_CompareR2_AsksAgainShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': the answer is the comparison of No. with R2; other Which: Rec.Find(Which). BC asks with '=>' and again with '=><', shows the first row, first row read R1/null/.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70695();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null/2030-01-01;F:=><=Yes:R1/null/;');
        Observer.Expect('reads', 'R:R1/null/;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_NoneFalse_AsksAgainShowsNoRow()
    // CLAIM: On the temporary only ListPart of a Card, unfiltered, OnOpenPage leaves Rec on the first row with a Date FlowFilter; OnFindRecord: '=>': false; '=><': false. BC asks with '=>' and again with '=><', shows no row, reads no row.
    begin
        Initialize();
        Arrange('DATE');
        ObserveP70669();
        Observer.Expect('asks', 'V:R1/null/2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null/2030-01-01;F:=><=No:R1/null/2030-01-01;');
        Observer.Expect('reads', '');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_Stored_GetNone_AsksAgainShowsFirstRow()
    // CLAIM: On a List over a normal table opened with OpenView, unfiltered, OnOpenPage leaves Rec on the first row as stored; OnFindRecord: '=>': false; '=><': Rec.Get of a row that does not exist, then true. BC asks with '=>' and again with '=><', shows the first row, first row read R1/other.
    begin
        Initialize();
        Arrange('PLAIN');
        InsertRows();
        ObserveP70697();
        Observer.Expect('asks', 'V:R1/other;F:=>=No:R1/other;V:R1/other;F:=><=Yes:R1/other;');
        Observer.Expect('reads', 'R:R1/other;N:1=1;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_FieldCtl_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, with a field control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2, the count control shows 2, 0, 0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70675();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/2;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '2|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcCount_FieldCtl_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, with a field control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2, the count control shows 2, 0, 0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70683();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/2;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '2|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcCount_ExprCtl_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, with an expression control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/0, the count control shows 0, 0, 0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70677();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '0|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcCount_ExprCtl_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, with an expression control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over a non-key field; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/2, the count control shows 2, 0, 0.
    begin
        Initialize();
        Arrange('CALCALT');
        ObserveP70684();
        Observer.Expect('asks', 'V:R1/null/2;F:=>=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '2|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_FieldCtl_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, with a field control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/3, the count control shows 3, 0, 0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70679();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/3;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '3|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_FieldCtl_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, with a field control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/3, the count control shows 3, 0, 0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70685();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/3;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '3|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure Part_KeyCount_ExprCtl_Plain_OneAskShowsFirstRow()
    // CLAIM: On the temporary only ListPart of a Card, with an expression control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: every Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/0, the count control shows 0, 0, 0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70681();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '0|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;

    [Test]
    procedure List_KeyCount_ExprCtl_TrueNone_OneAskShowsFirstRow()
    // CLAIM: On a temporary List opened with OpenView, with an expression control on the count, unfiltered, OnOpenPage leaves Rec on the first row with a calculated count over the key field; OnFindRecord: '=>': true with no find; other Which: Rec.Find(Which). BC asks once with '=>', shows the first row, first row read R1/null/3, the count control shows 3, 0, 0.
    begin
        Initialize();
        Arrange('CALCKEY');
        ObserveP70686();
        Observer.Expect('asks', 'V:R1/null/3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('shows', '3|0|0|');
        Observer.Expect('moves', '');
        Observer.Verify();
    end;
}
