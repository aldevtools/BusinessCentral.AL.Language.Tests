table 94228 "LT Y80 Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { AutoIncrement = true; }
        field(2; Entry; Text[250]) { }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }

    procedure Add(NewEntry: Text)
    var
        Line: Record "LT Y80 Log";
    begin
        Line.Entry := CopyStr(NewEntry, 1, 250);
        Line.Insert();
    end;

    procedure Take() Result: Text
    var
        Line: Record "LT Y80 Log";
    begin
        if Line.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Line.Entry;
            until Line.Next() = 0;
        Line.DeleteAll();
    end;
}

table 94229 "LT Y80 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Num; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('I:' + Format(Id));
    end;

    trigger OnModify()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('M:' + Format(Id));
    end;

    trigger OnDelete()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('D:' + Format(Id));
    end;
}
