// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-columnfilter-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table "LT QAW Line" (75081, objects/query/properties/orderby/QueryAggregatedWriteInLoop.al);
//   ALT Parent (60004), ALT Child (60005); own queries 75098-75101 and 71222-71228, test codeunit 75102
// local object: the ColumnFilter and DataItemTableFilter properties of the queries are what is under test
// Probe (observe only): al-runner issue 5199. TestQueryColumnFilter.al pins the rows of a query with a static ColumnFilter. This probe asks what
//   GetFilter(column) and GetFilters() answer for
//     a column with ColumnFilter = const, a column with ColumnFilter = filter(expression), a filter() element with a ColumnFilter,
//     a Count column with a ColumnFilter, and a data item with DataItemTableFilter on a field that is also a column,
//   on a fresh variable, after Open, after Read, after Close, after SetRange on another column, after SetFilter and SetRange on the column
//   itself (does the runtime filter replace the static one or add to it), and after the runtime filter is removed again.
//   Each step is observed as: GetFilter of the column, GetFilters, and the rows the query returns then.
//   Rows: header H1 lines 10, 20, 30 of contact C1; line 40 of contact C2; header H2 line 10 of contact C1. Kind is 1 for all but line 30 (kind 2).
// Area of the Query_SetRangeOrBlankSetFilter_* and Query_RepeatedSetRangeOrBlankSetFilter_* tests (queries 71222-71228, over "LT QAW Line", ALT Parent (60004) and ALT Child (60005)), written against a local BC 28.5.54976.60419 service tier: what removes a static ColumnFilter. On a fresh
//   variable each: SetRange(Column) alone, Clear of the variable after it, SetFilter(Column, '') alone, both after a SetFilter with a value, SetRange(Column) after a SetRange with a value, and SetRange(Column)
//   with a filter on another column, and each of the two calls after itself and after the other, for a Code, Integer, Decimal, Text, Sum, Count and FlowField column and an Integer filter() element, for a column of a data item with a
//   DataItemTableFilter, and for a column of either data item of an inner and a left outer join. Each step is observed as GetFilter of the column, GetFilters and the rows.
//   Facts: SetRange(Column) and SetFilter(Column, '') each take the static ColumnFilter away, with or without a runtime filter set before: GetFilter is
//   blank, GetFilters no longer lists the column, and the rows it kept out come back. The ColumnFilter of another column and the DataItemTableFilter still
//   apply. Clear of the variable brings the ColumnFilter back.
//   GetFilters names the FlowField column "Total" (source field "Child Amount", the sum of ALT Child's Amount) "Amount", with and without a static ColumnFilter.
// Area of the other Query_* tests at the end (queries 71229-71232 too), same service tier. Facts:
//   - SetRange(Column, From, To) replaces the ColumnFilter as one value does, and SetRange(Column) after it leaves no filter.
//   - A column and a filter() element over the same field have a filter each: both apply, and a call on one leaves the other as it is.
//   - Left outer join: the filter of a child column also decides about a parent without a child, which counts as 0: it comes back with no filter or >=0, not with >1 or <0. A parent
//     whose only child fails the filter does not come back.
//   - GetFilters lists columns in the order of the query, the parent's before the child's, whatever the order of the calls (inner and left outer join, one data item).
//   - A filter() element, wherever it is declared, stands before every column but the first one of the query. Between the filter() elements and that first column the order of the
//     calls decides: a call that sets one of them moves it behind the others, also when it was set before. The static ColumnFilters start in declaration order. Measured in one data item only.
//   - SetRange(Column) on an open query changes GetFilter at once; the next Read fails (code Query) until Open is called, and Open then gives all rows. After Close it works as on a fresh variable.
//   - SaveAsCsv of the query variable writes the rows the changed filters leave.
//   - Query_EachFilterForm_* (28.5.54976.60484): SetRange with one or two values and SetFilter with text or placeholders each replace the ColumnFilter, and SetRange(Column) after any of them
//     leaves no filter. GetFilter prints placeholders filled in (%1|%2 as C1|C2) and puts a value that holds an operator in quotes ('C1|C2').
//     Left outer join: a parent without a child comes back exactly with the forms that accept 0 (0, 0..20, 0|50), not with 5|50 or >5.
// BC versions: 27, 28, 29

query 75098 "LT QCF Column Const"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.") { }
            column(ContactNo; "Contact No.")
            {
                ColumnFilter = ContactNo = const('C1');
            }
        }
    }
}

query 75099 "LT QCF Column Expr"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.")
            {
                ColumnFilter = LineNo = filter(> 10 & < 40);
            }
            column(ContactNo; "Contact No.") { }
            filter(KindF; Kind)
            {
                ColumnFilter = KindF = const(1);
            }
        }
    }
}

query 75100 "LT QCF Table Filter"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            DataItemTableFilter = "Contact No." = const('C1');
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.") { }
            column(ContactNo; "Contact No.") { }
        }
    }
}

query 75101 "LT QCF Count Filter"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(Qty)
            {
                Method = Count;
                ColumnFilter = Qty = filter(> 1);
            }
        }
    }
}

query 71222 "LT QCF Decimal Filter"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.") { }
            column(Amt; Amount)
            {
                ColumnFilter = Amt = filter(> 10);
            }
        }
    }
}

query 71223 "LT QCF Text Filter"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.") { }
            column(Descr; "Error Description")
            {
                ColumnFilter = Descr = const('red');
            }
        }
    }
}

query 71224 "LT QCF Sum Filter"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(SumAmt; Amount)
            {
                Method = Sum;
                ColumnFilter = SumAmt = filter(> 60);
            }
        }
    }
}

query 71225 "LT QCF Both Filters"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            DataItemTableFilter = Kind = const(1);
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.") { }
            column(Amt; Amount)
            {
                ColumnFilter = Amt = filter(> 10);
            }
        }
    }
}

query 71226 "LT QCF FlowField Filter"
{
    QueryType = Normal;
    OrderBy = ascending(ParentNo);

    elements
    {
        dataitem(P; "ALT Parent")
        {
            column(ParentNo; "Entry No.") { }
            column(Total; "Child Amount")
            {
                ColumnFilter = Total = filter(> 60);
            }
        }
    }
}

query 71227 "LT QCF Inner Join"
{
    QueryType = Normal;
    OrderBy = ascending(ParentNo), ascending(ChildNo);

    elements
    {
        dataitem(P; "ALT Parent")
        {
            column(ParentNo; "Entry No.") { }
            column(ParentCode; Code)
            {
                ColumnFilter = ParentCode = const('BLUE');
            }
            dataitem(C; "ALT Child")
            {
                DataItemLink = "Parent Entry No." = P."Entry No.";
                SqlJoinType = InnerJoin;
                column(ChildNo; "Entry No.") { }
                column(Amt; Amount)
                {
                    ColumnFilter = Amt = filter(> 10);
                }
            }
        }
    }
}

query 71228 "LT QCF Left Join"
{
    QueryType = Normal;
    OrderBy = ascending(ParentNo), ascending(ChildNo);

    elements
    {
        dataitem(P; "ALT Parent")
        {
            column(ParentNo; "Entry No.") { }
            column(ParentCode; Code)
            {
                ColumnFilter = ParentCode = const('BLUE');
            }
            dataitem(C; "ALT Child")
            {
                DataItemLink = "Parent Entry No." = P."Entry No.";
                SqlJoinType = LeftOuterJoin;
                column(ChildNo; "Entry No.") { }
                column(Amt; Amount)
                {
                    ColumnFilter = Amt = filter(> 10);
                }
            }
        }
    }
}

query 71229 "LT QCF Same Field"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(LineNo; "Line No.")
            {
                ColumnFilter = LineNo = filter(> 10);
            }
            filter(LineF; "Line No.")
            {
                ColumnFilter = LineF = const(20);
            }
        }
    }
}

query 71230 "LT QCF FlowField No Filter"
{
    QueryType = Normal;
    OrderBy = ascending(ParentNo);

    elements
    {
        dataitem(P; "ALT Parent")
        {
            column(ParentNo; "Entry No.") { }
            column(Total; "Child Amount") { }
        }
    }
}

query 71231 "LT QCF Column Between"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            column(ContactNo; "Contact No.")
            {
                ColumnFilter = ContactNo = const('C1');
            }
            column(LineNo; "Line No.") { }
        }
    }
}

query 71232 "LT QCF Two Elements"
{
    QueryType = Normal;
    OrderBy = ascending(HeaderNo), ascending(LineNo);

    elements
    {
        dataitem(L; "LT QAW Line")
        {
            column(HeaderNo; "Header No.") { }
            filter(KindF; Kind)
            {
                ColumnFilter = KindF = const(1);
            }
            column(LineNo; "Line No.") { }
            filter(ContactF; "Contact No.")
            {
                ColumnFilter = ContactF = const('C1');
            }
        }
    }
}

