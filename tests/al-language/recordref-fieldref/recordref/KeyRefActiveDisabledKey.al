// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/keyref/keyref-active-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73620 "LT KRA Own Row", 73621 "LT KRA Ext Row" with its table extension 73621 "LT
//   KRA Ext Row Ext", and 73622 "LT KRA Removed Row"; test codeunit 73620
// local object: the keys of the tables and of the extension are what the tests measure.
// Probe (AL Runner issue 10789): KeyRef.Active() of a key with Enabled = false, and whether BC lists such a key at all. Every test
//   walks RR.KeyIndex(1 .. KeyCount()), so the enabled keys of the same table are the control, and a key after the disabled one
//   shows whether the index shifts.
//   Measured by this pull request's CI run 49144443172 on 27.5, 28.5 and 29.0; the readings are asserted verbatim and the three
//   versions agree on all of them.
//   Finding: Active() is No for every disabled key and Yes for every other key, $systemId included. A disabled key stays in the list
//   at its declared place, with its fields. It does not matter how the RecordRef is made (Open, temporary Open, GetTable of a Record
//   or of a temporary Record), whether Active is called on a KeyRef variable or on RR.KeyIndex(i), or whether the table or its
//   extension declares the key. No reading raised. The lists, * for Active No:
//     table 73620   5 keys: 1 Id, 2 Plain, 3 Off,Id *, 4 After, 5 $systemId
//     table 73621   7 keys: 1 Id, 2 Plain, 3 ExtPlain, 4 ExtOff *, 5 BaseOff *, 6 ExtAfter, 7 $systemId
//     table 73622   4 keys: 1 Id, 2 Off *, 3 Live, 4 $systemId (the Removed key takes no index)
//   Keys as declared (the numbers are the order of declaration):
//     table 73620   1 PK (Id), 2 PlainKey (Plain), 3 OffKey (Off, Id), Enabled = false, 4 AfterKey (After)
//     table 73621   1 PK (Id), 2 PlainKey (Plain); its extension, in the same app: ExtPlainKey (ExtPlain), ExtOffKey (ExtOff),
//                   Enabled = false, on a field of the extension, BaseOffKey (BaseOff), Enabled = false, on a field of the table,
//                   ExtAfterKey (ExtAfter)
//     table 73622   1 PK (Id), 2 RemovedKey (Gone), ObsoleteState = Removed on a Removed field, 3 OffKey (Off), Enabled = false,
//                   4 LiveKey (Live)
//   Tests, and the prefix of their reading keys:
//     OwnKey_Open (own)                        RR.Open(table 73620)
//     OwnKey_OpenTemporary (owntemp)           RR.Open(table 73620, true)
//     OwnKey_GetTable (owngettable)            RR.GetTable(Row), Row a Record never read
//     OwnKey_GetTableTemporary (owngettemp)    RR.GetTable(TempRow), TempRow a temporary Record never read
//     OwnKey_KeyIndexDirect (owndirect)        RR.Open(table 73620), Active called on RR.KeyIndex(i) without a KeyRef variable
//     ExtensionKey_Open (ext)                  RR.Open(table 73621)
//     ExtensionKey_OpenTemporary (exttemp)     RR.Open(table 73621, true)
//     AfterRemovedKey_Open (removed)           RR.Open(table 73622)
//   Readings: <prefix>_temporary (RR.IsTemporary()), <prefix>_keycount (RR.KeyCount()) and, for every index i, <prefix>_key<i>_active
//   (KeyRef.Active()), <prefix>_key<i>_fieldcount (KeyRef.FieldCount()) and <prefix>_key<i>_fields (the Name of every FieldIndex).
//   Each is read in a TryFunction of its own; one that raises gives |text and |code (ObserveError) instead.
//   A key with ObsoleteState = Removed has no Active to read: TestKeyMetadataRowVersionRemoved.al (codeunit 68540) pins that BC
//   leaves it out of the list, so no KeyRef for it exists. Table 73622 has the disabled key after one.
//   Not measured: a Removed key on a field that is not Removed; a Removed key in a table extension next to a disabled key; a
//   disabled key or extension in another app or over a Microsoft table; GetTable on the extended table; a disabled key as the current
//   key, or after CurrentKeyIndex or SetCurrentKey; a disabled key with SumIndexFields, Unique or another property; a KeyRef kept
//   after RR.Close or Clear; the Key virtual table (TestKeyVirtualTable.al has it).
// BC versions: 27, 28, 29 by CI
table 73620 "LT KRA Own Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Plain; Integer) { }
        field(3; Off; Integer) { }
        field(4; After; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(PlainKey; Plain) { }
        key(OffKey; Off, Id) { Enabled = false; }
        key(AfterKey; After) { }
    }
}

