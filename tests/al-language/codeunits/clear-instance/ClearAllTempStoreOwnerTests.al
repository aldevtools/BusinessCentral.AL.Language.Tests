// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 88036 and 88037 (tests; stores and owners in ClearAllTempStoreObjects.al and ClearAllTempStoreOwners.al)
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

// A plain helper codeunit that holds a TableNo owner (which holds the temporary-record-only store): ClearAll one level up.
codeunit 88036 "CTO Helper"
{
    var
        Owner: Codeunit "CTO TN Temp";
        Cnt: Integer;

    procedure Prepare(Rows: Boolean)
    begin
        Owner.Prepare(Rows);
        Cnt := 3;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure State(): Text
    begin
        exit(Owner.State() + ' hcnt=' + Format(Cnt));
    end;
}

codeunit 88037 "CTO ClearAll Owner Tests"
{
    Subtype = Test;

    [Test]
    procedure TableNoTemp_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Temp";
        E: Codeunit "CTO TN Temp";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('rows after insert', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTwoTemp_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Two Temp";
        E: Codeunit "CTO TN Two Temp";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] l[rows=1 all=2 filt=Qty: >10 marked=0 key=Qty asc=No buf=L2/BUF] cnt=7');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('rows after insert', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] l[rows=3 all=3 filt= marked=0 key=Code asc=Yes buf=NEW/NEW] cnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] l[rows=0 all=0 filt=Qty: >10 marked=0 key=Qty asc=No buf=X/BUF] cnt=7');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=0 all=0 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] l[rows=1 all=1 filt= marked=0 key=Code asc=Yes buf=NEW/NEW] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoMixed_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Mixed";
        E: Codeunit "CTO TN Mixed";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] num=5 cde=ABC names=1 cnt=7');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('rows after insert', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] num=5 cde=ABC names=1 cnt=7');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] num=0 cde= names=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoSameTemp_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Same Temp";
        E: Codeunit "CTO TN Same Temp";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] cnt=7');
        Observer.Expect('rows after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('rows after insert', 'a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cnt=0');
        Observer.Expect('empty before', 'a[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] b[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7');
        Observer.Expect('empty after', 'a[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('empty after insert', 'a[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTemp_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Plain Temp";
        E: Codeunit "CTO Plain Temp";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('rows after insert', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTwoTemp_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Plain Two Temp";
        E: Codeunit "CTO Plain Two Temp";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] l[rows=1 all=2 filt=Qty: >10 marked=0 key=Qty asc=No buf=L2/BUF] cnt=7');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('rows after insert', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] l[rows=3 all=3 filt= marked=0 key=Code asc=Yes buf=NEW/NEW] cnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] l[rows=0 all=0 filt=Qty: >10 marked=0 key=Qty asc=No buf=X/BUF] cnt=7');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=0 all=0 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] l[rows=1 all=1 filt= marked=0 key=Code asc=Yes buf=NEW/NEW] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMixed_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Plain Mixed";
        E: Codeunit "CTO Plain Mixed";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] num=5 cde=ABC names=1 cnt=7');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('rows after insert', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] num=5 cde=ABC names=1 cnt=7');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] num=0 cde= names=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTemp_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Codeunit.Run(Codeunit::"CTO TN Temp", Entry);
        Observer.Observe('rows', Fmt.Take());
        Entry.Mode := 2;
        Codeunit.Run(Codeunit::"CTO TN Temp", Entry);
        Observer.Observe('empty', Fmt.Take());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('empty', 'before e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7|after e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTwoTemp_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Codeunit.Run(Codeunit::"CTO TN Two Temp", Entry);
        Observer.Observe('rows', Fmt.Take());
        Entry.Mode := 2;
        Codeunit.Run(Codeunit::"CTO TN Two Temp", Entry);
        Observer.Observe('empty', Fmt.Take());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] l[rows=1 all=2 filt=Qty: >10 marked=0 key=Qty asc=No buf=L2/BUF] cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('empty', 'before e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] l[rows=0 all=0 filt=Qty: >10 marked=0 key=Qty asc=No buf=X/BUF] cnt=7|after e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=0 all=0 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoMixed_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Codeunit.Run(Codeunit::"CTO TN Mixed", Entry);
        Observer.Observe('rows', Fmt.Take());
        Entry.Mode := 2;
        Codeunit.Run(Codeunit::"CTO TN Mixed", Entry);
        Observer.Observe('empty', Fmt.Take());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] num=5 cde=ABC names=1 cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty', 'before e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] num=5 cde=ABC names=1 cnt=7|after e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoSameTemp_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Codeunit.Run(Codeunit::"CTO TN Same Temp", Entry);
        Observer.Observe('rows', Fmt.Take());
        Observer.Expect('rows', 'before a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] cnt=7|after a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTemp_VarRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Owner: Codeunit "CTO TN Temp";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Owner.Run(Entry);
        Observer.Observe('rows', Fmt.Take());
        Observer.Observe('owner after', Owner.State());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('owner after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTemp_VarRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        R: Codeunit "CTO Plain Temp";
        E: Codeunit "CTO Plain Temp";
    begin
        Setup();
        R.SetMode(1);
        R.Run();
        Observer.Observe('rows', Fmt.Take());
        Observer.Observe('rows owner after', R.State());
        E.SetMode(2);
        E.Run();
        Observer.Observe('empty', Fmt.Take());
        Observer.Observe('empty owner after', E.State());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('rows owner after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('empty', 'before e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7|after e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('empty owner after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTwoTemp_VarRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        R: Codeunit "CTO Plain Two Temp";
        E: Codeunit "CTO Plain Two Temp";
    begin
        Setup();
        R.SetMode(1);
        R.Run();
        Observer.Observe('rows', Fmt.Take());
        Observer.Observe('rows owner after', R.State());
        E.SetMode(2);
        E.Run();
        Observer.Observe('empty', Fmt.Take());
        Observer.Observe('empty owner after', E.State());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] l[rows=1 all=2 filt=Qty: >10 marked=0 key=Qty asc=No buf=L2/BUF] cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('rows owner after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=2 all=2 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('empty', 'before e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] l[rows=0 all=0 filt=Qty: >10 marked=0 key=Qty asc=No buf=X/BUF] cnt=7|after e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=0 all=0 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Expect('empty owner after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] l[rows=0 all=0 filt= marked=0 key=Code asc=Yes buf=/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMixed_VarRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        R: Codeunit "CTO Plain Mixed";
        E: Codeunit "CTO Plain Mixed";
    begin
        Setup();
        R.SetMode(1);
        R.Run();
        Observer.Observe('rows', Fmt.Take());
        Observer.Observe('rows owner after', R.State());
        E.SetMode(2);
        E.Run();
        Observer.Observe('empty', Fmt.Take());
        Observer.Observe('empty owner after', E.State());
        Observer.Expect('rows', 'before e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] num=5 cde=ABC names=1 cnt=7|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('rows owner after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty', 'before e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] num=5 cde=ABC names=1 cnt=7|after e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Expect('empty owner after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] num=0 cde= names=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTemp_Bound_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 3;
        Codeunit.Run(Codeunit::"CTO TN Temp", Entry);
        Observer.Observe('in run', Fmt.Take());
        Pub.Ping();
        Observer.Observe('ping after run', Fmt.Take());
        Observer.Expect('in run', 'M:2 filt=Mode: 0|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0|M:3 filt=|rebind err The binding of codeunit 88025 was unsuccessful. The codeunit has already been bound.|M:3 filt=');
        Observer.Expect('ping after run', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTemp_Bound_VarRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
        Owner: Codeunit "CTO Plain Temp";
    begin
        Setup();
        Owner.SetMode(3);
        Owner.Run();
        Observer.Observe('in run', Fmt.Take());
        Pub.Ping();
        Observer.Observe('ping after run', Fmt.Take());
        Observer.Observe('owner after', Owner.State());
        Observer.Expect('in run', 'M:2 filt=Mode: 0|after e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0|M:3 filt=|rebind err The binding of codeunit 88025 was unsuccessful. The codeunit has already been bound.|M:3 filt=');
        Observer.Expect('ping after run', 'M:3 filt=');
        Observer.Expect('owner after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTemp_Bound_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
        Owner: Codeunit "CTO TN Temp";
    begin
        Setup();
        Owner.PrepareBound();
        Pub.Ping();
        Observer.Observe('ping before', Fmt.Take());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Pub.Ping();
        Observer.Observe('ping after', Fmt.Take());
        Observer.Expect('ping before', 'M:2 filt=Mode: 0');
        Observer.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('ping after', 'M:3 filt=');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTemp_Bound_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Pub: Codeunit "CTO Pub";
        Owner: Codeunit "CTO Plain Temp";
    begin
        Setup();
        Owner.PrepareBound();
        Pub.Ping();
        Observer.Observe('ping before', Fmt.Take());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Pub.Ping();
        Observer.Observe('ping after', Fmt.Take());
        Observer.Expect('ping before', 'M:2 filt=Mode: 0');
        Observer.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Expect('ping after', 'M:3 filt=');
        Observer.Verify();
    end;

    [Test]
    procedure TableNoTemp_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTO TN Temp";
    begin
        Setup();
        Owner.Prepare(true);
        Observer.Observe('ok', Format(Owner.TryReset()));
        Observer.Observe('after', Owner.State());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure PlainTemp_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTO Plain Temp";
    begin
        Setup();
        Owner.Prepare(true);
        Observer.Observe('ok', Format(Owner.TryReset()));
        Observer.Observe('after', Owner.State());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Helper_HoldsOwner_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Helper";
        E: Codeunit "CTO Helper";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7 hcnt=3');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0 hcnt=0');
        Observer.Expect('empty before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7 hcnt=3');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0 hcnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Store_ClearAllInItself()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Temp Store";
        E: Codeunit "CTO Temp Store";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetSelf();
        Observer.Observe('rows after', R.State());
        E.Prepare(false);
        E.ResetSelf();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF]');
        Observer.Expect('rows after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        Observer.Expect('empty after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        Observer.Expect('empty after insert', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        Observer.Verify();
    end;

    local procedure Setup()
    var
        Log: Record "CTO Log";
        Entry: Record "CTO Entry";
    begin
        Log.DeleteAll();
        Entry.DeleteAll();
    end;
}
