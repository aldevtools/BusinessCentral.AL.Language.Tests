table 78412 "CRR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[50]) { }
        field(3; "Host No."; Code[10]) { }
        field(4; Qty; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 78413 "CRR Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 79107 "CRR Find Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        StartKey := '';
    end;

    procedure SetStartKey(NewKey: Text)
    begin
        StartKey := NewKey;
    end;

    procedure GetStartKey(): Text
    begin
        exit(StartKey);
    end;
}

codeunit 79114 "CRR Long Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        StartKey := '';
    end;

    procedure SetStartKey(NewKey: Text)
    begin
        StartKey := NewKey;
    end;

    procedure GetStartKey(): Text
    begin
        exit(StartKey);
    end;
}

codeunit 79115 "CRR Tree Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        StartKey := '';
    end;

    procedure SetStartKey(NewKey: Text)
    begin
        StartKey := NewKey;
    end;

    procedure GetStartKey(): Text
    begin
        exit(StartKey);
    end;
}

codeunit 79116 "CRR Doc Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        StartKey := '';
    end;

    procedure SetStartKey(NewKey: Text)
    begin
        StartKey := NewKey;
    end;

    procedure GetStartKey(): Text
    begin
        exit(StartKey);
    end;
}

codeunit 79117 "CRR Sheet Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        StartKey := '';
    end;

    procedure SetStartKey(NewKey: Text)
    begin
        StartKey := NewKey;
    end;

    procedure GetStartKey(): Text
    begin
        exit(StartKey);
    end;
}

codeunit 79118 "CRR Temp Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Reset()
    begin
        Entries := '';
        StartKey := '';
    end;

    procedure SetStartKey(NewKey: Text)
    begin
        StartKey := NewKey;
    end;

    procedure GetStartKey(): Text
    begin
        exit(StartKey);
    end;
}
