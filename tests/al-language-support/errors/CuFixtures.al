table 85300 "LT CU Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        if Name = 'commit-in-oninsert' then
            Commit();
    end;

    trigger OnModify()
    begin
        if Name = 'commit-in-onmodify' then
            Commit();
    end;
}
