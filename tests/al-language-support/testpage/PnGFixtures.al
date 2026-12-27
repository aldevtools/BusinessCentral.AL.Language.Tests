table 70130 "LT PnG Item"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT PnG Log";
            begin
                Log.Add('TblVal(' + "No." + ',' + Name + ')');
            end;
        }
        field(3; Qty; Integer) { }
        field(4; Amount; Decimal) { }
        field(5; Flag; Boolean) { }
        field(6; Grp; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByQty; Qty) { }
        key(ByNameQty; Name, Qty) { }
    }
}

table 70300 "LT PnG Log Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Integer) { }
        field(3; Name; Text[100]) { }
        field(4; Value; Text[2000]) { }
        field(5; Flag; Boolean) { }
        field(6; "Session Id"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// Table backed so that several test codeunits can share it: Kind 0 = log entry, Kind 1 = flag.
codeunit 70133 "LT PnG Log"
{
    procedure Reset()
    var
        Row: Record "LT PnG Log Row";
    begin
        Row.DeleteAll();
    end;

    local procedure NextNo(): Integer
    var
        Row: Record "LT PnG Log Row";
    begin
        if Row.FindLast() then
            exit(Row."Entry No." + 1);
        exit(1);
    end;

    procedure Add(Entry: Text)
    var
        Row: Record "LT PnG Log Row";
    begin
        Row."Entry No." := NextNo();
        Row.Kind := 0;
        Row."Session Id" := SessionId();
        Row.Value := CopyStr(Entry, 1, MaxStrLen(Row.Value));
        Row.Insert();
    end;

    procedure Count(): Integer
    var
        Row: Record "LT PnG Log Row";
    begin
        Row.SetRange(Kind, 0);
        Row.SetRange("Session Id", SessionId());
        exit(Row.Count());
    end;

    procedure Dump(): Text
    var
        Row: Record "LT PnG Log Row";
        Result: Text;
    begin
        Row.SetRange(Kind, 0);
        Row.SetRange("Session Id", SessionId());
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Row.Value;
            until Row.Next() = 0;
        exit(Result);
    end;

    procedure SetFlag(FlagName: Text; FlagValue: Boolean)
    var
        Row: Record "LT PnG Log Row";
    begin
        Row.SetRange(Kind, 1);
        Row.SetRange(Name, CopyStr(FlagName, 1, MaxStrLen(Row.Name)));
        if Row.FindFirst() then begin
            Row.Flag := FlagValue;
            Row.Modify();
            exit;
        end;
        Row.Reset();
        Row."Entry No." := NextNo();
        Row.Kind := 1;
        Row.Name := CopyStr(FlagName, 1, MaxStrLen(Row.Name));
        Row.Flag := FlagValue;
        Row.Insert();
    end;

    procedure GetFlag(FlagName: Text): Boolean
    var
        Row: Record "LT PnG Log Row";
    begin
        Row.SetRange(Kind, 1);
        Row.SetRange(Name, CopyStr(FlagName, 1, MaxStrLen(Row.Name)));
        if Row.FindFirst() then
            exit(Row.Flag);
        exit(false);
    end;
}
