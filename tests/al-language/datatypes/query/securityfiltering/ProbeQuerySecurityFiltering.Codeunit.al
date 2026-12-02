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

codeunit 56487 "Probe Query SecurityFiltering"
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
    procedure Query_SecurityFiltering_DefaultAndValidated()
    // CLAIM: the default is Filtered; Validated is refused with a fixed text and code Argument.
    var
        Q: Query "Probe Q Captions";
    begin
        Initialize();

        Assert.AreEqual('Filtered', Format(Q.SecurityFiltering()), 'default');
        Q.SecurityFiltering(SecurityFilter::Filtered);
        Assert.AreEqual('Filtered', Format(Q.SecurityFiltering()), 'after setting Filtered');

        asserterror Q.SecurityFiltering(SecurityFilter::Validated);

        Assert.AreEqual('SECURITYFILTERING cannot be set to "Validated" on a Query.', GetLastErrorText(), 'text');
        Assert.AreEqual('Argument', GetLastErrorCode(), 'code');
    end;
}
