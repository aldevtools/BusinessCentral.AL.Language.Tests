// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of PnAQueryObjects.al
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md row: Query: Query.GetFilters ... Probe wanted: three filters on a query whose OrderBy column is an Integer and which has a Text column; ColumnNo is 4001 + 97 * position
// Facts: Query.GetFilters order for three and four filters (OrderBy on an Integer column, a Text column, a Decimal column and a filter element); Query.ColumnNo of every column
// BC versions: 29 (27 and 28 by CI)

codeunit 56503 "LT PnA Q Filters ColumnNo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ColumnNo_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT PnA Q Plain";
    begin
        Observer.Observe('Entry', Format(Q.ColumnNo(Entry)));
        Observer.Observe('Txt', Format(Q.ColumnNo(Txt)));
        Observer.Observe('Qty', Format(Q.ColumnNo(Qty)));
        Observer.Observe('Amt', Format(Q.ColumnNo(Amt)));
        Observer.Observe('Grp-filter', Format(Q.ColumnNo(Grp)));
        Observer.Observe('Txt-minus-Entry', Format(Q.ColumnNo(Txt) - Q.ColumnNo(Entry)));
        Observer.Observe('Qty-minus-Txt', Format(Q.ColumnNo(Qty) - Q.ColumnNo(Txt)));
        Observer.Observe('Amt-minus-Qty', Format(Q.ColumnNo(Amt) - Q.ColumnNo(Qty)));
        Observer.Expect('Entry', '1327805081');
        Observer.Expect('Txt', '1619476965');
        Observer.Expect('Qty', '352015135');
        Observer.Expect('Amt', '84079987');
        Observer.Expect('Grp-filter', '322288688');
        Observer.Expect('Txt-minus-Entry', '291671884');
        Observer.Expect('Qty-minus-Txt', '-1267461830');
        Observer.Expect('Amt-minus-Qty', '-267935148');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnNo_Aggregated()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT PnA Q Agg";
    begin
        Observer.Observe('Grp', Format(Q.ColumnNo(Grp)));
        Observer.Observe('Cnt', Format(Q.ColumnNo(Cnt)));
        Observer.Observe('SumQty', Format(Q.ColumnNo(SumQty)));
        Observer.Observe('AvgQty', Format(Q.ColumnNo(AvgQty)));
        Observer.Observe('SumAmt', Format(Q.ColumnNo(SumAmt)));
        Observer.Observe('AvgAmt', Format(Q.ColumnNo(AvgAmt)));
        Observer.Observe('MinAmt', Format(Q.ColumnNo(MinAmt)));
        Observer.Observe('MaxAmt', Format(Q.ColumnNo(MaxAmt)));
        Observer.Expect('Grp', '322288688');
        Observer.Expect('Cnt', '1839419148');
        Observer.Expect('SumQty', '1324748874');
        Observer.Expect('AvgQty', '846325095');
        Observer.Expect('SumAmt', '2021249418');
        Observer.Expect('AvgAmt', '80119067');
        Observer.Expect('MinAmt', '359261017');
        Observer.Expect('MaxAmt', '1123027737');
        Observer.Verify();
    end;
}
