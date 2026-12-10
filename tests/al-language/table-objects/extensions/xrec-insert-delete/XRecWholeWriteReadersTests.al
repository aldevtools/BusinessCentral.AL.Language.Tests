// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A table "XA XWR Line" (94450), the log "XA XWR Log" (94451) and the subscriber
//   "XA XWR SetTable Sub" (94452); XApp B table extension "XB XWR Line Ext" (94460) and codeunit "XB XWR Reader" (94461); codeunit "LT XWR Copy Target" (94471, this file);
//   rows of "XA XWR Line" are deleted with DeleteAll(false) at the start of each test.
// Probe (al-runner issue 6924, runner PR 10478 review round 1): the cells of XRecInitFromOtherTests.al ("LT XIF Tests") read xRec
//   only in the extension's OnInsert and OnDelete. One record variable inserts row 1 with Insert(true), gets a whole-record write
//   (the six writers of that probe, PlainValidate as the control), is reset with Init() or not, gets key 2 and runs Insert(true)
//   and Delete(true). Three sets: Trg_* read xRec in each of the six insert and delete triggers of the extension in another app. Proc_*,
//   LocalProc_*, Validate_* and Filters_* are readers inside the extension's OnInsert and OnDelete that bind an xRec of their own
//   or read xRec's view. Copy* run the second insert and the delete on a COPY of the written record: a by-value parameter of a
//   local procedure, a by-value parameter of another codeunit, or R2 := R in the test (the by-value targets log the rows after
//   their insert as one log line, "rows row1 / row2").
// Area: writer {AssignTemp, AssignNormal, AssignDirect, AssignVariant, SetTableSub, TransferInto, PlainValidate} x reset {Init,
//   NoReset} x {Trg (all six triggers log), Proc (table procedure called on Rec), LocalProc (the same, unqualified from a local
//   procedure of the extension), Validate (the OnValidate of a Validate on Rec), Filters (xRec.GetFilters() after Rec.SetRange),
//   CopyLocal, CopyCodeunit, CopyAssigned}: 112 cells; and writer x reset x {ModInDelete (the extension's OnDelete runs Modify(true) on
//   Rec after the six triggers' log lines of OnDelete; its OnModify logs B.M), CopyAssignedInitFirst (R2.Init() before R2 := R)}:
//   28 cells; 140 in all.
//   Each cell asserts the rows after the second insert (row1, row2: Entry No.|Kind|Plain|No.|Description|Extra|Aux), every log
//   line of the second insert and of the delete, and the row count after the delete.
// Not measured: Rename triggers; Modify(true) anywhere but the extension's OnDelete; Clear as the reset; Microsoft tables.
// BC versions: 27, 28, 29

