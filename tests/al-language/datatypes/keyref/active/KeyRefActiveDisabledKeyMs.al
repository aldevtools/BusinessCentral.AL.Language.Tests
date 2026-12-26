// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/keyref/keyref-active-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); helper codeunit 73642 "LT KRA Key Reader" (KeyRefActiveDisabledKeyMore.al); Base Application
//   tables 15 "G/L Account", 6505 "Lot No. Information" and 286 Territory; own table extension 73641 "LT KRA Territory Ext"; test
//   codeunit 73641
// local object: the keys of the table extension are what a test measures.
// Probe (AL Runner issue 10789): KeyRef.Active() of a key with Enabled = false in another app than the test codeunit: the app of a
//   Microsoft table. No test reads or writes a row.
//   Measured by this pull request's CI run 49147478506 on 27.5, 28.5 and 29.0; the readings are asserted verbatim and the three
//   versions agree on all of them.
//   Finding: Active() is No for every disabled key and Yes for every other one, and it agrees with the column Enabled of the Key
//   virtual table on every key. It does not matter that Microsoft's app declares the key, or that our extension declares it on a
//   Microsoft table, on its own field or on a field of that table. The lists, * for Active No:
//     table 15     11 keys, 6 * and 7 *, 11 $systemId
//     table 6505   3 keys: 1 Item No.,Variant Code,Lot No., 2 Lot No. *, 3 $systemId
//     table 286    6 keys: 1 Code, 2 LT KRA Plain, 3 LT KRA Off *, 4 Name *, 5 LT KRA After, 6 $systemId
//   The Microsoft tables are the case "a disabled key declared in another app"; no other app of the corpus has a disabled key, and a
//   change to one of them starts a full CI run, so none is changed.
//   The source of 27.5, 28.5 and 29.0 declares the same keys in both tables:
//     table 15     10 keys; 6 ("Consol. Debit Acc.", "Consol. Translation Method") and 7 ("Consol. Credit Acc.", "Consol. Translation
//                  Method") have Enabled = false, 8 to 10 follow them
//     table 6505   2 keys; 2 ("Lot No.") has Enabled = false
//   Table extension 73641 on Territory (a table with one key, Code) declares, in this order: TerrPlainKey (an extension field),
//   TerrOffKey (an extension field), Enabled = false, TerrNameOffKey (Name, a field of the table), Enabled = false, TerrAfterKey (an
//   extension field).
//   Tests, and the prefix of their reading keys:
//     MicrosoftTable_GLAccount (gl)                RR.Open(table 15)
//     MicrosoftTable_LotNoInformation (lot)        RR.Open(table 6505)
//     ExtensionOnMicrosoftTable_Territory (terr)   RR.Open(table 286)
//   Readings: the key list and the comparison with the Key virtual table, named and explained in KeyRefActiveDisabledKeyMore.al.
//   Not measured: a table or extension of a dependency app that is not Microsoft's; the other Microsoft tables with a disabled key;
//   temporary RecordRefs and RR.GetTable of these tables; two extensions on one table.
// BC versions: 27, 28, 29 by CI
tableextension 73641 "LT KRA Territory Ext" extends Territory
{
    fields
    {
        field(73641; "LT KRA Plain"; Integer) { DataClassification = SystemMetadata; }
        field(73642; "LT KRA Off"; Integer) { DataClassification = SystemMetadata; }
        field(73643; "LT KRA After"; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(TerrPlainKey; "LT KRA Plain") { }
        key(TerrOffKey; "LT KRA Off") { Enabled = false; }
        key(TerrNameOffKey; Name) { Enabled = false; }
        key(TerrAfterKey; "LT KRA After") { }
    }
}

codeunit 73641 "LT KRA Disabled Key Ms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reader: Codeunit "LT KRA Key Reader";

    local procedure ObserveTable(var Observer: Codeunit "Probe Observer"; TableId: Integer; Prefix: Text)
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
        Reader.ObserveKeys(Observer, RR, Prefix);
        Reader.ObserveComparison(Observer, RR, Prefix);
    end;

    // Two disabled keys in the middle of a key list of a Microsoft table.
    [Test]
    procedure MicrosoftTable_GLAccount()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTable(Observer, Database::"G/L Account", 'gl');
        Observer.Expect('gl_temporary', 'No');
        Observer.Expect('gl_keycount', '11');
        Observer.Expect('gl_key1_active', 'Yes');
        Observer.Expect('gl_key1_fieldcount', '1');
        Observer.Expect('gl_key1_fields', 'No.');
        Observer.Expect('gl_key2_active', 'Yes');
        Observer.Expect('gl_key2_fieldcount', '1');
        Observer.Expect('gl_key2_fields', 'Search Name');
        Observer.Expect('gl_key3_active', 'Yes');
        Observer.Expect('gl_key3_fieldcount', '1');
        Observer.Expect('gl_key3_fields', 'Reconciliation Account');
        Observer.Expect('gl_key4_active', 'Yes');
        Observer.Expect('gl_key4_fieldcount', '1');
        Observer.Expect('gl_key4_fields', 'Gen. Bus. Posting Group');
        Observer.Expect('gl_key5_active', 'Yes');
        Observer.Expect('gl_key5_fieldcount', '1');
        Observer.Expect('gl_key5_fields', 'Gen. Prod. Posting Group');
        Observer.Expect('gl_key6_active', 'No');
        Observer.Expect('gl_key6_fieldcount', '2');
        Observer.Expect('gl_key6_fields', 'Consol. Debit Acc.,Consol. Translation Method');
        Observer.Expect('gl_key7_active', 'No');
        Observer.Expect('gl_key7_fieldcount', '2');
        Observer.Expect('gl_key7_fields', 'Consol. Credit Acc.,Consol. Translation Method');
        Observer.Expect('gl_key8_active', 'Yes');
        Observer.Expect('gl_key8_fieldcount', '1');
        Observer.Expect('gl_key8_fields', 'Name');
        Observer.Expect('gl_key9_active', 'Yes');
        Observer.Expect('gl_key9_fieldcount', '1');
        Observer.Expect('gl_key9_fields', 'Account Type');
        Observer.Expect('gl_key10_active', 'Yes');
        Observer.Expect('gl_key10_fieldcount', '1');
        Observer.Expect('gl_key10_fields', 'Account Category');
        Observer.Expect('gl_key11_active', 'Yes');
        Observer.Expect('gl_key11_fieldcount', '1');
        Observer.Expect('gl_key11_fields', '$systemId');
        Observer.Expect('gl_cmp', 'ok');
        Observer.Expect('gl_cmp_keyrefs', '11');
        Observer.Expect('gl_cmp_keyrows', '11');
        Observer.Expect('gl_cmp_agree', '11');
        Observer.Expect('gl_cmp_sameno', '11');
        Observer.Expect('gl_cmp_differ', '');
        Observer.Expect('gl_cmp_rowsonly', '');
        Observer.Verify();
    end;

    // A disabled key as the last declared key of a Microsoft table.
    [Test]
    procedure MicrosoftTable_LotNoInformation()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTable(Observer, Database::"Lot No. Information", 'lot');
        Observer.Expect('lot_temporary', 'No');
        Observer.Expect('lot_keycount', '3');
        Observer.Expect('lot_key1_active', 'Yes');
        Observer.Expect('lot_key1_fieldcount', '3');
        Observer.Expect('lot_key1_fields', 'Item No.,Variant Code,Lot No.');
        Observer.Expect('lot_key2_active', 'No');
        Observer.Expect('lot_key2_fieldcount', '1');
        Observer.Expect('lot_key2_fields', 'Lot No.');
        Observer.Expect('lot_key3_active', 'Yes');
        Observer.Expect('lot_key3_fieldcount', '1');
        Observer.Expect('lot_key3_fields', '$systemId');
        Observer.Expect('lot_cmp', 'ok');
        Observer.Expect('lot_cmp_keyrefs', '3');
        Observer.Expect('lot_cmp_keyrows', '3');
        Observer.Expect('lot_cmp_agree', '3');
        Observer.Expect('lot_cmp_sameno', '3');
        Observer.Expect('lot_cmp_differ', '');
        Observer.Expect('lot_cmp_rowsonly', '');
        Observer.Verify();
    end;

    // Two disabled keys our table extension declares on a Microsoft table.
    [Test]
    procedure ExtensionOnMicrosoftTable_Territory()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveTable(Observer, Database::Territory, 'terr');
        Observer.Expect('terr_temporary', 'No');
        Observer.Expect('terr_keycount', '6');
        Observer.Expect('terr_key1_active', 'Yes');
        Observer.Expect('terr_key1_fieldcount', '1');
        Observer.Expect('terr_key1_fields', 'Code');
        Observer.Expect('terr_key2_active', 'Yes');
        Observer.Expect('terr_key2_fieldcount', '1');
        Observer.Expect('terr_key2_fields', 'LT KRA Plain');
        Observer.Expect('terr_key3_active', 'No');
        Observer.Expect('terr_key3_fieldcount', '1');
        Observer.Expect('terr_key3_fields', 'LT KRA Off');
        Observer.Expect('terr_key4_active', 'No');
        Observer.Expect('terr_key4_fieldcount', '1');
        Observer.Expect('terr_key4_fields', 'Name');
        Observer.Expect('terr_key5_active', 'Yes');
        Observer.Expect('terr_key5_fieldcount', '1');
        Observer.Expect('terr_key5_fields', 'LT KRA After');
        Observer.Expect('terr_key6_active', 'Yes');
        Observer.Expect('terr_key6_fieldcount', '1');
        Observer.Expect('terr_key6_fields', '$systemId');
        Observer.Expect('terr_cmp', 'ok');
        Observer.Expect('terr_cmp_keyrefs', '6');
        Observer.Expect('terr_cmp_keyrows', '6');
        Observer.Expect('terr_cmp_agree', '6');
        Observer.Expect('terr_cmp_sameno', '6');
        Observer.Expect('terr_cmp_differ', '');
        Observer.Expect('terr_cmp_rowsonly', '');
        Observer.Verify();
    end;
}
