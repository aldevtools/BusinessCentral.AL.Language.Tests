// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 88038 (the test codeunit holds the stores of ClearAllTempStoreObjects.al)
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issues 6924 and 9913), observed first, then asserted.
// Shape: Microsoft's "Change Global Dim. Log Mgt." is a manual subscriber whose only global is one temporary record.
//   The stores here: "CTO Temp Store" (one temporary record only, a manual subscriber), "CTO Two Temp Store" (temporary
//   records of two tables), "CTO Mixed Store" (a temporary record plus an Integer, a Code and a List), "CTO Same Temp
//   Store" (two temporary records of one table). Owners hold one store and an Integer: TableNo owners ("CTO TN ...") and
//   plain owners ("CTO Plain ..."). Each store fills its records with rows (or none), marks the first row, sets a second
//   key, descending order and a filter, and leaves a value in the record buffer. State text per record: rows (Count as it
//   is), all (Count of the table), filt, marked, key, asc, buf (field values in the buffer).
// Facts (the same on 27.5, 28.5 and 29.0):
//   - ClearAll in the owner keeps the store instance and the rows of every temporary record (a store with rows keeps
//     them, an empty one stays empty, and an insert after the ClearAll adds to the kept rows). Each temporary record
//     loses its filters, marks, current key, descending order and buffer values (filt empty, marked=0, primary key,
//     asc=Yes, buffer at the field defaults). The store's Integer, Code and List and the owner's Integer go back to
//     their defaults. This is the same for one temporary record alone, two of two tables, two of one table, and a
//     temporary record with other globals; for TableNo and plain owners.
//   - The same when ClearAll runs in OnRun (static Codeunit.Run of the TableNo owner, Run of an owner variable), in a
//     procedure called directly, in a TryFunction, in a plain helper codeunit that holds the TableNo owner (two levels),
//     in the store itself, and in a test codeunit that holds the stores as globals (in the test or in a local procedure).
//   - A bound store stays bound through the ClearAll: its subscriber runs on the kept rows without the filter (M:3),
//     a second BindSubscription raises "already been bound", and UnbindSubscription after a ClearAll in the test
//     succeeds. After a static Codeunit.Run whose OnRun bound the store, a Ping reaches no subscriber; after the Run of
//     a plain owner variable, the subscriber still runs.
// Not measured: a SingleInstance store or owner, a store shared with another variable (other files of this folder),
//   owners of other kinds (page, report, table, Subtype Normal with OnRun only), temporary records with a
//   SourceTableTemporary page.
// BC versions: 27, 28, 29

// The test codeunit itself holds the stores as globals and calls ClearAll in the test or in a local helper procedure.
codeunit 88038 "CTO ClearAll In Test Tests"
{
    Subtype = Test;

    var
        TempStore: Codeunit "CTO Temp Store";
        TwoStore: Codeunit "CTO Two Temp Store";
        MixedStore: Codeunit "CTO Mixed Store";
        Cnt: Integer;

    [Test]
    procedure InTest_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare(true);
        ClearAll();
        Observer.Observe('temp', TempStore.State());
        Observer.Observe('two', TwoStore.State());
        Observer.Observe('mixed', MixedStore.State());
        Observer.Observe('cnt', Format(Cnt));
        Observer.Expect('temp', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        Observer.Expect('two', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/]');
        Observer.Expect('mixed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0');
        Observer.Expect('cnt', '0');
        Observer.Verify();
    end;

    [Test]
    procedure InTest_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare(false);
        ClearAll();
        Observer.Observe('temp', TempStore.State());
        Observer.Observe('two', TwoStore.State());
        Observer.Observe('mixed', MixedStore.State());
        Observer.Observe('cnt', Format(Cnt));
        Observer.Expect('temp', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        Observer.Expect('two', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=0 all=0 filt= marked=0 key=Code asc=Yes buf=/]');
        Observer.Expect('mixed', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0');
        Observer.Expect('cnt', '0');
        Observer.Verify();
    end;

    [Test]
    procedure InLocalHelper_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare(true);
        ResetState();
        Observer.Observe('temp', TempStore.State());
        Observer.Observe('two', TwoStore.State());
        Observer.Observe('mixed', MixedStore.State());
        Observer.Observe('cnt', Format(Cnt));
        Observer.Expect('temp', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        Observer.Expect('two', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/]');
        Observer.Expect('mixed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0');
        Observer.Expect('cnt', '0');
        Observer.Verify();
    end;

    [Test]
    procedure InTest_Bound()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
        Log: Record "CTO Log";
    begin
        Log.DeleteAll();
        Prepare(true);
        BindSubscription(TempStore);
        Pub.Ping();
        Observer.Observe('ping before', Fmt.Take());
        ClearAll();
        Pub.Ping();
        Observer.Observe('ping after', Fmt.Take());
        Observer.Observe('temp', TempStore.State());
        if TryUnbind() then
            Observer.Observe('unbind', 'ok')
        else
            Observer.Observe('unbind', 'err ' + GetLastErrorText());
        ClearLastError();
        Pub.Ping();
        Observer.Observe('ping after unbind', Fmt.Take());
        Observer.Expect('ping before', 'M:2 filt=Mode: 0');
        Observer.Expect('ping after', 'M:3 filt=');
        Observer.Expect('temp', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        Observer.Expect('unbind', 'ok');
        Observer.Expect('ping after unbind', '');
        Observer.Verify();
    end;

    local procedure Prepare(Rows: Boolean)
    begin
        TempStore.Prepare(Rows);
        TwoStore.Prepare(Rows);
        MixedStore.Prepare(Rows);
        Cnt := 4;
    end;

    [TryFunction]
    local procedure TryUnbind()
    begin
        UnbindSubscription(TempStore);
    end;

    local procedure ResetState()
    begin
        ClearAll();
    end;
}
