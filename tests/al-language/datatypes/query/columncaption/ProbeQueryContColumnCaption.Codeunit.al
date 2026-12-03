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

codeunit 56488 "Probe Query Cont ColumnCaption"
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
    procedure Query_ColumnCaption_WithoutCaptionProperty_IsTheFieldCaption()
    // CLAIM: a column with no Caption property shows the source field's caption.
    var
        Q: Query "Probe Q Captions";
    begin
        Initialize();

        Assert.AreEqual('Entry No.', Q.ColumnCaption(Entry), 'no Caption property');
        Assert.AreEqual('Custom Cap', Q.ColumnCaption(Cust), 'with a Caption property');
    end;
}
