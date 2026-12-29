// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/queryinstance-topnumberofrows-method
// Scope: in-scope
// Fixtures used: Assert; own tables 87772, 87773, 87776 and 87777, queries 87770 to 87780, codeunit 87781
// local object: a FlowField column of a data item with a DataItemTableFilter, its filters, the row limit and the join type are what is under test
// Probe (al-runner issue 6924): BC computes the FlowField per row and then applies the filter on the column. QueryTableFilterFlowField.al holds
//   one-value SetRange on a chain of data items; here: two-value SetRange, SetFilter, a blank SetFilter, TopNumberOfRows, the join type above.
// Cells: a row is <parent>:<header>=<value> or <parent>=<value>. Parent PX points to a header that the table filter drops.
//   NoTop: no TopNumberOfRows property. Top2: the property is 2. RunNone, Run1, Run2, Run99: the TopNumberOfRows call before Open.
//   Join: SqlJoinType of the parent data item, above the filtered one: none, InnerJoin, LeftOuterJoin.
// Not measured here: a static ColumnFilter, max, sum, lookup, average and their negated forms, a query without a parent data item.
// BC versions: 27, 28, 29

table 87776 "QFTJGrand"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 87777 "QFTJParent"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Header No."; Code[10]) { }
        field(3; "Grand No."; Code[10]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 87772 "QFTJLine"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Header No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "Header No.", "Line No.") { Clustered = true; } }
}

table 87773 "QFTJHeader"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Type; Option) { OptionMembers = A,B; }
        field(11; MinV; Decimal) { FieldClass = FlowField; CalcFormula = min("QFTJLine".Amount where("Header No." = field("No."))); }
        field(13; CntV; Integer) { FieldClass = FlowField; CalcFormula = count("QFTJLine" where("Header No." = field("No."))); }
        field(14; ExV; Boolean) { FieldClass = FlowField; CalcFormula = exist("QFTJLine" where("Header No." = field("No."))); }
        field(21; NMin; Decimal) { FieldClass = FlowField; CalcFormula = - min("QFTJLine".Amount where("Header No." = field("No."))); }
        field(23; NCnt; Integer) { FieldClass = FlowField; CalcFormula = - count("QFTJLine" where("Header No." = field("No."))); }
        field(24; NEx; Boolean) { FieldClass = FlowField; CalcFormula = - exist("QFTJLine" where("Header No." = field("No."))); }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

query 87770 "QFTJT MinV"
{
    OrderBy = ascending(P);
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(V; MinV) { }
            }
        }
    }
}

query 87771 "QFTJT CntV"
{
    OrderBy = ascending(P);
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(V; CntV) { }
            }
        }
    }
}

query 87772 "QFTJT ExV"
{
    OrderBy = ascending(P);
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(V; ExV) { }
            }
        }
    }
}

query 87773 "QFTJP MinV"
{
    OrderBy = ascending(P);
    TopNumberOfRows = 2;
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(V; MinV) { }
            }
        }
    }
}

query 87774 "QFTJP CntV"
{
    OrderBy = ascending(P);
    TopNumberOfRows = 2;
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(V; CntV) { }
            }
        }
    }
}

query 87775 "QFTJP ExV"
{
    OrderBy = ascending(P);
    TopNumberOfRows = 2;
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(V; ExV) { }
            }
        }
    }
}

query 87776 "QFTJNeg Min"
{
    OrderBy = ascending(P);
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(NMin; NMin) { }
            }
        }
    }
}

query 87777 "QFTJNeg"
{
    OrderBy = ascending(P);
    elements
    {
        dataitem(Par; "QFTJParent")
        {
            column(P; "No.") { }
            dataitem(Hdr; "QFTJHeader")
            {
                DataItemLink = "No." = Par."Header No.";
                DataItemTableFilter = Type = const(A);
                column(H; "No.") { }
                column(NCnt; NCnt) { }
                column(NEx; NEx) { }
            }
        }
    }
}

