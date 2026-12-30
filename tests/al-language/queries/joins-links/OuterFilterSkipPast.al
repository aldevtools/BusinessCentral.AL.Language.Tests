// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: Assert (60021); the tables and queries below.
// local object: the query definitions are under test.
// Probe: al-runner pull request 12461, values observed on a BC 28.5 service tier with a standalone app.
// Facts: parent A has no child; a ColumnFilter that the default passes keeps A. A third and a fourth data item are left joins
// below the child, and the fourth links to the parent. The parent stays when the third has a row for it, when it has none,
// when the third links to the missing child and finds a row that holds the default, and when no row matches that link.
// Not measured: join types other than left outer on the third and fourth data item; more than four data items; link fields
// of another type than Code and Integer here.
// Each result lists the rows as <parent>:<child Id>:<third Id>:<fourth Id>. 0 means no row.

table 88643 "REC OFSP Parent"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; KI; Integer) { }
        field(3; KC; Code[10]) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

table 88641 "REC OFSP Child"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentNo; Code[20]) { }
        field(3; F; Code[10]) { }
        field(4; K; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 88642 "REC OFSP Third"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; KI; Integer) { }
        field(3; KC; Code[10]) { }
        field(4; BI; Integer) { }
        field(5; KC2; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

query 88610 "REC OFSP Past Present"
{
    OrderBy = ascending(P), ascending(Cid), ascending(Tid), ascending(Uid);
    elements
    {
        dataitem(Parent; "REC OFSP Parent")
        {
            column(P; No) { }
            dataitem(Child; "REC OFSP Child")
            {
                DataItemLink = ParentNo = Parent.No;
                SqlJoinType = LeftOuterJoin;
                filter(Fx; F) { ColumnFilter = Fx = const(''); }
                column(Cid; Id) { }
                dataitem(Third; "REC OFSP Third")
                {
                    DataItemLink = KC = Parent.KC;
                    SqlJoinType = LeftOuterJoin;
                    column(Tid; Id) { }
                    dataitem(Fourth; "REC OFSP Third")
                    {
                        DataItemLink = KI = Parent.KI;
                        SqlJoinType = LeftOuterJoin;
                        column(Uid; Id) { }
                    }
                }
            }
        }
    }
}

query 88611 "REC OFSP Past Missing"
{
    OrderBy = ascending(P), ascending(Cid), ascending(Tid), ascending(Uid);
    elements
    {
        dataitem(Parent; "REC OFSP Parent")
        {
            column(P; No) { }
            dataitem(Child; "REC OFSP Child")
            {
                DataItemLink = ParentNo = Parent.No;
                SqlJoinType = LeftOuterJoin;
                filter(Fx; F) { ColumnFilter = Fx = const(''); }
                column(Cid; Id) { }
                dataitem(Third; "REC OFSP Third")
                {
                    DataItemLink = BI = Parent.KI;
                    SqlJoinType = LeftOuterJoin;
                    column(Tid; Id) { }
                    dataitem(Fourth; "REC OFSP Third")
                    {
                        DataItemLink = KI = Parent.KI;
                        SqlJoinType = LeftOuterJoin;
                        column(Uid; Id) { }
                    }
                }
            }
        }
    }
}

query 88612 "REC OFSP Present Via Child"
{
    OrderBy = ascending(P), ascending(Cid), ascending(Tid), ascending(Uid);
    elements
    {
        dataitem(Parent; "REC OFSP Parent")
        {
            column(P; No) { }
            dataitem(Child; "REC OFSP Child")
            {
                DataItemLink = ParentNo = Parent.No;
                SqlJoinType = LeftOuterJoin;
                filter(Fx; F) { ColumnFilter = Fx = const(''); }
                column(Cid; Id) { }
                dataitem(Third; "REC OFSP Third")
                {
                    DataItemLink = KC = Child.K;
                    SqlJoinType = LeftOuterJoin;
                    column(Tid; Id) { }
                    dataitem(Fourth; "REC OFSP Third")
                    {
                        DataItemLink = KI = Parent.KI;
                        SqlJoinType = LeftOuterJoin;
                        column(Uid; Id) { }
                    }
                }
            }
        }
    }
}

query 88613 "REC OFSP Missing Via Child"
{
    OrderBy = ascending(P), ascending(Cid), ascending(Tid), ascending(Uid);
    elements
    {
        dataitem(Parent; "REC OFSP Parent")
        {
            column(P; No) { }
            dataitem(Child; "REC OFSP Child")
            {
                DataItemLink = ParentNo = Parent.No;
                SqlJoinType = LeftOuterJoin;
                filter(Fx; F) { ColumnFilter = Fx = const(''); }
                column(Cid; Id) { }
                dataitem(Third; "REC OFSP Third")
                {
                    DataItemLink = KC = Child.K, KC2 = Parent.KC;
                    SqlJoinType = LeftOuterJoin;
                    column(Tid; Id) { }
                    dataitem(Fourth; "REC OFSP Third")
                    {
                        DataItemLink = KI = Parent.KI;
                        SqlJoinType = LeftOuterJoin;
                        column(Uid; Id) { }
                    }
                }
            }
        }
    }
}

codeunit 88610 "REC OFSP Skip Past Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LinkPastPresentThird()
    var
        Q: Query "REC OFSP Past Present";
        R: Text;
    begin
        Seed();
        Q.Open();
        while Q.Read() do
            R += StrSubstNo('%1:%2:%3:%4 ', Q.P, Q.Cid, Q.Tid, Q.Uid);
        Assert.AreEqual('A:0:11:11 B:1:0:0 ', R, 'third links to the parent and has a row');
    end;

    [Test]
    procedure LinkPastMissingThird()
    var
        Q: Query "REC OFSP Past Missing";
        R: Text;
    begin
        Seed();
        Q.Open();
        while Q.Read() do
            R += StrSubstNo('%1:%2:%3:%4 ', Q.P, Q.Cid, Q.Tid, Q.Uid);
        Assert.AreEqual('A:0:0:11 B:1:0:0 ', R, 'third links to the parent and has no row');
    end;

    [Test]
    procedure LinkPastPresentThirdViaChild()
    var
        Q: Query "REC OFSP Present Via Child";
        R: Text;
    begin
        Seed();
        Q.Open();
        while Q.Read() do
            R += StrSubstNo('%1:%2:%3:%4 ', Q.P, Q.Cid, Q.Tid, Q.Uid);
        Assert.AreEqual('A:0:10:11 A:0:12:11 B:1:10:0 B:1:12:0 ', R, 'third links to the child and a row holds the default');
    end;

    [Test]
    procedure LinkPastMissingThirdViaChild()
    var
        Q: Query "REC OFSP Missing Via Child";
        R: Text;
    begin
        Seed();
        Q.Open();
        while Q.Read() do
            R += StrSubstNo('%1:%2:%3:%4 ', Q.P, Q.Cid, Q.Tid, Q.Uid);
        Assert.AreEqual('A:0:0:11 B:1:0:0 ', R, 'third links to the child and no row matches');
    end;

    // A has no child. B has a child that passes the blank filter, D has one that does not; one child is an orphan.
    local procedure Seed()
    var
        Parent: Record "REC OFSP Parent";
        Child: Record "REC OFSP Child";
        Third: Record "REC OFSP Third";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Third.DeleteAll();
        AddParent('A', 1, 'K');
        AddParent('B', 2, 'L');
        AddParent('D', 3, 'M');
        AddChild(1, 'B', '');
        AddChild(2, 'D', 'X');
        AddChild(3, 'GONE', 'X');
        AddThird(10, 0, '');
        AddThird(11, 1, 'K');
        AddThird(12, 0, '');
    end;

    local procedure AddParent(No: Code[20]; KI: Integer; KC: Code[10])
    var
        Parent: Record "REC OFSP Parent";
    begin
        Parent.No := No;
        Parent.KI := KI;
        Parent.KC := KC;
        Parent.Insert();
    end;

    local procedure AddChild(Id: Integer; ParentNo: Code[20]; F: Code[10])
    var
        Child: Record "REC OFSP Child";
    begin
        Child.Id := Id;
        Child.ParentNo := ParentNo;
        Child.F := F;
        Child.Insert();
    end;

    local procedure AddThird(Id: Integer; KI: Integer; KC: Code[10])
    var
        Third: Record "REC OFSP Third";
    begin
        Third.Id := Id;
        Third.KI := KI;
        Third.KC := KC;
        Third.Insert();
    end;
}
