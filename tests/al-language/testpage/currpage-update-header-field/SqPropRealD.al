// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Object ids 83170 to 83200 (this file and the other SqProp files).
// local object: a page shape is under test (one page property or control property per page), over a table with that shape.
// Probe: which page and control properties change the row a list page stands on after a header control's OnValidate calls
//   CurrPage.Update(false) (al-runner issue 6924). Each test asserts the whole observation in one Expect line.
// Area of this matrix: (1) own list pages of the base shape plus one property (InsertAllowed, Editable and MultipleNewLines false/true,
//   and one property per family that shows no difference from the base shape: ODataKeyFields, ShowFilter, an OnLookup trigger,
//   a hidden group, actions with a Visible expression, a Style expression, all of them together with the control in a page extension),
//   OpenView and OpenEdit, four rows-standing scenarios; (2) the Base Application pages Sales Prices and Sales Line Discounts.
// BC versions: 27, 28, 29
// Not measured: a page extension on the Base Application pages; other page types; Update(true); a TestPage opened with OpenNew.
codeunit 83200 "LT SQ2 Real D Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: page Sales Line Discounts, OpenView, SalesTypeFilter.SetValue with row 1 current: row 1 (Customer) leaves, All Customers stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypeNext_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Types', 4, 0, 1, 'SalesTypeFilter', 'All Customers'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesTypeFilter.SetValue with row 3 current: row 3 (Campaign) leaves, All Customers stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypePrev_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Types', 4, 0, 3, 'SalesTypeFilter', 'All Customers'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesTypeFilter.SetValue with row 2 current: row 2 (All Customers) stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypeKept_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Types', 4, 0, 2, 'SalesTypeFilter', 'All Customers'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesTypeFilter.SetValue with row 2 current: Customer Disc. Group: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypeEmpty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Types', 4, 0, 2, 'SalesTypeFilter', 'Customer Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=|first=No:|rows=|next=No:|next2=No:');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, ItemTypeFilter.SetValue with row 1 current: row 1 (Item) leaves, the discount group row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypeNext_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Kinds', 4, 2, 1, 'ItemTypeFilter', 'Item Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=3.00|first=Yes:3.00|rows=3.00,|next=No:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, ItemTypeFilter.SetValue with row 3 current: row 3 (Item Disc. Group) stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypeKept_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Kinds', 4, 2, 3, 'ItemTypeFilter', 'Item Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=3.00|first=Yes:3.00|rows=3.00,|next=No:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, ItemTypeFilter.SetValue with row 3 current: row 3 leaves, the item rows stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypePrev_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Kinds', 4, 2, 3, 'ItemTypeFilter', 'Item'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, ItemTypeFilter.SetValue with row 2 current: no discount group row: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypeEmpty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Items', 4, 2, 2, 'ItemTypeFilter', 'Item Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=|first=No:|rows=|next=No:|next2=No:');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesCodeFilterCtrl.SetValue with row 1 current: the first row leaves, rows 2 and 3 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeNext_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Codes', 0, 2, 1, 'SalesCodeFilterCtrl', 'C2|C3'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesCodeFilterCtrl.SetValue with row 3 current: the last row leaves, rows 1 and 2 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodePrev_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Codes', 0, 2, 3, 'SalesCodeFilterCtrl', 'C1|C2'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesCodeFilterCtrl.SetValue with row 2 current: row 2 stays and is the first of the view; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeKeptFirst_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Codes', 0, 2, 2, 'SalesCodeFilterCtrl', 'C2|C3'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesCodeFilterCtrl.SetValue with row 2 current: row 2 stays behind row 1; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeKeptLater_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Codes', 0, 2, 2, 'SalesCodeFilterCtrl', 'C1|C2'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, SalesCodeFilterCtrl.SetValue with row 2 current: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeEmpty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Codes', 0, 2, 2, 'SalesCodeFilterCtrl', 'C4'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=|first=No:|rows=|next=No:|next2=No:');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, CodeFilterCtrl.SetValue with row 1 current: the first row leaves, rows 2 and 3 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemNext_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Items', 4, 0, 1, 'CodeFilterCtrl', 'I2|I3'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, CodeFilterCtrl.SetValue with row 3 current: the last row leaves, rows 1 and 2 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemPrev_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Items', 4, 0, 3, 'CodeFilterCtrl', 'I1|I2'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, CodeFilterCtrl.SetValue with row 2 current: row 2 stays and is the first of the view; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemKeptFirst_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Items', 4, 0, 2, 'CodeFilterCtrl', 'I2|I3'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, CodeFilterCtrl.SetValue with row 2 current: row 2 stays behind row 1; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemKeptLater_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Items', 4, 0, 2, 'CodeFilterCtrl', 'I1|I2'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, CodeFilterCtrl.SetValue with row 2 current: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemEmpty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Items', 4, 0, 2, 'CodeFilterCtrl', 'I4'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=|first=No:|rows=|next=No:|next2=No:');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, StartingDateFilter.SetValue with row 1 current: the first row leaves, rows 2 and 3 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateNext_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Dates', 4, 2, 1, 'StartingDateFilter', Format(DMY2Date(1, 2, 2024)) + '..' + Format(DMY2Date(1, 3, 2024))));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, StartingDateFilter.SetValue with row 3 current: the last row leaves, rows 1 and 2 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DatePrev_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Dates', 4, 2, 3, 'StartingDateFilter', Format(DMY2Date(1, 1, 2024)) + '..' + Format(DMY2Date(1, 2, 2024))));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, StartingDateFilter.SetValue with row 2 current: row 2 stays and is the first of the view; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateKeptFirst_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Dates', 4, 2, 2, 'StartingDateFilter', Format(DMY2Date(1, 2, 2024)) + '..' + Format(DMY2Date(1, 3, 2024))));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, StartingDateFilter.SetValue with row 2 current: row 2 stays behind row 1; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateKeptLater_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Dates', 4, 2, 2, 'StartingDateFilter', Format(DMY2Date(1, 1, 2024)) + '..' + Format(DMY2Date(1, 2, 2024))));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,|next=No:2.00|next2=No:2.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, StartingDateFilter.SetValue with row 2 current: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateEmpty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 'Dates', 4, 2, 2, 'StartingDateFilter', Format(DMY2Date(1, 5, 2024)) + '..' + Format(DMY2Date(1, 6, 2024))));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=|first=No:|rows=|next=No:|next2=No:');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenView, the Sales Type and the item set first, then the dates.
    [Test]
    procedure RD_ChainItemDate_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Chain(true));
        Observer.Expect('cell', 'open=1.00|type=1.00|itemtype=1.00|item=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,|next=Yes:3.00|next2=No:3.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesTypeFilter.SetValue with row 1 current: row 1 (Customer) leaves, All Customers stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypeNext_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Types', 4, 0, 1, 'SalesTypeFilter', 'All Customers'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesTypeFilter.SetValue with row 3 current: row 3 (Campaign) leaves, All Customers stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypePrev_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Types', 4, 0, 3, 'SalesTypeFilter', 'All Customers'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesTypeFilter.SetValue with row 2 current: row 2 (All Customers) stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypeKept_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Types', 4, 0, 2, 'SalesTypeFilter', 'All Customers'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesTypeFilter.SetValue with row 2 current: Customer Disc. Group: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_TypeEmpty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Types', 4, 0, 2, 'SalesTypeFilter', 'Customer Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=0.00|first=No:0.00|rows=|next=No:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, ItemTypeFilter.SetValue with row 1 current: row 1 (Item) leaves, the discount group row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypeNext_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Kinds', 4, 2, 1, 'ItemTypeFilter', 'Item Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=3.00|first=Yes:3.00|rows=3.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, ItemTypeFilter.SetValue with row 3 current: row 3 (Item Disc. Group) stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypeKept_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Kinds', 4, 2, 3, 'ItemTypeFilter', 'Item Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=3.00|first=Yes:3.00|rows=3.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, ItemTypeFilter.SetValue with row 3 current: row 3 leaves, the item rows stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypePrev_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Kinds', 4, 2, 3, 'ItemTypeFilter', 'Item'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, ItemTypeFilter.SetValue with row 2 current: no discount group row: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemTypeEmpty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Items', 4, 2, 2, 'ItemTypeFilter', 'Item Discount Group'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=0.00|first=No:0.00|rows=|next=No:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesCodeFilterCtrl.SetValue with row 1 current: the first row leaves, rows 2 and 3 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeNext_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Codes', 0, 2, 1, 'SalesCodeFilterCtrl', 'C2|C3'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesCodeFilterCtrl.SetValue with row 3 current: the last row leaves, rows 1 and 2 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodePrev_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Codes', 0, 2, 3, 'SalesCodeFilterCtrl', 'C1|C2'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesCodeFilterCtrl.SetValue with row 2 current: row 2 stays and is the first of the view; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeKeptFirst_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Codes', 0, 2, 2, 'SalesCodeFilterCtrl', 'C2|C3'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesCodeFilterCtrl.SetValue with row 2 current: row 2 stays behind row 1; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeKeptLater_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Codes', 0, 2, 2, 'SalesCodeFilterCtrl', 'C1|C2'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, SalesCodeFilterCtrl.SetValue with row 2 current: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_CodeEmpty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Codes', 0, 2, 2, 'SalesCodeFilterCtrl', 'C4'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=0.00|first=No:0.00|rows=|next=No:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, CodeFilterCtrl.SetValue with row 1 current: the first row leaves, rows 2 and 3 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemNext_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Items', 4, 0, 1, 'CodeFilterCtrl', 'I2|I3'));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, CodeFilterCtrl.SetValue with row 3 current: the last row leaves, rows 1 and 2 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemPrev_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Items', 4, 0, 3, 'CodeFilterCtrl', 'I1|I2'));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, CodeFilterCtrl.SetValue with row 2 current: row 2 stays and is the first of the view; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemKeptFirst_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Items', 4, 0, 2, 'CodeFilterCtrl', 'I2|I3'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, CodeFilterCtrl.SetValue with row 2 current: row 2 stays behind row 1; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemKeptLater_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Items', 4, 0, 2, 'CodeFilterCtrl', 'I1|I2'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, CodeFilterCtrl.SetValue with row 2 current: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_ItemEmpty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Items', 4, 0, 2, 'CodeFilterCtrl', 'I4'));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=0.00|first=No:0.00|rows=|next=No:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, StartingDateFilter.SetValue with row 1 current: the first row leaves, rows 2 and 3 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateNext_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Dates', 4, 2, 1, 'StartingDateFilter', Format(DMY2Date(1, 2, 2024)) + '..' + Format(DMY2Date(1, 3, 2024))));
        Observer.Expect('cell', 'open=1.00|at=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, StartingDateFilter.SetValue with row 3 current: the last row leaves, rows 1 and 2 stay; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DatePrev_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Dates', 4, 2, 3, 'StartingDateFilter', Format(DMY2Date(1, 1, 2024)) + '..' + Format(DMY2Date(1, 2, 2024))));
        Observer.Expect('cell', 'open=1.00|at=3.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, StartingDateFilter.SetValue with row 2 current: row 2 stays and is the first of the view; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateKeptFirst_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Dates', 4, 2, 2, 'StartingDateFilter', Format(DMY2Date(1, 2, 2024)) + '..' + Format(DMY2Date(1, 3, 2024))));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, StartingDateFilter.SetValue with row 2 current: row 2 stays behind row 1; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateKeptLater_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Dates', 4, 2, 2, 'StartingDateFilter', Format(DMY2Date(1, 1, 2024)) + '..' + Format(DMY2Date(1, 2, 2024))));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=2.00|first=Yes:1.00|rows=1.00,2.00,0.00,|next=Yes:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, StartingDateFilter.SetValue with row 2 current: no row stays; then the row shown, First(), the rows and Next() twice.
    [Test]
    procedure RD_DateEmpty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 'Dates', 4, 2, 2, 'StartingDateFilter', Format(DMY2Date(1, 5, 2024)) + '..' + Format(DMY2Date(1, 6, 2024))));
        Observer.Expect('cell', 'open=1.00|at=2.00|set=ok|cur=0.00|first=No:0.00|rows=|next=No:0.00|next2=No:0.00');
        Observer.Verify();
    end;

    // CLAIM: page Sales Line Discounts, OpenEdit, the Sales Type and the item set first, then the dates.
    [Test]
    procedure RD_ChainItemDate_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Chain(false));
        Observer.Expect('cell', 'open=1.00|type=1.00|itemtype=1.00|item=1.00|set=ok|cur=2.00|first=Yes:2.00|rows=2.00,3.00,0.00,|next=Yes:3.00|next2=Yes:0.00');
        Observer.Verify();
    end;

    local procedure Seed(Which: Text)
    var
        Rows: Record "Sales Line Discount";
        Item: Record Item;
        Customer: Record Customer;
        No: Text;
    begin
        Rows.DeleteAll(false);
        foreach No in 'I1,I2,I3,I4'.Split(',') do
            if not Item.Get(No) then begin
                Item.Init();
                Item."No." := CopyStr(No, 1, 20);
                Item.Insert(false);
            end;
        foreach No in 'C1,C2,C3,C4'.Split(',') do
            if not Customer.Get(No) then begin
                Customer.Init();
                Customer."No." := CopyStr(No, 1, 20);
                Customer.Insert(false);
            end;
        case Which of
            'Types':
                begin
                    AddRow(1, 0, 'I1', 0, 'C1', DMY2Date(1, 1, 2024));
                    AddRow(2, 0, 'I1', 2, '', DMY2Date(1, 2, 2024));
                    AddRow(3, 0, 'I1', 3, 'M1', DMY2Date(1, 3, 2024));
                end;
            'Codes':
                begin
                    AddRow(1, 0, 'I1', 0, 'C1', DMY2Date(1, 1, 2024));
                    AddRow(2, 0, 'I1', 0, 'C2', DMY2Date(1, 2, 2024));
                    AddRow(3, 0, 'I1', 0, 'C3', DMY2Date(1, 3, 2024));
                end;
            'Items':
                begin
                    AddRow(1, 0, 'I1', 0, 'C1', DMY2Date(1, 1, 2024));
                    AddRow(2, 0, 'I2', 0, 'C1', DMY2Date(1, 2, 2024));
                    AddRow(3, 0, 'I3', 0, 'C1', DMY2Date(1, 3, 2024));
                end;
            'Dates':
                begin
                    AddRow(1, 0, 'I1', 0, 'C1', DMY2Date(1, 1, 2024));
                    AddRow(2, 0, 'I1', 0, 'C1', DMY2Date(1, 2, 2024));
                    AddRow(3, 0, 'I1', 0, 'C1', DMY2Date(1, 3, 2024));
                end;
            'Kinds':
                begin
                    AddRow(1, 0, 'I1', 0, 'C1', DMY2Date(1, 1, 2024));
                    AddRow(2, 0, 'I2', 0, 'C1', DMY2Date(1, 2, 2024));
                    AddRow(3, 1, 'G1', 0, 'C1', DMY2Date(1, 3, 2024));
                end;
            'Chain':
                begin
                    AddRow(1, 0, 'I1', 2, '', DMY2Date(1, 1, 2024));
                    AddRow(2, 0, 'I1', 2, '', DMY2Date(1, 2, 2024));
                    AddRow(3, 0, 'I1', 2, '', DMY2Date(1, 3, 2024));
                    AddRow(4, 0, 'I2', 2, '', DMY2Date(1, 1, 2024));
                end;
        end;
    end;

    local procedure AddRow(Tag: Decimal; LineType: Integer; LineCode: Code[20]; SalesType: Integer; SalesCode: Code[20]; StartingDate: Date)
    var
        Disc: Record "Sales Line Discount";
    begin
        Disc.Init();
        if LineType = 0 then
            Disc.Type := Disc.Type::Item
        else
            Disc.Type := Disc.Type::"Item Disc. Group";
        Disc.Code := LineCode;
        case SalesType of
            0:
                Disc."Sales Type" := Disc."Sales Type"::Customer;
            1:
                Disc."Sales Type" := Disc."Sales Type"::"Customer Disc. Group";
            2:
                Disc."Sales Type" := Disc."Sales Type"::"All Customers";
            3:
                Disc."Sales Type" := Disc."Sales Type"::Campaign;
        end;
        Disc."Sales Code" := SalesCode;
        Disc."Starting Date" := StartingDate;
        Disc."Line Discount %" := Tag;
        Disc.Insert(false);
    end;

    // SaveValues keeps the header values between opens: every run first sets every header value.
    local procedure ResetPage(SavedType: Integer; ItemType: Integer)
    var
        P: TestPage "Sales Line Discounts";
    begin
        P.OpenEdit();
        P.SalesTypeFilter.SetValue(4);
        P.ItemTypeFilter.SetValue(2);
        P.StartingDateFilter.SetValue('');
        P.SalesTypeFilter.SetValue(SavedType);
        if ItemType <> 2 then
            P.ItemTypeFilter.SetValue(ItemType);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "Sales Line Discounts"; Control: Text; Value: Text)
    begin
        case Control of
            'SalesTypeFilter':
                P.SalesTypeFilter.SetValue(Value);
            'SalesCodeFilterCtrl':
                P.SalesCodeFilterCtrl.SetValue(Value);
            'CodeFilterCtrl':
                P.CodeFilterCtrl.SetValue(Value);
            'StartingDateFilter':
                P.StartingDateFilter.SetValue(Value);
            'ItemTypeFilter':
                P.ItemTypeFilter.SetValue(Value);
        end;
    end;

    local procedure OpenPage(var P: TestPage "Sales Line Discounts"; ViewMode: Boolean)
    begin
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
    end;

    local procedure Prep(var P: TestPage "Sales Line Discounts"; ViewMode: Boolean; Which: Text; SavedType: Integer; ItemType: Integer; Stand: Integer; Control: Text; Value: Text) Result: Text
    var
        SetText: Text;
        i: Integer;
    begin
        Seed(Which);
        ResetPage(SavedType, ItemType);
        OpenPage(P, ViewMode);
        Result := 'open=' + P."Line Discount %".Value();
        P.First();
        for i := 2 to Stand do
            P.Next();
        Result += '|at=' + P."Line Discount %".Value();
        if TrySet(P, Control, Value) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result += '|set=' + SetText + '|cur=' + P."Line Discount %".Value();
    end;

    local procedure Rest(var P: TestPage "Sales Line Discounts") Result: Text
    var
        Rows: Text;
        Moved: Boolean;
    begin
        Moved := P.First();
        Result := '|first=' + Format(Moved) + ':' + P."Line Discount %".Value();
        if P.First() then
            repeat
                Rows += P."Line Discount %".Value() + ',';
            until not P.Next();
        Result += '|rows=' + Rows;
    end;

    local procedure Nexts(var P2: TestPage "Sales Line Discounts") Result: Text
    var
        Moved: Boolean;
    begin
        Moved := P2.Next();
        Result := '|next=' + Format(Moved) + ':' + P2."Line Discount %".Value();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved) + ':' + P2."Line Discount %".Value();
    end;

    local procedure Cell(ViewMode: Boolean; Which: Text; SavedType: Integer; ItemType: Integer; Stand: Integer; Control: Text; Value: Text) Result: Text
    var
        P: TestPage "Sales Line Discounts";
        P2: TestPage "Sales Line Discounts";
    begin
        Result := Prep(P, ViewMode, Which, SavedType, ItemType, Stand, Control, Value) + Rest(P);
        P.Close();
        Prep(P2, ViewMode, Which, SavedType, ItemType, Stand, Control, Value);
        Result += Nexts(P2);
        P2.Close();
    end;

    local procedure ChainPrep(var P: TestPage "Sales Line Discounts"; ViewMode: Boolean) Result: Text
    var
        SetText: Text;
    begin
        Seed('Chain');
        ResetPage(4, 2);
        OpenPage(P, ViewMode);
        Result := 'open=' + P."Line Discount %".Value();
        P.SalesTypeFilter.SetValue(2);
        Result += '|type=' + P."Line Discount %".Value();
        P.ItemTypeFilter.SetValue(0);
        Result += '|itemtype=' + P."Line Discount %".Value();
        P.CodeFilterCtrl.SetValue('I1');
        Result += '|item=' + P."Line Discount %".Value();
        if TrySet(P, 'StartingDateFilter', Format(DMY2Date(1, 2, 2024)) + '..' + Format(DMY2Date(1, 3, 2024))) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result += '|set=' + SetText + '|cur=' + P."Line Discount %".Value();
    end;

    local procedure Chain(ViewMode: Boolean) Result: Text
    var
        P: TestPage "Sales Line Discounts";
        P2: TestPage "Sales Line Discounts";
    begin
        Result := ChainPrep(P, ViewMode) + Rest(P);
        P.Close();
        ChainPrep(P2, ViewMode);
        Result += Nexts(P2);
        P2.Close();
    end;
}
