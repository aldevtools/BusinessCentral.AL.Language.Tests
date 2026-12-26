// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table, log, subscriber and page in XApp A; the table extension and reader in XApp B (another app than the table); rows of "XA XNV Other Line" are deleted with DeleteAll(false) at the start of each test.
// Probe (al-runner issue 10482, following corpus PR 1949 / issue 6924): one record variable R inserts row 1, then gets a whole-record write
//   (Rec := Tmp temporary or normal, Rec := Variant, TransferFields, RecordRef.SetTable in the trigger or in a subscriber, Page.GetRecord, plain
//   field writes as control) INSIDE a nested Validate: R.Validate(Outer, Kind), the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate
//   of Kind (and its subscriber) writes Rec. Then R is reset (Init, no reset, Clear), key 2 is set and Insert(true) runs; Delete(true) follows.
//   The table extension reads xRec inline and passes xRec BY VALUE to a codeunit in its OnInsert and OnDelete. The DeleteDirect tests call
//   Delete(true) on R right after the nested Validate, with no reset and no second insert.
// Area: 8 write kinds x {Init, NoReset, Clear} (insert of row 2, then delete of row 2) + 8 write kinds DeleteDirect + 8 write kinds x {Init, no Init} FIRST Insert(true) of a record that was never inserted = 48 tests per layout.
// Facts (measured on BC 27.5, 28.5 and 29.0; identical on all three, all 48 tests of this file):
//   - In the extension OnInsert of the insert of row 2 xRec equals Rec as the caller passed it to Insert(true), inline and by value, in every
//     write kind and every reset: the whole-record write inside the nested Validate leaves no trace in xRec.
//   - Init() and Clear(R) give row 2 2||||D2| (the write is gone); with no reset row 2 carries the written values (Outer, Kind, No., Extra).
//   - The FIRST Insert(true) of a record that was never inserted (with or without Init before the Validate): xRec equals Rec as at the call
//     (the written values and Description D1), in OnInsert and in the OnDelete of the Delete(true) that follows.
//   - Delete(true) on the variable right after the nested Validate: xRec equals Rec in the extension's OnDelete, the written values.
//   - The control (PlainNested, no record write) shows the same results as every write kind.
// Not measured: Modify(true) and Rename after the write, the table's own triggers, Insert(false), Delete(false) and DeleteAll(true) (other probes).
// BC versions: 27, 28, 29

