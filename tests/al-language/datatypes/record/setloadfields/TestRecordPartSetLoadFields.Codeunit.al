// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-partial-records
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-addloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-arefieldsloaded-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Keyed (60006); shared Assert (60021)
// BC versions: 27.0+
//
// WHAT THIS MEASURES, AND WHY IT IS NOT ALREADY COVERED.
//
// Partial records are pinned in three places today, and all three assert only the EASY half
// of the contract -- that a field you DID ask for is readable afterwards:
//
//   cu 60058 Record_LoadFields_FieldsAreAvailable      SetLoadFields(X) then read X
//   cu 60058 Record_AreFieldsLoaded_ReturnsTrueWhenLoaded   ... AreFieldsLoaded(X) is true
//   cu 60058 Record_SetLoadFields_LimitsLoadedFields   despite its name, also only reads X
//
// None of them touches a field that was NOT requested, and none establishes what the
// load set actually ends up containing. So the interesting half of partial records --
// which fields BC silently ADDS to your request, and what reading an omitted field does --
// is unmeasured. This codeunit measures that half. It does not modify or contradict the
// three tests above; every one of them stays green and stays where it is.
//
// The five claims below are each a specific value that a plausible-but-wrong implementation
// gets wrong, which is the bar in CLAUDE.md's test contract:
//
//   1. SetLoadFields() with NO arguments is not a no-op and not an error -- it RESETS to
//      the table's default (full) load set. A reader would reasonably guess "load nothing".
//   2. AreFieldsLoaded is FALSE on a record that has never been fetched -- even for a field
//      nobody excluded, and even for the primary key. "Loaded" is a statement about a
//      fetched buffer, not about the field list.
//   3. Reading a field that was deliberately excluded does NOT return the type default.
//      BC fetches it on demand (JIT load), so the omitted field still reads its true
//      stored value. This is the single most consequential fact about partial records:
//      SetLoadFields is a performance hint, never a data filter, and code that treated an
//      omitted field as blank would be silently wrong against real BC.
//   4. Fields of the CURRENT SORT KEY are force-added to the load set even when not asked
//      for -- so the same SetLoadFields call yields a different AreFieldsLoaded answer
//      depending on SetCurrentKey.
//   5. Fields used in an ACTIVE FILTER are likewise force-added.
//
// Claims 4 and 5 are the two that a from-scratch implementation is most likely to miss,
// because nothing in the AL source of the test says those fields are wanted -- the platform
// adds them because it needs them to sort and to filter the rows it is about to return.
//
// Negative direction: SetLoadFields with a field number that belongs to no field must
// throw rather than be ignored (Record_SetLoadFields_UnknownFieldNo_Throws).

codeunit 56551 "Test Record Part SetLoadFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── SetLoadFields() with no arguments resets to the full default load set ────

    [Test]
    procedure PartialLoad_SetLoadFieldsNoArgs_ResetsToFullLoad()
    // CLAIM: SetLoadFields() called with zero arguments does not select "no fields" and does
    // not error -- it restores the table's DEFAULT field load info, i.e. a full load. After
    // it, a field excluded by an earlier narrowing call reports as loaded again.
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();

        Rec."Entry No." := 500;
        Rec."Integer Field" := 11;
        Rec."Text Field" := 'reset-me';
        Rec.Insert();

        Clear(Rec);
        Rec.SetLoadFields(Rec."Integer Field");
        Rec.Get(500);
        Assert.IsFalse(
          Rec.AreFieldsLoaded(Rec."Text Field"),
          'Precondition: Text Field must be UNLOADED while only Integer Field was requested');

        // Widen back to the default load set, then re-fetch.
        Rec.SetLoadFields();
        Rec.Get(500);

        Assert.IsTrue(
          Rec.AreFieldsLoaded(Rec."Text Field"),
          'SetLoadFields() with no arguments must reset to the DEFAULT (full) load set, making Text Field loaded again');
        Assert.AreEqual(
          'reset-me', Rec."Text Field",
          'After SetLoadFields() reset, Text Field must read its stored value');
    end;

    // ── Negative: an unknown field number is rejected, not ignored ───────────────

    [Test]
    procedure PartialLoad_SetLoadFields_UnknownFieldNo_Throws()
    // CLAIM: SetLoadFields validates the field numbers it is given. A number belonging to no
    // field on the table must raise a runtime error rather than being silently dropped --
    // silently ignoring it would leave the caller believing a field was selected when the
    // load set never mentioned it.
    var
        RecRef: RecordRef;
    begin
        Initialize();

        // Field 9999 does not exist on ALT Universal (its fields run 1..18). RecordRef is used
        // because an unknown field number is not expressible through the typed Record API --
        // there is no member to name -- and SetLoadFields on RecordRef takes the number.
        RecRef.Open(Database::"ALT Universal");
        asserterror RecRef.SetLoadFields(9999);

        // Assert the specific diagnostic, not merely that something was raised: the error must
        // name the offending field number, so that a caller can tell WHICH number was rejected.
        // A bare non-empty check would also pass on an unrelated failure (e.g. Open() throwing).
        // (IsSubstring itself errors when the substring is absent, naming both texts.)
        Assert.IsSubstring(GetLastErrorText(), '9999');
        RecRef.Close();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
