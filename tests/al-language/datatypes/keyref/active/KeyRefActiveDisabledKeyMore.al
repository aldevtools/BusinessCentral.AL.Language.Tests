// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/keyref/keyref-active-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 73620, 73621 and 73622 (KeyRefActiveDisabledKey.al); own table 73640 "LT KRA Property
//   Row"; helper codeunit 73642 "LT KRA Key Reader", which KeyRefActiveDisabledKeyMs.al uses too; test codeunit 73640
// local object: the keys of the table are what the tests measure.
// Probe (AL Runner issue 10789): KeyRef.Active() of a key with Enabled = false in the shapes KeyRefActiveDisabledKey.al (codeunit 73620)
//   does not have: beside another key property, as the current key, on a KeyRef kept after its RecordRef is closed or cleared, and by
//   RR.GetTable on an extended table. The enabled keys of the same table are the control.
//   Measured by this pull request's CI run 49147478506 on 27.5, 28.5 and 29.0; the readings are asserted verbatim and the three
//   versions agree on all of them.
//   Findings:
//     Active() equals the property Enabled in every cell: No for a disabled key, also with SumIndexFields, Unique = true or
//       ObsoleteState = Pending, as the current key, and on the extended table by GetTable; Yes for every other key.
//     RR.CurrentKeyIndex(3) on the disabled key raises DB:KeyNotFound, and the current key stays 1 (Id).
//     Row.SetCurrentKey(Off, Id) is accepted. After RR.GetTable(Row), CurrentKey() is 'Off,Id' and CurrentKeyIndex() is -1. With the
//       enabled key it is 4.
//     A KeyRef kept after RR.Close() or Clear(RR) still answers Active, FieldCount and the field names, as before the step.
//     Key virtual table: Active agrees with the column Enabled on every key, so each _cmp_differ is empty. It has a row for the Removed
//       key of table 73622 (Gone, Enabled = Yes), which KeyIndex does not list; there only the primary key has the same number on
//       both sides.
//   Table 73640, in this order: PK (Id), SumOffKey (SumOff), Enabled = false and SumIndexFields = Amount, UniqueOffKey (UniqueOff),
//   Enabled = false and Unique = true, PendingOffKey (PendingOff), Enabled = false and ObsoleteState = Pending, AfterKey (After).
//   Table 73620: key 3 (Off, Id) is the disabled one, key 4 (After) is enabled.
//   Tests, and the prefix of their reading keys:
//     PropertyKeys_Open (prop)                     RR.Open(table 73640)
//     CurrentKeyIndex_DisabledKey (cidxoff)        RR.Open(table 73620), RR.CurrentKeyIndex(3)
//     CurrentKeyIndex_EnabledKey (cidxon)          control: RR.CurrentKeyIndex(4)
//     SetCurrentKey_DisabledKey (setoff)           Row.SetCurrentKey(Off, Id), then RR.GetTable(Row), table 73620
//     SetCurrentKey_EnabledKey (seton)             control: Row.SetCurrentKey(After), then RR.GetTable(Row)
//     KeptKeyRef_AfterClose (close)                KeyRefs of keys 3 and 4 of table 73620, kept in variables, read after RR.Close()
//     KeptKeyRef_AfterClear (clear)                the same, read after Clear(RR)
//     ExtensionKey_GetTable (extgettable)          RR.GetTable(Row), table 73621 with its table extension
//     ExtensionKey_GetTableTemporary (extgettemp)  the same with a temporary Record
//     KeyTable_OwnTables (own, ext, removed)       the comparison below, for tables 73620, 73621 and 73622
//   Readings of a key list: <prefix>_temporary, <prefix>_keycount and, for every index i, <prefix>_key<i>_active, _fieldcount and
//   _fields, as in codeunit 73620. The four current key tests read <prefix>_select first ('ok', or |text and |code of the error when
//   BC refuses the key), then <prefix>_currentkeyindex and <prefix>_currentkey.
//   The kept KeyRefs: <prefix>_off_before and <prefix>_on_before (Active before the step), then <prefix>_off_active, _off_fieldcount,
//   _off_fields and the same with _on_ after it.
//   Comparison of KeyRef.Active() with the column Enabled of the Key virtual table, matched by the field names of the key, not by the
//   index: <prefix>_cmp_keyrefs (number of keys KeyIndex lists), _cmp_keyrows (rows of the Key table), _cmp_agree (keys on which the
//   two agree), _cmp_sameno (keys whose index equals the column "No."), _cmp_differ (the keys that do not agree, or that have no
//   row) and _cmp_rowsonly (rows with no KeyRef). PropertyKeys_Open has it too.
//   Every step that can raise runs in a TryFunction of its own; one that raises gives |text and |code (ObserveError) instead.
//   Not measured: a disabled key with two other properties, or with MaintainSqlIndex, MaintainSiftIndex, IncludedFields or SqlIndex;
//   reading rows while a disabled key is the current key; a KeyRef kept after the RecordRef is opened on another table; a Removed key
//   on a field that is not Removed; a Removed key in a table extension next to a disabled key.
// BC versions: 27, 28, 29 by CI
table 73640 "LT KRA Property Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; SumOff; Integer) { }
        field(3; UniqueOff; Integer) { }
        field(4; PendingOff; Integer) { }
        field(5; After; Integer) { }
        field(6; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(SumOffKey; SumOff) { Enabled = false; SumIndexFields = Amount; }
        key(UniqueOffKey; UniqueOff) { Enabled = false; Unique = true; }
        key(PendingOffKey; PendingOff)
        {
            Enabled = false;
            ObsoleteState = Pending;
            ObsoleteReason = 'pending in fixture';
            ObsoleteTag = '1.0';
        }
        key(AfterKey; After) { }
    }
}

