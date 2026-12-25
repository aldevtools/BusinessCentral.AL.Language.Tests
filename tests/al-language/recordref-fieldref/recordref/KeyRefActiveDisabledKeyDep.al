// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-currentkeyindex-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: table 60992 (support app), own table extension 73828; test codeunit 73828.
// local object: the keys of the table extension are what a test measures.
// Probe (AL Runner issues 10789 and 10800): KeyRef.Active() and RecordRef.CurrentKeyIndex of keys with Enabled = false that another
//   app than the test codeunit declares, and of a table extension of the test app on that table.
// BC versions: 27, 28, 29 by CI
tableextension 73828 "LT KDS Dep Row Ext" extends "LT KDS Dep Row"
{
    fields
    {
        field(73829; ExtOff; Integer) { }
        field(73830; ExtLive; Integer) { }
    }

    keys
    {
        key(EOff; ExtOff) { Enabled = false; }
        key(ELive; ExtLive) { }
    }
}

codeunit 73828 "LT KDS Disabled Key Dep"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NoActiveKeyErr: Label 'The LT KDS Dep Row table does not have an active key at index %1.', Comment = '%1 = key index', Locked = true;

    [TryFunction]
    local procedure TrySelectIndex(var RR: RecordRef; Index: Integer)
    begin
        RR.CurrentKeyIndex(Index);
    end;

    local procedure CheckKeys(var RR: RecordRef)
    var
        Flags: Text;
        i: Integer;
    begin
        Assert.AreEqual(9, RR.KeyCount(), 'KeyCount()');
        for i := 1 to RR.KeyCount() do
            Flags += Format(RR.KeyIndex(i).Active(), 0, 2);
        Assert.AreEqual('100001011', Flags, 'Active() by key index');
        for i := 1 to RR.KeyCount() do begin
            RR.CurrentKeyIndex(1);
            if i in [2, 3, 4, 5, 7] then begin
                Assert.IsFalse(TrySelectIndex(RR, i), StrSubstNo('index %1 is selected', i));
                Assert.ExpectedError(StrSubstNo(NoActiveKeyErr, i));
            end else begin
                Assert.IsTrue(TrySelectIndex(RR, i), StrSubstNo('index %1 is not selected', i));
                Assert.AreEqual(i, RR.CurrentKeyIndex(), 'CurrentKeyIndex()');
            end;
        end;
    end;

    [Test]
    procedure DependencyTable_Open()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KDS Dep Row");
        CheckKeys(RR);
    end;

    [Test]
    procedure DependencyTable_Temporary()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT KDS Dep Row", true);
        CheckKeys(RR);
    end;

    [Test]
    procedure DependencyTable_GetTableOfTemporaryRecord()
    var
        TempRow: Record "LT KDS Dep Row" temporary;
        RR: RecordRef;
    begin
        RR.GetTable(TempRow);
        CheckKeys(RR);
    end;

    [Test]
    procedure DependencyTable_DisabledCurrentKeyReadsMinusOne()
    var
        Row: Record "LT KDS Dep Row";
        RR: RecordRef;
    begin
        Row.SetCurrentKey(Off);
        RR.GetTable(Row);
        Assert.AreEqual(-1, RR.CurrentKeyIndex(), 'SetCurrentKey');
        RR.Close();
        Row.Reset();
        Row.SetView('SORTING(OffSum)');
        RR.GetTable(Row);
        Assert.AreEqual(-1, RR.CurrentKeyIndex(), 'SetView');
    end;
}
