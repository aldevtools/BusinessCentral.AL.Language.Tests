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

codeunit 56486 "Probe Query Contracts Close"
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

    local procedure Ins(EntryNo: Integer; TextValue: Text; IntegerValue: Integer; DecimalValue: Decimal)
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.Init();
        ALTUniversal."Entry No." := EntryNo;
        ALTUniversal."Text Field" := CopyStr(TextValue, 1, 100);
        ALTUniversal."Integer Field" := IntegerValue;
        ALTUniversal."Decimal Field" := DecimalValue;
        ALTUniversal.Insert();
    end;

    [Test]
    procedure Query_Close_KeepsFiltersAndTopNumberOfRows()
    // CLAIM: Close does not clear what was set before Open; the next Open uses it.
    var
        Q: Query "Probe Q Text";
        RowCount: Integer;
    begin
        Initialize();
        Ins(1, 'x', 0, 0);
        Ins(2, 'x', 0, 0);
        Ins(3, 'x', 0, 0);

        Q.SetRange(Entry, 3);
        Q.Open();
        while Q.Read() do
            RowCount += 1;
        Q.Close();
        Assert.AreEqual(1, RowCount, 'first open');

        RowCount := 0;
        Q.Open();
        while Q.Read() do
            RowCount += 1;
        Q.Close();
        Assert.AreEqual(1, RowCount, 'the filter is still set after Close');
        Assert.AreEqual('Entry No.: 3', Q.GetFilters(), 'GetFilters after Close');

        Q.SetRange(Entry);
        Q.TopNumberOfRows(2);
        Q.Open();
        Q.Close();
        RowCount := 0;
        Q.Open();
        while Q.Read() do
            RowCount += 1;
        Q.Close();
        Assert.AreEqual(2, RowCount, 'TopNumberOfRows is still set after Close');
    end;
}
