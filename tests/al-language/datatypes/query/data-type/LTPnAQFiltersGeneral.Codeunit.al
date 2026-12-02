// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of PnAQueryObjects.al
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md row: Query: Query.GetFilters ... Probe wanted: three filters on a query whose OrderBy column is an Integer and which has a Text column; ColumnNo is 4001 + 97 * position
// Facts: Query.GetFilters order for three and four filters (OrderBy on an Integer column, a Text column, a Decimal column and a filter element); Query.ColumnNo of every column
// BC versions: 29 (27 and 28 by CI)

codeunit 56502 "LT PnA Q Filters General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ThreeFilters_EntryTxtQty_AllOrders()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT PnA Q Plain";
    begin
        Q.SetRange(Entry, 1);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Qty, 3);
        Observer.Observe('entry-txt-qty', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Entry, 1);
        Q.SetRange(Qty, 3);
        Q.SetRange(Txt, 'a');
        Observer.Observe('entry-qty-txt', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Entry, 1);
        Q.SetRange(Qty, 3);
        Observer.Observe('txt-entry-qty', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Qty, 3);
        Q.SetRange(Entry, 1);
        Observer.Observe('txt-qty-entry', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Qty, 3);
        Q.SetRange(Entry, 1);
        Q.SetRange(Txt, 'a');
        Observer.Observe('qty-entry-txt', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Qty, 3);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Entry, 1);
        Observer.Observe('qty-txt-entry', Q.GetFilters());
        Observer.Expect('entry-txt-qty', 'Entry: 1, Name: a, Qty: 3');
        Observer.Expect('entry-qty-txt', 'Entry: 1, Name: a, Qty: 3');
        Observer.Expect('txt-entry-qty', 'Entry: 1, Name: a, Qty: 3');
        Observer.Expect('txt-qty-entry', 'Entry: 1, Name: a, Qty: 3');
        Observer.Expect('qty-entry-txt', 'Entry: 1, Name: a, Qty: 3');
        Observer.Expect('qty-txt-entry', 'Entry: 1, Name: a, Qty: 3');
        Observer.Verify();
    end;

    [Test]
    procedure FilterElement_And_OtherColumns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT PnA Q Plain";
    begin
        Q.SetRange(Grp, 'G');
        Q.SetRange(Entry, 1);
        Q.SetRange(Qty, 3);
        Observer.Observe('grp-entry-qty', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Entry, 1);
        Q.SetRange(Qty, 3);
        Q.SetRange(Grp, 'G');
        Observer.Observe('entry-qty-grp', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Grp, 'G');
        Q.SetRange(Qty, 3);
        Observer.Observe('txt-grp-qty', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Qty, 3);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Grp, 'G');
        Observer.Observe('qty-txt-grp', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Amt, 1.5);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Qty, 3);
        Observer.Observe('amt-txt-qty', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Amt, 1.5);
        Q.SetRange(Qty, 3);
        Observer.Observe('txt-amt-qty', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Qty, 3);
        Q.SetRange(Amt, 1.5);
        Q.SetRange(Txt, 'a');
        Observer.Observe('qty-amt-txt', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Qty, 3);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Amt, 1.5);
        Observer.Observe('qty-txt-amt', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Amt, 1.5);
        Q.SetRange(Entry, 1);
        Observer.Observe('amt-entry', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Entry, 1);
        Observer.Observe('txt-entry', Q.GetFilters());
        Clear(Q);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Amt, 1.5);
        Observer.Observe('txt-amt', Q.GetFilters());
        Observer.Expect('grp-entry-qty', 'Grp: G, Entry: 1, Qty: 3');
        Observer.Expect('entry-qty-grp', 'Entry: 1, Grp: G, Qty: 3');
        Observer.Expect('txt-grp-qty', 'Grp: G, Name: a, Qty: 3');
        Observer.Expect('qty-txt-grp', 'Grp: G, Name: a, Qty: 3');
        Observer.Expect('amt-txt-qty', 'Name: a, Qty: 3, Amt: 1.5');
        Observer.Expect('txt-amt-qty', 'Name: a, Qty: 3, Amt: 1.5');
        Observer.Expect('qty-amt-txt', 'Name: a, Qty: 3, Amt: 1.5');
        Observer.Expect('qty-txt-amt', 'Name: a, Qty: 3, Amt: 1.5');
        Observer.Expect('amt-entry', 'Entry: 1, Amt: 1.5');
        Observer.Expect('txt-entry', 'Entry: 1, Name: a');
        Observer.Expect('txt-amt', 'Name: a, Amt: 1.5');
        Observer.Verify();
    end;
}