codeunit 75102 "LT QCF ColumnFilter GetFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Add(HeaderNo: Code[10]; LineNo: Integer; ContactNo: Code[10]; Kind: Integer)
    var
        Line: Record "LT QAW Line";
    begin
        Line.Init();
        Line."Header No." := HeaderNo;
        Line."Line No." := LineNo;
        Line."Contact No." := ContactNo;
        Line.Kind := Kind;
        Line.Insert();
    end;

    local procedure Seed()
    var
        Line: Record "LT QAW Line";
    begin
        Line.DeleteAll();
        Add('H1', 10, 'C1', 1);
        Add('H1', 20, 'C1', 1);
        Add('H1', 30, 'C1', 2);
        Add('H1', 40, 'C2', 1);
        Add('H2', 10, 'C1', 1);
    end;

    local procedure ConstRows(var Q: Query "LT QCF Column Const"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Q.ContactNo + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure ConstState(var Q: Query "LT QCF Column Const"): Text
    begin
        exit('GetFilter(ContactNo)=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + ']');
    end;

    [Test]
    procedure ColumnFilterConst_GetFilter_Lifecycle()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Seed();
        Observer.Observe('fresh', ConstState(Q));
        Observer.Observe('other columns', 'GetFilter(HeaderNo)=[' + Q.GetFilter(HeaderNo) + '] GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + ']');
        Q.Open();
        Observer.Observe('after Open', ConstState(Q));
        Observer.Observe('Read', Format(Q.Read()));
        Observer.Observe('after Read', ConstState(Q));
        Q.Close();
        Observer.Observe('after Close', ConstState(Q));
        Observer.Observe('rows', ConstRows(Q));
        Observer.Expect('fresh', 'GetFilter(ContactNo)=[C1] GetFilters=[Contact No.: C1]');
        Observer.Expect('other columns', 'GetFilter(HeaderNo)=[] GetFilter(LineNo)=[]');
        Observer.Expect('after Open', 'GetFilter(ContactNo)=[C1] GetFilters=[Contact No.: C1]');
        Observer.Expect('Read', 'Yes');
        Observer.Expect('after Read', 'GetFilter(ContactNo)=[C1] GetFilters=[Contact No.: C1]');
        Observer.Expect('after Close', 'GetFilter(ContactNo)=[C1] GetFilters=[Contact No.: C1]');
        Observer.Expect('rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnFilterConst_RuntimeFilters()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('SetRange on another column', ConstState(Q));
        Observer.Observe('SetRange on another column rows', ConstRows(Q));
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('SetRange C2 on the column', ConstState(Q));
        Observer.Observe('SetRange C2 on the column rows', ConstRows(Q));
        Q.SetFilter(ContactNo, 'C1|C2');
        Observer.Observe('SetFilter C1|C2 on the column', ConstState(Q));
        Observer.Observe('SetFilter C1|C2 on the column rows', ConstRows(Q));
        Observer.Expect('SetRange on another column', 'GetFilter(ContactNo)=[C1] GetFilters=[Header No.: H1, Contact No.: C1]');
        Observer.Expect('SetRange on another column rows', 'H1/10/C1 H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetRange C2 on the column', 'GetFilter(ContactNo)=[C2] GetFilters=[Header No.: H1, Contact No.: C2]');
        Observer.Expect('SetRange C2 on the column rows', 'H1/40/C2 ');
        Observer.Expect('SetFilter C1|C2 on the column', 'GetFilter(ContactNo)=[C1|C2] GetFilters=[Header No.: H1, Contact No.: C1|C2]');
        Observer.Expect('SetFilter C1|C2 on the column rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnFilterConst_RuntimeFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Q.SetFilter(ContactNo, 'C1|C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange without a value on the column', ConstState(Q));
        Observer.Observe('SetRange without a value on the column rows', ConstRows(Q));
        Q.SetFilter(ContactNo, '');
        Observer.Observe('SetFilter blank on the column', ConstState(Q));
        Observer.Observe('SetFilter blank on the column rows', ConstRows(Q));
        Q.SetRange(HeaderNo);
        Observer.Observe('all runtime filters removed', ConstState(Q));
        Observer.Observe('all runtime filters removed rows', ConstRows(Q));
        Clear(Q);
        Observer.Observe('after Clear', ConstState(Q));
        Observer.Expect('SetRange without a value on the column', 'GetFilter(ContactNo)=[] GetFilters=[Header No.: H1]');
        Observer.Expect('SetRange without a value on the column rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Expect('SetFilter blank on the column', 'GetFilter(ContactNo)=[] GetFilters=[Header No.: H1]');
        Observer.Expect('SetFilter blank on the column rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Expect('all runtime filters removed', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('all runtime filters removed rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('after Clear', 'GetFilter(ContactNo)=[C1] GetFilters=[Contact No.: C1]');
        Observer.Verify();
    end;

    local procedure ExprRows(var Q: Query "LT QCF Column Expr"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Q.ContactNo + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure ExprState(var Q: Query "LT QCF Column Expr"): Text
    begin
        exit('GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + ']');
    end;

    [Test]
    procedure ColumnFilterExpression_AndFilterElement()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Seed();
        Observer.Observe('fresh', ExprState(Q));
        Observer.Observe('fresh rows', ExprRows(Q));
        Q.SetFilter(LineNo, '>=10');
        Observer.Observe('SetFilter >=10 on the column', ExprState(Q));
        Observer.Observe('SetFilter >=10 on the column rows', ExprRows(Q));
        Q.SetRange(KindF, 2);
        Observer.Observe('SetRange 2 on the filter element', ExprState(Q));
        Observer.Observe('SetRange 2 on the filter element rows', ExprRows(Q));
        Q.SetRange(LineNo);
        Q.SetRange(KindF);
        Observer.Observe('runtime filters removed', ExprState(Q));
        Observer.Observe('runtime filters removed rows', ExprRows(Q));
        Observer.Expect('fresh', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Line No.: >10&<40]');
        Observer.Expect('fresh rows', 'H1/20/C1 ');
        Observer.Expect('SetFilter >=10 on the column', 'GetFilter(LineNo)=[>=10] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Line No.: >=10]');
        Observer.Expect('SetFilter >=10 on the column rows', 'H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange 2 on the filter element', 'GetFilter(LineNo)=[>=10] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >=10]');
        Observer.Expect('SetRange 2 on the filter element rows', 'H1/30/C1 ');
        Observer.Expect('runtime filters removed', 'GetFilter(LineNo)=[] GetFilter(KindF)=[] GetFilters=[]');
        Observer.Expect('runtime filters removed rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    local procedure TableRows(var Q: Query "LT QCF Table Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Q.ContactNo + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure TableState(var Q: Query "LT QCF Table Filter"): Text
    begin
        exit('GetFilter(ContactNo)=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + ']');
    end;

    [Test]
    procedure DataItemTableFilter_GetFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Table Filter";
    begin
        Seed();
        Observer.Observe('fresh', TableState(Q));
        Observer.Observe('fresh rows', TableRows(Q));
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('SetRange C2 on the column', TableState(Q));
        Observer.Observe('SetRange C2 on the column rows', TableRows(Q));
        Q.SetRange(ContactNo);
        Observer.Observe('runtime filter removed', TableState(Q));
        Observer.Observe('runtime filter removed rows', TableRows(Q));
        Observer.Expect('fresh', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('fresh rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H2/10/C1 ');
        Observer.Expect('SetRange C2 on the column', 'GetFilter(ContactNo)=[C2] GetFilters=[Contact No.: C2]');
        Observer.Expect('SetRange C2 on the column rows', '');
        Observer.Expect('runtime filter removed', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('runtime filter removed rows', 'H1/10/C1 H1/20/C1 H1/30/C1 H2/10/C1 ');
        Observer.Verify();
    end;

    local procedure CountRows(var Q: Query "LT QCF Count Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '=' + Format(Q.Qty) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure CountState(var Q: Query "LT QCF Count Filter"): Text
    begin
        exit('GetFilter(Qty)=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + ']');
    end;

    [Test]
    procedure CountColumnFilter_GetFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Count Filter";
    begin
        Seed();
        Observer.Observe('fresh', CountState(Q));
        Observer.Observe('fresh rows', CountRows(Q));
        Q.SetFilter(Qty, '>0');
        Observer.Observe('SetFilter >0 on the column', CountState(Q));
        Observer.Observe('SetFilter >0 on the column rows', CountRows(Q));
        Q.SetRange(Qty);
        Observer.Observe('runtime filter removed', CountState(Q));
        Observer.Observe('runtime filter removed rows', CountRows(Q));
        Observer.Expect('fresh', 'GetFilter(Qty)=[>1] GetFilters=[Qty: >1]');
        Observer.Expect('fresh rows', 'H1=4 ');
        Observer.Expect('SetFilter >0 on the column', 'GetFilter(Qty)=[>0] GetFilters=[Qty: >0]');
        Observer.Expect('SetFilter >0 on the column rows', 'H1=4 H2=1 ');
        Observer.Expect('runtime filter removed', 'GetFilter(Qty)=[] GetFilters=[]');
        Observer.Expect('runtime filter removed rows', 'H1=4 H2=1 ');
        Observer.Verify();
    end;

    local procedure AddFull(HeaderNo: Code[10]; LineNo: Integer; Kind: Integer; Description: Text[50]; Amount: Decimal)
    var
        Line: Record "LT QAW Line";
    begin
        Line.Init();
        Line."Header No." := HeaderNo;
        Line."Line No." := LineNo;
        Line."Contact No." := 'C1';
        Line.Kind := Kind;
        Line."Error Description" := Description;
        Line.Amount := Amount;
        Line.Insert();
    end;

    local procedure AddParent(EntryNo: Integer; ParentCode: Code[20])
    var
        Parent: Record "ALT Parent";
    begin
        Parent.Init();
        Parent."Entry No." := EntryNo;
        Parent.Code := ParentCode;
        Parent.Insert();
    end;

    local procedure AddChild(EntryNo: Integer; ParentNo: Integer; Amount: Decimal)
    var
        Child: Record "ALT Child";
    begin
        Child.Init();
        Child."Entry No." := EntryNo;
        Child."Parent Entry No." := ParentNo;
        Child.Amount := Amount;
        Child.Insert();
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Line: Record "LT QAW Line";
    begin
        FixtureCleanup.Initialize();
        Line.DeleteAll();
    end;

    // Lines H1/10 kind 1 red 5, H1/20 kind 1 green 20, H1/30 kind 2 red 50 (sum 75), H2/10 kind 1 red 30.
    local procedure SeedAmounts()
    begin
        AddFull('H1', 10, 1, 'red', 5);
        AddFull('H1', 20, 1, 'green', 20);
        AddFull('H1', 30, 2, 'red', 50);
        AddFull('H2', 10, 1, 'red', 30);
    end;

    // Parent 1 BLUE with children 11 (5), 12 (20) and 13 (50), parent 2 GREY with child 21 (30), parent 3 BLUE with none.
    local procedure SeedParents()
    begin
        AddParent(1, 'BLUE');
        AddParent(2, 'GREY');
        AddParent(3, 'BLUE');
        AddChild(11, 1, 5);
        AddChild(12, 1, 20);
        AddChild(13, 1, 50);
        AddChild(21, 2, 30);
    end;

    local procedure DecRows(var Q: Query "LT QCF Decimal Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Format(Q.Amt, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure TxtRows(var Q: Query "LT QCF Text Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Q.Descr + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure SumRows(var Q: Query "LT QCF Sum Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '=' + Format(Q.SumAmt, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure BothRows(var Q: Query "LT QCF Both Filters"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Format(Q.Amt, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure FlowRows(var Q: Query "LT QCF FlowField Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Format(Q.ParentNo) + '=' + Format(Q.Total, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure InnerRows(var Q: Query "LT QCF Inner Join"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Format(Q.ParentNo) + '/' + Q.ParentCode + '/' + Format(Q.ChildNo) + '/' + Format(Q.Amt, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure LeftRows(var Q: Query "LT QCF Left Join"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Format(Q.ParentNo) + '/' + Q.ParentCode + '/' + Format(Q.ChildNo) + '/' + Format(Q.Amt, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_CodeColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, 'C1|C2');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, 'C1|C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, 'C1|C2');
        Q.SetFilter(ContactNo, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(ContactNo);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Observer.Expect('fresh', 'GetFilter=[C1] GetFilters=[Contact No.: C1] rows=H1/10/C1 H1/20/C1 H1/30/C1 H2/10/C1 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[C1] GetFilters=[Contact No.: C1] rows=H1/10/C1 H1/20/C1 H1/30/C1 H2/10/C1 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter value', 'GetFilter=[C1|C2] GetFilters=[Contact No.: C1|C2] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_IntegerColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>=10');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>=10');
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>=10');
        Q.SetFilter(LineNo, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 10);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>10&<40] GetFilters=[Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>10&<40] GetFilters=[Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>=10] GetFilters=[Kind: 1, Line No.: >=10] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1, Header No.: H1] rows=H1/10/C1 H1/20/C1 H1/40/C2 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_IntegerFilterElement_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Q.SetRange(KindF);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Q.SetFilter(KindF, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('fresh', 'GetFilter=[1] GetFilters=[Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[1] GetFilters=[Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter value', 'GetFilter=[1|2] GetFilters=[Kind: 1|2, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_DecimalColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Decimal Filter";
    begin
        Initialize();
        SeedAmounts();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(Amt);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>10] GetFilters=[Amount: >10] rows=H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>10] GetFilters=[Amount: >10] rows=H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>1] GetFilters=[Amount: >1] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1] rows=H1/10/5 H1/20/20 H1/30/50 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_TextColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Text Filter";
    begin
        Initialize();
        SeedAmounts();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(Descr);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, 'red|green');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, 'red|green');
        Q.SetRange(Descr);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, 'red|green');
        Q.SetFilter(Descr, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(Descr, 'green');
        Q.SetRange(Descr);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(Descr);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Observer.Expect('fresh', 'GetFilter=[red] GetFilters=[Error Description: red] rows=H1/10/red H1/30/red H2/10/red ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[red] GetFilters=[Error Description: red] rows=H1/10/red H1/30/red H2/10/red ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter value', 'GetFilter=[red|green] GetFilters=[Error Description: red|green] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1] rows=H1/10/red H1/20/green H1/30/red ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_SumColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Sum Filter";
    begin
        Initialize();
        SeedAmounts();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(SumAmt);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '>1');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '>1');
        Q.SetRange(SumAmt);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '>1');
        Q.SetFilter(SumAmt, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(SumAmt, 30);
        Q.SetRange(SumAmt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(SumAmt);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>60] GetFilters=[SumAmt: >60] rows=H1=75 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>60] GetFilters=[SumAmt: >60] rows=H1=75 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>1] GetFilters=[SumAmt: >1] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1] rows=H1=75 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_FlowFieldColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF FlowField Filter";
    begin
        Initialize();
        SeedParents();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>1');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>1');
        Q.SetRange(Total);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>1');
        Q.SetFilter(Total, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total, 30);
        Q.SetRange(Total);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1);
        Q.SetRange(Total);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>60] GetFilters=[Amount: >60] rows=1=75 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>60] GetFilters=[Amount: >60] rows=1=75 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>1] GetFilters=[Amount: >1] rows=1=75 2=30 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Entry No.: 1] rows=1=75 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_ColumnBesideDataItemTableFilter_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Both Filters";
    begin
        Initialize();
        SeedAmounts();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(Amt);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>10] GetFilters=[Amount: >10] rows=H1/20/20 H2/10/30 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>10] GetFilters=[Amount: >10] rows=H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>1] GetFilters=[Amount: >1] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1] rows=H1/10/5 H1/20/20 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_InnerJoin_ParentColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ChildNo, 13, 21);
        Q.SetRange(ParentCode);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('fresh', 'GetFilter=[BLUE] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[BLUE] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter value', 'GetFilter=[BLUE|GREY] GetFilters=[Code: BLUE|GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Entry No.: 13..21, Amount: >10] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_InnerJoin_ChildColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ChildNo, 12, 21);
        Q.SetRange(Amt);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>10] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>10] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>1] GetFilters=[Code: BLUE, Amount: >1] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE, Entry No.: 12..21] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_LeftJoin_ParentColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ChildNo, 13, 21);
        Q.SetRange(ParentCode);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('fresh', 'GetFilter=[BLUE] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[BLUE] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter value', 'GetFilter=[BLUE|GREY] GetFilters=[Code: BLUE|GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Entry No.: 13..21, Amount: >10] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_LeftJoin_ChildColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1);
        Q.SetRange(Amt);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>10] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>10] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>1] GetFilters=[Code: BLUE, Amount: >1] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Entry No.: 1, Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrBlankSetFilter_CountColumn_RemovesColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Count Filter";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(Qty);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Observer.Observe('SetRange(), Clear', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '');
        Observer.Observe('SetFilter blank', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '>0');
        Observer.Observe('SetFilter value', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '>0');
        Q.SetRange(Qty);
        Observer.Observe('SetFilter value, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '>0');
        Q.SetFilter(Qty, '');
        Observer.Observe('SetFilter value, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(Qty, 1);
        Q.SetRange(Qty);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(Qty);
        Observer.Observe('other column, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>1] GetFilters=[Qty: >1] rows=H1=4 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetRange(), Clear', 'GetFilter=[>1] GetFilters=[Qty: >1] rows=H1=4 ');
        Observer.Expect('SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter value', 'GetFilter=[>0] GetFilters=[Qty: >0] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter value, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('other column, SetRange()', 'GetFilter=[] GetFilters=[Header No.: H1] rows=H1=4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_CodeColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Q.SetRange(ContactNo);
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '');
        Q.SetFilter(ContactNo, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Q.SetFilter(ContactNo, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '');
        Q.SetRange(ContactNo);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_IntegerColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(LineNo);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '');
        Q.SetFilter(LineNo, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo);
        Q.SetFilter(LineNo, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '');
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_IntegerFilterElement_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(KindF);
        Q.SetRange(KindF);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '');
        Q.SetFilter(KindF, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Q.SetFilter(KindF, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '');
        Q.SetRange(KindF);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_DecimalColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Decimal Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Amt);
        Q.SetRange(Amt);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_TextColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Text Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Descr);
        Q.SetRange(Descr);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '');
        Q.SetFilter(Descr, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(Descr);
        Q.SetFilter(Descr, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '');
        Q.SetRange(Descr);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_SumColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Sum Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(SumAmt);
        Q.SetRange(SumAmt);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '');
        Q.SetFilter(SumAmt, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(SumAmt);
        Q.SetFilter(SumAmt, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '');
        Q.SetRange(SumAmt);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_FlowFieldColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF FlowField Filter";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Total);
        Q.SetRange(Total);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '');
        Q.SetFilter(Total, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total);
        Q.SetFilter(Total, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '');
        Q.SetRange(Total);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_ColumnBesideDataItemTableFilter_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Both Filters";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Amt);
        Q.SetRange(Amt);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_InnerJoin_ParentColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(ParentCode);
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '');
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode);
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_InnerJoin_ChildColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Amt);
        Q.SetRange(Amt);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_LeftJoin_ParentColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(ParentCode);
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '');
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode);
        Q.SetFilter(ParentCode, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_LeftJoin_ChildColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Amt);
        Q.SetRange(Amt);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetFilter(Amt, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_RepeatedSetRangeOrBlankSetFilter_CountColumn_KeepsColumnFilterRemoved()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Count Filter";
    begin
        Initialize();
        Seed();
        Q.SetRange(Qty);
        Q.SetRange(Qty);
        Observer.Observe('SetRange() twice', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '');
        Q.SetFilter(Qty, '');
        Observer.Observe('SetFilter blank twice', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(Qty);
        Q.SetFilter(Qty, '');
        Observer.Observe('SetRange(), SetFilter blank', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '');
        Q.SetRange(Qty);
        Observer.Observe('SetFilter blank, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Observer.Expect('SetRange() twice', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter blank twice', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetRange(), SetFilter blank', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter blank, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeFromTo_CodeColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Q.SetRange(ContactNo, 'C1', 'C2');
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C1', 'C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Observer.Expect('SetRange from to', 'GetFilter=[C1..C2] GetFilters=[Contact No.: C1..C2] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeFromTo_IntegerColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('SetRange from to', 'GetFilter=[20..40] GetFilters=[Kind: 1, Line No.: 20..40] rows=H1/20/C1 H1/40/C2 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeFromTo_DecimalColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Decimal Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Amt, 5, 20);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Q.SetRange(Amt);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Observer.Expect('SetRange from to', 'GetFilter=[5..20] GetFilters=[Amount: 5..20] rows=H1/10/5 H1/20/20 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetRangeOrSetFilter_ColumnAndFilterElementOverSameField_ChangesOnlyItsOwnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Same Field";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('column replaced', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF, 30);
        Observer.Observe('element replaced', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(LineF, 30);
        Observer.Observe('both replaced', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF, 30);
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('both replaced, element first', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineNo);
        Observer.Observe('column removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF);
        Observer.Observe('element removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(LineNo);
        Observer.Observe('column replaced, removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF, 30);
        Q.SetRange(LineF);
        Observer.Observe('element replaced, removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(LineF, 30);
        Q.SetRange(LineNo);
        Observer.Observe('both replaced, column removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(LineF, 30);
        Q.SetRange(LineF);
        Observer.Observe('both replaced, element removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineNo);
        Q.SetRange(LineF);
        Observer.Observe('both removed', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Observer.Expect('fresh', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: >10] rows=H1/20 ');
        Observer.Expect('column replaced', 'GetFilter(LineNo)=[>20] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: >20] rows=');
        Observer.Expect('element replaced', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[30] GetFilters=[Line No.: 30, Line No.: >10] rows=H1/30 ');
        Observer.Expect('both replaced', 'GetFilter(LineNo)=[>20] GetFilter(LineF)=[30] GetFilters=[Line No.: 30, Line No.: >20] rows=H1/30 ');
        Observer.Expect('both replaced, element first', 'GetFilter(LineNo)=[>20] GetFilter(LineF)=[30] GetFilters=[Line No.: 30, Line No.: >20] rows=H1/30 ');
        Observer.Expect('column removed', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Expect('element removed', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Expect('column replaced, removed', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Expect('element replaced, removed', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Expect('both replaced, column removed', 'GetFilter(LineNo)=[] GetFilter(LineF)=[30] GetFilters=[Line No.: 30] rows=H1/30 ');
        Observer.Expect('both replaced, element removed', 'GetFilter(LineNo)=[>20] GetFilter(LineF)=[] GetFilters=[Line No.: >20] rows=H1/30 H1/40 ');
        Observer.Expect('both removed', 'GetFilter(LineNo)=[] GetFilter(LineF)=[] GetFilters=[] rows=H1/10 H1/20 H1/30 H1/40 H2/10 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SetFilter_LeftJoin_ChildColumn_KeepsParentWithoutChildWhenFilterAcceptsZero()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        AddParent(4, 'BLUE');
        AddChild(41, 4, -5);
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Observer.Observe('SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>=0');
        Observer.Observe('SetFilter >=0', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetFilter >1', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '<0');
        Observer.Observe('SetFilter <0', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '>=0');
        Observer.Observe('SetRange(), SetFilter >=0', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetRange(), SetFilter >1', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt);
        Q.SetFilter(Amt, '>=0');
        Q.SetFilter(Amt, '>1');
        Observer.Observe('SetRange(), SetFilter >=0, SetFilter >1', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('fresh', 'GetFilter=[>10] GetFilters=[Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 4/BLUE/41/-5 ');
        Observer.Expect('SetFilter >=0', 'GetFilter=[>=0] GetFilters=[Code: BLUE, Amount: >=0] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter >1', 'GetFilter=[>1] GetFilters=[Code: BLUE, Amount: >1] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter <0', 'GetFilter=[<0] GetFilters=[Code: BLUE, Amount: <0] rows=4/BLUE/41/-5 ');
        Observer.Expect('SetRange(), SetFilter >=0', 'GetFilter=[>=0] GetFilters=[Code: BLUE, Amount: >=0] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetRange(), SetFilter >1', 'GetFilter=[>1] GetFilters=[Code: BLUE, Amount: >1] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange(), SetFilter >=0, SetFilter >1', 'GetFilter=[>1] GetFilters=[Code: BLUE, Amount: >1] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_ThreeColumns_ListsInDeclarationOrder()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('HeaderNo, LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('LineNo, HeaderNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('HeaderNo, LineNo, ContactNo C2', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('LineNo, HeaderNo, ContactNo C2', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('ContactNo C2, HeaderNo, LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('ContactNo C2, LineNo, HeaderNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactNo);
        Observer.Observe('HeaderNo, LineNo, ContactNo()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(ContactNo);
        Observer.Observe('LineNo, HeaderNo, ContactNo()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('ContactNo(), HeaderNo, LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('ContactNo(), LineNo, HeaderNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Observer.Expect('HeaderNo, LineNo', 'GetFilter=[C1] GetFilters=[Header No.: H1, Line No.: 20..40, Contact No.: C1] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('LineNo, HeaderNo', 'GetFilter=[C1] GetFilters=[Header No.: H1, Line No.: 20..40, Contact No.: C1] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('HeaderNo, LineNo, ContactNo C2', 'GetFilter=[C2] GetFilters=[Header No.: H1, Line No.: 20..40, Contact No.: C2] rows=H1/40/C2 ');
        Observer.Expect('LineNo, HeaderNo, ContactNo C2', 'GetFilter=[C2] GetFilters=[Header No.: H1, Line No.: 20..40, Contact No.: C2] rows=H1/40/C2 ');
        Observer.Expect('ContactNo C2, HeaderNo, LineNo', 'GetFilter=[C2] GetFilters=[Header No.: H1, Line No.: 20..40, Contact No.: C2] rows=H1/40/C2 ');
        Observer.Expect('ContactNo C2, LineNo, HeaderNo', 'GetFilter=[C2] GetFilters=[Header No.: H1, Line No.: 20..40, Contact No.: C2] rows=H1/40/C2 ');
        Observer.Expect('HeaderNo, LineNo, ContactNo()', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Expect('LineNo, HeaderNo, ContactNo()', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Expect('ContactNo(), HeaderNo, LineNo', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Expect('ContactNo(), LineNo, HeaderNo', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/20/C1 H1/30/C1 H1/40/C2 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_InnerJoin_ListsParentColumnsThenChildColumns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1, 2);
        Q.SetRange(ChildNo, 12, 21);
        Observer.Observe('ParentNo, ChildNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ChildNo, 12, 21);
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('ChildNo, ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1, 2);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetFilter(Amt, '>20');
        Observer.Observe('ParentNo, ParentCode, Amt', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>20');
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('Amt, ParentCode, ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1, 2);
        Q.SetRange(ChildNo, 12, 21);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetFilter(Amt, '>20');
        Observer.Observe('ParentNo, ChildNo, ParentCode, Amt', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>20');
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ChildNo, 12, 21);
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('Amt, ParentCode, ChildNo, ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('ParentNo', 'GetFilter(ParentCode)=[BLUE] GetFilter(Amt)=[>10] GetFilters=[Entry No.: 1..2, Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('ParentNo, ChildNo', 'GetFilter(ParentCode)=[BLUE] GetFilter(Amt)=[>10] GetFilters=[Entry No.: 1..2, Code: BLUE, Entry No.: 12..21, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('ChildNo, ParentNo', 'GetFilter(ParentCode)=[BLUE] GetFilter(Amt)=[>10] GetFilters=[Entry No.: 1..2, Code: BLUE, Entry No.: 12..21, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('ParentNo, ParentCode, Amt', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('Amt, ParentCode, ParentNo', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('ParentNo, ChildNo, ParentCode, Amt', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Entry No.: 12..21, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('Amt, ParentCode, ChildNo, ParentNo', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Entry No.: 12..21, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_ColumnAndFilterElement_ListsFilterElementFirst()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(KindF);
        Q.SetFilter(LineNo, '');
        Q.SetRange(KindF, 2);
        Observer.Observe('KindF(), LineNo blank, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(KindF, 2);
        Observer.Observe('KindF(), LineNo >20, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '');
        Q.SetRange(KindF);
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('LineNo blank, KindF(), LineNo >20', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '');
        Q.SetRange(KindF, 2);
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('LineNo blank, KindF 2, LineNo >20', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(KindF);
        Q.SetRange(KindF, 2);
        Observer.Observe('KindF 2, KindF(), KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetFilter(LineNo, '');
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('LineNo >20, LineNo blank, LineNo >20', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('KindF 2, LineNo >20', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(KindF, 2);
        Observer.Observe('LineNo >20, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetFilter(LineNo, '>5');
        Observer.Observe('LineNo >20, LineNo >5', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(KindF, 1);
        Observer.Observe('KindF 2, KindF 1', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('KindF(), LineNo blank, KindF 2', 'GetFilter(LineNo)=[] GetFilter(KindF)=[2] GetFilters=[Kind: 2] rows=H1/30/C1 ');
        Observer.Expect('KindF(), LineNo >20, KindF 2', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >20] rows=H1/30/C1 ');
        Observer.Expect('LineNo blank, KindF(), LineNo >20', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[] GetFilters=[Line No.: >20] rows=H1/30/C1 H1/40/C2 ');
        Observer.Expect('LineNo blank, KindF 2, LineNo >20', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >20] rows=H1/30/C1 ');
        Observer.Expect('KindF 2, KindF(), KindF 2', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('LineNo >20, LineNo blank, LineNo >20', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Line No.: >20] rows=H1/40/C2 ');
        Observer.Expect('KindF 2, LineNo >20', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >20] rows=H1/30/C1 ');
        Observer.Expect('LineNo >20, KindF 2', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >20] rows=H1/30/C1 ');
        Observer.Expect('LineNo >20, LineNo >5', 'GetFilter(LineNo)=[>5] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Line No.: >5] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('KindF 2, KindF 1', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_FlowFieldColumnWithColumnFilter_NamesTheSummedField()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF FlowField Filter";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Total, 75);
        Observer.Observe('SetRange 75', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total, 30);
        Observer.Observe('SetRange 30', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total);
        Q.SetFilter(Total, '>1');
        Observer.Observe('SetRange(), SetFilter >1', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '');
        Q.SetFilter(Total, '>1');
        Observer.Observe('SetFilter blank, SetFilter >1', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Observer.Expect('SetRange 75', 'GetFilter=[75] GetFilters=[Amount: 75] rows=1=75 ');
        Observer.Expect('SetRange 30', 'GetFilter=[30] GetFilters=[Amount: 30] rows=2=30 ');
        Observer.Expect('SetRange(), SetFilter >1', 'GetFilter=[>1] GetFilters=[Amount: >1] rows=1=75 2=30 ');
        Observer.Expect('SetFilter blank, SetFilter >1', 'GetFilter=[>1] GetFilters=[Amount: >1] rows=1=75 2=30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_FlowFieldColumnWithoutColumnFilter_NamesTheSummedField()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF FlowField No Filter";
    begin
        Initialize();
        SeedParents();
        Observer.Observe('fresh', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowNoFilterRows(Q));
        Clear(Q);
        Q.SetRange(Total, 75);
        Observer.Observe('SetRange 75', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowNoFilterRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>1');
        Observer.Observe('SetFilter >1', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowNoFilterRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>1');
        Q.SetRange(Total);
        Observer.Observe('SetFilter >1, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowNoFilterRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>1');
        Q.SetFilter(Total, '');
        Observer.Observe('SetFilter >1, SetFilter blank', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowNoFilterRows(Q));
        Observer.Expect('fresh', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetRange 75', 'GetFilter=[75] GetFilters=[Amount: 75] rows=1=75 ');
        Observer.Expect('SetFilter >1', 'GetFilter=[>1] GetFilters=[Amount: >1] rows=1=75 2=30 ');
        Observer.Expect('SetFilter >1, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter >1, SetFilter blank', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Verify();
    end;

    local procedure SameFieldRows(var Q: Query "LT QCF Same Field"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + ' ';
        Q.Close();
        exit(Rows);
    end;

    local procedure FlowNoFilterRows(var Q: Query "LT QCF FlowField No Filter"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Format(Q.ParentNo) + '=' + Format(Q.Total, 0, 9) + ' ';
        Q.Close();
        exit(Rows);
    end;

    [TryFunction]
    local procedure TryReadToEnd(var Q: Query "LT QCF Column Const"; var Rows: Text)
    begin
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Q.ContactNo + ' ';
    end;

    // The rows Read still gives without another Open, and the error when it fails.
    local procedure RowsLeft(var Q: Query "LT QCF Column Const"): Text
    var
        Rows: Text;
    begin
        ClearLastError();
        if TryReadToEnd(Q, Rows) then
            exit(Rows);
        exit(Rows + 'error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    // The CSV the query variable writes, with \ for a line end.
    local procedure CsvOf(var Q: Query "LT QCF Column Const"): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Csv: Text;
        Line: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Q.SaveAsCsv(OutS);
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Csv += Line + '\';
        end;
        exit(Csv);
    end;

    [Test]
    procedure Query_SetRange_WhileOpen_ReadFailsUntilOpen()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Q.Open();
        Q.Read();
        Observer.Observe('first row', Q.HeaderNo + '/' + Format(Q.LineNo) + '/' + Q.ContactNo);
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange() while open', ConstState(Q));
        Observer.Observe('read on', RowsLeft(Q));
        Observer.Observe('after reading on', ConstState(Q));
        Clear(Q);
        Q.Open();
        Q.Read();
        Q.SetRange(ContactNo);
        Q.Close();
        Observer.Observe('SetRange() while open, Close', ConstState(Q));
        Observer.Observe('SetRange() while open, Close, Open', ConstRows(Q));
        Clear(Q);
        Q.Open();
        Q.Read();
        Q.SetRange(ContactNo);
        Q.Open();
        Observer.Observe('SetRange() while open, Open', RowsLeft(Q));
        Clear(Q);
        Observer.Observe('read and closed', ConstRows(Q));
        Q.SetRange(ContactNo);
        Observer.Observe('read and closed, SetRange()', ConstState(Q));
        Observer.Observe('read and closed, SetRange(), Open', ConstRows(Q));
        Observer.Expect('first row', 'H1/10/C1');
        Observer.Expect('SetRange() while open', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('read on', 'error Query: The READ function is called on a query after query metadata has been changed by one of the following: SETFILTER, SETRANGE, SECURITYFILTERING, or TOPNUMBEROFROWS. After metadata changes, you must reopen the query by calling the OPEN function before calling the READ function.');
        Observer.Expect('after reading on', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('SetRange() while open, Close', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('SetRange() while open, Close, Open', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange() while open, Open', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('read and closed', 'H1/10/C1 H1/20/C1 H1/30/C1 H2/10/C1 ');
        Observer.Expect('read and closed, SetRange()', 'GetFilter(ContactNo)=[] GetFilters=[]');
        Observer.Expect('read and closed, SetRange(), Open', 'H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_SaveAsCsv_AfterSetRangeOrBlankSetFilter_WritesRowsWithoutColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', CsvOf(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange()', CsvOf(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '');
        Observer.Observe('SetFilter blank', CsvOf(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('SetRange value', CsvOf(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange value, SetRange()', CsvOf(Q));
        Observer.Expect('fresh', 'HeaderNo,LineNo,ContactNo\H1,10,C1\H1,20,C1\H1,30,C1\H2,10,C1\');
        Observer.Expect('SetRange()', 'HeaderNo,LineNo,ContactNo\H1,10,C1\H1,20,C1\H1,30,C1\H1,40,C2\H2,10,C1\');
        Observer.Expect('SetFilter blank', 'HeaderNo,LineNo,ContactNo\H1,10,C1\H1,20,C1\H1,30,C1\H1,40,C2\H2,10,C1\');
        Observer.Expect('SetRange value', 'HeaderNo,LineNo,ContactNo\H1,40,C2\');
        Observer.Expect('SetRange value, SetRange()', 'HeaderNo,LineNo,ContactNo\H1,10,C1\H1,20,C1\H1,30,C1\H1,40,C2\H2,10,C1\');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_LeftJoin_ListsParentColumnsThenChildColumns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1, 2);
        Q.SetRange(ChildNo, 12, 21);
        Observer.Observe('ParentNo, ChildNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ChildNo, 12, 21);
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('ChildNo, ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1, 2);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetFilter(Amt, '>20');
        Observer.Observe('ParentNo, ParentCode, Amt', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>20');
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('Amt, ParentCode, ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentNo, 1, 2);
        Q.SetRange(ChildNo, 12, 21);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetFilter(Amt, '>20');
        Observer.Observe('ParentNo, ChildNo, ParentCode, Amt', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>20');
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ChildNo, 12, 21);
        Q.SetRange(ParentNo, 1, 2);
        Observer.Observe('Amt, ParentCode, ChildNo, ParentNo', 'GetFilter(ParentCode)=[' + Q.GetFilter(ParentCode) + '] GetFilter(Amt)=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('ParentNo', 'GetFilter(ParentCode)=[BLUE] GetFilter(Amt)=[>10] GetFilters=[Entry No.: 1..2, Code: BLUE, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('ParentNo, ChildNo', 'GetFilter(ParentCode)=[BLUE] GetFilter(Amt)=[>10] GetFilters=[Entry No.: 1..2, Code: BLUE, Entry No.: 12..21, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('ChildNo, ParentNo', 'GetFilter(ParentCode)=[BLUE] GetFilter(Amt)=[>10] GetFilters=[Entry No.: 1..2, Code: BLUE, Entry No.: 12..21, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('ParentNo, ParentCode, Amt', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('Amt, ParentCode, ParentNo', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('ParentNo, ChildNo, ParentCode, Amt', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Entry No.: 12..21, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('Amt, ParentCode, ChildNo, ParentNo', 'GetFilter(ParentCode)=[BLUE|GREY] GetFilter(Amt)=[>20] GetFilters=[Entry No.: 1..2, Code: BLUE|GREY, Entry No.: 12..21, Amount: >20] rows=1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_ColumnDeclaredAfterColumnFilter_ListsInDeclarationOrder()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Between";
    begin
        Initialize();
        Seed();
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('LineNo, ContactNo C2', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('ContactNo C2, LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactNo);
        Observer.Observe('LineNo, ContactNo()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('ContactNo(), LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('HeaderNo, LineNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('LineNo, HeaderNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('HeaderNo, LineNo, ContactNo C2', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('ContactNo C2, LineNo, HeaderNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactNo);
        Observer.Observe('HeaderNo, LineNo, ContactNo()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('ContactNo(), LineNo, HeaderNo', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BetweenRows(Q));
        Observer.Expect('LineNo', 'GetFilter=[C1] GetFilters=[Contact No.: C1, Line No.: 20..40] rows=H1/C1/20 H1/C1/30 ');
        Observer.Expect('LineNo, ContactNo C2', 'GetFilter=[C2] GetFilters=[Contact No.: C2, Line No.: 20..40] rows=H1/C2/40 ');
        Observer.Expect('ContactNo C2, LineNo', 'GetFilter=[C2] GetFilters=[Contact No.: C2, Line No.: 20..40] rows=H1/C2/40 ');
        Observer.Expect('LineNo, ContactNo()', 'GetFilter=[] GetFilters=[Line No.: 20..40] rows=H1/C1/20 H1/C1/30 H1/C2/40 ');
        Observer.Expect('ContactNo(), LineNo', 'GetFilter=[] GetFilters=[Line No.: 20..40] rows=H1/C1/20 H1/C1/30 H1/C2/40 ');
        Observer.Expect('HeaderNo, LineNo', 'GetFilter=[C1] GetFilters=[Header No.: H1, Contact No.: C1, Line No.: 20..40] rows=H1/C1/20 H1/C1/30 ');
        Observer.Expect('LineNo, HeaderNo', 'GetFilter=[C1] GetFilters=[Header No.: H1, Contact No.: C1, Line No.: 20..40] rows=H1/C1/20 H1/C1/30 ');
        Observer.Expect('HeaderNo, LineNo, ContactNo C2', 'GetFilter=[C2] GetFilters=[Header No.: H1, Contact No.: C2, Line No.: 20..40] rows=H1/C2/40 ');
        Observer.Expect('ContactNo C2, LineNo, HeaderNo', 'GetFilter=[C2] GetFilters=[Header No.: H1, Contact No.: C2, Line No.: 20..40] rows=H1/C2/40 ');
        Observer.Expect('HeaderNo, LineNo, ContactNo()', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/C1/20 H1/C1/30 H1/C2/40 ');
        Observer.Expect('ContactNo(), LineNo, HeaderNo', 'GetFilter=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/C1/20 H1/C1/30 H1/C2/40 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_FilterElementBesideFirstColumn_LastSetComesAfterTheOther()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Q.SetFilter(LineNo, '>20');
        Observer.Observe('HeaderNo, LineNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('LineNo, HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(KindF, 2);
        Observer.Observe('HeaderNo, LineNo, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('KindF 2, LineNo, HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(KindF);
        Observer.Observe('HeaderNo, LineNo, KindF()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('KindF(), LineNo, HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 2);
        Observer.Observe('HeaderNo, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('KindF 2, HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF);
        Observer.Observe('HeaderNo, KindF()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('KindF(), HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('HeaderNo, LineNo', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Header No.: H1, Line No.: >20] rows=H1/40/C2 ');
        Observer.Expect('LineNo, HeaderNo', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Header No.: H1, Line No.: >20] rows=H1/40/C2 ');
        Observer.Expect('HeaderNo, LineNo, KindF 2', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Header No.: H1, Kind: 2, Line No.: >20] rows=H1/30/C1 ');
        Observer.Expect('KindF 2, LineNo, HeaderNo', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Header No.: H1, Line No.: >20] rows=H1/30/C1 ');
        Observer.Expect('HeaderNo, LineNo, KindF()', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[] GetFilters=[Header No.: H1, Line No.: >20] rows=H1/30/C1 H1/40/C2 ');
        Observer.Expect('KindF(), LineNo, HeaderNo', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[] GetFilters=[Header No.: H1, Line No.: >20] rows=H1/30/C1 H1/40/C2 ');
        Observer.Expect('HeaderNo', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Header No.: H1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('HeaderNo, KindF 2', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Header No.: H1, Kind: 2, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('KindF 2, HeaderNo', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Header No.: H1, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('HeaderNo, KindF()', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[] GetFilters=[Header No.: H1, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('KindF(), HeaderNo', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[] GetFilters=[Header No.: H1, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_FilterElementBesideLaterColumn_ListsFilterElementBeforeIt()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(ContactNo, 'C1');
        Observer.Observe('ContactNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C1');
        Q.SetRange(KindF, 2);
        Observer.Observe('ContactNo, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(ContactNo, 'C1');
        Observer.Observe('KindF 2, ContactNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C1');
        Q.SetRange(KindF);
        Observer.Observe('ContactNo, KindF()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Q.SetRange(ContactNo, 'C1');
        Observer.Observe('KindF(), ContactNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(ContactNo, 'C1');
        Q.SetRange(KindF, 2);
        Observer.Observe('HeaderNo, LineNo, ContactNo, KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(ContactNo, 'C1');
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('KindF 2, ContactNo, LineNo, HeaderNo', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('ContactNo', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Kind: 1, Line No.: >10&<40, Contact No.: C1] rows=H1/20/C1 ');
        Observer.Expect('ContactNo, KindF 2', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >10&<40, Contact No.: C1] rows=H1/30/C1 ');
        Observer.Expect('KindF 2, ContactNo', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Line No.: >10&<40, Contact No.: C1] rows=H1/30/C1 ');
        Observer.Expect('ContactNo, KindF()', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[] GetFilters=[Line No.: >10&<40, Contact No.: C1] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('KindF(), ContactNo', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[] GetFilters=[Line No.: >10&<40, Contact No.: C1] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('HeaderNo, LineNo, ContactNo, KindF 2', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Header No.: H1, Kind: 2, Line No.: >20, Contact No.: C1] rows=H1/30/C1 ');
        Observer.Expect('KindF 2, ContactNo, LineNo, HeaderNo', 'GetFilter(LineNo)=[>20] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Header No.: H1, Line No.: >20, Contact No.: C1] rows=H1/30/C1 ');
        Observer.Verify();
    end;

    local procedure BetweenRows(var Q: Query "LT QCF Column Between"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Q.ContactNo + '/' + Format(Q.LineNo) + ' ';
        Q.Close();
        exit(Rows);
    end;

    [Test]
    procedure Query_GetFilters_FilterElementOrFirstColumnSetAgain_MovesBehindTheOther()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 2);
        Q.SetRange(KindF, 1);
        Observer.Observe('HeaderNo H1, KindF 2, KindF 1', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 1);
        Observer.Observe('KindF 2, HeaderNo H1, KindF 1', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(HeaderNo, 'H2');
        Observer.Observe('KindF 2, HeaderNo H1, HeaderNo H2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 2);
        Q.SetRange(HeaderNo, 'H2');
        Observer.Observe('HeaderNo H1, KindF 2, HeaderNo H2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF);
        Q.SetRange(KindF, 2);
        Observer.Observe('HeaderNo H1, KindF(), KindF 2', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 2);
        Q.SetRange(HeaderNo);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('HeaderNo H1, KindF 2, HeaderNo(), HeaderNo H1', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetFilter(LineNo, '>20');
        Q.SetRange(KindF, 2);
        Q.SetFilter(LineNo, '>5');
        Observer.Observe('HeaderNo H1, LineNo >20, KindF 2, LineNo >5', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 1);
        Observer.Observe('HeaderNo H1, KindF 1', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('HeaderNo H1, KindF 2, KindF 1', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Header No.: H1, Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('KindF 2, HeaderNo H1, KindF 1', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Header No.: H1, Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Expect('KindF 2, HeaderNo H1, HeaderNo H2', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Header No.: H2, Line No.: >10&<40] rows=');
        Observer.Expect('HeaderNo H1, KindF 2, HeaderNo H2', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Header No.: H2, Line No.: >10&<40] rows=');
        Observer.Expect('HeaderNo H1, KindF(), KindF 2', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Header No.: H1, Kind: 2, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('HeaderNo H1, KindF 2, HeaderNo(), HeaderNo H1', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[2] GetFilters=[Kind: 2, Header No.: H1, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('HeaderNo H1, LineNo >20, KindF 2, LineNo >5', 'GetFilter(LineNo)=[>5] GetFilter(KindF)=[2] GetFilters=[Header No.: H1, Kind: 2, Line No.: >5] rows=H1/30/C1 ');
        Observer.Expect('HeaderNo H1, KindF 1', 'GetFilter(LineNo)=[>10&<40] GetFilter(KindF)=[1] GetFilters=[Header No.: H1, Kind: 1, Line No.: >10&<40] rows=H1/20/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_TwoFilterElements_LastSetComesAfterTheOther()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Two Elements";
    begin
        Initialize();
        Seed();
        Observer.Observe('fresh', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('HeaderNo', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('LineNo', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('HeaderNo, LineNo', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Observer.Observe('KindF 2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 1);
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('KindF 1, ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(ContactF, 'C2');
        Q.SetRange(KindF, 1);
        Observer.Observe('ContactF C2, KindF 1', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 2);
        Observer.Observe('HeaderNo, KindF 2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('HeaderNo, ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF, 1);
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('HeaderNo, KindF 1, ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(ContactF, 'C2');
        Q.SetRange(KindF, 1);
        Observer.Observe('HeaderNo, ContactF C2, KindF 1', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Observer.Expect('fresh', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1] GetFilters=[Kind: 1, Contact No.: C1] rows=H1/10 H1/20 H2/10 ');
        Observer.Expect('HeaderNo', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1] GetFilters=[Kind: 1, Contact No.: C1, Header No.: H1] rows=H1/10 H1/20 ');
        Observer.Expect('LineNo', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1] GetFilters=[Kind: 1, Contact No.: C1, Line No.: 20..40] rows=H1/20 ');
        Observer.Expect('HeaderNo, LineNo', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1] GetFilters=[Kind: 1, Contact No.: C1, Header No.: H1, Line No.: 20..40] rows=H1/20 ');
        Observer.Expect('KindF 2', 'GetFilter(KindF)=[2] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Kind: 2] rows=H1/30 ');
        Observer.Expect('ContactF C2', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Kind: 1, Contact No.: C2] rows=H1/40 ');
        Observer.Expect('KindF 1, ContactF C2', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Kind: 1, Contact No.: C2] rows=H1/40 ');
        Observer.Expect('ContactF C2, KindF 1', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Contact No.: C2, Kind: 1] rows=H1/40 ');
        Observer.Expect('HeaderNo, KindF 2', 'GetFilter(KindF)=[2] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Header No.: H1, Kind: 2] rows=H1/30 ');
        Observer.Expect('HeaderNo, ContactF C2', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Kind: 1, Header No.: H1, Contact No.: C2] rows=H1/40 ');
        Observer.Expect('HeaderNo, KindF 1, ContactF C2', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Header No.: H1, Kind: 1, Contact No.: C2] rows=H1/40 ');
        Observer.Expect('HeaderNo, ContactF C2, KindF 1', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Header No.: H1, Contact No.: C2, Kind: 1] rows=H1/40 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_GetFilters_TwoFilterElementsBesideTwoColumns_ListsLaterColumnLast()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Two Elements";
    begin
        Initialize();
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(KindF, 1);
        Observer.Observe('HeaderNo, LineNo, KindF 1', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('HeaderNo, LineNo, ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(KindF, 1);
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('HeaderNo, LineNo, KindF 1, ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(ContactF, 'C2');
        Q.SetRange(KindF, 1);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(HeaderNo, 'H1');
        Observer.Observe('ContactF C2, KindF 1, LineNo, HeaderNo', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(KindF);
        Observer.Observe('HeaderNo, LineNo, KindF()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(ContactF);
        Observer.Observe('HeaderNo, LineNo, ContactF()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(KindF);
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('HeaderNo, KindF(), ContactF C2', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(KindF);
        Q.SetRange(ContactF);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('KindF(), ContactF(), HeaderNo, LineNo', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Observer.Expect('HeaderNo, LineNo, KindF 1', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Header No.: H1, Kind: 1, Line No.: 20..40] rows=H1/20 ');
        Observer.Expect('HeaderNo, LineNo, ContactF C2', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Kind: 1, Header No.: H1, Contact No.: C2, Line No.: 20..40] rows=H1/40 ');
        Observer.Expect('HeaderNo, LineNo, KindF 1, ContactF C2', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Header No.: H1, Kind: 1, Contact No.: C2, Line No.: 20..40] rows=H1/40 ');
        Observer.Expect('ContactF C2, KindF 1, LineNo, HeaderNo', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Contact No.: C2, Kind: 1, Header No.: H1, Line No.: 20..40] rows=H1/40 ');
        Observer.Expect('HeaderNo, LineNo, KindF()', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Header No.: H1, Line No.: 20..40] rows=H1/20 H1/30 ');
        Observer.Expect('HeaderNo, LineNo, ContactF()', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[] GetFilters=[Kind: 1, Header No.: H1, Line No.: 20..40] rows=H1/20 H1/40 ');
        Observer.Expect('HeaderNo, KindF(), ContactF C2', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C2] GetFilters=[Header No.: H1, Contact No.: C2] rows=H1/40 ');
        Observer.Expect('KindF(), ContactF(), HeaderNo, LineNo', 'GetFilter(KindF)=[] GetFilter(ContactF)=[] GetFilters=[Header No.: H1, Line No.: 20..40] rows=H1/20 H1/30 H1/40 ');
        Observer.Verify();
    end;

    local procedure TwoElementRows(var Q: Query "LT QCF Two Elements"): Text
    var
        Rows: Text;
    begin
        Q.Open();
        while Q.Read() do
            Rows += Q.HeaderNo + '/' + Format(Q.LineNo) + ' ';
        Q.Close();
        exit(Rows);
    end;

    [Test]
    procedure Query_EachFilterForm_CodeColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C1', 'C2');
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(ContactNo, 'C1', 'C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, 'C1|C2');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, 'C1|C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '%1|%2', 'C1', 'C2');
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '%1|%2', 'C1', 'C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '>%1', 'C1');
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '>%1', 'C1');
        Q.SetRange(ContactNo);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '%1', 'C1|C2');
        Observer.Observe('SetFilter placeholder with | in the value', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetFilter(ContactNo, '%1', 'C1|C2');
        Q.SetRange(ContactNo);
        Observer.Observe('SetFilter placeholder with | in the value, SetRange()', 'GetFilter=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[C2] GetFilters=[Contact No.: C2] rows=H1/40/C2 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange from to', 'GetFilter=[C1..C2] GetFilters=[Contact No.: C1..C2] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter text', 'GetFilter=[C1|C2] GetFilters=[Contact No.: C1|C2] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[C1|C2] GetFilters=[Contact No.: C1|C2] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>C1] GetFilters=[Contact No.: >C1] rows=H1/40/C2 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter placeholder with | in the value', 'GetFilter=[''C1|C2''] GetFilters=[Contact No.: ''C1|C2''] rows=');
        Observer.Expect('SetFilter placeholder with | in the value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/C1 H1/20/C1 H1/30/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_IntegerColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(LineNo, 40);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 40);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20, 40);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '10|40');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '10|40');
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '%1|%2', 10, 40);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '%1|%2', 10, 40);
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>%1', 20);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>%1', 20);
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(LineNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[40] GetFilters=[Kind: 1, Line No.: 40] rows=H1/40/C2 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetRange from to', 'GetFilter=[20..40] GetFilters=[Kind: 1, Line No.: 20..40] rows=H1/20/C1 H1/40/C2 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter text', 'GetFilter=[10|40] GetFilters=[Kind: 1, Line No.: 10|40] rows=H1/10/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[10|40] GetFilters=[Kind: 1, Line No.: 10|40] rows=H1/10/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>20] GetFilters=[Kind: 1, Line No.: >20] rows=H1/40/C2 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[Kind: 1] rows=H1/10/C1 H1/20/C1 H1/40/C2 H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_IntegerFilterElement_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Expr";
    begin
        Initialize();
        Seed();
        Q.SetRange(KindF, 2);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 1, 2);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 1, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Q.SetRange(KindF);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '%1|%2', 1, 2);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '%1|%2', 1, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '>%1', 1);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '>%1', 1);
        Q.SetRange(KindF);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(KindF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ExprRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[2] GetFilters=[Kind: 2, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetRange from to', 'GetFilter=[1..2] GetFilters=[Kind: 1..2, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter text', 'GetFilter=[1|2] GetFilters=[Kind: 1|2, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[1|2] GetFilters=[Kind: 1|2, Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>1] GetFilters=[Kind: >1, Line No.: >10&<40] rows=H1/30/C1 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[Line No.: >10&<40] rows=H1/20/C1 H1/30/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_CountColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Count Filter";
    begin
        Initialize();
        Seed();
        Q.SetRange(Qty, 1);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(Qty, 1);
        Q.SetRange(Qty);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(Qty, 1, 4);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetRange(Qty, 1, 4);
        Q.SetRange(Qty);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '1|4');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '1|4');
        Q.SetRange(Qty);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '%1|%2', 1, 4);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '%1|%2', 1, 4);
        Q.SetRange(Qty);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '>%1', 0);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Clear(Q);
        Q.SetFilter(Qty, '>%1', 0);
        Q.SetRange(Qty);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Qty) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + CountRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[1] GetFilters=[Qty: 1] rows=H2=1 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetRange from to', 'GetFilter=[1..4] GetFilters=[Qty: 1..4] rows=H1=4 H2=1 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter text', 'GetFilter=[1|4] GetFilters=[Qty: 1|4] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[1|4] GetFilters=[Qty: 1|4] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>0] GetFilters=[Qty: >0] rows=H1=4 H2=1 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=4 H2=1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_OtherColumnSetTwice_CodeColumn_KeepsItsLastFilterBesideColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Column Const";
    begin
        Initialize();
        Seed();
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(HeaderNo, 'H2');
        Q.SetFilter(ContactNo, 'C1|C2');
        Observer.Observe('HeaderNo H1, HeaderNo H2, ContactNo C1|C2', 'GetFilter(HeaderNo)=[' + Q.GetFilter(HeaderNo) + '] GetFilter(ContactNo)=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(HeaderNo, 'H2');
        Q.SetRange(ContactNo, 'C2');
        Observer.Observe('HeaderNo H1, HeaderNo H2, ContactNo C2', 'GetFilter(HeaderNo)=[' + Q.GetFilter(HeaderNo) + '] GetFilter(ContactNo)=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Clear(Q);
        Q.SetRange(HeaderNo, 'H1');
        Q.SetRange(HeaderNo, 'H2');
        Observer.Observe('HeaderNo H1, HeaderNo H2', 'GetFilter(HeaderNo)=[' + Q.GetFilter(HeaderNo) + '] GetFilter(ContactNo)=[' + Q.GetFilter(ContactNo) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + ConstRows(Q));
        Observer.Expect('HeaderNo H1, HeaderNo H2, ContactNo C1|C2', 'GetFilter(HeaderNo)=[H2] GetFilter(ContactNo)=[C1|C2] GetFilters=[Header No.: H2, Contact No.: C1|C2] rows=H2/10/C1 ');
        Observer.Expect('HeaderNo H1, HeaderNo H2, ContactNo C2', 'GetFilter(HeaderNo)=[H2] GetFilter(ContactNo)=[C2] GetFilters=[Header No.: H2, Contact No.: C2] rows=');
        Observer.Expect('HeaderNo H1, HeaderNo H2', 'GetFilter(HeaderNo)=[H2] GetFilter(ContactNo)=[C1] GetFilters=[Header No.: H2, Contact No.: C1] rows=H2/10/C1 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_DecimalColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Decimal Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Amt, 5);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Q.SetRange(Amt);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 5, 30);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 5, 30);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + DecRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[5] GetFilters=[Amount: 5] rows=H1/10/5 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetRange from to', 'GetFilter=[5..20] GetFilters=[Amount: 5..20] rows=H1/10/5 H1/20/20 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter text', 'GetFilter=[5|50] GetFilters=[Amount: 5|50] rows=H1/10/5 H1/30/50 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[5|30] GetFilters=[Amount: 5|30] rows=H1/10/5 H2/10/30 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>5] GetFilters=[Amount: >5] rows=H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H1/30/50 H2/10/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_DecimalColumnBesideDataItemTableFilter_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Both Filters";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Amt, 5);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Q.SetRange(Amt);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 5, 30);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 5, 30);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + BothRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[5] GetFilters=[Amount: 5] rows=H1/10/5 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetRange from to', 'GetFilter=[5..20] GetFilters=[Amount: 5..20] rows=H1/10/5 H1/20/20 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter text', 'GetFilter=[5|50] GetFilters=[Amount: 5|50] rows=H1/10/5 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[5|30] GetFilters=[Amount: 5|30] rows=H1/10/5 H2/10/30 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>5] GetFilters=[Amount: >5] rows=H1/20/20 H2/10/30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/5 H1/20/20 H2/10/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_TextColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Text Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(Descr, 'green');
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(Descr, 'green');
        Q.SetRange(Descr);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(Descr, 'green', 'red');
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetRange(Descr, 'green', 'red');
        Q.SetRange(Descr);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, 'green|blue');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, 'green|blue');
        Q.SetRange(Descr);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '%1|%2', 'green', 'red');
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '%1|%2', 'green', 'red');
        Q.SetRange(Descr);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '>%1', 'green');
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Clear(Q);
        Q.SetFilter(Descr, '>%1', 'green');
        Q.SetRange(Descr);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Descr) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TxtRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[green] GetFilters=[Error Description: green] rows=H1/20/green ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetRange from to', 'GetFilter=[green..red] GetFilters=[Error Description: green..red] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter text', 'GetFilter=[green|blue] GetFilters=[Error Description: green|blue] rows=H1/20/green ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[green|red] GetFilters=[Error Description: green|red] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>green] GetFilters=[Error Description: >green] rows=H1/10/red H1/30/red H2/10/red ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1/10/red H1/20/green H1/30/red H2/10/red ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_SumColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Sum Filter";
    begin
        Initialize();
        SeedAmounts();
        Q.SetRange(SumAmt, 30);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(SumAmt, 30);
        Q.SetRange(SumAmt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(SumAmt, 30, 75);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetRange(SumAmt, 30, 75);
        Q.SetRange(SumAmt);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '30|75');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '30|75');
        Q.SetRange(SumAmt);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '%1|%2', 30, 60);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '%1|%2', 30, 60);
        Q.SetRange(SumAmt);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '>%1', 20);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Clear(Q);
        Q.SetFilter(SumAmt, '>%1', 20);
        Q.SetRange(SumAmt);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(SumAmt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SumRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[30] GetFilters=[SumAmt: 30] rows=H2=30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetRange from to', 'GetFilter=[30..75] GetFilters=[SumAmt: 30..75] rows=H1=75 H2=30 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter text', 'GetFilter=[30|75] GetFilters=[SumAmt: 30|75] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[30|60] GetFilters=[SumAmt: 30|60] rows=H2=30 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>20] GetFilters=[SumAmt: >20] rows=H1=75 H2=30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=H1=75 H2=30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_FlowFieldColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF FlowField Filter";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Total, 30);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total, 30);
        Q.SetRange(Total);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total, 0, 30);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetRange(Total, 0, 30);
        Q.SetRange(Total);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '0|75');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '0|75');
        Q.SetRange(Total);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '%1|%2', 30, 75);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '%1|%2', 30, 75);
        Q.SetRange(Total);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>%1', 20);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Clear(Q);
        Q.SetFilter(Total, '>%1', 20);
        Q.SetRange(Total);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Total) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + FlowRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[30] GetFilters=[Amount: 30] rows=2=30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetRange from to', 'GetFilter=[0..30] GetFilters=[Amount: 0..30] rows=2=30 3=0 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter text', 'GetFilter=[0|75] GetFilters=[Amount: 0|75] rows=1=75 3=0 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[30|75] GetFilters=[Amount: 30|75] rows=1=75 2=30 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>20] GetFilters=[Amount: >20] rows=1=75 2=30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[] rows=1=75 2=30 3=0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_InnerJoin_ParentColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(ParentCode, 'GREY');
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'BLUE', 'GREY');
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'BLUE', 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '%1|%2', 'BLUE', 'GREY');
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '%1|%2', 'BLUE', 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '>%1', 'BLUE');
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '>%1', 'BLUE');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[GREY] GetFilters=[Code: GREY, Amount: >10] rows=2/GREY/21/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange from to', 'GetFilter=[BLUE..GREY] GetFilters=[Code: BLUE..GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter text', 'GetFilter=[BLUE|GREY] GetFilters=[Code: BLUE|GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[BLUE|GREY] GetFilters=[Code: BLUE|GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>BLUE] GetFilters=[Code: >BLUE, Amount: >10] rows=2/GREY/21/30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_LeftJoin_ParentColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(ParentCode, 'GREY');
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'BLUE', 'GREY');
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(ParentCode, 'BLUE', 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, 'BLUE|GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '%1|%2', 'BLUE', 'GREY');
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '%1|%2', 'BLUE', 'GREY');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '>%1', 'BLUE');
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(ParentCode, '>%1', 'BLUE');
        Q.SetRange(ParentCode);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(ParentCode) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[GREY] GetFilters=[Code: GREY, Amount: >10] rows=2/GREY/21/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange from to', 'GetFilter=[BLUE..GREY] GetFilters=[Code: BLUE..GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter text', 'GetFilter=[BLUE|GREY] GetFilters=[Code: BLUE|GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[BLUE|GREY] GetFilters=[Code: BLUE|GREY, Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>BLUE] GetFilters=[Code: >BLUE, Amount: >10] rows=2/GREY/21/30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[Amount: >10] rows=1/BLUE/12/20 1/BLUE/13/50 2/GREY/21/30 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_InnerJoin_ChildColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Inner Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Amt, 5);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 5, 20);
        Q.SetRange(Amt);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 5, 20);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 5, 20);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + InnerRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[5] GetFilters=[Code: BLUE, Amount: 5] rows=1/BLUE/11/5 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetRange from to', 'GetFilter=[5..20] GetFilters=[Code: BLUE, Amount: 5..20] rows=1/BLUE/11/5 1/BLUE/12/20 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter text', 'GetFilter=[5|50] GetFilters=[Code: BLUE, Amount: 5|50] rows=1/BLUE/11/5 1/BLUE/13/50 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[5|20] GetFilters=[Code: BLUE, Amount: 5|20] rows=1/BLUE/11/5 1/BLUE/12/20 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>5] GetFilters=[Code: BLUE, Amount: >5] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_LeftJoin_ChildColumn_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Left Join";
    begin
        Initialize();
        SeedParents();
        Q.SetRange(Amt, 0);
        Observer.Observe('SetRange value', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 0);
        Q.SetRange(Amt);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 0, 20);
        Observer.Observe('SetRange from to', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetRange(Amt, 0, 20);
        Q.SetRange(Amt);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Observer.Observe('SetFilter text', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '5|50');
        Q.SetRange(Amt);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 0, 50);
        Observer.Observe('SetFilter two placeholders', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '%1|%2', 0, 50);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Observer.Observe('SetFilter > placeholder', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Clear(Q);
        Q.SetFilter(Amt, '>%1', 5);
        Q.SetRange(Amt);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter=[' + Q.GetFilter(Amt) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + LeftRows(Q));
        Observer.Expect('SetRange value', 'GetFilter=[0] GetFilters=[Code: BLUE, Amount: 0] rows=3/BLUE/0/0 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetRange from to', 'GetFilter=[0..20] GetFilters=[Code: BLUE, Amount: 0..20] rows=1/BLUE/11/5 1/BLUE/12/20 3/BLUE/0/0 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter text', 'GetFilter=[5|50] GetFilters=[Code: BLUE, Amount: 5|50] rows=1/BLUE/11/5 1/BLUE/13/50 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter=[0|50] GetFilters=[Code: BLUE, Amount: 0|50] rows=1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter=[>5] GetFilters=[Code: BLUE, Amount: >5] rows=1/BLUE/12/20 1/BLUE/13/50 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter=[] GetFilters=[Code: BLUE] rows=1/BLUE/11/5 1/BLUE/12/20 1/BLUE/13/50 3/BLUE/0/0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_ColumnOverSameField_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Same Field";
    begin
        Initialize();
        Seed();
        Q.SetRange(LineNo, 20);
        Observer.Observe('SetRange value', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 20);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 10, 20);
        Observer.Observe('SetRange from to', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineNo, 10, 20);
        Q.SetRange(LineNo);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '20|30');
        Observer.Observe('SetFilter text', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '20|30');
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '%1|%2', 10, 30);
        Observer.Observe('SetFilter two placeholders', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '%1|%2', 10, 30);
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>%1', 20);
        Observer.Observe('SetFilter > placeholder', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineNo, '>%1', 20);
        Q.SetRange(LineNo);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Observer.Expect('SetRange value', 'GetFilter(LineNo)=[20] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: 20] rows=H1/20 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Expect('SetRange from to', 'GetFilter(LineNo)=[10..20] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: 10..20] rows=H1/20 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Expect('SetFilter text', 'GetFilter(LineNo)=[20|30] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: 20|30] rows=H1/20 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter(LineNo)=[10|30] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: 10|30] rows=');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter(LineNo)=[>20] GetFilter(LineF)=[20] GetFilters=[Line No.: 20, Line No.: >20] rows=');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter(LineNo)=[] GetFilter(LineF)=[20] GetFilters=[Line No.: 20] rows=H1/20 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_FilterElementOverSameField_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Same Field";
    begin
        Initialize();
        Seed();
        Q.SetRange(LineF, 30);
        Observer.Observe('SetRange value', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF, 30);
        Q.SetRange(LineF);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF, 10, 30);
        Observer.Observe('SetRange from to', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetRange(LineF, 10, 30);
        Q.SetRange(LineF);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineF, '10|40');
        Observer.Observe('SetFilter text', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineF, '10|40');
        Q.SetRange(LineF);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineF, '%1|%2', 30, 40);
        Observer.Observe('SetFilter two placeholders', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineF, '%1|%2', 30, 40);
        Q.SetRange(LineF);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineF, '>%1', 20);
        Observer.Observe('SetFilter > placeholder', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Clear(Q);
        Q.SetFilter(LineF, '>%1', 20);
        Q.SetRange(LineF);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter(LineNo)=[' + Q.GetFilter(LineNo) + '] GetFilter(LineF)=[' + Q.GetFilter(LineF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + SameFieldRows(Q));
        Observer.Expect('SetRange value', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[30] GetFilters=[Line No.: 30, Line No.: >10] rows=H1/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Expect('SetRange from to', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[10..30] GetFilters=[Line No.: 10..30, Line No.: >10] rows=H1/20 H1/30 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Expect('SetFilter text', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[10|40] GetFilters=[Line No.: 10|40, Line No.: >10] rows=H1/40 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[30|40] GetFilters=[Line No.: 30|40, Line No.: >10] rows=H1/30 H1/40 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[>20] GetFilters=[Line No.: >20, Line No.: >10] rows=H1/30 H1/40 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter(LineNo)=[>10] GetFilter(LineF)=[] GetFilters=[Line No.: >10] rows=H1/20 H1/30 H1/40 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_FirstOfTwoFilterElements_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Two Elements";
    begin
        Initialize();
        Seed();
        Q.SetRange(KindF, 2);
        Observer.Observe('SetRange value', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 1, 2);
        Observer.Observe('SetRange from to', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(KindF, 1, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Observer.Observe('SetFilter text', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '1|2');
        Q.SetRange(KindF);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '%1|%2', 1, 2);
        Observer.Observe('SetFilter two placeholders', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '%1|%2', 1, 2);
        Q.SetRange(KindF);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '>%1', 1);
        Observer.Observe('SetFilter > placeholder', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(KindF, '>%1', 1);
        Q.SetRange(KindF);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Observer.Expect('SetRange value', 'GetFilter(KindF)=[2] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Kind: 2] rows=H1/30 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetRange from to', 'GetFilter(KindF)=[1..2] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Kind: 1..2] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetFilter text', 'GetFilter(KindF)=[1|2] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Kind: 1|2] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter(KindF)=[1|2] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Kind: 1|2] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter(KindF)=[>1] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1, Kind: >1] rows=H1/30 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter(KindF)=[] GetFilter(ContactF)=[C1] GetFilters=[Contact No.: C1] rows=H1/10 H1/20 H1/30 H2/10 ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_EachFilterForm_SecondOfTwoFilterElements_ReplacesColumnFilterUntilSetRange()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QCF Two Elements";
    begin
        Initialize();
        Seed();
        Q.SetRange(ContactF, 'C2');
        Observer.Observe('SetRange value', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(ContactF, 'C2');
        Q.SetRange(ContactF);
        Observer.Observe('SetRange value, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(ContactF, 'C1', 'C2');
        Observer.Observe('SetRange from to', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetRange(ContactF, 'C1', 'C2');
        Q.SetRange(ContactF);
        Observer.Observe('SetRange from to, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(ContactF, 'C1|C2');
        Observer.Observe('SetFilter text', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(ContactF, 'C1|C2');
        Q.SetRange(ContactF);
        Observer.Observe('SetFilter text, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(ContactF, '%1|%2', 'C1', 'C2');
        Observer.Observe('SetFilter two placeholders', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(ContactF, '%1|%2', 'C1', 'C2');
        Q.SetRange(ContactF);
        Observer.Observe('SetFilter two placeholders, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(ContactF, '>%1', 'C1');
        Observer.Observe('SetFilter > placeholder', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Clear(Q);
        Q.SetFilter(ContactF, '>%1', 'C1');
        Q.SetRange(ContactF);
        Observer.Observe('SetFilter > placeholder, SetRange()', 'GetFilter(KindF)=[' + Q.GetFilter(KindF) + '] GetFilter(ContactF)=[' + Q.GetFilter(ContactF) + '] GetFilters=[' + Q.GetFilters() + '] rows=' + TwoElementRows(Q));
        Observer.Expect('SetRange value', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C2] GetFilters=[Kind: 1, Contact No.: C2] rows=H1/40 ');
        Observer.Expect('SetRange value, SetRange()', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[] GetFilters=[Kind: 1] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetRange from to', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1..C2] GetFilters=[Kind: 1, Contact No.: C1..C2] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetRange from to, SetRange()', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[] GetFilters=[Kind: 1] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetFilter text', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1|C2] GetFilters=[Kind: 1, Contact No.: C1|C2] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetFilter text, SetRange()', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[] GetFilters=[Kind: 1] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetFilter two placeholders', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[C1|C2] GetFilters=[Kind: 1, Contact No.: C1|C2] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetFilter two placeholders, SetRange()', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[] GetFilters=[Kind: 1] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Expect('SetFilter > placeholder', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[>C1] GetFilters=[Kind: 1, Contact No.: >C1] rows=H1/40 ');
        Observer.Expect('SetFilter > placeholder, SetRange()', 'GetFilter(KindF)=[1] GetFilter(ContactF)=[] GetFilters=[Kind: 1] rows=H1/10 H1/20 H1/40 H2/10 ');
        Observer.Verify();
    end;
}
