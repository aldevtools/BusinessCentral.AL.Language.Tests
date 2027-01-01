// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-execute-method
// Scope: in-scope
// local object: table 69144 "RRP Line", codeunit 69144 "RRP Log", codeunit 69145 "RRP Calls",
// reports 69144-69148 and 69150 (RrpObjects.al)
//
// A report call that gets BOTH a parameters string and a RecordRef reads with the RecordRef's view.
// Filters and sorting of the parameters string have no effect. What the data item declares in
// DataItemTableView stays. Rows in the table: A(X,3) B(Y,1) C(X,2) D(Y,4); the second key is Amt.
// The parameters string filters Code=B|C unless a test says otherwise.

codeunit 69146 "RRP RecRef Params Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Calls: Codeunit "RRP Calls";

    local procedure Check(Expected: Text; Call: Integer; StateNo: Integer; ParNo: Integer)
    begin
        Assert.AreEqual(Expected, Calls.Run(Call, StateNo, ParNo), 'view of the data item and rows read');
    end;

    [Test]
    procedure StaticSaveAsUnfilteredRecRefReadsAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 1, 0, 1);
    end;

    [Test]
    procedure VarSaveAsUnfilteredRecRefReadsAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 2, 0, 1);
    end;

    [Test]
    procedure VarExecuteUnfilteredRecRefReadsAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 3, 0, 1);
    end;

    [Test]
    procedure StaticExecuteUnfilteredRecRefReadsAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 4, 0, 1);
    end;

    [Test]
    procedure PositionedRecRefReadsAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 1, 1, 1);
    end;

    [Test]
    procedure EmptyParametersReadAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 1, 0, 0);
    end;

    [Test]
    procedure ParametersSortingWithoutFilterHasNoEffect()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 1, 0, 2);
    end;

    [Test]
    procedure NonKeyFieldFilterOfTheRecRefApplies()
    begin
        Check('{VERSION(1) SORTING(Field1) WHERE(Field2=1(Y)) g2=}BD', 1, 2, 1);
    end;

    [Test]
    procedure DescendingRecRefReadsDescending()
    begin
        Check('{VERSION(1) SORTING(Field1) ORDER(1) g2=}DCBA', 3, 4, 1);
    end;

    [Test]
    procedure OtherKeyAndFilterOfTheRecRefApply()
    begin
        Check('{VERSION(1) SORTING(Field3) WHERE(Field2=1(Y)) g2=}BD', 1, 5, 1);
    end;

    [Test]
    procedure MarkedOnlyRecRefReadsMarkedRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Marked: Yes}BD', 2, 6, 1);
    end;

    [Test]
    procedure MarkedOnlyRecRefReadsMarkedRowsOnStaticExecute()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Marked: Yes}BD', 4, 6, 1);
    end;

    [Test]
    procedure MarksWithoutMarkedOnlyReadAllRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 3, 7, 1);
    end;

    [Test]
    procedure FilterGroup2OfTheRecRefApplies()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Grp: Y}BD', 4, 8, 1);
    end;

    [Test]
    procedure PrimaryKeyFilterOfTheRecRefReplacesParameterFilter()
    begin
        Check('{VERSION(1) SORTING(Field1) WHERE(Field1=1(A|B|D)) g2=}ABD', 1, 9, 1);
    end;

    [Test]
    procedure TemporaryRecRefDoesNotChangeTheRows()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=}ABCD', 2, 10, 1);
    end;

    [Test]
    procedure MarkedOnlyWithoutMarksReadsNoRow()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Marked: Yes}', 3, 11, 1);
    end;

    // DataItemTableView = sorting(Amt) order(descending) where(Grp = const('X')).

    [Test]
    procedure VarExecuteKeepsTableViewSortingAndWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 5, 0, 1);
    end;

    [Test]
    procedure StaticExecuteKeepsTableViewSortingAndWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 6, 0, 1);
    end;

    [Test]
    procedure StaticExecuteAddsRecRefFilterToTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field2=1(Y)) g2=Grp: X}', 6, 2, 1);
    end;

    [Test]
    procedure VarExecuteAddsRecRefFilterToTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field2=1(Y)) g2=Grp: X}', 5, 2, 1);
    end;

    [Test]
    procedure StaticExecuteTableViewSortingWinsOverRecRefKey()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 6, 3, 1);
    end;

    [Test]
    procedure StaticExecuteTableViewDirectionWinsOverDescendingRecRef()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 6, 4, 1);
    end;

    [Test]
    procedure StaticExecuteTableViewGroup2WinsOverRecRefGroup2()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 6, 8, 1);
    end;

    [Test]
    procedure VarExecuteTableViewGroup2WinsOverRecRefGroup2()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 5, 8, 1);
    end;

    // DataItemTableView = where(Grp = const('X')), no sorting.

    [Test]
    procedure VarExecuteKeepsTableViewWhereWithoutSorting()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Grp: X}AC', 7, 0, 1);
    end;

    [Test]
    procedure StaticExecuteKeepsTableViewWhereWithoutSorting()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Grp: X}AC', 8, 0, 1);
    end;

    [Test]
    procedure VarExecuteRecRefKeyAppliesWithoutTableViewSorting()
    begin
        Check('{VERSION(1) SORTING(Field3) g2=Grp: X}CA', 7, 3, 1);
    end;

    [Test]
    procedure StaticExecuteRecRefKeyAppliesWithoutTableViewSorting()
    begin
        Check('{VERSION(1) SORTING(Field3) g2=Grp: X}CA', 8, 3, 1);
    end;

    [Test]
    procedure StaticExecuteRecRefFilterAndTableViewWhereBothApply()
    begin
        Check('{VERSION(1) SORTING(Field1) WHERE(Field2=1(Y)) g2=Grp: X}', 8, 2, 1);
    end;

    [Test]
    procedure VarExecuteTableViewWhereWinsOverRecRefGroup2()
    begin
        Check('{VERSION(1) SORTING(Field1) g2=Grp: X}AC', 7, 8, 1);
    end;

    // DataItemTableView = sorting(Amt) order(descending), no where.

    [Test]
    procedure VarExecuteKeepsTableViewSortingWithoutWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=}DACB', 9, 0, 1);
    end;

    [Test]
    procedure StaticExecuteKeepsTableViewSortingWithoutWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=}DACB', 10, 0, 1);
    end;

    [Test]
    procedure VarExecuteRecRefFilterReadsInTableViewSorting()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field2=1(Y)) g2=}DB', 9, 2, 1);
    end;

    [Test]
    procedure StaticExecuteTableViewSortingWithoutWhereWinsOverRecRefKey()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=}DACB', 10, 3, 1);
    end;

    [Test]
    procedure VarExecuteTableViewSortingWithoutWhereWinsOverDescendingRecRef()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=}DACB', 9, 4, 1);
    end;

    // DataItemTableView = sorting(Amt) order(descending) where(Grp = const('X')) again. The RecordRef
    // holds a filter group 2 filter on Code (state 12), or on Code and on Grp = Y (state 14).

    [Test]
    procedure VarExecuteRecRefGroup2OtherFieldJoinsTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 5, 12, 1);
    end;

    [Test]
    procedure VarExecuteRecRefGroup2BothFieldsKeepTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 5, 14, 1);
    end;

    [Test]
    procedure StaticExecuteRecRefGroup2OtherFieldJoinsTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 6, 12, 1);
    end;

    [Test]
    procedure StaticExecuteRecRefGroup2BothFieldsKeepTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 6, 14, 1);
    end;

    // SaveAs of a report with the same DataItemTableView.

    [Test]
    procedure StaticSaveAsUnfilteredRecRefKeepsTableView()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 11, 0, 1);
    end;

    [Test]
    procedure StaticSaveAsRecRefFilterAndTableViewWhereBothApply()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field2=1(Y)) g2=Grp: X}', 11, 2, 1);
    end;

    [Test]
    procedure StaticSaveAsTableViewSortingWinsOverDescendingRecRef()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 11, 4, 1);
    end;

    [Test]
    procedure StaticSaveAsTableViewWhereWinsOverRecRefGroup2()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 11, 8, 1);
    end;

    [Test]
    procedure StaticSaveAsRecRefGroup2OtherFieldJoinsTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 11, 12, 1);
    end;

    [Test]
    procedure StaticSaveAsRecRefGroup2BothFieldsKeepTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 11, 14, 1);
    end;

    [Test]
    procedure VarSaveAsUnfilteredRecRefKeepsTableView()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 12, 0, 1);
    end;

    [Test]
    procedure VarSaveAsRecRefFilterAndTableViewWhereBothApply()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field2=1(Y)) g2=Grp: X}', 12, 2, 1);
    end;

    [Test]
    procedure VarSaveAsTableViewSortingWinsOverDescendingRecRef()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 12, 4, 1);
    end;

    [Test]
    procedure VarSaveAsTableViewWhereWinsOverRecRefGroup2()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Grp: X}AC', 12, 8, 1);
    end;

    [Test]
    procedure VarSaveAsRecRefGroup2OtherFieldJoinsTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 12, 12, 1);
    end;

    [Test]
    procedure VarSaveAsRecRefGroup2BothFieldsKeepTableViewWhere()
    begin
        Check('{VERSION(1) SORTING(Field3) ORDER(1) g2=Code: A|B|D, Grp: X}A', 12, 14, 1);
    end;
}
