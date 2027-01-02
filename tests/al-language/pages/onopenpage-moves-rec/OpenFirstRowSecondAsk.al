// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 72482 and 72483, codeunit 72482 (log), pages 72482 - 72494,
//   test codeunit 72483 (writer OFS)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord and a later part's OnOpenPage are under
//   test; the log must be a SingleInstance codeunit of its own; the tables carry the FlowField and counted key under test
// Probe: al-runner issue 11156 (PR 11346, review round 1): the second ask '=><' off the surfaces OpenFirstRowCombos.al measures it
//   on, the other modes next to a later part, and single answers over a changed buffer of a List over a normal table.
// Facts: the log and the modes A to D, F to I, K and M are those of OpenFirstRowCombos.al (same bodies, own objects). MF and ML
//   are M with Rec.Get on the first ('R1') and the last ('R3') row; MV is M with Rec.Get('R3'), for the filtered view (R2 to R4,
//   where Rec starts on R2). The pages 72487 - 72493 hold one literal body each and log V:<No.>/<id>, L:<LinesAlt> (the count
//   pages) and Q:<Which> before it; no answer is logged there. OnNextRecord logs N:<steps>=<moved>; OnAfterGetRecord logs
//   R:<No.>/<id>. Every cell opens and closes its page once first, then clears the log, opens it again and records 'open' and
//   'current' (and 'later current' next to a later part).
//   The cells named <surface>_<state>_<mode>_... also log Rec after each answer (F:<Which>=<answer>:<No.>/<id>/<value>) and the
//   value of every row read (R:<No.>/<id>/<value>); they observe the log as 'asks' and 'reads' (from the first R: on). <value> is
//   LinesAlt (assigned 7 or calculated), LinesKey (a calculated count whose condition column is the counted table's first key
//   field, 3 for R1) or the Date Filter. MZ runs if Rec.Get('ZZ') then; on '=><' and MO runs Rec.Get('R5'), both answering true.
// Control: TwoParts_OpenView_FindAnswer_OneAskShowsFirstRow is the control for the other modes next to the later part; codeunit
//   67397 "LT OFX Tests", HostTwoParts_OpenView_PlainLaterPart (OpenFirstRowLaterParts.al), already pins its ask, reads and
//   current row.
// Cells: K and M (MV in the filtered view) over a normal table (OpenView), on OpenEdit, trapped Page.Run, RunModal, in a filtered
//   view and in a ListPart followed by a second unlinked ListPart; MF and ML on a temporary and a normal-table List; A, C, D, F,
//   G1, G2, H1, H2, I next to the later part; K and M bodies without any Find(Which), temporary and normal table; on a List over
//   a normal table, only false over an assigned and over a calculated count, and only Rec.FindLast() over an assigned SystemId.
//   On a temporary List and on the only ListPart of a Card: LinesKey with A, B, D, G1, G2, H1, H2; K, M with an assigned
//   SystemId, an assigned and a calculated LinesAlt, a Date Filter and LinesKey; MZ in those five states and in none. On the view
//   R2 to R4 of five rows, temporary and normal table: MF (Get('R1')) and MO.
// Result (27.5, 28.5 and 29.0 gave the same values): the first OnFindRecord of the open gets '=>' in every cell. An answer of
//   true is not followed by a second ask; an answer of false is followed by '=><', and the reads and the row shown follow from
//   where that ask leaves Rec: the last row when it runs Rec.FindLast() or Gets the last row, the row Get names when it Gets
//   another row, and the first row when it runs Rec.Find(Which) or returns true without a find, on every surface listed under
//   Cells. Next to the later part each mode reads as it does without it. Each test asserts its own log.
//   LinesKey: after Find(Which), FindSet() or Find('+') answer '=>', Rec and every row read hold 0. After true without a find or
//   the comparison with 'R1', Rec holds 3 and so does the first read of R1; the later reads hold 0. After false or the comparison
//   with 'R2', Rec holds 3 and the Find(Which) of '=><' leaves 0, as do the rows read. K and M in the five states: Rec holds the
//   changed value after the false answer; after '=><' it and every row read hold a null SystemId, count 0 or a blank Date Filter. MZ: Rec keeps
//   the changed value after '=><' and the first read of R1 has it; R2 and R3 do not; the second read of R1 has the assigned
//   SystemId and the Date Filter again, but count 0. Get of a row outside the view shows that row: after Get('R1') the reads are
//   R1 to R4 and R1 again, after Get('R5') R5 down to R2. The List and the ListPart logs are equal.
// Not measured: OnNextRecord bodies other than Rec.Next(Steps); other row counts; page types other than List and ListPart; the
//   value-logging cells over a normal table (except MF and MO), with OpenEdit, Page.Run, RunModal or next to a later part; an
//   assigned LinesKey; a Get that finds no row or a row outside the view in a changed state inside a filtered view.
// BC versions: 27, 28, 29

