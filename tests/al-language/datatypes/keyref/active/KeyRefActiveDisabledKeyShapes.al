// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-currentkeyindex-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: own table 73827, table extension 73827; test codeunit 73827; Base Application table 15 "G/L Account".
// local object: the keys of the table and of its extension are what the tests measure.
// Probe (AL Runner issues 10789 and 10800): KeyRef.Active() and RecordRef.CurrentKeyIndex of keys with Enabled = false beside the
//   properties MaintainSQLIndex, MaintainSIFTIndex, Clustered = false and ObsoleteState = Pending without a reason, for a table
//   extension, on a temporary RecordRef, after RecordRef.GetTable of a temporary Record, and of a Microsoft table.
// BC versions: 27, 28, 29 by CI
table 73827 "LT KDS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Bare; Integer) { }
        field(3; NoSql; Integer) { }
        field(4; NoSift; Integer) { }
        field(5; NotClu; Integer) { }
        field(6; Live; Integer) { }
        field(7; Amt; Decimal) { }
    }

    keys
    {
        key(PK; Id) { }
        key(KBare; Bare) { Enabled = false; ObsoleteState = Pending; }
        key(KNoSql; NoSql) { Enabled = false; MaintainSQLIndex = false; }
        key(KNoSift; NoSift) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(KNotClu; NotClu) { Enabled = false; Clustered = false; }
        key(KLive; Live) { }
    }
}

tableextension 73827 "LT KDS Row Ext" extends "LT KDS Row"
{
    fields
    {
        field(73827; ExtOff; Integer) { }
        field(73828; ExtLive; Integer) { }
    }

    keys
    {
        key(EOff; ExtOff) { Enabled = false; }
        key(ELive; ExtLive) { }
    }
}

codeunit 73827 "LT KDS Disabled Key Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NoActiveKeyErr: Label 'The LT KDS Row table does not have an active key at index %1.', Comment = '%1 = key index', Locked = true;

    local procedure ActiveFlags(var RR: RecordRef): Text
    var
        Flags: Text;
        i: Integer;
    begin
        for i := 1 to RR.KeyCount() do
            Flags += Format(RR.KeyIndex(i).Active(), 0, 2);
        exit(Flags);
    end;

    [TryFunction]
    local procedure TrySelectIndex(var RR: RecordRef; Index: Integer)
    begin
        RR.CurrentKeyIndex(Index);
    end;

    local procedure CheckSelectByIndex(var RR: RecordRef)
    var
        i: Integer;
    begin
        for i := 1 to RR.KeyCount() do begin
            RR.CurrentKeyIndex(1);
            if i in [2, 3, 4, 5, 7] then begin
                Assert.IsFalse(TrySelectIndex(RR, i), StrSubstNo('index %1 is selected', i));
                Assert.ExpectedError(StrSubstNo(NoActiveKeyErr, i));
                Assert.AreEqual(1, RR.CurrentKeyIndex(), 'the current key stays');
            end else begin
                Assert.IsTrue(TrySelectIndex(RR, i), StrSubstNo('index %1 is not selected', i));
                Assert.AreEqual(i, RR.CurrentKeyIndex(), 'CurrentKeyIndex()');
            end;
        end;
    end;

    [Test]
    procedure PropertyAndExtensionKeys_Open()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KDS Row");
        Assert.AreEqual(9, RR.KeyCount(), 'KeyCount()');
        Assert.AreEqual('100001011', ActiveFlags(RR), 'Active() by key index');
        CheckSelectByIndex(RR);
    end;

    [Test]
    procedure DisabledKeys_TemporaryRecordRef()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KDS Row", true);
        Assert.AreEqual('100001011', ActiveFlags(RR), 'Active() by key index');
        CheckSelectByIndex(RR);
    end;

    [Test]
    procedure DisabledKeys_GetTableOfTemporaryRecord()
    var
        TempRow: Record "LT KDS Row" temporary;
        RR: RecordRef;
    begin
        RR.GetTable(TempRow);
        Assert.AreEqual('100001011', ActiveFlags(RR), 'Active() by key index');
        CheckSelectByIndex(RR);
    end;

    [Test]
    procedure DisabledCurrentKey_GetTableReadsMinusOne()
    var
        Row: Record "LT KDS Row";
        TempRow: Record "LT KDS Row" temporary;
        RR: RecordRef;
    begin
        TempRow.SetCurrentKey(Bare);
        RR.GetTable(TempRow);
        Assert.AreEqual(-1, RR.CurrentKeyIndex(), 'temporary Record, SetCurrentKey');
        RR.Close();
        Row.SetView('SORTING(ExtOff)');
        RR.GetTable(Row);
        Assert.AreEqual(-1, RR.CurrentKeyIndex(), 'stored Record, SetView on the extension key');
    end;

    [Test]
    procedure DisabledKey_SetViewOnRecordRefReadsMinusOne()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KDS Row", true);
        RR.SetView('SORTING(Bare)');
        Assert.AreEqual(-1, RR.CurrentKeyIndex(), 'temporary RecordRef, SetView');
    end;

    [Test]
    procedure MicrosoftTable_DisabledKeyByIndexAndTemporary()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"G/L Account");
        Assert.IsFalse(TrySelectIndex(RR, 6), 'index 6 is selected');
        Assert.ExpectedError('The G/L Account table does not have an active key at index 6.');
        RR.Close();
        RR.Open(Database::"G/L Account", true);
        Assert.IsFalse(RR.KeyIndex(6).Active(), 'Active() of key 6, temporary');
        Assert.IsTrue(RR.KeyIndex(8).Active(), 'Active() of key 8, temporary');
    end;
}
