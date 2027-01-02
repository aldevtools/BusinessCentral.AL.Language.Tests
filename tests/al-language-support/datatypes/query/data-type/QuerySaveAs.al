table 71921 "LT P160 QRow"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50]) { }
        field(3; Amt; Decimal) { }
        field(4; D; Date) { }
        field(5; Flag; Boolean) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

query 71922 "LT P160 QSave"
{
    QueryType = Normal;
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Rows; "LT P160 QRow")
        {
            column(Id; Id) { }
            column(Name; Name) { }
            column(Amt; Amt) { }
            column(D; D) { }
            column(Flag; Flag) { }
        }
    }
}
