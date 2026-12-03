// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-overview
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Storage Write Probe (67815), Storage Write Recorder (67816) -- declared below. Deliberately NOT the
// xRec Stamp fixtures of codeunit 67812: a SingleInstance fixture shared between two test codeunits is refused by
// the repo's own guard (issue #261).
// BC versions: 27.0+
//
// WHAT THIS PINS. TestXRecStampFields (67812) pins, for a code-driven Insert(true) / Modify(true), that the
// AutoIncrement key and the Created/Modified stamps are written BELOW the table trigger: inside OnInsert
// Rec."Entry No." is 0 and the stamps are default, inside OnModify Rec.SystemModifiedAt is still the stored value.
// This codeunit asks the same question of the OTHER routes that reach the same data layer, and of the integration
// events around the trigger:
//   - the OnBeforeInsertEvent / OnAfterInsertEvent / OnBeforeModifyEvent / OnAfterModifyEvent subscribers
//     (before the trigger: nothing written; after the storage write: the key and the stamps are there),
//   - Insert(false), which runs no trigger but still writes the key and the stamps,
//   - RecordRef.Insert(true),
//   - ModifyAll(Field, Value, true), whose per-row OnModify must see the stored SystemModifiedAt.
//
// Written for StefanMaron/BusinessCentral.AL.Runner#5509. All DateTime/Guid comparisons go through
// Format(_, 0, 9): Assert compares DateTimes at minute resolution (AlRunner#4439).

codeunit 56573 "Test Storage Write Rout Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Recorder: Codeunit "Storage Write Recorder";
        NullGuidTxt: Label '{00000000-0000-0000-0000-000000000000}', Locked = true;

    [Test]
    procedure StorageWrite_RecordRefInsertTrue_TriggerSeesNothingWritten()
    // CLAIM: RecordRef.Insert(true) reaches the same table trigger with the same before-write state: key 0 and
    //        default stamps inside OnInsert; both are present on the record once Insert has returned.
    var
        RR: RecordRef;
        P: Record "Storage Write Probe";
        AssignedKey: Integer;
    begin
        Initialize();

        RR.Open(Database::"Storage Write Probe");
        RR.Field(P.FieldNo(Payload)).Value := 'one';
        RR.Insert(true);
        AssignedKey := RR.Field(P.FieldNo("Entry No.")).Value;

        Assert.AreEqual('0', Recorder.Read('OnInsert', 'Rec.EntryNo'), 'Rec."Entry No." in OnInsert via RecordRef must still be 0');
        Assert.AreEqual('', Recorder.Read('OnInsert', 'Rec.SystemCreatedAt'), 'Rec.SystemCreatedAt in OnInsert via RecordRef must still be the default DateTime');
        Assert.AreEqual('', Recorder.Read('OnInsert', 'Rec.SystemModifiedAt'), 'Rec.SystemModifiedAt in OnInsert via RecordRef must still be the default DateTime');
        Assert.AreEqual(NullGuidTxt, Recorder.Read('OnInsert', 'Rec.SystemCreatedBy'), 'Rec.SystemCreatedBy in OnInsert via RecordRef must still be the null guid');

        Assert.AreNotEqual(0, AssignedKey, 'control: after RecordRef.Insert the key must be assigned');
        Assert.IsTrue(P.Get(AssignedKey), 'control: the row must be stored under the assigned key');
        Assert.AreNotEqual('', Format(P.SystemCreatedAt, 0, 9), 'control: the stored row must carry a SystemCreatedAt');
    end;

    local procedure Initialize()
    var
        P: Record "Storage Write Probe";
    begin
        P.DeleteAll();
        Recorder.Wipe();
    end;
}
