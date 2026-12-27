// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-currentkeyindex-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-obsoletestate-property
// Scope: in-scope
// Fixtures used: own table 73829, table extension 73829; test codeunit 73829.
// local object: where the Removed and the disabled keys are declared is what the tests measure.
// Probe (AL Runner issues 10800 and 10802): which number CurrentKeyIndex takes, reads and names in its errors on a table with
//   Removed keys, and a disabled key with Clustered = true.
// BC versions: 27, 28, 29 by CI
table 73829 "LT KRN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Gone; Integer) { }
        field(3; Live; Integer) { }
        field(4; OffClu; Integer) { }
        field(5; Gone2; Integer) { }
        field(6; OffUni; Integer) { }
        field(7; Live2; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = false; }
        key(KGone; Gone) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(KLive; Live) { }
        key(KOffClu; OffClu) { Enabled = false; Clustered = true; }
        key(KGone2; Gone2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(KOffUni; OffUni) { Enabled = false; Unique = true; }
        key(KLive2; Live2) { }
    }
}

tableextension 73829 "LT KRN Row Ext" extends "LT KRN Row"
{
    fields
    {
        field(73829; ExtGone; Integer) { }
        field(73830; ExtOff; Integer) { }
        field(73831; ExtLive; Integer) { }
    }

    keys
    {
        key(EGone; ExtGone) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(EOff; ExtOff) { Enabled = false; }
        key(ELive; ExtLive) { }
    }
}

codeunit 73829 "LT KRN Removed Key Index"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NoActiveKeyErr: Label 'The LT KRN Row table does not have an active key at index %1.', Comment = '%1 = key number', Locked = true;
        OutsideErr: Label 'Index was outside the bounds of the array.', Locked = true;
        OverflowErr: Label 'Arithmetic operation resulted in an overflow.', Locked = true;

    [Test]
    procedure KeyIndexAndActiveCountNoRemovedKey()
    var
        RR: RecordRef;
        Flags: Text;
        i: Integer;
    begin
        RR.Open(Database::"LT KRN Row");
        Assert.AreEqual(8, RR.KeyCount(), 'KeyCount()');
        for i := 1 to RR.KeyCount() do
            Flags += Format(RR.KeyIndex(i).Active(), 0, 2);
        Assert.AreEqual('11001011', Flags, 'Active() by key index');
    end;

    [Test]
    procedure DeclaredKeyIsSelectedAndReadByItsKeyIndex()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KRN Row");
        RR.CurrentKeyIndex(5);
        // Selected by key index 5, read back as 7, the "No." of its Key table row (the Removed keys count there).
        Assert.AreEqual(7, RR.CurrentKeyIndex(), 'KLive2');
        Assert.AreEqual('Live2', RR.CurrentKey(), 'CurrentKey() of KLive2');
        RR.CurrentKeyIndex(7);
        Assert.AreEqual(7, RR.CurrentKeyIndex(), 'ELive');
        Assert.AreEqual('ExtLive', RR.CurrentKey(), 'CurrentKey() of ELive');
    end;

    [Test]
    procedure SystemIdKeyReadsItsKeyTableNumber()
    var
        Row: Record "LT KRN Row";
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KRN Row");
        RR.CurrentKeyIndex(8);
        Assert.AreEqual(11, RR.CurrentKeyIndex(), 'selected by its key index');
        RR.Close();
        Row.SetCurrentKey(SystemId);
        RR.GetTable(Row);
        Assert.AreEqual(11, RR.CurrentKeyIndex(), 'SetCurrentKey(SystemId)');
    end;

    [Test]
    procedure DisabledKeyErrorNamesItsKeyTableNumber()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KRN Row");
        asserterror RR.CurrentKeyIndex(3);
        Assert.ExpectedError(StrSubstNo(NoActiveKeyErr, 4));
        asserterror RR.CurrentKeyIndex(4);
        Assert.ExpectedError(StrSubstNo(NoActiveKeyErr, 6));
        asserterror RR.CurrentKeyIndex(6);
        Assert.ExpectedError(StrSubstNo(NoActiveKeyErr, 9));
        Assert.AreEqual(1, RR.CurrentKeyIndex(), 'the current key stays');
    end;

    [Test]
    procedure IndexOutsideRaisesTheArrayError()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KRN Row");
        asserterror RR.CurrentKeyIndex(0);
        Assert.ExpectedError(OutsideErr);
        asserterror RR.CurrentKeyIndex(9);
        Assert.ExpectedError(OutsideErr);
        asserterror RR.CurrentKeyIndex(11);
        Assert.ExpectedError(OutsideErr);
        Assert.AreEqual(1, RR.CurrentKeyIndex(), 'the current key stays');
    end;

    [Test]
    procedure SmallestIntegerRaisesTheOverflowError()
    var
        RR: RecordRef;
        Smallest: Integer;
    begin
        RR.Open(Database::"LT KRN Row");
        Smallest := -2147483647;
        Smallest -= 1;
        asserterror RR.CurrentKeyIndex(Smallest);
        Assert.ExpectedError(OverflowErr);
        Assert.AreEqual(1, RR.CurrentKeyIndex(), 'the current key stays');
    end;
}
