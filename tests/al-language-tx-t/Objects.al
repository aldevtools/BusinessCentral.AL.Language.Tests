// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

codeunit 52954 "LT TX Log"
{
    SingleInstance = true;
    var
        Text1: Text;
    procedure Add(Tag: Text)
    begin
        if Text1 <> '' then
            Text1 += ' ';
        Text1 += Tag;
    end;
    procedure Take() Result: Text
    begin
        Result := Text1;
        Text1 := '';
    end;
}

codeunit 52955 "LT TX Bulk Log"
{
    SingleInstance = true;
    var
        Text1: Text;
    procedure Add(Tag: Text)
    begin
        if Text1 <> '' then
            Text1 += ' ';
        Text1 += Tag;
    end;
    procedure Take() Result: Text
    begin
        Result := Text1;
        Text1 := '';
    end;
}

table 52956 "LT TX Log"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52957 "LT TX Set"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52958 "LT TX Err"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52959 "LT TX Ord"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52960 "LT TX Val"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52961 "LT TX B1"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 52962 "LT TX B2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 52963 "LT TX B3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 52964 "LT TX B6"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 52965 "LT TX B7"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 52966 "LT TX B8"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[80]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

tableextension 52975 "LT TX T B1 Ext" extends "LT TX B1"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('T.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('T.OD rf=' + Rec.GetFilters);
    end;
}

tableextension 52976 "LT TX T B2 Ext" extends "LT TX B2"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('T.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('T.OD rf=' + Rec.GetFilters);
    end;
}

tableextension 52977 "LT TX T B3 Ext" extends "LT TX B3"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('T.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('T.OD rf=' + Rec.GetFilters);
    end;
}

tableextension 52978 "LT TX T B6 Ext" extends "LT TX B6"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('T.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('T.OD rf=' + Rec.GetFilters);
    end;
}

