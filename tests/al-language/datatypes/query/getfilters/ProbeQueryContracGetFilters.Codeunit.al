// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALTFixtureCleanup (60019), shared Assert (60021);
//                self-contained queries 68110..68115
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier
// produced. Other BC versions were not measured.
//
// Pins query behaviour that the other query tests leave open: how Text columns sort and
// group (the database collation, not an ordinal comparison), the exact text of GetFilters,
// that ColumnNo is not a 1-based position, that Close keeps filters, the tie-break by the
// primary key of every dataitem, how Average rounds, scalar aggregates over no rows, and
// the state errors of Read, column access and SecurityFiltering.
// BC versions: 27.5

codeunit 56484 "Probe Query Contrac GetFilters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure Query_GetFilters_TextForSingleAndCombinedFilters()
    // CLAIM: GetFilters is "<field caption>: <filter>" pairs joined by ", " and the filter text is as typed.
    var
        Q: Query "Probe Q Text";
    begin
        Initialize();

        Q.SetRange(Entry, 7);
        Assert.AreEqual('Entry No.: 7', Q.GetFilters(), 'single SetRange');
        Q.SetRange(Entry, 7, 9);
        Assert.AreEqual('Entry No.: 7..9', Q.GetFilters(), 'range');
        Q.SetFilter(Entry, '<>5');
        Assert.AreEqual('Entry No.: <>5', Q.GetFilters(), 'SetFilter');
        Q.SetFilter(Entry, '');
        Assert.AreEqual('', Q.GetFilters(), 'an empty SetFilter clears the filter');
        Assert.AreEqual('', Q.GetFilter(Txt), 'GetFilter of a column without a filter is empty');

        Q.SetRange(Entry, 2);
        Q.SetFilter(Txt, 'S*');
        Assert.AreEqual('Entry No.: 2, Text Field: S*', Q.GetFilters(), 'range and expression');
        Assert.AreEqual('2', Q.GetFilter(Entry), 'GetFilter of one column');
    end;

    [Test]
    procedure Query_GetFilters_ThreeFilters_OrderIsNotColumnOrder()
    // CLAIM: with filters on Entry (column 1), Txt (column 2) and IntF (filter 3), the pairs come out with Txt last and Entry and IntF in the order they were set. Measured, not derived: column order (Entry, Txt, IntF) and table field order (Entry, IntF, Txt) both fail it.
    var
        Q: Query "Probe Q Text";
    begin
        Initialize();

        Q.SetRange(Entry, 1);
        Q.SetRange(Txt, 'a');
        Q.SetRange(IntF, 3);
        Assert.AreEqual('Entry No.: 1, Integer Field: 3, Text Field: a', Q.GetFilters(), 'set Entry, Txt, IntF');
        Clear(Q);

        Q.SetRange(Entry, 1);
        Q.SetRange(IntF, 3);
        Q.SetRange(Txt, 'a');
        Assert.AreEqual('Entry No.: 1, Integer Field: 3, Text Field: a', Q.GetFilters(), 'set Entry, IntF, Txt');
        Clear(Q);

        Q.SetRange(Txt, 'a');
        Q.SetRange(Entry, 1);
        Q.SetRange(IntF, 3);
        Assert.AreEqual('Entry No.: 1, Integer Field: 3, Text Field: a', Q.GetFilters(), 'set Txt, Entry, IntF');
        Clear(Q);

        Q.SetRange(Txt, 'a');
        Q.SetRange(IntF, 3);
        Q.SetRange(Entry, 1);
        Assert.AreEqual('Integer Field: 3, Entry No.: 1, Text Field: a', Q.GetFilters(), 'set Txt, IntF, Entry');
        Clear(Q);

        Q.SetRange(IntF, 3);
        Q.SetRange(Entry, 1);
        Q.SetRange(Txt, 'a');
        Assert.AreEqual('Integer Field: 3, Entry No.: 1, Text Field: a', Q.GetFilters(), 'set IntF, Entry, Txt');
        Clear(Q);

        Q.SetRange(IntF, 3);
        Q.SetRange(Txt, 'a');
        Q.SetRange(Entry, 1);
        Assert.AreEqual('Integer Field: 3, Entry No.: 1, Text Field: a', Q.GetFilters(), 'set IntF, Txt, Entry');
        Clear(Q);

        Q.SetRange(Entry, 1);
        Q.SetRange(IntF, 3);
        Assert.AreEqual('Entry No.: 1, Integer Field: 3', Q.GetFilters(), 'set Entry, IntF');
        Clear(Q);

        Q.SetRange(IntF, 3);
        Q.SetRange(Entry, 1);
        Assert.AreEqual('Integer Field: 3, Entry No.: 1', Q.GetFilters(), 'set IntF, Entry');
    end;
}