codeunit 54190 "LT XNV Other Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XNV Other Log";

    local procedure Initialize()
    var
        Row: Record "XA XNV Other Line";
    begin
        Row.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ShowRow(EntryNo: Integer): Text
    var
        Row: Record "XA XNV Other Line";
    begin
        if not Row.Get(EntryNo) then
            exit('missing');
        exit(Format(Row."Entry No.") + '|' + Row.Outer + '|' + Row.Kind + '|' + Row."No." + '|' + Row.Description + '|' + Row.Extra);
    end;

    local procedure ObserveRows(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('row1', ShowRow(1));
        Observer.Observe('row2', ShowRow(2));
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XA XNV Other Line";
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        Observer.Observe('rows_after_delete', Format(Row.Count()));
    end;

    [Test]
    procedure XNV_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'T') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'T');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'T') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'T');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|T|T|NO-T|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|T|T|NO-T|D2|EXTRA x=2|T|T|NO-T|D2|EXTRA v=2|T|T|NO-T|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|T|T|NO-T|D2|EXTRA x=2|T|T|NO-T|D2|EXTRA v=2|T|T|NO-T|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignTemp_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'T') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'T');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignTemp_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'T') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'T');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|T|T|NO-T|D1|EXTRA x=1|T|T|NO-T|D1|EXTRA v=1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|T|T|NO-T|D1|EXTRA x=1|T|T|NO-T|D1|EXTRA v=1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignTemp_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'T') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'T');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|T|T|NO-T|D1|EXTRA x=1|T|T|NO-T|D1|EXTRA v=1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|T|T|NO-T|D1|EXTRA x=1|T|T|NO-T|D1|EXTRA v=1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignTemp_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'T') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'T');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|T|T|NO-T|D1|EXTRA x=1|T|T|NO-T|D1|EXTRA v=1|T|T|NO-T|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'N') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a normal copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'N');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'N') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a normal copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'N');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|N|N|NO-N|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|N|N|NO-N|D2|EXTRA x=2|N|N|NO-N|D2|EXTRA v=2|N|N|NO-N|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|N|N|NO-N|D2|EXTRA x=2|N|N|NO-N|D2|EXTRA v=2|N|N|NO-N|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignNormal_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'N') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a normal copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'N');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignNormal_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'N') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a normal copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'N');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|N|N|NO-N|D1|EXTRA x=1|N|N|NO-N|D1|EXTRA v=1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|N|N|NO-N|D1|EXTRA x=1|N|N|NO-N|D1|EXTRA v=1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignNormal_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'N') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a normal copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'N');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|N|N|NO-N|D1|EXTRA x=1|N|N|NO-N|D1|EXTRA v=1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|N|N|NO-N|D1|EXTRA x=1|N|N|NO-N|D1|EXTRA v=1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignNormal_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'N') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := a normal copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp)), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'N');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|N|N|NO-N|D1|EXTRA x=1|N|N|NO-N|D1|EXTRA v=1|N|N|NO-N|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'V') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := V with a Variant that holds a normal copy of Rec with changed No. and Extra), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'V');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'V') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := V with a Variant that holds a normal copy of Rec with changed No. and Extra), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'V');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|V|V|NO-V|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|V|V|NO-V|D2|EXTRA x=2|V|V|NO-V|D2|EXTRA v=2|V|V|NO-V|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|V|V|NO-V|D2|EXTRA x=2|V|V|NO-V|D2|EXTRA v=2|V|V|NO-V|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignVariant_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'V') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := V with a Variant that holds a normal copy of Rec with changed No. and Extra), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'V');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignVariant_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'V') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := V with a Variant that holds a normal copy of Rec with changed No. and Extra), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'V');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|V|V|NO-V|D1|EXTRA x=1|V|V|NO-V|D1|EXTRA v=1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|V|V|NO-V|D1|EXTRA x=1|V|V|NO-V|D1|EXTRA v=1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignVariant_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'V') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := V with a Variant that holds a normal copy of Rec with changed No. and Extra), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'V');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|V|V|NO-V|D1|EXTRA x=1|V|V|NO-V|D1|EXTRA v=1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|V|V|NO-V|D1|EXTRA x=1|V|V|NO-V|D1|EXTRA v=1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_AssignVariant_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'V') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec := V with a Variant that holds a normal copy of Rec with changed No. and Extra), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'V');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|V|V|NO-V|D1|EXTRA x=1|V|V|NO-V|D1|EXTRA v=1|V|V|NO-V|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_TransferFields_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'F') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec.TransferFields(Tmp) with a normal copy of Rec with changed No. and Extra), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'F');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_TransferFields_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'F') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec.TransferFields(Tmp) with a normal copy of Rec with changed No. and Extra), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'F');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|F|F|NO-F|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|F|F|NO-F|D2|EXTRA x=2|F|F|NO-F|D2|EXTRA v=2|F|F|NO-F|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|F|F|NO-F|D2|EXTRA x=2|F|F|NO-F|D2|EXTRA v=2|F|F|NO-F|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_TransferFields_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'F') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec.TransferFields(Tmp) with a normal copy of Rec with changed No. and Extra), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'F');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_TransferFields_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'F') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec.TransferFields(Tmp) with a normal copy of Rec with changed No. and Extra), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'F');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|F|F|NO-F|D1|EXTRA x=1|F|F|NO-F|D1|EXTRA v=1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|F|F|NO-F|D1|EXTRA x=1|F|F|NO-F|D1|EXTRA v=1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_TransferFields_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'F') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec.TransferFields(Tmp) with a normal copy of Rec with changed No. and Extra), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'F');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|F|F|NO-F|D1|EXTRA x=1|F|F|NO-F|D1|EXTRA v=1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|F|F|NO-F|D1|EXTRA x=1|F|F|NO-F|D1|EXTRA v=1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_TransferFields_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'F') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Rec.TransferFields(Tmp) with a normal copy of Rec with changed No. and Extra), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'F');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|F|F|NO-F|D1|EXTRA x=1|F|F|NO-F|D1|EXTRA v=1|F|F|NO-F|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'S') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does RecRef.GetTable(Rec), two fields set through FieldRef, RecRef.SetTable(Rec) in the OnValidate of Kind), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'S');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'S') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does RecRef.GetTable(Rec), two fields set through FieldRef, RecRef.SetTable(Rec) in the OnValidate of Kind), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'S');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|S|S|NO-S|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|S|S|NO-S|D2|EXTRA x=2|S|S|NO-S|D2|EXTRA v=2|S|S|NO-S|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|S|S|NO-S|D2|EXTRA x=2|S|S|NO-S|D2|EXTRA v=2|S|S|NO-S|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableDirect_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'S') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does RecRef.GetTable(Rec), two fields set through FieldRef, RecRef.SetTable(Rec) in the OnValidate of Kind), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'S');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableDirect_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'S') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does RecRef.GetTable(Rec), two fields set through FieldRef, RecRef.SetTable(Rec) in the OnValidate of Kind), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'S');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|S|S|NO-S|D1|EXTRA x=1|S|S|NO-S|D1|EXTRA v=1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|S|S|NO-S|D1|EXTRA x=1|S|S|NO-S|D1|EXTRA v=1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableDirect_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'S') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does RecRef.GetTable(Rec), two fields set through FieldRef, RecRef.SetTable(Rec) in the OnValidate of Kind), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'S');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|S|S|NO-S|D1|EXTRA x=1|S|S|NO-S|D1|EXTRA v=1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|S|S|NO-S|D1|EXTRA x=1|S|S|NO-S|D1|EXTRA v=1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableDirect_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'S') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does RecRef.GetTable(Rec), two fields set through FieldRef, RecRef.SetTable(Rec) in the OnValidate of Kind), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'S');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|S|S|NO-S|D1|EXTRA x=1|S|S|NO-S|D1|EXTRA v=1|S|S|NO-S|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'SS') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does the same RecordRef write in an OnAfterValidateEvent subscriber of Kind), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'SS');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'SS') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does the same RecordRef write in an OnAfterValidateEvent subscriber of Kind), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'SS');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|SS|SS|NO-SS|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|SS|SS|NO-SS|D2|EXTRA x=2|SS|SS|NO-SS|D2|EXTRA v=2|SS|SS|NO-SS|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|SS|SS|NO-SS|D2|EXTRA x=2|SS|SS|NO-SS|D2|EXTRA v=2|SS|SS|NO-SS|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableSub_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'SS') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does the same RecordRef write in an OnAfterValidateEvent subscriber of Kind), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'SS');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableSub_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'SS') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does the same RecordRef write in an OnAfterValidateEvent subscriber of Kind), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'SS');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|SS|SS|NO-SS|D1|EXTRA x=1|SS|SS|NO-SS|D1|EXTRA v=1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|SS|SS|NO-SS|D1|EXTRA x=1|SS|SS|NO-SS|D1|EXTRA v=1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableSub_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'SS') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does the same RecordRef write in an OnAfterValidateEvent subscriber of Kind), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'SS');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|SS|SS|NO-SS|D1|EXTRA x=1|SS|SS|NO-SS|D1|EXTRA v=1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|SS|SS|NO-SS|D1|EXTRA x=1|SS|SS|NO-SS|D1|EXTRA v=1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_SetTableSub_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'SS') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does the same RecordRef write in an OnAfterValidateEvent subscriber of Kind), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'SS');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|SS|SS|NO-SS|D1|EXTRA x=1|SS|SS|NO-SS|D1|EXTRA v=1|SS|SS|NO-SS|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_GetRecord_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'G') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Page.SetRecord(Tmp) and Page.GetRecord(Rec) on a page variable (Tmp: normal copy of Rec with changed No. and Extra)), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'G');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_GetRecord_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'G') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Page.SetRecord(Tmp) and Page.GetRecord(Rec) on a page variable (Tmp: normal copy of Rec with changed No. and Extra)), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'G');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|G|G|NO-G|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|G|G|NO-G|D2|EXTRA x=2|G|G|NO-G|D2|EXTRA v=2|G|G|NO-G|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|G|G|NO-G|D2|EXTRA x=2|G|G|NO-G|D2|EXTRA v=2|G|G|NO-G|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_GetRecord_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'G') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Page.SetRecord(Tmp) and Page.GetRecord(Rec) on a page variable (Tmp: normal copy of Rec with changed No. and Extra)), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'G');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_GetRecord_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'G') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Page.SetRecord(Tmp) and Page.GetRecord(Rec) on a page variable (Tmp: normal copy of Rec with changed No. and Extra)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'G');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|G|G|NO-G|D1|EXTRA x=1|G|G|NO-G|D1|EXTRA v=1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|G|G|NO-G|D1|EXTRA x=1|G|G|NO-G|D1|EXTRA v=1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_GetRecord_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'G') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Page.SetRecord(Tmp) and Page.GetRecord(Rec) on a page variable (Tmp: normal copy of Rec with changed No. and Extra)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'G');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|G|G|NO-G|D1|EXTRA x=1|G|G|NO-G|D1|EXTRA v=1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|G|G|NO-G|D1|EXTRA x=1|G|G|NO-G|D1|EXTRA v=1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_GetRecord_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'G') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does Page.SetRecord(Tmp) and Page.GetRecord(Rec) on a page variable (Tmp: normal copy of Rec with changed No. and Extra)), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'G');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|G|G|NO-G|D1|EXTRA x=1|G|G|NO-G|D1|EXTRA v=1|G|G|NO-G|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_PlainNested_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'P') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does no record write: the OnValidate of Kind sets No. and Extra on Rec directly (control)), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'P');
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_PlainNested_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'P') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does no record write: the OnValidate of Kind sets No. and Extra on Rec directly (control)), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'P');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|P|P|NO-P|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|P|P|NO-P|D2|EXTRA x=2|P|P|NO-P|D2|EXTRA v=2|P|P|NO-P|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|P|P|NO-P|D2|EXTRA x=2|P|P|NO-P|D2|EXTRA v=2|P|P|NO-P|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_PlainNested_Clear()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'P') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does no record write: the OnValidate of Kind sets No. and Extra on Rec directly (control)), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'P');
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_PlainNested_FirstInsert_Init()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; R.Init()) gets key 1, then R.Validate(Outer, 'P') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does no record write: the OnValidate of Kind sets No. and Extra on Rec directly (control)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Validate(Outer, 'P');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|P|P|NO-P|D1|EXTRA x=1|P|P|NO-P|D1|EXTRA v=1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|P|P|NO-P|D1|EXTRA x=1|P|P|NO-P|D1|EXTRA v=1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_PlainNested_FirstInsert_NoInit()
    // CLAIM: a fresh variable R (the record is NOT inserted yet; no Init (a fresh variable)) gets key 1, then R.Validate(Outer, 'P') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does no record write: the OnValidate of Kind sets No. and Extra on Rec directly (control)), then Description, then the FIRST Insert(true) of R:
    //   the extension OnInsert sees in xRec (inline and passed by value) the record as at the call; Delete(true) follows.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Validate(Outer, 'P');
        R.Description := 'D1';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('row2', 'missing');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=1|P|P|NO-P|D1|EXTRA x=1|P|P|NO-P|D1|EXTRA v=1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('l2', 'B.D r=1|P|P|NO-P|D1|EXTRA x=1|P|P|NO-P|D1|EXTRA v=1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XNV_PlainNested_DeleteDirect()
    // CLAIM: one variable R inserts row 1 with Insert(true), then R.Validate(Outer, 'P') (the OnValidate of Outer calls Validate(Kind, Outer), the OnValidate of Kind does no record write: the OnValidate of Kind sets No. and Extra on Rec directly (control)), then R.Delete(true) on the same variable:
    //   the extension OnDelete sees in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XNV Other Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Outer, 'P');
        Log.Reset();
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.D r=1|P|P|NO-P|D1|EXTRA x=1|P|P|NO-P|D1|EXTRA v=1|P|P|NO-P|D1|EXTRA');
        Observer.Expect('rows_after_delete', '0');
        Observer.Verify();
    end;
}
