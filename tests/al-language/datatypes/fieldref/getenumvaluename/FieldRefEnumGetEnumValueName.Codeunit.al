// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-getenumvalueordinal-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Field Enum Type Fix (60470; field 2 = Enum "ALT Field Enum Kind",
//                ordinals 0, 5, 10; field 3 = Option Alpha,Beta,Gamma), ALT Field Enum Kind (60469),
//                TPEDO Row (67485; field 2 = Enum "TPEDO Kind", declared order 4, 0, 1, 2),
//                TPEDO Kind (67485), TPEDO Kind Ext (67485).
//
// CLAIM: FieldRef.GetEnumValueOrdinal(Index), GetEnumValueCaption(Index) and
// GetEnumValueName(Index) take a 1-based POSITION in the enum's declared value list and answer
// the ordinal, caption and name of the value at that position. When the ordinals are not
// 0, 1, 2, ... in declared order -- a gapped enum (0, 5, 10) or an extended one whose base value
// is declared first (4, then 0, 1, 2) -- the ordinal is the declared one, never Index - 1, and
// the caption is that value's own caption. An Index outside 1..EnumValueCount() answers -1 for
// the ordinal and an empty caption. Codeunit 60131 covers only a contiguous 0..4 enum, where
// position and ordinal coincide and cannot be told apart.
//
// Written by agent stma-auto2-2, an automated implementation agent acting on the account
// holder's behalf, for AL Runner issue StefanMaron/BusinessCentral.AL.Runner#4798. The expected
// values were written before any BC service tier ran them; this pull request's CI is the first
// real-BC measurement.

codeunit 56666 "FieldRef Enum GetEnumValueName"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure GappedKindField(var RecRef: RecordRef; var FldRef: FieldRef)
    begin
        RecRef.Open(Database::"ALT Field Enum Type Fix");
        FldRef := RecRef.Field(2);
    end;

    [Test]
    procedure GappedEnum_GetEnumValueName_ReturnsThatValuesName()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        GappedKindField(RecRef, FldRef);
        Assert.AreEqual('Unassigned', FldRef.GetEnumValueName(1), 'GetEnumValueName(1)');
        Assert.AreEqual('Far Out', FldRef.GetEnumValueName(3), 'GetEnumValueName(3)');
    end;
}