query 87778 "QFTJJ Default"
{
    OrderBy = ascending(G), ascending(P);
    elements
    {
        dataitem(Grand; "QFTJGrand")
        {
            column(G; "No.") { }
            dataitem(Par; "QFTJParent")
            {
                DataItemLink = "Grand No." = Grand."No.";
                column(P; "No.") { }
                dataitem(Hdr; "QFTJHeader")
                {
                    DataItemLink = "No." = Par."Header No.";
                    DataItemTableFilter = Type = const(A);
                    column(H; "No.") { }
                    column(MinV; MinV) { }
                    column(CntV; CntV) { }
                    column(ExV; ExV) { }
                }
            }
        }
    }
}

query 87779 "QFTJJ Inner"
{
    OrderBy = ascending(G), ascending(P);
    elements
    {
        dataitem(Grand; "QFTJGrand")
        {
            column(G; "No.") { }
            dataitem(Par; "QFTJParent")
            {
                DataItemLink = "Grand No." = Grand."No.";
                SqlJoinType = InnerJoin;
                column(P; "No.") { }
                dataitem(Hdr; "QFTJHeader")
                {
                    DataItemLink = "No." = Par."Header No.";
                    DataItemTableFilter = Type = const(A);
                    column(H; "No.") { }
                    column(MinV; MinV) { }
                    column(CntV; CntV) { }
                    column(ExV; ExV) { }
                }
            }
        }
    }
}

query 87780 "QFTJJ Left"
{
    OrderBy = ascending(G), ascending(P);
    elements
    {
        dataitem(Grand; "QFTJGrand")
        {
            column(G; "No.") { }
            dataitem(Par; "QFTJParent")
            {
                DataItemLink = "Grand No." = Grand."No.";
                SqlJoinType = LeftOuterJoin;
                column(P; "No.") { }
                dataitem(Hdr; "QFTJHeader")
                {
                    DataItemLink = "No." = Par."Header No.";
                    DataItemTableFilter = Type = const(A);
                    column(H; "No.") { }
                    column(MinV; MinV) { }
                    column(CntV; CntV) { }
                    column(ExV; ExV) { }
                }
            }
        }
    }
}