codeunit 73640 "LT KRA Disabled Key More"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reader: Codeunit "LT KRA Key Reader";

    // Every test's first line: the tables start empty.
    local procedure Initialize()
    var
        OwnRow: Record "LT KRA Own Row";
        ExtRow: Record "LT KRA Ext Row";
        RemovedRow: Record "LT KRA Removed Row";
        PropertyRow: Record "LT KRA Property Row";
    begin
        OwnRow.DeleteAll();
        ExtRow.DeleteAll();
        RemovedRow.DeleteAll();
        PropertyRow.DeleteAll();
    end;

    [TryFunction]
    local procedure TrySelectIndex(var RR: RecordRef; Index: Integer)
    begin
        RR.CurrentKeyIndex(Index);
    end;

    [TryFunction]
    local procedure TrySelectDisabled(var Row: Record "LT KRA Own Row")
    begin
        Row.SetCurrentKey(Off, Id);
    end;

    [TryFunction]
    local procedure TrySelectEnabled(var Row: Record "LT KRA Own Row")
    begin
        Row.SetCurrentKey(After);
    end;

    [TryFunction]
    local procedure TryCurrentKeyIndex(var RR: RecordRef; var Result: Text)
    begin
        Result := Format(RR.CurrentKeyIndex());
    end;

    [TryFunction]
    local procedure TryCurrentKey(var RR: RecordRef; var Result: Text)
    begin
        Result := RR.CurrentKey();
    end;

    local procedure ObserveCurrentKey(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Prefix: Text)
    var
        Ok: Boolean;
        Result: Text;
    begin
        Ok := TryCurrentKeyIndex(RR, Result);
        Reader.ObserveResult(Observer, Prefix + '_currentkeyindex', Ok, Result);
        Ok := TryCurrentKey(RR, Result);
        Reader.ObserveResult(Observer, Prefix + '_currentkey', Ok, Result);
        Reader.ObserveKeys(Observer, RR, Prefix);
    end;

    // A disabled key with SumIndexFields, one with Unique = true and one with ObsoleteState = Pending.
    [Test]
    procedure PropertyKeys_Open()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT KRA Property Row");
        Reader.ObserveKeys(Observer, RR, 'prop');
        Reader.ObserveComparison(Observer, RR, 'prop');
        Observer.Expect('prop_temporary', 'No');
        Observer.Expect('prop_keycount', '6');
        Observer.Expect('prop_key1_active', 'Yes');
        Observer.Expect('prop_key1_fieldcount', '1');
        Observer.Expect('prop_key1_fields', 'Id');
        Observer.Expect('prop_key2_active', 'No');
        Observer.Expect('prop_key2_fieldcount', '1');
        Observer.Expect('prop_key2_fields', 'SumOff');
        Observer.Expect('prop_key3_active', 'No');
        Observer.Expect('prop_key3_fieldcount', '1');
        Observer.Expect('prop_key3_fields', 'UniqueOff');
        Observer.Expect('prop_key4_active', 'No');
        Observer.Expect('prop_key4_fieldcount', '1');
        Observer.Expect('prop_key4_fields', 'PendingOff');
        Observer.Expect('prop_key5_active', 'Yes');
        Observer.Expect('prop_key5_fieldcount', '1');
        Observer.Expect('prop_key5_fields', 'After');
        Observer.Expect('prop_key6_active', 'Yes');
        Observer.Expect('prop_key6_fieldcount', '1');
        Observer.Expect('prop_key6_fields', '$systemId');
        Observer.Expect('prop_cmp', 'ok');
        Observer.Expect('prop_cmp_keyrefs', '6');
        Observer.Expect('prop_cmp_keyrows', '6');
        Observer.Expect('prop_cmp_agree', '6');
        Observer.Expect('prop_cmp_sameno', '6');
        Observer.Expect('prop_cmp_differ', '');
        Observer.Expect('prop_cmp_rowsonly', '');
        Observer.Verify();
    end;

    // The disabled key as the current key, by its index.
    [Test]
    procedure CurrentKeyIndex_DisabledKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Ok: Boolean;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT KRA Own Row");
        Ok := TrySelectIndex(RR, 3);
        Reader.ObserveResult(Observer, 'cidxoff_select', Ok, 'ok');
        ObserveCurrentKey(Observer, RR, 'cidxoff');
        Observer.Expect('cidxoff_select|text', 'The LT KRA Own Row table does not have an active key at index 3.');
        Observer.Expect('cidxoff_select|code', 'DB:KeyNotFound');
        Observer.Expect('cidxoff_currentkeyindex', '1');
        Observer.Expect('cidxoff_currentkey', 'Id');
        Observer.Expect('cidxoff_temporary', 'No');
        Observer.Expect('cidxoff_keycount', '5');
        Observer.Expect('cidxoff_key1_active', 'Yes');
        Observer.Expect('cidxoff_key1_fieldcount', '1');
        Observer.Expect('cidxoff_key1_fields', 'Id');
        Observer.Expect('cidxoff_key2_active', 'Yes');
        Observer.Expect('cidxoff_key2_fieldcount', '1');
        Observer.Expect('cidxoff_key2_fields', 'Plain');
        Observer.Expect('cidxoff_key3_active', 'No');
        Observer.Expect('cidxoff_key3_fieldcount', '2');
        Observer.Expect('cidxoff_key3_fields', 'Off,Id');
        Observer.Expect('cidxoff_key4_active', 'Yes');
        Observer.Expect('cidxoff_key4_fieldcount', '1');
        Observer.Expect('cidxoff_key4_fields', 'After');
        Observer.Expect('cidxoff_key5_active', 'Yes');
        Observer.Expect('cidxoff_key5_fieldcount', '1');
        Observer.Expect('cidxoff_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // Control: an enabled key as the current key, by its index.
    [Test]
    procedure CurrentKeyIndex_EnabledKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Ok: Boolean;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT KRA Own Row");
        Ok := TrySelectIndex(RR, 4);
        Reader.ObserveResult(Observer, 'cidxon_select', Ok, 'ok');
        ObserveCurrentKey(Observer, RR, 'cidxon');
        Observer.Expect('cidxon_select', 'ok');
        Observer.Expect('cidxon_currentkeyindex', '4');
        Observer.Expect('cidxon_currentkey', 'After');
        Observer.Expect('cidxon_temporary', 'No');
        Observer.Expect('cidxon_keycount', '5');
        Observer.Expect('cidxon_key1_active', 'Yes');
        Observer.Expect('cidxon_key1_fieldcount', '1');
        Observer.Expect('cidxon_key1_fields', 'Id');
        Observer.Expect('cidxon_key2_active', 'Yes');
        Observer.Expect('cidxon_key2_fieldcount', '1');
        Observer.Expect('cidxon_key2_fields', 'Plain');
        Observer.Expect('cidxon_key3_active', 'No');
        Observer.Expect('cidxon_key3_fieldcount', '2');
        Observer.Expect('cidxon_key3_fields', 'Off,Id');
        Observer.Expect('cidxon_key4_active', 'Yes');
        Observer.Expect('cidxon_key4_fieldcount', '1');
        Observer.Expect('cidxon_key4_fields', 'After');
        Observer.Expect('cidxon_key5_active', 'Yes');
        Observer.Expect('cidxon_key5_fieldcount', '1');
        Observer.Expect('cidxon_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // The disabled key as the current key of a Record, then GetTable.
    [Test]
    procedure SetCurrentKey_DisabledKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT KRA Own Row";
        RR: RecordRef;
        Ok: Boolean;
    begin
        Initialize();
        ClearLastError();
        Ok := TrySelectDisabled(Row);
        Reader.ObserveResult(Observer, 'setoff_select', Ok, 'ok');
        RR.GetTable(Row);
        ObserveCurrentKey(Observer, RR, 'setoff');
        Observer.Expect('setoff_select', 'ok');
        Observer.Expect('setoff_currentkeyindex', '-1');
        Observer.Expect('setoff_currentkey', 'Off,Id');
        Observer.Expect('setoff_temporary', 'No');
        Observer.Expect('setoff_keycount', '5');
        Observer.Expect('setoff_key1_active', 'Yes');
        Observer.Expect('setoff_key1_fieldcount', '1');
        Observer.Expect('setoff_key1_fields', 'Id');
        Observer.Expect('setoff_key2_active', 'Yes');
        Observer.Expect('setoff_key2_fieldcount', '1');
        Observer.Expect('setoff_key2_fields', 'Plain');
        Observer.Expect('setoff_key3_active', 'No');
        Observer.Expect('setoff_key3_fieldcount', '2');
        Observer.Expect('setoff_key3_fields', 'Off,Id');
        Observer.Expect('setoff_key4_active', 'Yes');
        Observer.Expect('setoff_key4_fieldcount', '1');
        Observer.Expect('setoff_key4_fields', 'After');
        Observer.Expect('setoff_key5_active', 'Yes');
        Observer.Expect('setoff_key5_fieldcount', '1');
        Observer.Expect('setoff_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // Control: an enabled key as the current key of a Record, then GetTable.
    [Test]
    procedure SetCurrentKey_EnabledKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT KRA Own Row";
        RR: RecordRef;
        Ok: Boolean;
    begin
        Initialize();
        ClearLastError();
        Ok := TrySelectEnabled(Row);
        Reader.ObserveResult(Observer, 'seton_select', Ok, 'ok');
        RR.GetTable(Row);
        ObserveCurrentKey(Observer, RR, 'seton');
        Observer.Expect('seton_select', 'ok');
        Observer.Expect('seton_currentkeyindex', '4');
        Observer.Expect('seton_currentkey', 'After');
        Observer.Expect('seton_temporary', 'No');
        Observer.Expect('seton_keycount', '5');
        Observer.Expect('seton_key1_active', 'Yes');
        Observer.Expect('seton_key1_fieldcount', '1');
        Observer.Expect('seton_key1_fields', 'Id');
        Observer.Expect('seton_key2_active', 'Yes');
        Observer.Expect('seton_key2_fieldcount', '1');
        Observer.Expect('seton_key2_fields', 'Plain');
        Observer.Expect('seton_key3_active', 'No');
        Observer.Expect('seton_key3_fieldcount', '2');
        Observer.Expect('seton_key3_fields', 'Off,Id');
        Observer.Expect('seton_key4_active', 'Yes');
        Observer.Expect('seton_key4_fieldcount', '1');
        Observer.Expect('seton_key4_fields', 'After');
        Observer.Expect('seton_key5_active', 'Yes');
        Observer.Expect('seton_key5_fieldcount', '1');
        Observer.Expect('seton_key5_fields', '$systemId');
        Observer.Verify();
    end;

    // A KeyRef of the disabled key and one of an enabled key, read after RR.Close().
    [Test]
    procedure KeptKeyRef_AfterClose()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OffKey: KeyRef;
        OnKey: KeyRef;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT KRA Own Row");
        OffKey := RR.KeyIndex(3);
        OnKey := RR.KeyIndex(4);
        Reader.ObserveActive(Observer, OffKey, 'close_off_before');
        Reader.ObserveActive(Observer, OnKey, 'close_on_before');
        RR.Close();
        Reader.ObserveKey(Observer, OffKey, 'close_off');
        Reader.ObserveKey(Observer, OnKey, 'close_on');
        Observer.Expect('close_off_before', 'No');
        Observer.Expect('close_on_before', 'Yes');
        Observer.Expect('close_off_active', 'No');
        Observer.Expect('close_off_fieldcount', '2');
        Observer.Expect('close_off_fields', 'Off,Id');
        Observer.Expect('close_on_active', 'Yes');
        Observer.Expect('close_on_fieldcount', '1');
        Observer.Expect('close_on_fields', 'After');
        Observer.Verify();
    end;

    // The same two KeyRefs, read after Clear(RR).
    [Test]
    procedure KeptKeyRef_AfterClear()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OffKey: KeyRef;
        OnKey: KeyRef;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT KRA Own Row");
        OffKey := RR.KeyIndex(3);
        OnKey := RR.KeyIndex(4);
        Reader.ObserveActive(Observer, OffKey, 'clear_off_before');
        Reader.ObserveActive(Observer, OnKey, 'clear_on_before');
        Clear(RR);
        Reader.ObserveKey(Observer, OffKey, 'clear_off');
        Reader.ObserveKey(Observer, OnKey, 'clear_on');
        Observer.Expect('clear_off_before', 'No');
        Observer.Expect('clear_on_before', 'Yes');
        Observer.Expect('clear_off_active', 'No');
        Observer.Expect('clear_off_fieldcount', '2');
        Observer.Expect('clear_off_fields', 'Off,Id');
        Observer.Expect('clear_on_active', 'Yes');
        Observer.Expect('clear_on_fieldcount', '1');
        Observer.Expect('clear_on_fields', 'After');
        Observer.Verify();
    end;

    // The extended table, the RecordRef taken from a Record.
    [Test]
    procedure ExtensionKey_GetTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT KRA Ext Row";
        RR: RecordRef;
    begin
        Initialize();
        RR.GetTable(Row);
        Reader.ObserveKeys(Observer, RR, 'extgettable');
        Observer.Expect('extgettable_temporary', 'No');
        Observer.Expect('extgettable_keycount', '7');
        Observer.Expect('extgettable_key1_active', 'Yes');
        Observer.Expect('extgettable_key1_fieldcount', '1');
        Observer.Expect('extgettable_key1_fields', 'Id');
        Observer.Expect('extgettable_key2_active', 'Yes');
        Observer.Expect('extgettable_key2_fieldcount', '1');
        Observer.Expect('extgettable_key2_fields', 'Plain');
        Observer.Expect('extgettable_key3_active', 'Yes');
        Observer.Expect('extgettable_key3_fieldcount', '1');
        Observer.Expect('extgettable_key3_fields', 'ExtPlain');
        Observer.Expect('extgettable_key4_active', 'No');
        Observer.Expect('extgettable_key4_fieldcount', '1');
        Observer.Expect('extgettable_key4_fields', 'ExtOff');
        Observer.Expect('extgettable_key5_active', 'No');
        Observer.Expect('extgettable_key5_fieldcount', '1');
        Observer.Expect('extgettable_key5_fields', 'BaseOff');
        Observer.Expect('extgettable_key6_active', 'Yes');
        Observer.Expect('extgettable_key6_fieldcount', '1');
        Observer.Expect('extgettable_key6_fields', 'ExtAfter');
        Observer.Expect('extgettable_key7_active', 'Yes');
        Observer.Expect('extgettable_key7_fieldcount', '1');
        Observer.Expect('extgettable_key7_fields', '$systemId');
        Observer.Verify();
    end;

    // The extended table, the RecordRef taken from a temporary Record.
    [Test]
    procedure ExtensionKey_GetTableTemporary()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT KRA Ext Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        RR.GetTable(TempRow);
        Reader.ObserveKeys(Observer, RR, 'extgettemp');
        Observer.Expect('extgettemp_temporary', 'Yes');
        Observer.Expect('extgettemp_keycount', '7');
        Observer.Expect('extgettemp_key1_active', 'Yes');
        Observer.Expect('extgettemp_key1_fieldcount', '1');
        Observer.Expect('extgettemp_key1_fields', 'Id');
        Observer.Expect('extgettemp_key2_active', 'Yes');
        Observer.Expect('extgettemp_key2_fieldcount', '1');
        Observer.Expect('extgettemp_key2_fields', 'Plain');
        Observer.Expect('extgettemp_key3_active', 'Yes');
        Observer.Expect('extgettemp_key3_fieldcount', '1');
        Observer.Expect('extgettemp_key3_fields', 'ExtPlain');
        Observer.Expect('extgettemp_key4_active', 'No');
        Observer.Expect('extgettemp_key4_fieldcount', '1');
        Observer.Expect('extgettemp_key4_fields', 'ExtOff');
        Observer.Expect('extgettemp_key5_active', 'No');
        Observer.Expect('extgettemp_key5_fieldcount', '1');
        Observer.Expect('extgettemp_key5_fields', 'BaseOff');
        Observer.Expect('extgettemp_key6_active', 'Yes');
        Observer.Expect('extgettemp_key6_fieldcount', '1');
        Observer.Expect('extgettemp_key6_fields', 'ExtAfter');
        Observer.Expect('extgettemp_key7_active', 'Yes');
        Observer.Expect('extgettemp_key7_fieldcount', '1');
        Observer.Expect('extgettemp_key7_fields', '$systemId');
        Observer.Verify();
    end;

    // Active against the column Enabled of the Key virtual table, for the three tables of codeunit 73620.
    [Test]
    procedure KeyTable_OwnTables()
    var
        Observer: Codeunit "Probe Observer";
        OwnRef: RecordRef;
        ExtRef: RecordRef;
        RemovedRef: RecordRef;
    begin
        Initialize();
        OwnRef.Open(Database::"LT KRA Own Row");
        Reader.ObserveComparison(Observer, OwnRef, 'own');
        ExtRef.Open(Database::"LT KRA Ext Row");
        Reader.ObserveComparison(Observer, ExtRef, 'ext');
        RemovedRef.Open(Database::"LT KRA Removed Row");
        Reader.ObserveComparison(Observer, RemovedRef, 'removed');
        Observer.Expect('own_cmp', 'ok');
        Observer.Expect('own_cmp_keyrefs', '5');
        Observer.Expect('own_cmp_keyrows', '5');
        Observer.Expect('own_cmp_agree', '5');
        Observer.Expect('own_cmp_sameno', '5');
        Observer.Expect('own_cmp_differ', '');
        Observer.Expect('own_cmp_rowsonly', '');
        Observer.Expect('ext_cmp', 'ok');
        Observer.Expect('ext_cmp_keyrefs', '7');
        Observer.Expect('ext_cmp_keyrows', '7');
        Observer.Expect('ext_cmp_agree', '7');
        Observer.Expect('ext_cmp_sameno', '7');
        Observer.Expect('ext_cmp_differ', '');
        Observer.Expect('ext_cmp_rowsonly', '');
        Observer.Expect('removed_cmp', 'ok');
        Observer.Expect('removed_cmp_keyrefs', '4');
        Observer.Expect('removed_cmp_keyrows', '5');
        Observer.Expect('removed_cmp_agree', '4');
        Observer.Expect('removed_cmp_sameno', '1');
        Observer.Expect('removed_cmp_differ', '');
        Observer.Expect('removed_cmp_rowsonly', '[Gone enabled=Yes]');
        Observer.Verify();
    end;
}

// Plain helper, no state: the readings of one key, of a key list, and the comparison with the Key virtual table.
codeunit 73642 "LT KRA Key Reader"
{
    [TryFunction]
    local procedure TryKeyIndex(var RR: RecordRef; Index: Integer; var KR: KeyRef)
    begin
        KR := RR.KeyIndex(Index);
    end;

    [TryFunction]
    local procedure TryActive(var KR: KeyRef; var Result: Text)
    begin
        Result := Format(KR.Active());
    end;

    [TryFunction]
    local procedure TryFieldCount(var KR: KeyRef; var Result: Text)
    begin
        Result := Format(KR.FieldCount());
    end;

    [TryFunction]
    local procedure TryFieldNames(var KR: KeyRef; var Result: Text)
    var
        FR: FieldRef;
        j: Integer;
    begin
        Result := '';
        for j := 1 to KR.FieldCount() do begin
            FR := KR.FieldIndex(j);
            if j > 1 then
                Result += ',';
            Result += FR.Name();
        end;
    end;

    [TryFunction]
    local procedure TryCompare(var RR: RecordRef; var KeyRefs: Integer; var KeyRows: Integer; var Agree: Integer; var SameNo: Integer; var Differ: Text; var RowsOnly: Text)
    var
        KeyRow: Record "Key";
        KR: KeyRef;
        Names: Text;
        Seen: List of [Text];
        i: Integer;
        Found: Boolean;
    begin
        KeyRow.SetRange(TableNo, RR.Number());
        KeyRefs := RR.KeyCount();
        for i := 1 to KeyRefs do begin
            KR := RR.KeyIndex(i);
            TryFieldNamesOrError(KR, Names);
            Seen.Add(Names);
            Found := false;
            if KeyRow.FindSet() then
                repeat
                    if KeyRow."Key" = Names then begin
                        Found := true;
                        if KeyRow.Enabled = KR.Active() then
                            Agree += 1
                        else
                            Differ += '[' + Names + ' active=' + Format(KR.Active()) + ' enabled=' + Format(KeyRow.Enabled) + ']';
                        if KeyRow."No." = i then
                            SameNo += 1;
                    end;
                until (KeyRow.Next() = 0) or Found;
            if not Found then
                Differ += '[' + Names + ' active=' + Format(KR.Active()) + ' no row]';
        end;
        if KeyRow.FindSet() then
            repeat
                KeyRows += 1;
                if not Seen.Contains(KeyRow."Key") then
                    RowsOnly += '[' + KeyRow."Key" + ' enabled=' + Format(KeyRow.Enabled) + ']';
            until KeyRow.Next() = 0;
    end;

    local procedure TryFieldNamesOrError(var KR: KeyRef; var Names: Text)
    begin
        if not TryFieldNames(KR, Names) then
            Names := 'error ' + GetLastErrorCode();
    end;

    procedure ObserveResult(var Observer: Codeunit "Probe Observer"; Reading: Text; Ok: Boolean; Result: Text)
    begin
        if Ok then
            Observer.Observe(Reading, Result)
        else
            Observer.ObserveError(Reading);
    end;

    procedure ObserveActive(var Observer: Codeunit "Probe Observer"; var KR: KeyRef; Reading: Text)
    var
        Ok: Boolean;
        Result: Text;
    begin
        Ok := TryActive(KR, Result);
        ObserveResult(Observer, Reading, Ok, Result);
    end;

    // One key: Active, FieldCount and the field names.
    procedure ObserveKey(var Observer: Codeunit "Probe Observer"; var KR: KeyRef; Prefix: Text)
    var
        Ok: Boolean;
        Result: Text;
    begin
        ObserveActive(Observer, KR, Prefix + '_active');
        Ok := TryFieldCount(KR, Result);
        ObserveResult(Observer, Prefix + '_fieldcount', Ok, Result);
        Ok := TryFieldNames(KR, Result);
        ObserveResult(Observer, Prefix + '_fields', Ok, Result);
    end;

    // Every key RR.KeyIndex(1 .. KeyCount()) lists.
    procedure ObserveKeys(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Prefix: Text)
    var
        KR: KeyRef;
        i: Integer;
    begin
        ClearLastError();
        Observer.Observe(Prefix + '_temporary', Format(RR.IsTemporary()));
        Observer.Observe(Prefix + '_keycount', Format(RR.KeyCount()));
        for i := 1 to RR.KeyCount() do
            if TryKeyIndex(RR, i, KR) then
                ObserveKey(Observer, KR, Prefix + '_key' + Format(i))
            else
                Observer.ObserveError(Prefix + '_key' + Format(i));
    end;

    // KeyRef.Active() against the column Enabled of the Key virtual table, matched by the field names of the key.
    procedure ObserveComparison(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Prefix: Text)
    var
        KeyRefs: Integer;
        KeyRows: Integer;
        Agree: Integer;
        SameNo: Integer;
        Differ: Text;
        RowsOnly: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryCompare(RR, KeyRefs, KeyRows, Agree, SameNo, Differ, RowsOnly);
        ObserveResult(Observer, Prefix + '_cmp', Ok, 'ok');
        Observer.Observe(Prefix + '_cmp_keyrefs', Format(KeyRefs));
        Observer.Observe(Prefix + '_cmp_keyrows', Format(KeyRows));
        Observer.Observe(Prefix + '_cmp_agree', Format(Agree));
        Observer.Observe(Prefix + '_cmp_sameno', Format(SameNo));
        Observer.Observe(Prefix + '_cmp_differ', Differ);
        Observer.Observe(Prefix + '_cmp_rowsonly', RowsOnly);
    end;
}
