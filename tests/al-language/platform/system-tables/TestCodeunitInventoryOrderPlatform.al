// Split from TestCodeunitInventoryOrder.al (corpus restructure): the tests of this file that belong to platform/system-tables.

codeunit 50110 "Test Codeunit Inventory O Plat"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Record_AllObjWithCaption_CodeunitRows_FindSetReturnsAscendingObjectId()
    // CLAIM: the same order holds for the other inventory, AllObjWithCaption, whose key is
    // ("Object Type", "Object ID"). BC's pre-CLEAN27 GetTestMethods overload walks this one.
    var
        AllObjWithCaption: Record AllObjWithCaption;
        Ids: Text;
    begin
        Initialize();

        AllObjWithCaption.SetRange("Object Type", AllObjWithCaption."Object Type"::Codeunit);
        AllObjWithCaption.SetFilter(
            "Object ID", '%1|%2|%3',
            Codeunit::"Test AllObj Virtual Table", Codeunit::"ALT Codeunit Meta Probe", Codeunit::"SIS Cache");

        Assert.IsTrue(AllObjWithCaption.FindSet(), 'FindSet must succeed for three existing codeunits.');
        repeat
            if Ids <> '' then
                Ids += ',';
            Ids += Format(AllObjWithCaption."Object ID");
        until AllObjWithCaption.Next() = 0;

        Assert.AreEqual(
            AscendingIdSequence(), Ids,
            'AllObjWithCaption must return the codeunit rows in ascending Object ID.');
    end;

    local procedure AscendingIdSequence(): Text
    begin
        exit(
            StrSubstNo(
                '%1,%2,%3',
                Codeunit::"SIS Cache", Codeunit::"Test AllObj Virtual Table", Codeunit::"ALT Codeunit Meta Probe"));
    end;

    local procedure Initialize()
    begin
        // Both inventories are read-only system virtual tables — nothing to reset. What DOES
        // need asserting is that the three codeunits this file leans on still stand in the
        // relative order the tests assume; a renumbering would otherwise make every ordering
        // assertion above quietly stop discriminating.
        Assert.IsTrue(
            Codeunit::"SIS Cache" < Codeunit::"Test AllObj Virtual Table",
            'Fixture assumption broken: SIS Cache must have a lower object id than Test AllObj Virtual Table.');
        Assert.IsTrue(
            Codeunit::"Test AllObj Virtual Table" < Codeunit::"ALT Codeunit Meta Probe",
            'Fixture assumption broken: Test AllObj Virtual Table must have a lower object id than ALT Codeunit Meta Probe.');
    end;
}
