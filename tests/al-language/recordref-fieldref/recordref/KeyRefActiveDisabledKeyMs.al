// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/keyref/keyref-active-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); helper codeunit 73642 "LT KRA Key Reader" (KeyRefActiveDisabledKeyMore.al); Base Application
//   tables 15 "G/L Account", 6505 "Lot No. Information" and 286 Territory; own table extension 73641 "LT KRA Territory Ext"; test
//   codeunit 73641
// local object: the keys of the table extension are what a test measures.
// Probe (AL Runner issue 10789): KeyRef.Active() of a key with Enabled = false in another app than the test codeunit: the app of a
//   Microsoft table. No test reads or writes a row.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages) and the tests fail
//   on purpose; the assertions follow.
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

    local procedure ObserveTable(TableId: Integer; Prefix: Text)
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        RR.Open(TableId);
        Reader.ObserveKeys(Observer, RR, Prefix);
        Reader.ObserveComparison(Observer, RR, Prefix);
        Observer.Finish();
    end;

    // Two disabled keys in the middle of a key list of a Microsoft table.
    [Test]
    procedure MicrosoftTable_GLAccount()
    begin
        ObserveTable(Database::"G/L Account", 'gl');
    end;

    // A disabled key as the last declared key of a Microsoft table.
    [Test]
    procedure MicrosoftTable_LotNoInformation()
    begin
        ObserveTable(Database::"Lot No. Information", 'lot');
    end;

    // Two disabled keys our table extension declares on a Microsoft table.
    [Test]
    procedure ExtensionOnMicrosoftTable_Territory()
    begin
        ObserveTable(Database::Territory, 'terr');
    end;
}
