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

codeunit 56485 "Probe Query Contracts ColumnNo"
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
    procedure Query_ColumnNo_IsNotAOneBasedPosition()
    // CLAIM: ColumnNo of the first and second column are neither 1 nor 2.
    var
        Q: Query "Probe Q Text";
    begin
        Initialize();

        Assert.AreNotEqual(1, Q.ColumnNo(Entry), 'the first column is not number 1');
        Assert.AreNotEqual(2, Q.ColumnNo(Txt), 'the second column is not number 2');
        Assert.AreNotEqual(Q.ColumnNo(Entry), Q.ColumnNo(Txt), 'the numbers differ per column');
        Assert.AreEqual('Integer Field', Q.ColumnCaption(IntF), 'a filter element has the field caption');
        Assert.AreEqual('IntF', Q.ColumnName(IntF), 'and its own name');
    end;
}
