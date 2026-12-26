// Fixtures for QtsTrailingSpace.Codeunit.al and QtsTrailingSpaceFilter.Codeunit.al: how a query groups, sorts and
// filters text with trailing spaces.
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
        field(7; D; Date) { }
        field(8; Heads; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("QTS Header" where(No = field(HdrNo)));
        }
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

table 88652 "QTS Relation"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Star; Integer) { TableRelation = "QTS Row".No where(G = filter('*A')); }
        field(3; Plain; Integer) { TableRelation = "QTS Row".No where(G = filter('A')); }
        field(4; TwoChars; Integer) { TableRelation = "QTS Row".No where(G = filter('??')); }
        field(5; Constant; Integer) { TableRelation = "QTS Row".No where(G = const('A')); }
        field(6; "Ends A"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("QTS Row" where(G = filter('*A')));
        }
        field(7; "G Filter"; Text[20]) { FieldClass = FlowFilter; }
        field(8; "Flow Filtered"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("QTS Row" where(G = field("G Filter")));
        }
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

query 88658 "QTS Group Num Text"
{
    OrderBy = ascending(HdrNo), ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(HdrNo; HdrNo) { }
            column(G; G) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88659 "QTS Group Date Text"
{
    OrderBy = ascending(D), ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(D; D) { }
            column(G; G) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88660 "QTS Num Text"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(No; No) { }
            column(HdrNo; HdrNo) { }
            column(G; G) { }
        }
    }
}

query 88663 "QTS Join Inner"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(L; "QTS Row")
        {
            column(No; No) { }
            column(G; G) { }
            dataitem(H; "QTS Header")
            {
                DataItemLink = No = L.HdrNo;
                SqlJoinType = InnerJoin;
                column(Descr; Descr) { }
            }
        }
    }
}

query 88664 "QTS Join Left"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(L; "QTS Row")
        {
            column(No; No) { }
            column(G; G) { }
            dataitem(H; "QTS Header")
            {
                DataItemLink = No = L.HdrNo;
                SqlJoinType = LeftOuterJoin;
                column(Descr; Descr) { }
            }
        }
    }
}

query 88665 "QTS Col Filter Wild"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(No; No) { }
            column(G; G) { ColumnFilter = G = filter('*A'); }
        }
    }
}

query 88666 "QTS Col Filter Plain"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(No; No) { }
            column(G; G) { ColumnFilter = G = filter('A'); }
        }
    }
}

query 88667 "QTS Item Filter Wild"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            DataItemTableFilter = G = filter('*A');
            column(No; No) { }
            column(G; G) { }
        }
    }
}

query 88668 "QTS Item Filter Plain"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            DataItemTableFilter = G = filter('A');
            column(No; No) { }
            column(G; G) { }
        }
    }
}

query 88669 "QTS Filter Element"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(No; No) { }
            filter(GF; G) { }
        }
    }
}

query 88670 "QTS Col Filter Grouped"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(G; G) { ColumnFilter = G = filter('*A'); }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88671 "QTS Item Filter Grouped"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            DataItemTableFilter = G = filter('*A');
            column(G; G) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88672 "QTS Code Text"
{
    OrderBy = ascending(No);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(No; No) { }
            column(C; C) { }
            column(G; G) { }
        }
    }
}

query 88673 "QTS Elem Grouped"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(G; G) { }
            filter(GF; G) { }
            column(Cnt) { Method = Count; }
            column(SumAmt; Amt) { Method = Sum; }
        }
    }
}

query 88674 "QTS Group Parent"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(L; "QTS Row")
        {
            column(G; G) { }
            dataitem(H; "QTS Header")
            {
                DataItemLink = No = L.HdrNo;
                SqlJoinType = InnerJoin;
                column(Cnt) { Method = Count; }
            }
        }
    }
}

query 88675 "QTS Group Two Items"
{
    OrderBy = ascending(Descr, G);
    elements
    {
        dataitem(H; "QTS Header")
        {
            column(Descr; Descr) { }
            dataitem(L; "QTS Row")
            {
                DataItemLink = HdrNo = H.No;
                SqlJoinType = InnerJoin;
                column(G; G) { }
                column(Cnt) { Method = Count; }
            }
        }
    }
}

query 88676 "QTS Group FlowField"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(S; "QTS Row")
        {
            column(G; G) { }
            column(Heads; Heads) { }
            column(Cnt) { Method = Count; }
        }
    }
}