codeunit 87781 "QFTJ Filter Top Join Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Query_FlowFieldColumn_Min_NoTop_RunNone_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 P2=3 P3=0 P4=0 ', TopMin(false, 0, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(false, 0, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 P4=0 ', TopMin(false, 0, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(false, 0, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(false, 0, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 P2=3 P3=0 P4=0 ', TopMin(false, 0, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_NoTop_Run1_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 ', TopMin(false, 1, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(false, 1, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopMin(false, 1, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 ', TopMin(false, 1, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(false, 1, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 ', TopMin(false, 1, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_NoTop_Run2_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 P2=3 ', TopMin(false, 2, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(false, 2, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 P4=0 ', TopMin(false, 2, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(false, 2, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(false, 2, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(false, 2, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_NoTop_Run99_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 P2=3 P3=0 P4=0 ', TopMin(false, 99, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(false, 99, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 P4=0 ', TopMin(false, 99, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(false, 99, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(false, 99, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 P2=3 P3=0 P4=0 ', TopMin(false, 99, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_Top2_RunNone_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 0, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(true, 0, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 P4=0 ', TopMin(true, 0, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 0, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(true, 0, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 0, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_Top2_Run1_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 ', TopMin(true, 1, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(true, 1, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopMin(true, 1, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 ', TopMin(true, 1, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(true, 1, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 ', TopMin(true, 1, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_Top2_Run2_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 2, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(true, 2, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 P4=0 ', TopMin(true, 2, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 2, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(true, 2, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 2, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Min_Top2_Run99_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=1 P2=3 P3=0 P4=0 ', TopMin(true, 99, 0), 'no filter');
        Assert.AreEqual('P1=1 ', TopMin(true, 99, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 P4=0 ', TopMin(true, 99, 2), 'SetRange zero value');
        Assert.AreEqual('P1=1 P2=3 ', TopMin(true, 99, 3), 'SetRange two values');
        Assert.AreEqual('P1=1 ', TopMin(true, 99, 4), 'SetFilter expression');
        Assert.AreEqual('P1=1 P2=3 P3=0 P4=0 ', TopMin(true, 99, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_NoTop_RunNone_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 P2=1 P3=0 P4=1 ', TopCnt(false, 0, 0), 'no filter');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(false, 0, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(false, 0, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 P2=1 P4=1 ', TopCnt(false, 0, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(false, 0, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 P2=1 P3=0 P4=1 ', TopCnt(false, 0, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_NoTop_Run1_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 ', TopCnt(false, 1, 0), 'no filter');
        Assert.AreEqual('P2=1 ', TopCnt(false, 1, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(false, 1, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 ', TopCnt(false, 1, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 ', TopCnt(false, 1, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 ', TopCnt(false, 1, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_NoTop_Run2_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(false, 2, 0), 'no filter');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(false, 2, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(false, 2, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(false, 2, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(false, 2, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(false, 2, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_NoTop_Run99_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 P2=1 P3=0 P4=1 ', TopCnt(false, 99, 0), 'no filter');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(false, 99, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(false, 99, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 P2=1 P4=1 ', TopCnt(false, 99, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(false, 99, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 P2=1 P3=0 P4=1 ', TopCnt(false, 99, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_Top2_RunNone_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(true, 0, 0), 'no filter');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(true, 0, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(true, 0, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(true, 0, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(true, 0, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(true, 0, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_Top2_Run1_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 ', TopCnt(true, 1, 0), 'no filter');
        Assert.AreEqual('P2=1 ', TopCnt(true, 1, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(true, 1, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 ', TopCnt(true, 1, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 ', TopCnt(true, 1, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 ', TopCnt(true, 1, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_Top2_Run2_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(true, 2, 0), 'no filter');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(true, 2, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(true, 2, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(true, 2, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(true, 2, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 P2=1 ', TopCnt(true, 2, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Count_Top2_Run99_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=2 P2=1 P3=0 P4=1 ', TopCnt(true, 99, 0), 'no filter');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(true, 99, 1), 'SetRange one value');
        Assert.AreEqual('P3=0 ', TopCnt(true, 99, 2), 'SetRange zero value');
        Assert.AreEqual('P1=2 P2=1 P4=1 ', TopCnt(true, 99, 3), 'SetRange two values');
        Assert.AreEqual('P2=1 P4=1 ', TopCnt(true, 99, 4), 'SetFilter expression');
        Assert.AreEqual('P1=2 P2=1 P3=0 P4=1 ', TopCnt(true, 99, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_NoTop_RunNone_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(false, 0, 0), 'no filter');
        Assert.AreEqual('P1=true P2=true P4=true ', TopEx(false, 0, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(false, 0, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(false, 0, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(false, 0, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(false, 0, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_NoTop_Run1_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true ', TopEx(false, 1, 0), 'no filter');
        Assert.AreEqual('P1=true ', TopEx(false, 1, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(false, 1, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true ', TopEx(false, 1, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(false, 1, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true ', TopEx(false, 1, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_NoTop_Run2_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true P2=true ', TopEx(false, 2, 0), 'no filter');
        Assert.AreEqual('P1=true P2=true ', TopEx(false, 2, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(false, 2, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true P2=true ', TopEx(false, 2, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(false, 2, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true P2=true ', TopEx(false, 2, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_NoTop_Run99_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(false, 99, 0), 'no filter');
        Assert.AreEqual('P1=true P2=true P4=true ', TopEx(false, 99, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(false, 99, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(false, 99, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(false, 99, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(false, 99, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_Top2_RunNone_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 0, 0), 'no filter');
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 0, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(true, 0, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 0, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(true, 0, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 0, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_Top2_Run1_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true ', TopEx(true, 1, 0), 'no filter');
        Assert.AreEqual('P1=true ', TopEx(true, 1, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(true, 1, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true ', TopEx(true, 1, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(true, 1, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true ', TopEx(true, 1, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_Top2_Run2_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 2, 0), 'no filter');
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 2, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(true, 2, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 2, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(true, 2, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true P2=true ', TopEx(true, 2, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_Exist_Top2_Run99_Cells()
    begin
        Seed();
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(true, 99, 0), 'no filter');
        Assert.AreEqual('P1=true P2=true P4=true ', TopEx(true, 99, 1), 'SetRange one value');
        Assert.AreEqual('P3=false ', TopEx(true, 99, 2), 'SetRange zero value');
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(true, 99, 3), 'SetRange two values');
        Assert.AreEqual('P3=false ', TopEx(true, 99, 4), 'SetFilter expression');
        Assert.AreEqual('P1=true P2=true P3=false P4=true ', TopEx(true, 99, 5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_NegMin_Cells()
    begin
        Seed();
        Assert.AreEqual('P1:H1=-1 P2:H2=-3 P3:H3=0 P4:H4=0 ', NegMin(0), 'no filter');
        Assert.AreEqual('P1:H1=-1 ', NegMin(1), 'SetRange one value');
        Assert.AreEqual('P3:H3=0 P4:H4=0 ', NegMin(2), 'SetRange zero value');
        Assert.AreEqual('P1:H1=-1 P2:H2=-3 ', NegMin(3), 'SetRange two values');
        Assert.AreEqual('P1:H1=-1 ', NegMin(4), 'SetFilter expression');
        Assert.AreEqual('P1:H1=-1 P2:H2=-3 P3:H3=0 P4:H4=0 ', NegMin(5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_NegCount_Cells()
    begin
        Seed();
        Assert.AreEqual('P1:H1=-2 P2:H2=-1 P3:H3=0 P4:H4=-1 ', NegCnt(0), 'no filter');
        Assert.AreEqual('P2:H2=-1 P4:H4=-1 ', NegCnt(1), 'SetRange one value');
        Assert.AreEqual('P3:H3=0 ', NegCnt(2), 'SetRange zero value');
        Assert.AreEqual('P1:H1=-2 P2:H2=-1 P4:H4=-1 ', NegCnt(3), 'SetRange two values');
        Assert.AreEqual('P2:H2=-1 P4:H4=-1 ', NegCnt(4), 'SetFilter expression');
        Assert.AreEqual('P1:H1=-2 P2:H2=-1 P3:H3=0 P4:H4=-1 ', NegCnt(5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_NegExist_Cells()
    begin
        Seed();
        Assert.AreEqual('P1:H1=false P2:H2=false P3:H3=true P4:H4=false ', NegEx(0), 'no filter');
        Assert.AreEqual('P3:H3=true ', NegEx(1), 'SetRange one value');
        Assert.AreEqual('P1:H1=false P2:H2=false P4:H4=false ', NegEx(2), 'SetRange zero value');
        Assert.AreEqual('P1:H1=false P2:H2=false P3:H3=true P4:H4=false ', NegEx(3), 'SetRange two values');
        Assert.AreEqual('P1:H1=false P2:H2=false P4:H4=false ', NegEx(4), 'SetFilter expression');
        Assert.AreEqual('P1:H1=false P2:H2=false P3:H3=true P4:H4=false ', NegEx(5), 'SetFilter blank');
    end;

    [Test]
    procedure Query_FlowFieldColumn_JoinAbove_Default_Cells()
    begin
        Seed();
        Assert.AreEqual('G1/P1:H1=1,2,true G1/P2:H2=3,1,true G1/P3:H3=0,0,false G1/P4:H4=0,1,true ', Join(1, 0, 0), 'no filter');
        Assert.AreEqual('G1/P1:H1=1,2,true ', Join(1, 1, 1), 'min 1');
        Assert.AreEqual('G1/P3:H3=0,0,false G1/P4:H4=0,1,true ', Join(1, 1, 2), 'min 0');
        Assert.AreEqual('G1/P2:H2=3,1,true G1/P4:H4=0,1,true ', Join(1, 3, 1), 'count 1');
        Assert.AreEqual('G1/P3:H3=0,0,false ', Join(1, 3, 2), 'count 0');
        Assert.AreEqual('G1/P1:H1=1,2,true G1/P2:H2=3,1,true G1/P4:H4=0,1,true ', Join(1, 4, 1), 'exist true');
        Assert.AreEqual('G1/P3:H3=0,0,false ', Join(1, 4, 2), 'exist false');
    end;

    [Test]
    procedure Query_FlowFieldColumn_JoinAbove_Inner_Cells()
    begin
        Seed();
        Assert.AreEqual('G1/P1:H1=1,2,true G1/P2:H2=3,1,true G1/P3:H3=0,0,false G1/P4:H4=0,1,true ', Join(2, 0, 0), 'no filter');
        Assert.AreEqual('G1/P1:H1=1,2,true ', Join(2, 1, 1), 'min 1');
        Assert.AreEqual('G1/P3:H3=0,0,false G1/P4:H4=0,1,true ', Join(2, 1, 2), 'min 0');
        Assert.AreEqual('G1/P2:H2=3,1,true G1/P4:H4=0,1,true ', Join(2, 3, 1), 'count 1');
        Assert.AreEqual('G1/P3:H3=0,0,false ', Join(2, 3, 2), 'count 0');
        Assert.AreEqual('G1/P1:H1=1,2,true G1/P2:H2=3,1,true G1/P4:H4=0,1,true ', Join(2, 4, 1), 'exist true');
        Assert.AreEqual('G1/P3:H3=0,0,false ', Join(2, 4, 2), 'exist false');
    end;

    [Test]
    procedure Query_FlowFieldColumn_JoinAbove_LeftOuter_Cells()
    begin
        Seed();
        Assert.AreEqual('G1/P1:H1=1,2,true G1/P2:H2=3,1,true G1/P3:H3=0,0,false G1/P4:H4=0,1,true ', Join(3, 0, 0), 'no filter');
        Assert.AreEqual('G1/P1:H1=1,2,true ', Join(3, 1, 1), 'min 1');
        Assert.AreEqual('G1/P3:H3=0,0,false G1/P4:H4=0,1,true ', Join(3, 1, 2), 'min 0');
        Assert.AreEqual('G1/P2:H2=3,1,true G1/P4:H4=0,1,true ', Join(3, 3, 1), 'count 1');
        Assert.AreEqual('G1/P3:H3=0,0,false ', Join(3, 3, 2), 'count 0');
        Assert.AreEqual('G1/P1:H1=1,2,true G1/P2:H2=3,1,true G1/P4:H4=0,1,true ', Join(3, 4, 1), 'exist true');
        Assert.AreEqual('G1/P3:H3=0,0,false ', Join(3, 4, 2), 'exist false');
    end;

    local procedure Seed()
    var
        G: Record "QFTJGrand";
        P: Record "QFTJParent";
        H: Record "QFTJHeader";
        L: Record "QFTJLine";
    begin
        G.DeleteAll();
        P.DeleteAll();
        H.DeleteAll();
        L.DeleteAll();
        G."No." := 'G1';
        G.Insert();
        G."No." := 'G2';
        G.Insert();
        AddParent('P1', 'H1');
        AddParent('P2', 'H2');
        AddParent('P3', 'H3');
        AddParent('P4', 'H4');
        AddParent('P9', 'H9');
        AddParent('PX', 'X1');
        AddHeader('H1', 0);
        AddHeader('H2', 0);
        AddHeader('H3', 0);
        AddHeader('H4', 0);
        AddHeader('X1', 1);
        AddLine('H1', 1, 1);
        AddLine('H1', 2, 5);
        AddLine('H2', 1, 3);
        AddLine('H4', 1, 0);
        AddLine('X1', 1, 7);
    end;

    local procedure AddParent(No: Code[10]; HeaderNo: Code[10])
    var
        P: Record "QFTJParent";
    begin
        P."No." := No;
        P."Header No." := HeaderNo;
        P."Grand No." := 'G1';
        P.Insert();
    end;

    local procedure AddHeader(No: Code[10]; T: Integer)
    var
        H: Record "QFTJHeader";
    begin
        H."No." := No;
        H.Type := T;
        H.Insert();
    end;

    local procedure AddLine(No: Code[10]; LineNo: Integer; Amount: Decimal)
    var
        L: Record "QFTJLine";
    begin
        L."Header No." := No;
        L."Line No." := LineNo;
        L.Amount := Amount;
        L.Insert();
    end;

    local procedure F(V: Variant): Text
    begin
        exit(Format(V, 0, 9));
    end;

    // Flt: 0 none, 1 one value, 2 zero value, 3 two values, 4 expression, 5 blank. T: run-time TopNumberOfRows, 0 = no call.
    local procedure TopMin(Prop: Boolean; T: Integer; Flt: Integer): Text
    var
        Q: Query "QFTJT MinV";
        Z: Query "QFTJP MinV";
        R: Text;
    begin
        if Prop then begin
            case Flt of
                1: Z.SetRange(V, 1);
                2: Z.SetRange(V, 0);
                3: Z.SetRange(V, 1, 3);
                4: Z.SetFilter(V, '>0&<>3');
                5: Z.SetFilter(V, '');
            end;
            if T <> 0 then
                Z.TopNumberOfRows(T);
            Z.Open();
            while Z.Read() do
                R += Z.P + '=' + F(Z.V) + ' ';
        end else begin
            case Flt of
                1: Q.SetRange(V, 1);
                2: Q.SetRange(V, 0);
                3: Q.SetRange(V, 1, 3);
                4: Q.SetFilter(V, '>0&<>3');
                5: Q.SetFilter(V, '');
            end;
            if T <> 0 then
                Q.TopNumberOfRows(T);
            Q.Open();
            while Q.Read() do
                R += Q.P + '=' + F(Q.V) + ' ';
        end;
        exit(R);
    end;

    local procedure TopCnt(Prop: Boolean; T: Integer; Flt: Integer): Text
    var
        Q: Query "QFTJT CntV";
        Z: Query "QFTJP CntV";
        R: Text;
    begin
        if Prop then begin
            case Flt of
                1: Z.SetRange(V, 1);
                2: Z.SetRange(V, 0);
                3: Z.SetRange(V, 1, 2);
                4: Z.SetFilter(V, '>0&<>2');
                5: Z.SetFilter(V, '');
            end;
            if T <> 0 then
                Z.TopNumberOfRows(T);
            Z.Open();
            while Z.Read() do
                R += Z.P + '=' + F(Z.V) + ' ';
        end else begin
            case Flt of
                1: Q.SetRange(V, 1);
                2: Q.SetRange(V, 0);
                3: Q.SetRange(V, 1, 2);
                4: Q.SetFilter(V, '>0&<>2');
                5: Q.SetFilter(V, '');
            end;
            if T <> 0 then
                Q.TopNumberOfRows(T);
            Q.Open();
            while Q.Read() do
                R += Q.P + '=' + F(Q.V) + ' ';
        end;
        exit(R);
    end;

    local procedure TopEx(Prop: Boolean; T: Integer; Flt: Integer): Text
    var
        Q: Query "QFTJT ExV";
        Z: Query "QFTJP ExV";
        R: Text;
    begin
        if Prop then begin
            case Flt of
                1: Z.SetRange(V, true);
                2: Z.SetRange(V, false);
                3: Z.SetRange(V, false, true);
                4: Z.SetFilter(V, '<>%1', true);
                5: Z.SetFilter(V, '');
            end;
            if T <> 0 then
                Z.TopNumberOfRows(T);
            Z.Open();
            while Z.Read() do
                R += Z.P + '=' + F(Z.V) + ' ';
        end else begin
            case Flt of
                1: Q.SetRange(V, true);
                2: Q.SetRange(V, false);
                3: Q.SetRange(V, false, true);
                4: Q.SetFilter(V, '<>%1', true);
                5: Q.SetFilter(V, '');
            end;
            if T <> 0 then
                Q.TopNumberOfRows(T);
            Q.Open();
            while Q.Read() do
                R += Q.P + '=' + F(Q.V) + ' ';
        end;
        exit(R);
    end;

    local procedure NegMin(Flt: Integer): Text
    var
        Q: Query "QFTJNeg Min";
        R: Text;
    begin
        case Flt of
            1: Q.SetRange(NMin, -1);
            2: Q.SetRange(NMin, 0);
            3: Q.SetRange(NMin, -3, -1);
            4: Q.SetFilter(NMin, '<0&<>-3');
            5: Q.SetFilter(NMin, '');
        end;
        Q.Open();
        while Q.Read() do
            R += Q.P + ':' + Q.H + '=' + F(Q.NMin) + ' ';
        exit(R);
    end;

    local procedure NegCnt(Flt: Integer): Text
    var
        Q: Query "QFTJNeg";
        R: Text;
    begin
        case Flt of
            1: Q.SetRange(NCnt, -1);
            2: Q.SetRange(NCnt, 0);
            3: Q.SetRange(NCnt, -2, -1);
            4: Q.SetFilter(NCnt, '<0&<>-2');
            5: Q.SetFilter(NCnt, '');
        end;
        Q.Open();
        while Q.Read() do
            R += Q.P + ':' + Q.H + '=' + F(Q.NCnt) + ' ';
        exit(R);
    end;

    local procedure NegEx(Flt: Integer): Text
    var
        Q: Query "QFTJNeg";
        R: Text;
    begin
        case Flt of
            1: Q.SetRange(NEx, true);
            2: Q.SetRange(NEx, false);
            3: Q.SetRange(NEx, false, true);
            4: Q.SetFilter(NEx, '<>%1', true);
            5: Q.SetFilter(NEx, '');
        end;
        Q.Open();
        while Q.Read() do
            R += Q.P + ':' + Q.H + '=' + F(Q.NEx) + ' ';
        exit(R);
    end;

    // J: 1 no SqlJoinType, 2 InnerJoin, 3 LeftOuterJoin. Col: 1 min, 3 count, 4 exist. Flt: 1 one value, 2 zero value.
    local procedure Join(J: Integer; Col: Integer; Flt: Integer): Text
    var
        A: Query "QFTJJ Default";
        B: Query "QFTJJ Inner";
        C: Query "QFTJJ Left";
        R: Text;
    begin
        case J of
            1:
                begin
                    case Col * 10 + Flt of
                        11: A.SetRange(MinV, 1);
                        12: A.SetRange(MinV, 0);
                        31: A.SetRange(CntV, 1);
                        32: A.SetRange(CntV, 0);
                        41: A.SetRange(ExV, true);
                        42: A.SetRange(ExV, false);
                    end;
                    A.Open();
                    while A.Read() do
                        R += A.G + '/' + A.P + ':' + A.H + '=' + F(A.MinV) + ',' + F(A.CntV) + ',' + F(A.ExV) + ' ';
                end;
            2:
                begin
                    case Col * 10 + Flt of
                        11: B.SetRange(MinV, 1);
                        12: B.SetRange(MinV, 0);
                        31: B.SetRange(CntV, 1);
                        32: B.SetRange(CntV, 0);
                        41: B.SetRange(ExV, true);
                        42: B.SetRange(ExV, false);
                    end;
                    B.Open();
                    while B.Read() do
                        R += B.G + '/' + B.P + ':' + B.H + '=' + F(B.MinV) + ',' + F(B.CntV) + ',' + F(B.ExV) + ' ';
                end;
            3:
                begin
                    case Col * 10 + Flt of
                        11: C.SetRange(MinV, 1);
                        12: C.SetRange(MinV, 0);
                        31: C.SetRange(CntV, 1);
                        32: C.SetRange(CntV, 0);
                        41: C.SetRange(ExV, true);
                        42: C.SetRange(ExV, false);
                    end;
                    C.Open();
                    while C.Read() do
                        R += C.G + '/' + C.P + ':' + C.H + '=' + F(C.MinV) + ',' + F(C.CntV) + ',' + F(C.ExV) + ' ';
                end;
        end;
        exit(R);
    end;
}