table 73621 "LT KRA Ext Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Plain; Integer) { }
        field(3; BaseOff; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(PlainKey; Plain) { }
    }
}

tableextension 73621 "LT KRA Ext Row Ext" extends "LT KRA Ext Row"
{
    fields
    {
        field(73620; ExtPlain; Integer) { DataClassification = SystemMetadata; }
        field(73621; ExtOff; Integer) { DataClassification = SystemMetadata; }
        field(73622; ExtAfter; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(ExtPlainKey; ExtPlain) { }
        key(ExtOffKey; ExtOff) { Enabled = false; }
        key(BaseOffKey; BaseOff) { Enabled = false; }
        key(ExtAfterKey; ExtAfter) { }
    }
}

// The Removed key and its Removed field are declared as in "KRV Row" (TestKeyMetadataRowVersionRemoved.Fixtures.al).
table 73622 "LT KRA Removed Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Gone; Integer)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
        field(3; Off; Integer) { }
        field(4; Live; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RemovedKey; Gone)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
        key(OffKey; Off) { Enabled = false; }
        key(LiveKey; Live) { }
    }
}

codeunit 73620 "LT KRA Disabled Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the three tables start empty.
    local procedure Initialize()
    var
        OwnRow: Record "LT KRA Own Row";
        ExtRow: Record "LT KRA Ext Row";
        RemovedRow: Record "LT KRA Removed Row";
    begin
        OwnRow.DeleteAll();
        ExtRow.DeleteAll();
        RemovedRow.DeleteAll();
    end;

    [TryFunction]
    local procedure TryActive(var RR: RecordRef; Index: Integer; var Result: Text)
    var
        KR: KeyRef;
    begin
        KR := RR.KeyIndex(Index);
        Result := Format(KR.Active());
    end;

    [TryFunction]
    local procedure TryActiveDirect(var RR: RecordRef; Index: Integer; var Result: Text)
    begin
        Result := Format(RR.KeyIndex(Index).Active());
    end;

    [TryFunction]
    local procedure TryFieldCount(var RR: RecordRef; Index: Integer; var Result: Text)
    var
        KR: KeyRef;
    begin
        KR := RR.KeyIndex(Index);
        Result := Format(KR.FieldCount());
    end;

    [TryFunction]
    local procedure TryFieldNames(var RR: RecordRef; Index: Integer; var Result: Text)
    var
        KR: KeyRef;
        FR: FieldRef;
        j: Integer;
    begin
        KR := RR.KeyIndex(Index);
        Result := '';
        for j := 1 to KR.FieldCount() do begin
            FR := KR.FieldIndex(j);
            if j > 1 then
                Result += ',';
            Result += FR.Name();
        end;
    end;

    local procedure ObserveResult(var Observer: Codeunit "Probe Observer"; Reading: Text; Ok: Boolean; Result: Text)
    begin
        if Ok then
            Observer.Observe(Reading, Result)
        else
            Observer.ObserveError(Reading);
    end;

    // Reads every key RR.KeyIndex(1 .. KeyCount()) lists. Direct: Active is called on RR.KeyIndex(i), not on a KeyRef variable.
    local procedure ObserveKeys(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Prefix: Text; Direct: Boolean)
    var
        i: Integer;
        Ok: Boolean;
        KeyPrefix: Text;
        Result: Text;
    begin
        ClearLastError();
        Observer.Observe(Prefix + '_temporary', Format(RR.IsTemporary()));
        Observer.Observe(Prefix + '_keycount', Format(RR.KeyCount()));
        for i := 1 to RR.KeyCount() do begin
            KeyPrefix := Prefix + '_key' + Format(i);
            if Direct then
                Ok := TryActiveDirect(RR, i, Result)
            else
                Ok := TryActive(RR, i, Result);
            ObserveResult(Observer, KeyPrefix + '_active', Ok, Result);
            Ok := TryFieldCount(RR, i, Result);
            ObserveResult(Observer, KeyPrefix + '_fieldcount', Ok, Result);
            Ok := TryFieldNames(RR, i, Result);
            ObserveResult(Observer, KeyPrefix + '_fields', Ok, Result);
        end;
    end;

    // A disabled key the table declares, on a RecordRef opened on the table.
    [Test]
    procedure OwnKey_Open()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Own Row");
        ObserveKeys(Observer, RR, 'own', false);
        Observer.Expect('own_temporary', 'No');
        Observer.Expect('own_keycount', '5');
        Observer.Expect('own_key1_active', 'Yes');
        Observer.Expect('own_key1_fieldcount', '1');
        Observer.Expect('own_key1_fields', 'Id');
        Observer.Expect('own_key2_active', 'Yes');
        Observer.Expect('own_key2_fieldcount', '1');
        Observer.Expect('own_key2_fields', 'Plain');
        Observer.Expect('own_key3_active', 'No');
        Observer.Expect('own_key3_fieldcount', '2');
        Observer.Expect('own_key3_fields', 'Off,Id');
        Observer.Expect('own_key4_active', 'Yes');
        Observer.Expect('own_key4_fieldcount', '1');
        Observer.Expect('own_key4_fields', 'After');
        Observer.Expect('own_key5_active', 'Yes');
        Observer.Expect('own_key5_fieldcount', '1');
        Observer.Expect('own_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // The same table, on a temporary RecordRef.
    [Test]
    procedure OwnKey_OpenTemporary()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Own Row", true);
        ObserveKeys(Observer, RR, 'owntemp', false);
        Observer.Expect('owntemp_temporary', 'Yes');
        Observer.Expect('owntemp_keycount', '5');
        Observer.Expect('owntemp_key1_active', 'Yes');
        Observer.Expect('owntemp_key1_fieldcount', '1');
        Observer.Expect('owntemp_key1_fields', 'Id');
        Observer.Expect('owntemp_key2_active', 'Yes');
        Observer.Expect('owntemp_key2_fieldcount', '1');
        Observer.Expect('owntemp_key2_fields', 'Plain');
        Observer.Expect('owntemp_key3_active', 'No');
        Observer.Expect('owntemp_key3_fieldcount', '2');
        Observer.Expect('owntemp_key3_fields', 'Off,Id');
        Observer.Expect('owntemp_key4_active', 'Yes');
        Observer.Expect('owntemp_key4_fieldcount', '1');
        Observer.Expect('owntemp_key4_fields', 'After');
        Observer.Expect('owntemp_key5_active', 'Yes');
        Observer.Expect('owntemp_key5_fieldcount', '1');
        Observer.Expect('owntemp_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // The same table, the RecordRef taken from a Record.
    [Test]
    procedure OwnKey_GetTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT KRA Own Row";
        RR: RecordRef;
    begin
        Initialize();
        RR.GetTable(Row);
        ObserveKeys(Observer, RR, 'owngettable', false);
        Observer.Expect('owngettable_temporary', 'No');
        Observer.Expect('owngettable_keycount', '5');
        Observer.Expect('owngettable_key1_active', 'Yes');
        Observer.Expect('owngettable_key1_fieldcount', '1');
        Observer.Expect('owngettable_key1_fields', 'Id');
        Observer.Expect('owngettable_key2_active', 'Yes');
        Observer.Expect('owngettable_key2_fieldcount', '1');
        Observer.Expect('owngettable_key2_fields', 'Plain');
        Observer.Expect('owngettable_key3_active', 'No');
        Observer.Expect('owngettable_key3_fieldcount', '2');
        Observer.Expect('owngettable_key3_fields', 'Off,Id');
        Observer.Expect('owngettable_key4_active', 'Yes');
        Observer.Expect('owngettable_key4_fieldcount', '1');
        Observer.Expect('owngettable_key4_fields', 'After');
        Observer.Expect('owngettable_key5_active', 'Yes');
        Observer.Expect('owngettable_key5_fieldcount', '1');
        Observer.Expect('owngettable_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // The same table, the RecordRef taken from a temporary Record.
    [Test]
    procedure OwnKey_GetTableTemporary()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT KRA Own Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        RR.GetTable(TempRow);
        ObserveKeys(Observer, RR, 'owngettemp', false);
        Observer.Expect('owngettemp_temporary', 'Yes');
        Observer.Expect('owngettemp_keycount', '5');
        Observer.Expect('owngettemp_key1_active', 'Yes');
        Observer.Expect('owngettemp_key1_fieldcount', '1');
        Observer.Expect('owngettemp_key1_fields', 'Id');
        Observer.Expect('owngettemp_key2_active', 'Yes');
        Observer.Expect('owngettemp_key2_fieldcount', '1');
        Observer.Expect('owngettemp_key2_fields', 'Plain');
        Observer.Expect('owngettemp_key3_active', 'No');
        Observer.Expect('owngettemp_key3_fieldcount', '2');
        Observer.Expect('owngettemp_key3_fields', 'Off,Id');
        Observer.Expect('owngettemp_key4_active', 'Yes');
        Observer.Expect('owngettemp_key4_fieldcount', '1');
        Observer.Expect('owngettemp_key4_fields', 'After');
        Observer.Expect('owngettemp_key5_active', 'Yes');
        Observer.Expect('owngettemp_key5_fieldcount', '1');
        Observer.Expect('owngettemp_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // The same table, Active called on the result of RR.KeyIndex(i).
    [Test]
    procedure OwnKey_KeyIndexDirect()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Own Row");
        ObserveKeys(Observer, RR, 'owndirect', true);
        Observer.Expect('owndirect_temporary', 'No');
        Observer.Expect('owndirect_keycount', '5');
        Observer.Expect('owndirect_key1_active', 'Yes');
        Observer.Expect('owndirect_key1_fieldcount', '1');
        Observer.Expect('owndirect_key1_fields', 'Id');
        Observer.Expect('owndirect_key2_active', 'Yes');
        Observer.Expect('owndirect_key2_fieldcount', '1');
        Observer.Expect('owndirect_key2_fields', 'Plain');
        Observer.Expect('owndirect_key3_active', 'No');
        Observer.Expect('owndirect_key3_fieldcount', '2');
        Observer.Expect('owndirect_key3_fields', 'Off,Id');
        Observer.Expect('owndirect_key4_active', 'Yes');
        Observer.Expect('owndirect_key4_fieldcount', '1');
        Observer.Expect('owndirect_key4_fields', 'After');
        Observer.Expect('owndirect_key5_active', 'Yes');
        Observer.Expect('owndirect_key5_fieldcount', '1');
        Observer.Expect('owndirect_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // Two disabled keys a table extension declares, one on its own field and one on a field of the table.
    [Test]
    procedure ExtensionKey_Open()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Ext Row");
        ObserveKeys(Observer, RR, 'ext', false);
        Observer.Expect('ext_temporary', 'No');
        Observer.Expect('ext_keycount', '7');
        Observer.Expect('ext_key1_active', 'Yes');
        Observer.Expect('ext_key1_fieldcount', '1');
        Observer.Expect('ext_key1_fields', 'Id');
        Observer.Expect('ext_key2_active', 'Yes');
        Observer.Expect('ext_key2_fieldcount', '1');
        Observer.Expect('ext_key2_fields', 'Plain');
        Observer.Expect('ext_key3_active', 'Yes');
        Observer.Expect('ext_key3_fieldcount', '1');
        Observer.Expect('ext_key3_fields', 'ExtPlain');
        Observer.Expect('ext_key4_active', 'No');
        Observer.Expect('ext_key4_fieldcount', '1');
        Observer.Expect('ext_key4_fields', 'ExtOff');
        Observer.Expect('ext_key5_active', 'No');
        Observer.Expect('ext_key5_fieldcount', '1');
        Observer.Expect('ext_key5_fields', 'BaseOff');
        Observer.Expect('ext_key6_active', 'Yes');
        Observer.Expect('ext_key6_fieldcount', '1');
        Observer.Expect('ext_key6_fields', 'ExtAfter');
        Observer.Expect('ext_key7_active', 'Yes');
        Observer.Expect('ext_key7_fieldcount', '1');
        Observer.Expect('ext_key7_fields', '$systemId');
        Observer.Verify();
    end;

    // The same extended table, on a temporary RecordRef.
    [Test]
    procedure ExtensionKey_OpenTemporary()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Ext Row", true);
        ObserveKeys(Observer, RR, 'exttemp', false);
        Observer.Expect('exttemp_temporary', 'Yes');
        Observer.Expect('exttemp_keycount', '7');
        Observer.Expect('exttemp_key1_active', 'Yes');
        Observer.Expect('exttemp_key1_fieldcount', '1');
        Observer.Expect('exttemp_key1_fields', 'Id');
        Observer.Expect('exttemp_key2_active', 'Yes');
        Observer.Expect('exttemp_key2_fieldcount', '1');
        Observer.Expect('exttemp_key2_fields', 'Plain');
        Observer.Expect('exttemp_key3_active', 'Yes');
        Observer.Expect('exttemp_key3_fieldcount', '1');
        Observer.Expect('exttemp_key3_fields', 'ExtPlain');
        Observer.Expect('exttemp_key4_active', 'No');
        Observer.Expect('exttemp_key4_fieldcount', '1');
        Observer.Expect('exttemp_key4_fields', 'ExtOff');
        Observer.Expect('exttemp_key5_active', 'No');
        Observer.Expect('exttemp_key5_fieldcount', '1');
        Observer.Expect('exttemp_key5_fields', 'BaseOff');
        Observer.Expect('exttemp_key6_active', 'Yes');
        Observer.Expect('exttemp_key6_fieldcount', '1');
        Observer.Expect('exttemp_key6_fields', 'ExtAfter');
        Observer.Expect('exttemp_key7_active', 'Yes');
        Observer.Expect('exttemp_key7_fieldcount', '1');
        Observer.Expect('exttemp_key7_fields', '$systemId');
        Observer.Verify();
    end;

    // A disabled key declared after a key with ObsoleteState = Removed.
    [Test]
    procedure AfterRemovedKey_Open()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Removed Row");
        ObserveKeys(Observer, RR, 'removed', false);
        Observer.Expect('removed_temporary', 'No');
        Observer.Expect('removed_keycount', '4');
        Observer.Expect('removed_key1_active', 'Yes');
        Observer.Expect('removed_key1_fieldcount', '1');
        Observer.Expect('removed_key1_fields', 'Id');
        Observer.Expect('removed_key2_active', 'No');
        Observer.Expect('removed_key2_fieldcount', '1');
        Observer.Expect('removed_key2_fields', 'Off');
        Observer.Expect('removed_key3_active', 'Yes');
        Observer.Expect('removed_key3_fieldcount', '1');
        Observer.Expect('removed_key3_fields', 'Live');
        Observer.Expect('removed_key4_active', 'Yes');
        Observer.Expect('removed_key4_fieldcount', '1');
        Observer.Expect('removed_key4_fields', '$systemId');
        Observer.Verify();
    end;
}
