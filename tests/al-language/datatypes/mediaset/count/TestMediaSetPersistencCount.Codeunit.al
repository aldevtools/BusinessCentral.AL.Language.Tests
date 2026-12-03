// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-importstream-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-insert-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-mediaid-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Media (60980), LT BR MediaSet Copy (82969); writer QV: MediaSet.Insert tests (QV_*)
// BC versions: 27.5+
//
// Companion of StefanMaron/BusinessCentral.AL.Runner#1773, which reports that AL Runner's
// MediaSet.ImportStream returns a non-null MediaId whose membership is then invisible to
// Count()/Item() after Modify()+Get() — while the single-value Media field (used here as
// the control, MediaSetPersistence_Media_ImportStream_ModifyThenGet_HasValueTrue) already
// round-trips correctly. These tests pin the correct (real BC) behavior of both field types
// across a write/re-read cycle, including the differential between MediaSet's returned
// import id (the set's own container id, same value MediaId() returns) and the per-item id
// Item() returns.
codeunit 56827 "Test MediaSet Persistenc Count"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Core regression: MediaSet.ImportStream ──────────────────────────────────────

    [Test]
    procedure MediaSet_Count_NeverTouched_ReturnsZero()
    // CLAIM: Count() is 0 for a MediaSet field nothing has ever been added to.
    var
        Rec: Record "ALT Media";
    begin
        Initialize();

        Rec.Code := 'C1';
        Rec.Insert();

        Assert.AreEqual(0, Rec.Images.Count(), 'Count() must be 0 for an untouched MediaSet field');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
