// Fixtures for QtsTrailingSpace.Codeunit.al: how a query groups and sorts text with trailing spaces.
// local object: the tables' Text and Code fields and the queries' grouping, totals and OrderBy are the shape under test.

table 88650 "QTS Row"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; G; Text[20]) { }
        field(3; C; Code[20]) { }
        field(4; G2; Text[20]) { }
        field(5; Amt; Integer) { }
        field(6; HdrNo; Integer) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

table 88651 "QTS Header"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Descr; Text[20]) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

query 88652 "QTS Group Text"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(G; G) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
            column(MinAmt; Amt) { Method = Min; }
            column(MaxAmt; Amt) { Method = Max; }
            column(AvgAmt; Amt) { Method = Average; }
        }
    }
}

query 88653 "QTS Group Code"
{
    OrderBy = ascending(C);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(C; C) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88654 "QTS Group Two"
{
    OrderBy = ascending(G), ascending(G2);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(G; G) { }
            column(G2; G2) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88655 "QTS Group Joined"
{
    OrderBy = ascending(Descr);
    elements
    {
        dataitem(L; "QTS Row")
        {
            column(SumAmt; Amt) { Method = Sum; }
            dataitem(H; "QTS Header")
            {
                DataItemLink = No = L.HdrNo;
                SqlJoinType = InnerJoin;
                column(Descr; Descr) { }
                column(Cnt) { Method = Count; }
            }
        }
    }
}

query 88656 "QTS Sort Text Amt"
{
    OrderBy = ascending(G), ascending(Amt);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(G; G) { }
            column(No; No) { }
            column(Amt; Amt) { }
        }
    }
}
