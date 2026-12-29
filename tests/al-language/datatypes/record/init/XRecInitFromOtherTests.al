// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A table "XA XIF Line" (54104), the log "XA XIF Log" (54107) and the subscriber
//   "XA XIF SetTable Sub" (54108); XApp B table extension
//   "XB XIF Line Ext" (54134) and codeunit "XB XIF Reader" (54135); rows of "XA XIF Line" are deleted with DeleteAll(false) at the start of
//   each test.
// Probe (al-runner issue 6924, runner PR 10280): one record variable is reused for two inserts, as Library - Sales CreateSalesLine is called
//   twice with the same Sales Line variable. Between the inserts the variable gets its values from another record (a whole-record
//   write inside a field's OnValidate: Rec := Tmp with a temporary or a normal Tmp, Rec := a Variant, Rec.TransferFields(Tmp); a
//   RecRef.SetTable(Rec) in an OnAfterValidate subscriber; or R := Other in the test) and is then reset.
//   The second Insert(true) runs a table extension OnInsert in another app that reads xRec inline and passes it BY VALUE to a codeunit; the
//   following Delete(true) does the same in OnDelete. Question: does the whole-record write before the reset change what xRec holds
//   in those triggers, and does Init() differ from Clear() or no reset at all?
// Area (Rule 0 matrix, 42 cells): source of the values {AssignTemp, AssignNormal, AssignDirect, PlainValidate (control: the OnValidate sets
//   the same fields without a record write), AssignVariant, SetTableSub, TransferInto} x reset before the second insert {Init, NoReset, Clear} x {NoModify, Modify (Modify(true)
//   between the act and the reset, as Library - Sales does)}. Each cell asserts the rows in the database after the second insert (row1,
//   row2: Entry No.|Kind|Plain|No.|Description|Extra), the extension's log line of the second insert and of the delete (r= Rec, x= xRec
//   inline, v= xRec by value) and the row count after the delete.
// Facts (the 24 cells of AssignTemp, AssignNormal, AssignDirect and PlainValidate measured on BC 27.5, 28.5 and 29.0; the 18 cells of
//   AssignVariant, SetTableSub and TransferInto predicted from them, CI decides):
//   - In the extension OnInsert of the second insert xRec equals Rec as the caller passed it to Insert(true), inline and by value, in every
//     cell: the record write before the reset leaves no trace in xRec.
//   - Init() resets every field but the key (Entry No. is then set to 2 by the test): row 2 is 2||||D2| after Init, the same as after
//     Clear(R); with no reset row 2 carries Kind or Plain, No. and Extra of the first row.
//   - The extension OnDelete of Delete(true) right after the insert sees the same record in Rec and xRec.
//   - Row 1 keeps the values of its own insert (1||||D1|) unless Modify(true) wrote the values of the act.
// Not measured: Modify and Rename triggers of the extension (other probes); Microsoft's Sales Line itself (no Library - Sales in the main
//   app); a record write inside the extension's own trigger; Rec.Copy (tracked by the runner with a separate flag); the page writers
//   Page.GetRecord and Page.SetSelectionFilter.
// BC versions: 27, 28, 29

