// Fixtures of PgwmRefillRuleTests.al.
table 95545 "PGWM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "User ID"; Code[50]) { }
        field(2; "Line No."; Integer) { }
        field(3; Sort; Integer) { }
        field(4; Indent; Integer) { }
        field(6; Qty; Integer) { }
    }

    keys
    {
        key(PK; "User ID", "Line No.") { Clustered = true; }
        key(BySort; Sort) { }
    }
}

// Modes: M = a fill marks rows 102 and 103 and sets MarkedOnly; S = the page calls CurrPage.SaveRecord after a fill;
// N = a fill narrows Line No. to 102..; q = every fill writes other Qty values (without q every fill writes the same data).
// Rows < 0: fill 1, 2, 3 and 4 write 3, 5, 2 and 4 rows.
codeunit 95546 "PGWM Cfg"
{
    SingleInstance = true;

    var
        Entries: Text;
        Modes: Text;
        Rows: Integer;
        SecondRows: Integer;
        UpdateMode: Integer;
        Fills: Integer;

    procedure Setup(NewModes: Text; NewRows: Integer; NewSecond: Integer; NewUpdate: Integer)
    var
        Row: Record "PGWM Row";
    begin
        Entries := '';
        Modes := NewModes;
        Rows := NewRows;
        SecondRows := NewSecond;
        UpdateMode := NewUpdate;
        Fills := 0;
        Row.DeleteAll(false);
    end;

    procedure Has(Mode: Text): Boolean
    begin
        exit(StrPos(Modes, Mode) > 0);
    end;

    procedure Update(): Integer
    begin
        exit(UpdateMode);
    end;

    procedure SetUpdate(NewMode: Integer)
    begin
        UpdateMode := NewMode;
    end;

    procedure Open(var Row: Record "PGWM Row")
    begin
        Add('O');
        Row.SetRange("User ID", 'U');
    end;

    local procedure RowCount(): Integer
    begin
        if Rows >= 0 then begin
            if Fills >= 2 then
                exit(SecondRows);
            exit(Rows);
        end;
        case Fills of
            1:
                exit(3);
            2:
                exit(5);
            3:
                exit(2);
        end;
        exit(4);
    end;

    local procedure Fill(var Row: Record "PGWM Row")
    var
        I: Integer;
    begin
        Fills += 1;
        Row.DeleteAll(false);
        for I := 1 to RowCount() do begin
            Row.Init();
            Row."User ID" := 'U';
            Row."Line No." := 100 + I;
            Row.Sort := -(100 + I);
            Row.Indent := (I - 1) mod 3;
            Row.Qty := I;
            if Has('q') then
                Row.Qty := I + 10 * Fills;
            Row.Insert(false);
        end;
    end;

    procedure Refill(var PageRow: Record "PGWM Row")
    var
        Row: Record "PGWM Row";
    begin
        Add('T');
        Row.SetRange("User ID", 'U');
        Fill(Row);
        Finish(PageRow);
    end;

    procedure RefillTemp(var PageRow: Record "PGWM Row")
    var
        View: Text;
    begin
        Add('T');
        View := PageRow.GetView();
        PageRow.Reset();
        Fill(PageRow);
        PageRow.SetView(View);
        Finish(PageRow);
    end;

    local procedure Finish(var PageRow: Record "PGWM Row")
    var
        I: Integer;
    begin
        if Has('N') then
            PageRow.SetFilter("Line No.", '102..');
        if Has('M') then begin
            for I := 102 to 103 do
                if PageRow.Get('U', I) then
                    PageRow.Mark(true);
            PageRow.MarkedOnly(true);
        end;
        if PageRow.FindFirst() then;
    end;

    procedure MarkTwo(var PageRow: Record "PGWM Row")
    var
        LineNo: Integer;
    begin
        LineNo := PageRow."Line No.";
        if PageRow.Get('U', 102) then
            PageRow.Mark(true);
        if PageRow.Get('U', 103) then
            PageRow.Mark(true);
        if PageRow.Get('U', LineNo) then;
        PageRow.MarkedOnly(true);
        Add('Y' + Format(PageRow."Line No."));
    end;

    procedure Add(Entry: Text)
    begin
        if StrLen(Entries) < 4000 then
            Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := '{' + Entries + '}';
        Entries := '';
    end;
}
