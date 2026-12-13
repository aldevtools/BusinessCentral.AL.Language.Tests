// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/keyref/keyref-active-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73620 "LT KRA Own Row", 73621 "LT KRA Ext Row" with its table extension 73621 "LT
//   KRA Ext Row Ext", and 73622 "LT KRA Removed Row"; test codeunit 73620
// local object: the keys of the tables and of the extension are what the tests measure.
// Probe (AL Runner issue 10789): KeyRef.Active() of a key with Enabled = false, and whether BC lists such a key at all. Every test
//   walks RR.KeyIndex(1 .. KeyCount()), so the enabled keys of the same table are the control, and a key after the disabled one
//   shows whether the index shifts.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages) and the tests fail
//   on purpose; the assertions follow.
//   Keys as declared (the numbers are the order of declaration, not a measured index):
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
//   leaves it out of the list, so no KeyRef for it exists. Table 73622 measures only what that does to a disabled key after it.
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
