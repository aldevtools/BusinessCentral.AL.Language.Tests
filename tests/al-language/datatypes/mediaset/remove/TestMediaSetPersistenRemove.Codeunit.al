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
codeunit 56825 "Test MediaSet Persisten Remove"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure MediaSet_Remove_ModifyThenGet_CountIsZero()
    // CLAIM: Remove()'s effect on Count() survives Modify()+Get(), same as Insert()'s does.
    var
        Rec: Record "ALT Media";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        MediaId: Guid;
    begin
        Initialize();

        Rec.Code := 'MS6';
        Rec.Insert();
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText('to-be-removed-bytes');
        TempBlob.CreateInStream(InStr);
        Rec.Images.ImportStream(InStr, 'to be removed');
        Rec.Modify();

        Rec.Get('MS6');
        MediaId := Rec.Images.Item(1);
        Assert.IsTrue(Rec.Images.Remove(MediaId), 'Remove() must return true for an id that is really in the set');
        Rec.Modify();

        Rec.Get('MS6');
        Assert.AreEqual(0, Rec.Images.Count(), 'Count() must be 0 after Remove()+Modify()+Get()');
    end;

    [Test]
    procedure MediaSet_Remove_NeverInserted_ReturnsFalse()
    // CLAIM: Remove() returns false (negative case) for an id that was never added.
    var
        Rec: Record "ALT Media";
    begin
        Initialize();

        Rec.Code := 'MS7';
        Rec.Insert();

        Assert.IsFalse(Rec.Images.Remove(CreateGuid()), 'Remove() must return false for an id never inserted');
    end;

    // Corpus issue 668 item 73 (writer br): Item() renumbers after Remove of the first item; a MediaSet field copied by assignment to the
    // same field of another row, to a field with the same id in another table, and to a field with another id.
    local procedure BrImport(var Rec: Record "ALT Media"; Payload: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText(Payload);
        TempBlob.CreateInStream(InStr);
        Rec.Images.ImportStream(InStr, Payload);
    end;

    [Test]
    procedure MediaSet_RemoveFirstItem_ItemsRenumber()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "ALT Media";
        I1: Guid;
        I2: Guid;
        I3: Guid;
    begin
        Initialize();
        Rec.Code := 'BR1';
        Rec.Insert();
        BrImport(Rec, 'first-bytes');
        BrImport(Rec, 'second-bytes');
        BrImport(Rec, 'third-bytes');
        Rec.Modify();
        Rec.Get('BR1');
        Observer.Observe('count', Format(Rec.Images.Count()));
        I1 := Rec.Images.Item(1);
        I2 := Rec.Images.Item(2);
        I3 := Rec.Images.Item(3);
        Observer.Observe('distinct', Format((I1 <> I2) and (I2 <> I3) and (I1 <> I3)));
        Observer.Observe('remove first', Format(Rec.Images.Remove(I1)));
        Observer.Observe('count after remove', Format(Rec.Images.Count()));
        Observer.Observe('item1 is old item2', Format(Rec.Images.Item(1) = I2));
        Observer.Observe('item2 is old item3', Format(Rec.Images.Item(2) = I3));
        Rec.Modify();
        Rec.Get('BR1');
        Observer.Observe('after modify get', Format(Rec.Images.Count()) + '|' + Format(Rec.Images.Item(1) = I2) + '|' + Format(Rec.Images.Item(2) = I3));
        Observer.Expect('count', '3');
        Observer.Expect('distinct', 'Yes');
        Observer.Expect('remove first', 'Yes');
        Observer.Expect('count after remove', '2');
        Observer.Expect('item1 is old item2', 'Yes');
        Observer.Expect('item2 is old item3', 'Yes');
        Observer.Expect('after modify get', '2|Yes|Yes');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
