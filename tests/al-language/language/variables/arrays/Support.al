// Support objects of the array-element probe (corpus issue: al-runner 10653).
table 55645 "LRE Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 55646 "LRE Counter"
{
    var
        Count: Integer;

    procedure Inc()
    begin
        Count += 1;
    end;

    procedure Get(): Integer
    begin
        exit(Count);
    end;
}

interface "LRE Iface"
{
    procedure Name(): Text;
}

codeunit 55647 "LRE Iface Impl" implements "LRE Iface"
{
    procedure Name(): Text
    begin
        exit('impl');
    end;
}

query 55648 "LRE Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Rec; "LRE Rec")
        {
            column(Id; Id) { }
        }
    }
}