codeunit 54223 "LT XIF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XIF Log";

    local procedure Initialize()
    var
        Row: Record "XA XIF Line";
    begin
        Row.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ShowRow(EntryNo: Integer): Text
    var
        Row: Record "XA XIF Line";
    begin
        if not Row.Get(EntryNo) then
            exit('missing');
        exit(Format(Row."Entry No.") + '|' + Row.Kind + '|' + Row.Plain + '|' + Row."No." + '|' + Row.Description + '|' + Row.Extra);
    end;

    local procedure ObserveRows(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('row1', ShowRow(1));
        Observer.Observe('row2', ShowRow(2));
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XA XIF Line";
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        Observer.Observe('rows_after_delete', Format(Row.Count()));
    end;

    [Test]
    procedure XIF_AssignTemp_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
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
    procedure XIF_AssignTemp_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|T||NO-T|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignTemp_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|T||NO-T|D2|EXTRA x=2|T||NO-T|D2|EXTRA v=2|T||NO-T|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|T||NO-T|D2|EXTRA x=2|T||NO-T|D2|EXTRA v=2|T||NO-T|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignTemp_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|T||NO-T|D1|EXTRA');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|T||NO-T|D2|EXTRA x=2|T||NO-T|D2|EXTRA v=2|T||NO-T|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|T||NO-T|D2|EXTRA x=2|T||NO-T|D2|EXTRA v=2|T||NO-T|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignTemp_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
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
    procedure XIF_AssignTemp_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|T||NO-T|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignNormal_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a non-temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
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
    procedure XIF_AssignNormal_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a non-temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|N||NO-N|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignNormal_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a non-temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|N||NO-N|D2|EXTRA x=2|N||NO-N|D2|EXTRA v=2|N||NO-N|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|N||NO-N|D2|EXTRA x=2|N||NO-N|D2|EXTRA v=2|N||NO-N|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignNormal_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a non-temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|N||NO-N|D1|EXTRA');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|N||NO-N|D2|EXTRA x=2|N||NO-N|D2|EXTRA v=2|N||NO-N|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|N||NO-N|D2|EXTRA x=2|N||NO-N|D2|EXTRA v=2|N||NO-N|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignNormal_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a non-temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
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
    procedure XIF_AssignNormal_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a non-temporary copy (Tmp := Rec, Tmp changes No. and Extra, Rec := Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|N||NO-N|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignDirect_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test method (Other read with Get(1), then Kind, No. and Extra changed), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Other: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        Other.Get(1);
        Other.Kind := 'D';
        Other."No." := 'NO-D';
        Other.Extra := 'EXTRA';
        R := Other;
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
    procedure XIF_AssignDirect_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test method (Other read with Get(1), then Kind, No. and Extra changed), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Other: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        Other.Get(1);
        Other.Kind := 'D';
        Other."No." := 'NO-D';
        Other.Extra := 'EXTRA';
        R := Other;
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|D||NO-D|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignDirect_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test method (Other read with Get(1), then Kind, No. and Extra changed), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Other: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        Other.Get(1);
        Other.Kind := 'D';
        Other."No." := 'NO-D';
        Other.Extra := 'EXTRA';
        R := Other;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|D||NO-D|D2|EXTRA x=2|D||NO-D|D2|EXTRA v=2|D||NO-D|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|D||NO-D|D2|EXTRA x=2|D||NO-D|D2|EXTRA v=2|D||NO-D|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignDirect_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test method (Other read with Get(1), then Kind, No. and Extra changed), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Other: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        Other.Get(1);
        Other.Kind := 'D';
        Other."No." := 'NO-D';
        Other.Extra := 'EXTRA';
        R := Other;
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|D||NO-D|D1|EXTRA');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|D||NO-D|D2|EXTRA x=2|D||NO-D|D2|EXTRA v=2|D||NO-D|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|D||NO-D|D2|EXTRA x=2|D||NO-D|D2|EXTRA v=2|D||NO-D|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignDirect_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test method (Other read with Get(1), then Kind, No. and Extra changed), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Other: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        Other.Get(1);
        Other.Kind := 'D';
        Other."No." := 'NO-D';
        Other.Extra := 'EXTRA';
        R := Other;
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
    procedure XIF_AssignDirect_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test method (Other read with Get(1), then Kind, No. and Extra changed), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Other: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        Other.Get(1);
        Other.Kind := 'D';
        Other."No." := 'NO-D';
        Other.Extra := 'EXTRA';
        R := Other;
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|D||NO-D|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_PlainValidate_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from control: Validate of a field whose OnValidate sets No. and Extra on Rec directly (no record assignment), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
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
    procedure XIF_PlainValidate_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from control: Validate of a field whose OnValidate sets No. and Extra on Rec directly (no record assignment), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||P|NO-P|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_PlainValidate_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from control: Validate of a field whose OnValidate sets No. and Extra on Rec directly (no record assignment), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||P|NO-P|D2|EXTRA x=2||P|NO-P|D2|EXTRA v=2||P|NO-P|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2||P|NO-P|D2|EXTRA x=2||P|NO-P|D2|EXTRA v=2||P|NO-P|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_PlainValidate_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from control: Validate of a field whose OnValidate sets No. and Extra on Rec directly (no record assignment), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||P|NO-P|D1|EXTRA');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||P|NO-P|D2|EXTRA x=2||P|NO-P|D2|EXTRA v=2||P|NO-P|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2||P|NO-P|D2|EXTRA x=2||P|NO-P|D2|EXTRA v=2||P|NO-P|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_PlainValidate_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from control: Validate of a field whose OnValidate sets No. and Extra on Rec directly (no record assignment), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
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
    procedure XIF_PlainValidate_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from control: Validate of a field whose OnValidate sets No. and Extra on Rec directly (no record assignment), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||P|NO-P|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignVariant_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate calls a local procedure that does Tmp := Rec, changes No. and Extra on Tmp, V := Tmp and Rec := V (V: Variant), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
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
    procedure XIF_AssignVariant_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate calls a local procedure that does Tmp := Rec, changes No. and Extra on Tmp, V := Tmp and Rec := V (V: Variant), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|V||NO-V|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignVariant_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate calls a local procedure that does Tmp := Rec, changes No. and Extra on Tmp, V := Tmp and Rec := V (V: Variant), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|V||NO-V|D2|EXTRA x=2|V||NO-V|D2|EXTRA v=2|V||NO-V|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|V||NO-V|D2|EXTRA x=2|V||NO-V|D2|EXTRA v=2|V||NO-V|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignVariant_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate calls a local procedure that does Tmp := Rec, changes No. and Extra on Tmp, V := Tmp and Rec := V (V: Variant), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|V||NO-V|D1|EXTRA');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|V||NO-V|D2|EXTRA x=2|V||NO-V|D2|EXTRA v=2|V||NO-V|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|V||NO-V|D2|EXTRA x=2|V||NO-V|D2|EXTRA v=2|V||NO-V|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_AssignVariant_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate calls a local procedure that does Tmp := Rec, changes No. and Extra on Tmp, V := Tmp and Rec := V (V: Variant), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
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
    procedure XIF_AssignVariant_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate calls a local procedure that does Tmp := Rec, changes No. and Extra on Tmp, V := Tmp and Rec := V (V: Variant), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|V||NO-V|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_SetTableSub_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field with an OnAfterValidate subscriber in the same app that does RecRef.GetTable(Rec), sets No. and Extra through FieldRef and RecRef.SetTable(Rec), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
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
    procedure XIF_SetTableSub_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field with an OnAfterValidate subscriber in the same app that does RecRef.GetTable(Rec), sets No. and Extra through FieldRef and RecRef.SetTable(Rec), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|S||NO-S|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_SetTableSub_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field with an OnAfterValidate subscriber in the same app that does RecRef.GetTable(Rec), sets No. and Extra through FieldRef and RecRef.SetTable(Rec), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|S||NO-S|D2|EXTRA x=2|S||NO-S|D2|EXTRA v=2|S||NO-S|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|S||NO-S|D2|EXTRA x=2|S||NO-S|D2|EXTRA v=2|S||NO-S|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_SetTableSub_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field with an OnAfterValidate subscriber in the same app that does RecRef.GetTable(Rec), sets No. and Extra through FieldRef and RecRef.SetTable(Rec), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|S||NO-S|D1|EXTRA');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|S||NO-S|D2|EXTRA x=2|S||NO-S|D2|EXTRA v=2|S||NO-S|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|S||NO-S|D2|EXTRA x=2|S||NO-S|D2|EXTRA v=2|S||NO-S|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_SetTableSub_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field with an OnAfterValidate subscriber in the same app that does RecRef.GetTable(Rec), sets No. and Extra through FieldRef and RecRef.SetTable(Rec), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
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
    procedure XIF_SetTableSub_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field with an OnAfterValidate subscriber in the same app that does RecRef.GetTable(Rec), sets No. and Extra through FieldRef and RecRef.SetTable(Rec), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|S||NO-S|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_TransferInto_Init_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Tmp := Rec, changes No. and Extra on Tmp and then Rec.TransferFields(Tmp), then nothing between the act and the reset, then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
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
    procedure XIF_TransferInto_Init_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Tmp := Rec, changes No. and Extra on Tmp and then Rec.TransferFields(Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then R.Init(),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R.Modify(true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|F||NO-F|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_TransferInto_NoReset_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Tmp := Rec, changes No. and Extra on Tmp and then Rec.TransferFields(Tmp), then nothing between the act and the reset, then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1|');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|F||NO-F|D2|EXTRA x=2|F||NO-F|D2|EXTRA v=2|F||NO-F|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|F||NO-F|D2|EXTRA x=2|F||NO-F|D2|EXTRA v=2|F||NO-F|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_TransferInto_NoReset_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Tmp := Rec, changes No. and Extra on Tmp and then Rec.TransferFields(Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then no reset,
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R.Modify(true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|F||NO-F|D1|EXTRA');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2|F||NO-F|D2|EXTRA x=2|F||NO-F|D2|EXTRA v=2|F||NO-F|D2|EXTRA');
        Observer.Expect('l2', 'B.D r=2|F||NO-F|D2|EXTRA x=2|F||NO-F|D2|EXTRA v=2|F||NO-F|D2|EXTRA');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XIF_TransferInto_Clear_NoModify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Tmp := Rec, changes No. and Extra on Tmp and then Rec.TransferFields(Tmp), then nothing between the act and the reset, then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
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
    procedure XIF_TransferInto_Clear_Modify()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Tmp := Rec, changes No. and Extra on Tmp and then Rec.TransferFields(Tmp), then R.Modify(true) between the act and the reset (as Library - Sales does after its Validates), then Clear(R),
    //   key 2 and Insert(true): the extension OnInsert and OnDelete of row 2 see in xRec (inline and passed by value) the record as at the call.
    var
        R: Record "XA XIF Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R.Modify(true);
        Clear(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1|F||NO-F|D1|EXTRA');
        Observer.Expect('row2', '2||||D2|');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.I r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('l2', 'B.D r=2||||D2| x=2||||D2| v=2||||D2|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;
}