table 72482 "LT OFS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; LinesAlt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFS Other" where("Alt No." = field("No.")));
        }
        field(4; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        // A count whose condition column is the counted table's first key field.
        field(5; LinesKey; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFS Other" where("Row No." = field("No.")));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 72483 "LT OFS Other"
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

codeunit 72482 "LT OFS Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        AssignedId: Guid;
        Mode: Code[10];
        State: Code[10];
        RowCount: Integer;
        Filtered: Boolean;
        LogValues: Boolean;

    procedure Setup(NewMode: Code[10]; NewState: Code[10]; NewRowCount: Integer; NewFiltered: Boolean)
    begin
        Mode := NewMode;
        State := NewState;
        RowCount := NewRowCount;
        Filtered := NewFiltered;
        LogValues := false;
    end;

    // The cells that also log the changed field on the rows after an ask, and on every row read.
    procedure WithValues()
    begin
        LogValues := true;
    end;

    local procedure Value(var Row: Record "LT OFS Row"): Text
    begin
        case State of
            'SETALT', 'CALCALT':
                exit('/' + Format(Row.LinesAlt));
            'CALCKEY':
                exit('/' + Format(Row.LinesKey));
            'DATE':
                exit('/' + Format(Row."Date Filter", 0, 9));
        end;
        exit('');
    end;

    procedure Clear()
    var
        NoId: Guid;
    begin
        Entries := '';
        AssignedId := NoId;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure IdKind(var Row: Record "LT OFS Row"): Text
    begin
        if IsNullGuid(Row.SystemId) then
            exit('null');
        if Row.SystemId = AssignedId then
            exit('assigned');
        exit('other');
    end;

    // R1, R2, ...; with ten rows or more R01, R02, ... so that the key order is the insert order.
    local procedure RowNo(Index: Integer): Code[10]
    begin
        if (RowCount > 9) and (Index < 10) then
            exit('R0' + Format(Index));
        exit('R' + Format(Index));
    end;

    procedure InsertRows(var Row: Record "LT OFS Row")
    var
        Index: Integer;
    begin
        for Index := 1 to RowCount do begin
            Row.Init();
            Row."No." := RowNo(Index);
            Row.Name := 'name';
            Row.Insert();
        end;
    end;

    // Two rows of the other table count for the first row.
    procedure InsertOthers()
    begin
        InsertOther(10, RowNo(1));
        InsertOther(20, RowNo(1));
    end;

    // Three rows of the other table count for the first row by their first key field.
    procedure InsertKeyOthers()
    var
        Other: Record "LT OFS Other";
        LineNo: Integer;
    begin
        for LineNo := 1 to 3 do begin
            Other.Init();
            Other."Row No." := RowNo(1);
            Other."Line No." := LineNo;
            Other.Insert();
        end;
    end;

    local procedure InsertOther(LineNo: Integer; AltNo: Code[10])
    var
        Other: Record "LT OFS Other";
    begin
        Other.Init();
        Other."Row No." := 'X';
        Other."Line No." := LineNo;
        Other."Alt No." := AltNo;
        Other.Insert();
    end;

    // The temporary page's own rows, then as Position.
    procedure FillPositioned(var Row: Record "LT OFS Row")
    begin
        InsertRows(Row);
        Position(Row);
    end;

    // Rec on the first row of its view (R2 to R4 when filtered), then the state's change.
    procedure Position(var Row: Record "LT OFS Row")
    begin
        if Filtered then
            Row.SetRange("No.", 'R2', 'R4');
        Row.FindFirst();
        case State of
            'SYSID':
                Row.SystemId := NewId();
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

    procedure NewId(): Guid
    begin
        AssignedId := CreateGuid();
        exit(AssignedId);
    end;

    procedure Find(var Row: Record "LT OFS Row"; Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Add('V:' + Row."No." + '/' + IdKind(Row));
        if (State = 'SETALT') or (State = 'CALCALT') then
            Add('L:' + Format(Row.LinesAlt));
        if State = 'CALCKEY' then
            Add('L:' + Format(Row.LinesKey));
        if State = 'DATE' then
            Add('D:' + Format(Row."Date Filter", 0, 9));
        Found := Answer(Row, Which);
        if LogValues then
            Add('F:' + Which + '=' + Format(Found) + ':' + Row."No." + '/' + IdKind(Row) + Value(Row))
        else
            Add('F:' + Which + '=' + Format(Found) + ':' + Row."No.");
        exit(Found);
    end;

    // What the single-answer pages log before their literal body: the row and the changed field, then the Which.
    procedure Seen(var Row: Record "LT OFS Row"; Which: Text)
    begin
        Add('V:' + Row."No." + '/' + IdKind(Row));
        if (State = 'SETALT') or (State = 'CALCALT') then
            Add('L:' + Format(Row.LinesAlt));
        Add('Q:' + Which);
    end;

    local procedure Answer(var Row: Record "LT OFS Row"; Which: Text): Boolean
    begin
        if Which <> '=>' then begin
            if (Mode = 'K') and (Which = '=><') then
                exit(Row.FindLast());
            if (Mode = 'M') and (Which = '=><') then begin
                Row.Get('R2');
                exit(true);
            end;
            if (Mode = 'MF') and (Which = '=><') then begin
                Row.Get('R1');
                exit(true);
            end;
            if (Mode = 'ML') and (Which = '=><') then begin
                Row.Get('R3');
                exit(true);
            end;
            if (Mode = 'MV') and (Which = '=><') then begin
                Row.Get('R3');
                exit(true);
            end;
            if (Mode = 'MZ') and (Which = '=><') then begin
                if Row.Get('ZZ') then;
                exit(true);
            end;
            if (Mode = 'MO') and (Which = '=><') then begin
                Row.Get('R5');
                exit(true);
            end;
            if Mode = 'J' then
                exit(false);
            if (Mode = 'I') and (Which = '=><') then
                exit(true);
            exit(Row.Find(Which));
        end;
        case Mode of
            'A':
                exit(Row.Find(Which));
            'B', 'I', 'J':
                exit(false);
            'C':
                begin
                    Row.Find(Which);
                    exit(false);
                end;
            'D':
                exit(true);
            'E':
                exit(Row.FindLast());
            'F':
                begin
                    Row.FindLast();
                    exit(false);
                end;
            'G1':
                exit(Row.FindSet());
            'G2':
                exit(Row.Find('+'));
            'H1':
                exit(Row."No." = 'R1');
            'H2':
                exit(Row."No." = 'R2');
            'K', 'M', 'MF', 'ML', 'MV', 'MZ', 'MO':
                exit(false);
        end;
        Error('unknown mode %1', Mode);
    end;

    procedure Next(var Row: Record "LT OFS Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;

    procedure AfterGet(var Row: Record "LT OFS Row")
    begin
        if LogValues then
            Add('R:' + Row."No." + '/' + IdKind(Row) + Value(Row))
        else
            Add('R:' + Row."No." + '/' + IdKind(Row));
    end;
}

page 72482 "LT OFS List"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 72483 "LT OFS Real List"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 72484 "LT OFS Part"
{
    PageType = ListPart;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// The later unlinked part (as "LT OFX Later" of OpenFirstRowLaterParts.al): its own OnOpenPage inserts one row.
page 72485 "LT OFS Later"
{
    PageType = ListPart;
    SourceTable = "LT OFS Row";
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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

page 72486 "LT OFS Host Two"
{
    PageType = Card;
    SourceTable = "LT OFS Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFS Part") { ApplicationArea = All; }
            part(LinesB; "LT OFS Later") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A host of the ListPart alone.
page 72494 "LT OFS Host One"
{
    PageType = Card;
    SourceTable = "LT OFS Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFS Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// False to '=>', Rec.FindLast() to every other ask: no Find(Which) in the body.
page 72487 "LT OFS K NoFind"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(false);
        exit(Rec.FindLast());
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// False to '=>', Rec.Get('R2') and true to every other ask: no Find(Which) in the body.
page 72488 "LT OFS M NoFind"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(false);
        Rec.Get('R2');
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// The same as "LT OFS K NoFind" over the normal table.
page 72489 "LT OFS K NoFind Real"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(false);
        exit(Rec.FindLast());
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// The same as "LT OFS M NoFind" over the normal table.
page 72490 "LT OFS M NoFind Real"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(false);
        Rec.Get('R2');
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// Only false to '=>' beside Rec.Find(Which), over an assigned count.
page 72491 "LT OFS False SetAlt"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Rec.LinesAlt := 7;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(false);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// Only false to '=>' beside Rec.Find(Which), over a calculated count.
page 72492 "LT OFS False CalcAlt"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Rec.CalcFields(LinesAlt);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(false);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

// Only Rec.FindLast() to '=>' beside Rec.Find(Which), over an assigned SystemId.
page 72493 "LT OFS Last SysId"
{
    PageType = List;
    SourceTable = "LT OFS Row";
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
        Log: Codeunit "LT OFS Log";
    begin
        Rec.FindFirst();
        Rec.SystemId := Log.NewId();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.Seen(Rec, Which);
        if Which = '=>' then
            exit(Rec.FindLast());
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFS Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFS Log";
    begin
        Log.AfterGet(Rec);
    end;
}

codeunit 72483 "LT OFS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFS Log";

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal tables' are deleted.
    local procedure Initialize()
    var
        Row: Record "LT OFS Row";
        Other: Record "LT OFS Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Log.Clear();
        Log.Setup('A', 'PLAIN', 3, false);
        Clear(Observer);
    end;

    local procedure Arrange(Mode: Code[10]; State: Code[10]; RowCount: Integer; Filtered: Boolean)
    begin
        Log.Setup(Mode, State, RowCount, Filtered);
        Log.InsertOthers();
    end;

    local procedure StartLog()
    begin
        Log.Clear();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryOpenList(var P: TestPage "LT OFS List"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentList(var P: TestPage "LT OFS List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT OFS List")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseList(var P: TestPage "LT OFS List")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseList(P) then
            Observer.ObserveError('close');
    end;

    local procedure ObserveList(Edit: Boolean)
    var
        P: TestPage "LT OFS List";
    begin
        ClearLastError();
        if not TryOpenList(P, Edit) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseList(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenList(P, Edit) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseList(P);
    end;

    [TryFunction]
    local procedure TryOpenReal(var P: TestPage "LT OFS Real List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentReal(var P: TestPage "LT OFS Real List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseReal(var P: TestPage "LT OFS Real List")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseReal(var P: TestPage "LT OFS Real List")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentReal(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseReal(P) then
            Observer.ObserveError('close');
    end;

    local procedure ObserveReal()
    var
        P: TestPage "LT OFS Real List";
    begin
        ClearLastError();
        if not TryOpenReal(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseReal(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenReal(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseReal(P);
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"LT OFS List");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"LT OFS List");
    end;

    local procedure WarmList()
    var
        P: TestPage "LT OFS List";
    begin
        ClearLastError();
        if not TryOpenList(P, false) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseList(P) then
                Observer.ObserveError('warm close');
    end;

    local procedure ObserveRun()
    var
        P: TestPage "LT OFS List";
    begin
        WarmList();
        StartLog();
        P.Trap();
        if not TryRun() then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseList(P);
    end;

    local procedure ObserveRunModal()
    begin
        WarmList();
        // RunModal is refused inside a write transaction.
        Commit();
        StartLog();
        if not TryRunModal() then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
        end;
    end;

    [ModalPageHandler]
    procedure ListModalHandler(var P: TestPage "LT OFS List")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
    end;

    [TryFunction]
    local procedure TryOpenTwo(var P: TestPage "LT OFS Host Two")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentTwo(var P: TestPage "LT OFS Host Two"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryLaterTwo(var P: TestPage "LT OFS Host Two"; var Value: Text)
    begin
        Value := P.LinesB.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseTwo(var P: TestPage "LT OFS Host Two")
    begin
        P.Close();
    end;

    local procedure ObserveTwo()
    var
        P: TestPage "LT OFS Host Two";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenTwo(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseTwo(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenTwo(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentTwo(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        ClearLastError();
        if TryLaterTwo(P, Value) then
            Observer.Observe('later current', Value)
        else
            Observer.ObserveError('later current');
        if not TryCloseTwo(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenKT(var P: TestPage "LT OFS K NoFind")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentKT(var P: TestPage "LT OFS K NoFind"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseKT(var P: TestPage "LT OFS K NoFind")
    begin
        P.Close();
    end;

    local procedure ObserveKT()
    var
        P: TestPage "LT OFS K NoFind";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenKT(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseKT(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenKT(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentKT(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseKT(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenMT(var P: TestPage "LT OFS M NoFind")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentMT(var P: TestPage "LT OFS M NoFind"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseMT(var P: TestPage "LT OFS M NoFind")
    begin
        P.Close();
    end;

    local procedure ObserveMT()
    var
        P: TestPage "LT OFS M NoFind";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenMT(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseMT(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenMT(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentMT(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseMT(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenKR(var P: TestPage "LT OFS K NoFind Real")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentKR(var P: TestPage "LT OFS K NoFind Real"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseKR(var P: TestPage "LT OFS K NoFind Real")
    begin
        P.Close();
    end;

    local procedure ObserveKR()
    var
        P: TestPage "LT OFS K NoFind Real";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenKR(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseKR(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenKR(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentKR(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseKR(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenMR(var P: TestPage "LT OFS M NoFind Real")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentMR(var P: TestPage "LT OFS M NoFind Real"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseMR(var P: TestPage "LT OFS M NoFind Real")
    begin
        P.Close();
    end;

    local procedure ObserveMR()
    var
        P: TestPage "LT OFS M NoFind Real";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenMR(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseMR(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenMR(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentMR(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseMR(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenSA(var P: TestPage "LT OFS False SetAlt")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentSA(var P: TestPage "LT OFS False SetAlt"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseSA(var P: TestPage "LT OFS False SetAlt")
    begin
        P.Close();
    end;

    local procedure ObserveSA()
    var
        P: TestPage "LT OFS False SetAlt";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenSA(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseSA(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenSA(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentSA(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseSA(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenCA(var P: TestPage "LT OFS False CalcAlt")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentCA(var P: TestPage "LT OFS False CalcAlt"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseCA(var P: TestPage "LT OFS False CalcAlt")
    begin
        P.Close();
    end;

    local procedure ObserveCA()
    var
        P: TestPage "LT OFS False CalcAlt";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenCA(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseCA(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenCA(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentCA(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseCA(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenLS(var P: TestPage "LT OFS Last SysId")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentLS(var P: TestPage "LT OFS Last SysId"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseLS(var P: TestPage "LT OFS Last SysId")
    begin
        P.Close();
    end;

    local procedure ObserveLS()
    var
        P: TestPage "LT OFS Last SysId";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenLS(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseLS(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenLS(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentLS(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseLS(P) then
            Observer.ObserveError('close');
    end;

    // One cell: the surface and the mode of OnFindRecord.
    local procedure Cell(Surface: Code[10]; Mode: Code[10])
    var
        Row: Record "LT OFS Row";
    begin
        if Surface = 'FILTER' then
            Arrange(Mode, 'PLAIN', 5, true)
        else
            Arrange(Mode, 'PLAIN', 3, false);
        case Surface of
            'LIST', 'FILTER':
                ObserveList(false);
            'EDIT':
                ObserveList(true);
            'REAL':
                begin
                    Log.InsertRows(Row);
                    ObserveReal();
                end;
            'RUN':
                ObserveRun();
            'MODAL':
                ObserveRunModal();
            'TWO':
                ObserveTwo();
            else
                Error('unknown surface %1', Surface);
        end;
    end;

    // One single-answer page over 3 rows; the pages over the normal table get their rows here.
    local procedure PageCell(PageKey: Code[10]; State: Code[10])
    var
        Row: Record "LT OFS Row";
    begin
        Arrange('A', State, 3, false);
        if not (PageKey in ['KT', 'MT']) then
            Log.InsertRows(Row);
        case PageKey of
            'KT':
                ObserveKT();
            'MT':
                ObserveMT();
            'KR':
                ObserveKR();
            'MR':
                ObserveMR();
            'SA':
                ObserveSA();
            'CA':
                ObserveCA();
            'LS':
                ObserveLS();
            else
                Error('unknown page %1', PageKey);
        end;
    end;

    [Test]
    procedure RealList_OpenView_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('REAL', 'K');
        Observer.Expect('open', 'V:R1/other;F:=>=No:R1;V:R1/other;F:=><=Yes:R3;R:R3/other;N:1=0;N:-1=-1;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        Cell('REAL', 'M');
        Observer.Expect('open', 'V:R1/other;F:=>=No:R1;V:R1/other;F:=><=Yes:R2;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('EDIT', 'K');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        Cell('EDIT', 'M');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R2;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_Run_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('RUN', 'K');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_Run_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        Cell('RUN', 'M');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R2;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('MODAL', 'K');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        Cell('MODAL', 'M');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R2;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_Filtered_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('FILTER', 'K');
        Observer.Expect('open', 'V:R2/null;F:=>=No:R2;V:R2/null;F:=><=Yes:R4;R:R4/null;N:1=0;N:-1=-1;R:R3/null;N:-1=-1;R:R2/null;N:-1=0;');
        Observer.Expect('current', 'R4');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_Filtered_FalseThenGetR3_AsksAgainShowsSecondRow()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns false to '=>' and runs Rec.Get('R3') and returns true to '=><', the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        Cell('FILTER', 'MV');
        Observer.Expect('open', 'V:R2/null;F:=>=No:R2;V:R2/null;F:=><=Yes:R3;R:R3/null;N:1=1;R:R4/null;N:1=0;R:R3/null;N:-1=-1;R:R2/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('TWO', 'K');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        Cell('TWO', 'M');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R2;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FalseThenGetFirst_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R1') (the first row) and returns true to '=><', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Cell('LIST', 'MF');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FalseThenGetLast_AsksAgainShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R3') (the last row) and returns true to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('LIST', 'ML');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FalseThenGetFirst_AsksAgainShowsFirstRow()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R1') (the first row) and returns true to '=><', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Cell('REAL', 'MF');
        Observer.Expect('open', 'V:R1/other;F:=>=No:R1;V:R1/other;F:=><=Yes:R1;R:R1/other;N:1=1;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FalseThenGetLast_AsksAgainShowsLastRow()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R3') (the last row) and returns true to '=><', the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        Cell('REAL', 'ML');
        Observer.Expect('open', 'V:R1/other;F:=>=No:R1;V:R1/other;F:=><=Yes:R3;R:R3/other;N:1=0;N:-1=-1;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FindAnswer_OneAskShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>', the open asks once and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'A');
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FindThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'C');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_TrueWithoutFind_OneAskShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns true without a find to '=>', the open asks once and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'D');
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FindLastThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'F');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R3;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FindSetAnswer_OneAskShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>', the open asks once and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'G1');
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FindPlusAnswer_OneAskShowsLastRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>', the open asks once and shows the last row.
    begin
        Initialize();
        Cell('TWO', 'G2');
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_IsR1Answer_OneAskShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>', the open asks once and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'H1');
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_IsR2Answer_AsksAgainShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'H2');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_OpenView_FalseThenTrue_AsksAgainShowsFirstRow()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Cell('TWO', 'I');
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('later current', 'B1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_NoFindBody_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and Rec.FindLast() to every other ask, with no Find(Which) in its body, the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        PageCell('KT', 'PLAIN');
        Observer.Expect('open', 'V:R1/null;Q:=>;V:R1/null;Q:=><;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_NoFindBody_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to every other ask, with no Find(Which) in its body, the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        PageCell('MT', 'PLAIN');
        Observer.Expect('open', 'V:R1/null;Q:=>;V:R1/null;Q:=><;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_NoFindBody_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List over a normal table: when OnFindRecord returns false to '=>' and Rec.FindLast() to every other ask, with no Find(Which) in its body, the open asks again with '=><' and shows the last row.
    begin
        Initialize();
        PageCell('KR', 'PLAIN');
        Observer.Expect('open', 'V:R1/other;Q:=>;V:R1/other;Q:=><;R:R3/other;N:1=0;N:-1=-1;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_NoFindBody_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List over a normal table: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to every other ask, with no Find(Which) in its body, the open asks again with '=><' and shows the second row.
    begin
        Initialize();
        PageCell('MR', 'PLAIN');
        Observer.Expect('open', 'V:R1/other;Q:=>;V:R1/other;Q:=><;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_AssignedFlowField_OnlyFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List over a normal table with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and Rec.Find(Which) otherwise, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        PageCell('SA', 'SETALT');
        Observer.Expect('open', 'V:R1/other;L:7;Q:=>;V:R1/other;L:7;Q:=><;R:R1/other;N:1=1;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_CalcFlowField_OnlyFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List over a normal table with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and Rec.Find(Which) otherwise, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        PageCell('CA', 'CALCALT');
        Observer.Expect('open', 'V:R1/other;L:2;Q:=>;V:R1/other;L:2;Q:=><;R:R1/other;N:1=1;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_AssignedSystemId_OnlyFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List over a normal table with an assigned SystemId on Rec: when OnFindRecord returns Rec.FindLast() to '=>' and Rec.Find(Which) otherwise, the open asks once and shows the last row.
    begin
        Initialize();
        PageCell('LS', 'SYSID');
        Observer.Expect('open', 'V:R1/assigned;Q:=>;R:R3/other;N:1=0;N:-1=-1;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    // The log of the open as two observations: what OnFindRecord logged, and the reads from the first row read on.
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

    local procedure ObserveValuesList()
    var
        P: TestPage "LT OFS List";
        Value: Text;
    begin
        WarmList();
        StartLog();
        if not TryOpenList(P, false) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseList(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryOpenOne(var P: TestPage "LT OFS Host One")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentOne(var P: TestPage "LT OFS Host One"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseOne(var P: TestPage "LT OFS Host One")
    begin
        P.Close();
    end;

    local procedure ObserveValuesOne()
    var
        P: TestPage "LT OFS Host One";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenOne(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseOne(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenOne(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentOne(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseOne(P) then
            Observer.ObserveError('close');
    end;

    local procedure ObserveValuesReal()
    var
        P: TestPage "LT OFS Real List";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenReal(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseReal(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenReal(P) then begin
            Observer.ObserveError('open');
            ObserveLog();
            exit;
        end;
        ObserveLog();
        ClearLastError();
        if TryCurrentReal(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseReal(P) then
            Observer.ObserveError('close');
    end;

    // One cell that logs the changed field: the surface, the mode of OnFindRecord and the state OnOpenPage leaves. 'FILTER' and
    // 'RFILTER' are the temporary and the normal-table List on the view R2 to R4 of five rows.
    local procedure ValuesCell(Surface: Code[10]; Mode: Code[10]; State: Code[10])
    var
        Row: Record "LT OFS Row";
    begin
        if Surface in ['FILTER', 'RFILTER'] then
            Arrange(Mode, State, 5, true)
        else
            Arrange(Mode, State, 3, false);
        Log.WithValues();
        if State = 'CALCKEY' then
            Log.InsertKeyOthers();
        case Surface of
            'LIST', 'FILTER':
                ObserveValuesList();
            'ONE':
                ObserveValuesOne();
            'RFILTER':
                begin
                    Log.InsertRows(Row);
                    ObserveValuesReal();
                end;
            else
                Error('unknown surface %1', Surface);
        end;
    end;

    [Test]
    procedure List_CalcKey_Find_OneAskShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec.Find(Which) to '=>', the open asks once and shows the first row. After each answer Rec holds 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'A', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_False_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'B', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_True_OneAskShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns true without a find to '=>', the open asks once and shows the first row. After each answer Rec holds 3; the rows read hold, in order, 3, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'D', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_FindSet_OneAskShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec.FindSet() to '=>', the open asks once and shows the first row. After each answer Rec holds 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'G1', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_FindPlus_OneAskShowsLastRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec.Find('+') to '=>', the open asks once and shows the last row. After each answer Rec holds 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'G2', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_IsR1_OneAskShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec."No." = 'R1' to '=>', the open asks once and shows the first row. After each answer Rec holds 3; the rows read hold, in order, 3, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'H1', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_IsR2_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec."No." = 'R2' to '=>', the open asks again with '=><' and shows the first row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'H2', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_Find_OneAskShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec.Find(Which) to '=>', the open asks once and shows the first row. After each answer Rec holds 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'A', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_False_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'B', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_True_OneAskShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns true without a find to '=>', the open asks once and shows the first row. After each answer Rec holds 3; the rows read hold, in order, 3, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'D', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_FindSet_OneAskShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec.FindSet() to '=>', the open asks once and shows the first row. After each answer Rec holds 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'G1', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_FindPlus_OneAskShowsLastRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec.Find('+') to '=>', the open asks once and shows the last row. After each answer Rec holds 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'G2', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_IsR1_OneAskShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec."No." = 'R1' to '=>', the open asks once and shows the first row. After each answer Rec holds 3; the rows read hold, in order, 3, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'H1', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_IsR2_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns Rec."No." = 'R2' to '=>', the open asks again with '=><' and shows the first row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'H2', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R1/null/0;');
        Observer.Expect('reads', 'R:R1/null/0;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_SysId_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with an assigned SystemId on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer the SystemId is assigned, then null; the rows read log, in order, null, null, null.
    begin
        Initialize();
        ValuesCell('LIST', 'K', 'SYSID');
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R3/null;');
        Observer.Expect('reads', 'R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_SysId_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with an assigned SystemId on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer the SystemId is assigned, then null; the rows read log, in order, null, null, null, null.
    begin
        Initialize();
        ValuesCell('LIST', 'M', 'SYSID');
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R2/null;');
        Observer.Expect('reads', 'R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_SetAlt_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 7, then 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'K', 'SETALT');
        Observer.Expect('asks', 'V:R1/null;L:7;F:=>=No:R1/null/7;V:R1/null;L:7;F:=><=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_SetAlt_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 7, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'M', 'SETALT');
        Observer.Expect('asks', 'V:R1/null;L:7;F:=>=No:R1/null/7;V:R1/null;L:7;F:=><=Yes:R2/null/0;');
        Observer.Expect('reads', 'R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcAlt_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 2, then 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'K', 'CALCALT');
        Observer.Expect('asks', 'V:R1/null;L:2;F:=>=No:R1/null/2;V:R1/null;L:2;F:=><=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcAlt_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 2, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'M', 'CALCALT');
        Observer.Expect('asks', 'V:R1/null;L:2;F:=>=No:R1/null/2;V:R1/null;L:2;F:=><=Yes:R2/null/0;');
        Observer.Expect('reads', 'R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_DateFilter_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a Date FlowFilter value on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 2030-01-01, then blank; the rows read hold, in order, blank, blank, blank.
    begin
        Initialize();
        ValuesCell('LIST', 'K', 'DATE');
        Observer.Expect('asks', 'V:R1/null;D:2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null;D:2030-01-01;F:=><=Yes:R3/null/;');
        Observer.Expect('reads', 'R:R3/null/;N:1=0;N:-1=-1;R:R2/null/;N:-1=-1;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_DateFilter_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a Date FlowFilter value on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 2030-01-01, then blank; the rows read hold, in order, blank, blank, blank, blank.
    begin
        Initialize();
        ValuesCell('LIST', 'M', 'DATE');
        Observer.Expect('asks', 'V:R1/null;D:2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null;D:2030-01-01;F:=><=Yes:R2/null/;');
        Observer.Expect('reads', 'R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R2/null/;N:-1=-1;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'K', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'M', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R2/null/0;');
        Observer.Expect('reads', 'R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_Plain_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        ValuesCell('LIST', 'MZ', 'PLAIN');
        Observer.Expect('asks', 'V:R1/null;F:=>=No:R1/null;V:R1/null;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_SysId_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with an assigned SystemId on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer the SystemId is assigned, then assigned; the rows read log, in order, assigned, null, null, assigned.
    begin
        Initialize();
        ValuesCell('LIST', 'MZ', 'SYSID');
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R1/assigned;');
        Observer.Expect('reads', 'R:R1/assigned;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/assigned;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_SetAlt_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 7, then 7; the rows read hold, in order, 7, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'MZ', 'SETALT');
        Observer.Expect('asks', 'V:R1/null;L:7;F:=>=No:R1/null/7;V:R1/null;L:7;F:=><=Yes:R1/null/7;');
        Observer.Expect('reads', 'R:R1/null/7;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcAlt_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 2, then 2; the rows read hold, in order, 2, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'MZ', 'CALCALT');
        Observer.Expect('asks', 'V:R1/null;L:2;F:=>=No:R1/null/2;V:R1/null;L:2;F:=><=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_DateFilter_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a Date FlowFilter value on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 2030-01-01, then 2030-01-01; the rows read hold, in order, 2030-01-01, blank, blank, 2030-01-01.
    begin
        Initialize();
        ValuesCell('LIST', 'MZ', 'DATE');
        Observer.Expect('asks', 'V:R1/null;D:2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null;D:2030-01-01;F:=><=Yes:R1/null/2030-01-01;');
        Observer.Expect('reads', 'R:R1/null/2030-01-01;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/2030-01-01;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_CalcKey_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: A List whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 3, then 3; the rows read hold, in order, 3, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('LIST', 'MZ', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with an assigned SystemId on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer the SystemId is assigned, then null; the rows read log, in order, null, null, null.
    begin
        Initialize();
        ValuesCell('ONE', 'K', 'SYSID');
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R3/null;');
        Observer.Expect('reads', 'R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with an assigned SystemId on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer the SystemId is assigned, then null; the rows read log, in order, null, null, null, null.
    begin
        Initialize();
        ValuesCell('ONE', 'M', 'SYSID');
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R2/null;');
        Observer.Expect('reads', 'R:R2/null;N:1=1;R:R3/null;N:1=0;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetAlt_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 7, then 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'K', 'SETALT');
        Observer.Expect('asks', 'V:R1/null;L:7;F:=>=No:R1/null/7;V:R1/null;L:7;F:=><=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetAlt_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 7, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'M', 'SETALT');
        Observer.Expect('asks', 'V:R1/null;L:7;F:=>=No:R1/null/7;V:R1/null;L:7;F:=><=Yes:R2/null/0;');
        Observer.Expect('reads', 'R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcAlt_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 2, then 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'K', 'CALCALT');
        Observer.Expect('asks', 'V:R1/null;L:2;F:=>=No:R1/null/2;V:R1/null;L:2;F:=><=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcAlt_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 2, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'M', 'CALCALT');
        Observer.Expect('asks', 'V:R1/null;L:2;F:=>=No:R1/null/2;V:R1/null;L:2;F:=><=Yes:R2/null/0;');
        Observer.Expect('reads', 'R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a Date FlowFilter value on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 2030-01-01, then blank; the rows read hold, in order, blank, blank, blank.
    begin
        Initialize();
        ValuesCell('ONE', 'K', 'DATE');
        Observer.Expect('asks', 'V:R1/null;D:2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null;D:2030-01-01;F:=><=Yes:R3/null/;');
        Observer.Expect('reads', 'R:R3/null/;N:1=0;N:-1=-1;R:R2/null/;N:-1=-1;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a Date FlowFilter value on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 2030-01-01, then blank; the rows read hold, in order, blank, blank, blank, blank.
    begin
        Initialize();
        ValuesCell('ONE', 'M', 'DATE');
        Observer.Expect('asks', 'V:R1/null;D:2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null;D:2030-01-01;F:=><=Yes:R2/null/;');
        Observer.Expect('reads', 'R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R2/null/;N:-1=-1;R:R1/null/;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_FalseThenFindLast_AsksAgainShowsLastRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the open asks again with '=><' and shows the last row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'K', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R3/null/0;');
        Observer.Expect('reads', 'R:R3/null/0;N:1=0;N:-1=-1;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_FalseThenGetR2_AsksAgainShowsSecondRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the open asks again with '=><' and shows the second row. After each answer Rec holds 3, then 0; the rows read hold, in order, 0, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'M', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R2/null/0;');
        Observer.Expect('reads', 'R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R2/null/0;N:-1=-1;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure Part_Plain_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        ValuesCell('ONE', 'MZ', 'PLAIN');
        Observer.Expect('asks', 'V:R1/null;F:=>=No:R1/null;V:R1/null;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SysId_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with an assigned SystemId on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer the SystemId is assigned, then assigned; the rows read log, in order, assigned, null, null, assigned.
    begin
        Initialize();
        ValuesCell('ONE', 'MZ', 'SYSID');
        Observer.Expect('asks', 'V:R1/assigned;F:=>=No:R1/assigned;V:R1/assigned;F:=><=Yes:R1/assigned;');
        Observer.Expect('reads', 'R:R1/assigned;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/assigned;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_SetAlt_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with an assigned count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 7, then 7; the rows read hold, in order, 7, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'MZ', 'SETALT');
        Observer.Expect('asks', 'V:R1/null;L:7;F:=>=No:R1/null/7;V:R1/null;L:7;F:=><=Yes:R1/null/7;');
        Observer.Expect('reads', 'R:R1/null/7;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcAlt_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 2, then 2; the rows read hold, in order, 2, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'MZ', 'CALCALT');
        Observer.Expect('asks', 'V:R1/null;L:2;F:=>=No:R1/null/2;V:R1/null;L:2;F:=><=Yes:R1/null/2;');
        Observer.Expect('reads', 'R:R1/null/2;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_DateFilter_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a Date FlowFilter value on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 2030-01-01, then 2030-01-01; the rows read hold, in order, 2030-01-01, blank, blank, 2030-01-01.
    begin
        Initialize();
        ValuesCell('ONE', 'MZ', 'DATE');
        Observer.Expect('asks', 'V:R1/null;D:2030-01-01;F:=>=No:R1/null/2030-01-01;V:R1/null;D:2030-01-01;F:=><=Yes:R1/null/2030-01-01;');
        Observer.Expect('reads', 'R:R1/null/2030-01-01;N:1=1;R:R2/null/;N:1=1;R:R3/null/;N:1=0;R:R1/null/2030-01-01;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Part_CalcKey_FalseThenGetNone_AsksAgainShowsFirstRow()
    // CLAIM: The ListPart of a Card whose OnOpenPage left Rec on the first row of its view with a calculated count FlowField over the key field on Rec: when OnFindRecord returns false to '=>' and runs Rec.Get('ZZ'), which finds no row, and returns true to '=><', the open asks again with '=><' and shows the first row. After each answer Rec holds 3, then 3; the rows read hold, in order, 3, 0, 0, 0.
    begin
        Initialize();
        ValuesCell('ONE', 'MZ', 'CALCKEY');
        Observer.Expect('asks', 'V:R1/null;L:3;F:=>=No:R1/null/3;V:R1/null;L:3;F:=><=Yes:R1/null/3;');
        Observer.Expect('reads', 'R:R1/null/3;N:1=1;R:R2/null/0;N:1=1;R:R3/null/0;N:1=0;R:R1/null/0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Filtered_Plain_FalseThenGetR1_AsksAgainShowsRowR1()
    // CLAIM: A List on the view R2 to R4 whose OnOpenPage left Rec on the first row of its view: when OnFindRecord returns false to '=>' and runs Rec.Get('R1') (before the view) and returns true to '=><', the open asks again with '=><' and shows R1, outside the view.
    begin
        Initialize();
        ValuesCell('FILTER', 'MF', 'PLAIN');
        Observer.Expect('asks', 'V:R2/null;F:=>=No:R2/null;V:R2/null;F:=><=Yes:R1/null;');
        Observer.Expect('reads', 'R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=1;R:R4/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure Filtered_Plain_FalseThenGetR5_AsksAgainShowsRowR5()
    // CLAIM: A List on the view R2 to R4 whose OnOpenPage left Rec on the first row of its view: when OnFindRecord returns false to '=>' and runs Rec.Get('R5') (after the view) and returns true to '=><', the open asks again with '=><' and shows R5, outside the view.
    begin
        Initialize();
        ValuesCell('FILTER', 'MO', 'PLAIN');
        Observer.Expect('asks', 'V:R2/null;F:=>=No:R2/null;V:R2/null;F:=><=Yes:R5/null;');
        Observer.Expect('reads', 'R:R5/null;N:1=0;N:-1=-1;R:R4/null;N:-1=-1;R:R3/null;N:-1=-1;R:R2/null;N:-1=0;');
        Observer.Expect('current', 'R5');
        Observer.Verify();
    end;

    [Test]
    procedure RealFiltered_Plain_FalseThenGetR1_AsksAgainShowsRowR1()
    // CLAIM: A List over a normal table on the view R2 to R4 whose OnOpenPage left Rec on the first row of its view: when OnFindRecord returns false to '=>' and runs Rec.Get('R1') (before the view) and returns true to '=><', the open asks again with '=><' and shows R1, outside the view.
    begin
        Initialize();
        ValuesCell('RFILTER', 'MF', 'PLAIN');
        Observer.Expect('asks', 'V:R2/other;F:=>=No:R2/other;V:R2/other;F:=><=Yes:R1/other;');
        Observer.Expect('reads', 'R:R1/other;N:1=1;R:R2/other;N:1=1;R:R3/other;N:1=1;R:R4/other;N:1=0;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealFiltered_Plain_FalseThenGetR5_AsksAgainShowsRowR5()
    // CLAIM: A List over a normal table on the view R2 to R4 whose OnOpenPage left Rec on the first row of its view: when OnFindRecord returns false to '=>' and runs Rec.Get('R5') (after the view) and returns true to '=><', the open asks again with '=><' and shows R5, outside the view.
    begin
        Initialize();
        ValuesCell('RFILTER', 'MO', 'PLAIN');
        Observer.Expect('asks', 'V:R2/other;F:=>=No:R2/other;V:R2/other;F:=><=Yes:R5/other;');
        Observer.Expect('reads', 'R:R5/other;N:1=0;N:-1=-1;R:R4/other;N:-1=-1;R:R3/other;N:-1=-1;R:R2/other;N:-1=0;');
        Observer.Expect('current', 'R5');
        Observer.Verify();
    end;
}
