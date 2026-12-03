// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: TXN Log (69420), Shipment Method (69422), TXN Local Own Ext (69423),
//   TXN Local Qualified Ext (69424), TXN Base Qualified Ext (69425), TXN Base Imported Ext (69427),
//   TXN Own Namespace Ext (69429),
//   Assert (60021) -- and Base Application table "Shipment Method"
//
// A tableextension extends ONE table: the one its `extends` clause names, with the namespace
// written out or resolved from the file's own namespace and `using`s. This app's "Shipment Method"
// and Base Application's table of that name are two tables, so an extension of one must not take
// effect on the other, however it spells the name. Each arm reads what the extension contributed:
// the trigger it runs, the fields and keys it adds, the field caption it modifies.

codeunit 56830 "TXN Target Namespace Te Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        LogRec: Record ALLanguage.Coverage.TxnShared."TXN Log";
    begin
        LogRec.DeleteAll();
    end;

    local procedure CountOf(TriggerName: Text): Integer
    var
        LogRec: Record ALLanguage.Coverage.TxnShared."TXN Log";
    begin
        LogRec.SetRange("Trigger Name", TriggerName);
        exit(LogRec.Count());
    end;

    // Positive: both extensions of this app's table run once, whether one writes the namespace or
    // is declared inside it. Negative: the two extensions of Base Application's table do not.
    [Test]
    procedure InsertIntoTheLocalTableRunsOnlyItsOwnExtensions()
    var
        Entry: Record ALLanguage.Coverage.TxnLocal."Shipment Method";
    begin
        Initialize();
        Entry.DeleteAll();

        Entry.Code := 'TXN-L';
        Entry."TXN Local Only" := 5;
        Entry.Insert(true);

        Assert.AreEqual(1, CountOf('local-own'), 'the extension declared in the local namespace must run once');
        Assert.AreEqual(1, CountOf('local-qualified'), 'the extension qualifying the local table must run once');
        Assert.AreEqual(0, CountOf('base-qualified'), 'an extension of Base Application''s table must not run for the local table');
        Assert.AreEqual(0, CountOf('base-imported'), 'an extension reaching Base Application''s table through a using must not run for the local table');
        Entry.Get('TXN-L');
        Assert.AreEqual(5, Entry."TXN Local Only", 'the field the local extension adds must be stored');
    end;

    // The mirror image: a write to Base Application's table runs only the extensions that name it.
    [Test]
    procedure InsertIntoTheBaseTableRunsOnlyItsOwnExtensions()
    var
        Entry: Record Microsoft.Foundation.Shipping."Shipment Method";
    begin
        Initialize();
        if Entry.Get('TXN-B') then
            Entry.Delete();

        Entry.Code := 'TXN-B';
        Entry."TXN Base Only" := 6;
        Entry.Insert(true);

        Assert.AreEqual(1, CountOf('base-qualified'), 'the extension qualifying Base Application''s table must run once');
        Assert.AreEqual(1, CountOf('base-imported'), 'the extension reaching Base Application''s table through a using must run once');
        Assert.AreEqual(0, CountOf('local-own'), 'an extension declared in the local namespace must not run for Base Application''s table');
        Assert.AreEqual(0, CountOf('local-qualified'), 'an extension of the local table must not run for Base Application''s table');
        Entry.Get('TXN-B');
        Assert.AreEqual(6, Entry."TXN Base Only", 'the field the base extension adds must be stored');
        Entry.Delete();
    end;
}