codeunit 94470 "LT XWR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XWR Log";

    local procedure Initialize()
    var
        Row: Record "XA XWR Line";
    begin
        Row.DeleteAll(false);
        Log.Reset();
        Log.SetMode('');
    end;

    local procedure InsertDeleteByValue(R: Record "XA XWR Line"; ResetFirst: Boolean)
    begin
        if ResetFirst then
            R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        Log.Add('rows ' + ShowRow(1) + ' / ' + ShowRow(2));
        R.Delete(true);
    end;

    local procedure ShowRow(EntryNo: Integer): Text
    var
        Row: Record "XA XWR Line";
    begin
        if not Row.Get(EntryNo) then
            exit('missing');
        exit(Format(Row."Entry No.") + '|' + Row.Kind + '|' + Row.Plain + '|' + Row."No." + '|' + Row.Description + '|' + Row.Extra + '|' + Row.Aux);
    end;

    local procedure ObserveRows(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('row1', ShowRow(1));
        Observer.Observe('row2', ShowRow(2));
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XA XWR Line";
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        Observer.Observe('rows_after_delete', Format(Row.Count()));
    end;

    [Test]
    procedure XWR_Trg_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Trg_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then no reset, key 2, Insert(true) and Delete(true): the extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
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
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I proc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D proc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Proc_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls the table procedure ReadX on Rec, which returns the xRec it sees (proc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('PROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.I proc=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l7', 'B.D proc=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I lproc=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D lproc=2||||D2||');
        Observer.Expect('l8', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_LocalProc_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each calls a local procedure of the extension that calls the table procedure ReadX unqualified (lproc=).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('LPROC');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.I lproc=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l7', 'B.D lproc=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l8', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2|T||NO-T|D2|EXTRA|A1 x=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|T||NO-T|D2|EXTRA|A1 x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|T||NO-T|D2|EXTRA|A1 x=2|T||NO-T|D2|EXTRA|A1 v=2|T||NO-T|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2|T||NO-T|D2|EXTRA|A1 x=2|T||NO-T|D2|EXTRA|A1 v=2|T||NO-T|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2|T||NO-T|D2|EXTRA|A1 x=2|T||NO-T|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2|T||NO-T|D2|EXTRA|A1 x=2|T||NO-T|D2|EXTRA|A1 v=2|T||NO-T|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2|N||NO-N|D2|EXTRA|A1 x=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|N||NO-N|D2|EXTRA|A1 x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|N||NO-N|D2|EXTRA|A1 x=2|N||NO-N|D2|EXTRA|A1 v=2|N||NO-N|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2|N||NO-N|D2|EXTRA|A1 x=2|N||NO-N|D2|EXTRA|A1 v=2|N||NO-N|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2|N||NO-N|D2|EXTRA|A1 x=2|N||NO-N|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2|N||NO-N|D2|EXTRA|A1 x=2|N||NO-N|D2|EXTRA|A1 v=2|N||NO-N|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2|D||NO-D|D2|EXTRA|A1 x=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|D||NO-D|D2|EXTRA|A1 x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|D||NO-D|D2|EXTRA|A1 x=2|D||NO-D|D2|EXTRA|A1 v=2|D||NO-D|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2|D||NO-D|D2|EXTRA|A1 x=2|D||NO-D|D2|EXTRA|A1 v=2|D||NO-D|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2|D||NO-D|D2|EXTRA|A1 x=2|D||NO-D|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2|D||NO-D|D2|EXTRA|A1 x=2|D||NO-D|D2|EXTRA|A1 v=2|D||NO-D|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2|V||NO-V|D2|EXTRA|A1 x=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|V||NO-V|D2|EXTRA|A1 x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|V||NO-V|D2|EXTRA|A1 x=2|V||NO-V|D2|EXTRA|A1 v=2|V||NO-V|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2|V||NO-V|D2|EXTRA|A1 x=2|V||NO-V|D2|EXTRA|A1 v=2|V||NO-V|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2|V||NO-V|D2|EXTRA|A1 x=2|V||NO-V|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2|V||NO-V|D2|EXTRA|A1 x=2|V||NO-V|D2|EXTRA|A1 v=2|V||NO-V|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2|S||NO-S|D2|EXTRA|A1 x=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|S||NO-S|D2|EXTRA|A1 x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|S||NO-S|D2|EXTRA|A1 x=2|S||NO-S|D2|EXTRA|A1 v=2|S||NO-S|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2|S||NO-S|D2|EXTRA|A1 x=2|S||NO-S|D2|EXTRA|A1 v=2|S||NO-S|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2|S||NO-S|D2|EXTRA|A1 x=2|S||NO-S|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2|S||NO-S|D2|EXTRA|A1 x=2|S||NO-S|D2|EXTRA|A1 v=2|S||NO-S|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2|F||NO-F|D2|EXTRA|A1 x=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2|F||NO-F|D2|EXTRA|A1 x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|F||NO-F|D2|EXTRA|A1 x=2|F||NO-F|D2|EXTRA|A1 v=2|F||NO-F|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2|F||NO-F|D2|EXTRA|A1 x=2|F||NO-F|D2|EXTRA|A1 v=2|F||NO-F|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2|F||NO-F|D2|EXTRA|A1 x=2|F||NO-F|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2|F||NO-F|D2|EXTRA|A1 x=2|F||NO-F|D2|EXTRA|A1 v=2|F||NO-F|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'A.V r=2||||D2||A1 x=2||||D2||');
        Observer.Expect('l4', 'B.AI r=2||||D2||A1 x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l6', 'B.D r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('l7', 'A.V r=2||||D2||A1 x=2||||D2||A1');
        Observer.Expect('l8', 'B.AD r=2||||D2||A1 x=2||||D2||A1 v=2||||D2||A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Validate_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each runs Validate(Aux, 'A1'); the table's OnValidate of Aux logs Rec and the xRec it sees (A.V).
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('VAL');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|A1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'A.V r=2||P|NO-P|D2|EXTRA|A1 x=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.AI r=2||P|NO-P|D2|EXTRA|A1 x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2||P|NO-P|D2|EXTRA|A1 x=2||P|NO-P|D2|EXTRA|A1 v=2||P|NO-P|D2|EXTRA|A1');
        Observer.Expect('l6', 'B.D r=2||P|NO-P|D2|EXTRA|A1 x=2||P|NO-P|D2|EXTRA|A1 v=2||P|NO-P|D2|EXTRA|A1');
        Observer.Expect('l7', 'A.V r=2||P|NO-P|D2|EXTRA|A1 x=2||P|NO-P|D2|EXTRA|A1');
        Observer.Expect('l8', 'B.AD r=2||P|NO-P|D2|EXTRA|A1 x=2||P|NO-P|D2|EXTRA|A1 v=2||P|NO-P|D2|EXTRA|A1');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then R.Init(), key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_Filters_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then no reset, key 2, Insert(true) and Delete(true): the extension's OnInsert and OnDelete each sets a range on Rec, logs Rec.GetFilters() and xRec.GetFilters(), removes the range and logs both again.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('FILT');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.I set rf=Description: F xf=Description: F');
        Observer.Expect('l4', 'B.I unset rf= xf=');
        Observer.Expect('l5', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l7', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l8', 'B.D set rf=Description: F xf=Description: F');
        Observer.Expect('l9', 'B.D unset rf= xf=');
        Observer.Expect('l10', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyLocal_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write) and is passed BY VALUE to a local procedure of the test codeunit; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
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
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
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
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        Target.InsertDeleteByValue(R, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||||D2||');
        Observer.Expect('l5', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyCodeunit_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write) and is passed BY VALUE to a procedure of codeunit "LT XWR Copy Target"; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Target: Codeunit "LT XWR Copy Target";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        Target.InsertDeleteByValue(R, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'rows 1||||D1|| / 2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed) and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
        R2: Record "XA XWR Line";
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
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed) and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
        R2: Record "XA XWR Line";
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
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec) and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec) and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy) and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy) and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write) and is copied with R2 := R in the test; the copy then does R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssigned_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write) and is copied with R2 := R in the test; the copy then does no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a temporary copy, then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a normal copy, then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from R := Other in the test (Other read from the database and changed), then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy, then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec), then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy), then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then R.Init(), key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.M r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l7', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_ModInDelete_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true), gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write), then no reset, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value); the extension's OnDelete then runs Modify(true) on Rec, whose OnModify logs the same.
    var
        R: Record "XA XWR Line";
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
        Log.SetMode('MOD');
        R.Insert(true);
        ObserveRows(Observer);
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.M r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l7', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignTemp_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec := a temporary copy; a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignTemp_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec := a temporary copy; a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'T');
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|T||NO-T|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|T||NO-T|D2|EXTRA| x=2|T||NO-T|D2|EXTRA| v=2|T||NO-T|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignNormal_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec := a normal copy; a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignNormal_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec := a normal copy; a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'N');
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|N||NO-N|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|N||NO-N|D2|EXTRA| x=2|N||NO-N|D2|EXTRA| v=2|N||NO-N|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignDirect_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from R := Other in the test (Other read from the database and changed); a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
        R2: Record "XA XWR Line";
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
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignDirect_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from R := Other in the test (Other read from the database and changed); a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        Other: Record "XA XWR Line";
        R2: Record "XA XWR Line";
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
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignVariant_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy; a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_AssignVariant_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec := a Variant that holds a normal copy; a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'V');
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|V||NO-V|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|V||NO-V|D2|EXTRA| x=2|V||NO-V|D2|EXTRA| v=2|V||NO-V|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_SetTableSub_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec); a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_SetTableSub_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnAfterValidateEvent subscriber does RecordRef.SetTable(Rec); a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'S');
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|S||NO-S|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|S||NO-S|D2|EXTRA| x=2|S||NO-S|D2|EXTRA| v=2|S||NO-S|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_TransferInto_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy); a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_TransferInto_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate does Rec.TransferFields(a normal copy); a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Kind, 'F');
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|F||NO-F|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|F||NO-F|D2|EXTRA| x=2|F||NO-F|D2|EXTRA| v=2|F||NO-F|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_PlainValidate_Init()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write); a second variable R2 is initialized with R2.Init(), then R2 := R, then R.Init() on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R2.Init();
        R2 := R;
        R2.Init();
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XWR_CopyAssignedInitFirst_PlainValidate_NoReset()
    // CLAIM: one variable R inserts row 1 with Insert(true) and gets its values from Validate of a field whose OnValidate sets the fields directly (control: no whole-record write); a second variable R2 is initialized with R2.Init(), then R2 := R, then no reset on R2, key 2, Insert(true) and Delete(true): the six extension triggers each log Rec and the xRec they see (inline and passed by value).
    var
        R: Record "XA XWR Line";
        R2: Record "XA XWR Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Validate(Plain, 'P');
        R2.Init();
        R2 := R;
        R2."Entry No." := 2;
        R2.Description := 'D2';
        Log.Reset();
        R2.Insert(true);
        ObserveRows(Observer);
        R2.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||P|NO-P|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2||P|NO-P|D2|EXTRA| x=2||P|NO-P|D2|EXTRA| v=2||P|NO-P|D2|EXTRA|');
        Observer.Expect('rows_after_delete', '1');
        Observer.Verify();
    end;
}

codeunit 94471 "LT XWR Copy Target"
{
    procedure InsertDeleteByValue(R: Record "XA XWR Line"; ResetFirst: Boolean)
    var
        Log: Codeunit "XA XWR Log";
    begin
        if ResetFirst then
            R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        R.Insert(true);
        Log.Add('rows ' + ShowRow(1) + ' / ' + ShowRow(2));
        R.Delete(true);
    end;

    local procedure ShowRow(EntryNo: Integer): Text
    var
        Row: Record "XA XWR Line";
    begin
        if not Row.Get(EntryNo) then
            exit('missing');
        exit(Format(Row."Entry No.") + '|' + Row.Kind + '|' + Row.Plain + '|' + Row."No." + '|' + Row.Description + '|' + Row.Extra + '|' + Row.Aux);
    end;
}
