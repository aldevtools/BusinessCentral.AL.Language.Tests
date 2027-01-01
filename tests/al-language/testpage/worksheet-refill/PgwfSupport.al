// Fixtures of the PGWF tests: a stored table, its FlowField entries and the SingleInstance harness that
// refills the table, notes the triggers and builds the compact text the tests assert.
table 94689 "PGWF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "User ID"; Code[50]) { }
        field(2; "Line No."; Integer) { }
        field(3; Sort; Integer) { }
        field(4; Indent; Integer) { }
        field(5; "Zone Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(6; Qty; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("PGWF Entry".Qty where("Line No." = field("Line No."), Zone = field("Zone Filter")));
        }
    }

    keys
    {
        key(PK; "User ID", "Line No.") { Clustered = true; }
        key(BySort; Sort) { }
    }
}

table 94691 "PGWF Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Zone; Code[10]) { }
        field(4; Qty; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// Modes, one letter each:
//   f = OnOpenPage filters User ID on U; the refill starts with Rec.Reset and the same filter
//   x = OnOpenPage filters User ID on U; the refill leaves the filters alone
//   g = only the refill sets the filter on U
//   r = the refill starts with Rec.Reset, no filter
//   k = the refill calls SetCurrentKey(Sort) after the fill (Sort falls when Line No. rises); K = OnOpenPage calls it
//   q = the refill sets the FlowFilter after the fill; Q = OnOpenPage sets it
//   o = the table holds one row of user A and one of user Z
//   h = the table holds the rows U 101 and U 102 at the open
//   n = the second refill inserts the keys 201.. in place of 101..
// singleinstance-shared-on-purpose: every test starts with Setup, which resets all of its state.
codeunit 94688 "PGWF Cfg"
{
    SingleInstance = true;

    var
        Entries: Text;
        Modes: Text;
        Rows: Integer;
        FindMode: Integer;
        UpdateMode: Integer;
        Fills: Integer;
        SecondRows: Integer;
        HasSecond: Boolean;

    // Find: 0 none, 1 FindFirst, 2 FindLast, 3 Get(U, 102). Update: 0 none, 1 Update(false), 2 Update(true).
    procedure Setup(NewModes: Text; NewRows: Integer; NewFind: Integer; NewUpdate: Integer)
    var
        Row: Record "PGWF Row";
        PgwfEntry: Record "PGWF Entry";
        I: Integer;
    begin
        Entries := '';
        Modes := NewModes;
        Rows := NewRows;
        FindMode := NewFind;
        UpdateMode := NewUpdate;
        Fills := 0;
        HasSecond := false;
        Row.DeleteAll(false);
        PgwfEntry.DeleteAll(false);
        for I := 1 to 3 do begin
            PgwfEntry."Entry No." := I;
            PgwfEntry."Line No." := 100 + I;
            PgwfEntry.Zone := 'Z';
            PgwfEntry.Qty := I;
            PgwfEntry.Insert(false);
            PgwfEntry."Entry No." := 10 + I;
            PgwfEntry.Zone := 'Y';
            PgwfEntry.Qty := 10;
            PgwfEntry.Insert(false);
        end;
        if Has('o') then begin
            AddRow(Row, 'A', 900);
            AddRow(Row, 'Z', 901);
        end;
        if Has('h') then begin
            AddRow(Row, 'U', 101);
            AddRow(Row, 'U', 102);
        end;
    end;

    // The second fill inserts NewRows rows in place of the first fill's count.
    procedure Second(NewRows: Integer)
    begin
        SecondRows := NewRows;
        HasSecond := true;
    end;

    procedure NoUpdate()
    begin
        UpdateMode := 0;
    end;

    procedure Update(): Integer
    begin
        exit(UpdateMode);
    end;

    procedure Has(Mode: Text): Boolean
    begin
        exit(StrPos(Modes, Mode) > 0);
    end;

    procedure Open(var Row: Record "PGWF Row")
    begin
        Add('O');
        if Has('f') or Has('x') then
            Row.SetRange("User ID", 'U');
        if Has('K') then
            Row.SetCurrentKey(Sort);
        if Has('Q') then
            Row.SetRange("Zone Filter", 'Z');
    end;

    procedure Refill(var PageRow: Record "PGWF Row")
    var
        Row: Record "PGWF Row";
    begin
        Add('T');
        if Has('f') or Has('r') then
            PageRow.Reset();
        if Has('f') or Has('g') then
            PageRow.SetRange("User ID", 'U');
        Row.SetRange("User ID", 'U');
        Fill(Row);
        if Has('k') then
            PageRow.SetCurrentKey(Sort);
        if Has('q') then
            PageRow.SetRange("Zone Filter", 'Z');
        case FindMode of
            1:
                if PageRow.FindFirst() then;
            2:
                if PageRow.FindLast() then;
            3:
                if PageRow.Get('U', 102) then;
        end;
    end;

    local procedure Fill(var Row: Record "PGWF Row")
    var
        First: Integer;
        I: Integer;
        Count: Integer;
    begin
        Fills += 1;
        First := 100;
        if Has('n') and (Fills = 2) then
            First := 200;
        Row.DeleteAll(false);
        Count := Rows;
        if (Fills = 2) and HasSecond then
            Count := SecondRows;
        for I := 1 to Count do
            AddRow(Row, 'U', First + I);
    end;

    local procedure AddRow(var Row: Record "PGWF Row"; UserId: Code[50]; LineNo: Integer)
    begin
        Row.Init();
        Row."User ID" := UserId;
        Row."Line No." := LineNo;
        Row.Sort := -LineNo;
        Row.Indent := Level(LineNo);
        Row.Insert(false);
    end;

    // Levels of rows 101, 102, 103 and so on: a = 0,1,2; b = 2,1,0; c = 0,0,1; e = 0,1; z = 0; no letter = 1,0.
    local procedure Level(LineNo: Integer): Integer
    var
        Place: Integer;
    begin
        Place := (LineNo - 1) mod 100;
        case true of
            Has('a'):
                exit(Place mod 3);
            Has('b'):
                exit(2 - Place mod 3);
            Has('c'):
                exit((Place mod 3) div 2);
            Has('e'):
                exit(Place mod 2);
            Has('z'):
                exit(0);
        end;
        exit(LineNo mod 2);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure AddCurr(Now: Integer; Before: Integer)
    begin
        Add('C' + Format(Now) + '/' + Format(Before));
    end;

    // A row is written as its line number. ":qty" follows when Qty differs from 11, 12, 13 for the lines
    // 101 to 103 and from 0 for every other line.
    procedure Row(Line: Text; Qty: Text): Text
    var
        LineNo: Integer;
        Usual: Text;
    begin
        if (Line = '') or not Evaluate(LineNo, Line) then
            exit(Line + ':' + Qty);
        Usual := '0';
        if LineNo in [101, 102, 103] then
            Usual := Format(LineNo - 90);
        if Qty = Usual then
            exit(Line);
        exit(Line + ':' + Qty);
    end;

    // "/shown" follows when the page variable differs from line * 100 + Qty.
    procedure RowShown(Line: Text; Qty: Text; Shown: Text): Text
    var
        LineNo: Integer;
        QtyValue: Integer;
    begin
        if Evaluate(LineNo, Line) and Evaluate(QtyValue, Qty) then
            if Shown = Format(LineNo * 100 + QtyValue, 0, 9) then
                exit(Row(Line, Qty));
        exit(Row(Line, Qty) + '/' + Shown);
    end;

    // The notes since the last call, as {a b c}. Three or more R notes with rising or falling keys are
    // written as R<first>..<last>. No note gives an empty text.
    procedure Take(): Text
    var
        Parts: List of [Text];
        Result: Text;
        Item: Text;
        I: Integer;
        Length: Integer;
        Direction: Integer;
        First: Integer;
    begin
        Parts := Entries.Split(';');
        Entries := '';
        I := 1;
        while I < Parts.Count() do begin
            First := ReadKey(Parts, I);
            Direction := 1;
            Length := RunLength(Parts, I, First, Direction);
            if Length < 3 then begin
                Direction := -1;
                Length := RunLength(Parts, I, First, Direction);
            end;
            if Length >= 3 then
                Item := 'R' + Format(First) + '..' + Format(First + Direction * (Length - 1))
            else begin
                Item := Parts.Get(I);
                Length := 1;
            end;
            if Result <> '' then
                Result += ' ';
            Result += Item;
            I += Length;
        end;
        if Result = '' then
            exit('');
        exit('{' + Result + '}');
    end;

    local procedure RunLength(Parts: List of [Text]; Start: Integer; First: Integer; Direction: Integer) Length: Integer
    begin
        if First < 0 then
            exit(1);
        Length := 1;
        while ReadKey(Parts, Start + Length) = First + Direction * Length do
            Length += 1;
    end;

    local procedure ReadKey(Parts: List of [Text]; Index: Integer): Integer
    var
        Part: Text;
        Number: Integer;
    begin
        if Index >= Parts.Count() then
            exit(-1);
        Part := Parts.Get(Index);
        if not Part.StartsWith('R') then
            exit(-1);
        if not Evaluate(Number, Part.Substring(2)) then
            exit(-1);
        exit(Number);
    end;
}
