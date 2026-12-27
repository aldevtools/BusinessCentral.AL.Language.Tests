// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A table "XA XWT Line" (94453), the log "XA XWT Log" (94454) and the subscribers "XA XWT Subs" (94455);
//   XApp B table extensions "XB XWT Line Ext" (94462) and "XB XWT Line Validate Ext" (94463), codeunits "XB XWT Reader" (94466) and "XB XWT Subs" (94465)
// Probe (al-runner issue 6924, runner PR 10933 review round 1 and runner PR 10433 cell XT). Measured on BC 27.5, 28.5 and 29.0; every value is identical on the three.
//   TMP_*: the cells of XRecWholeWriteReadersTests.al with a TEMPORARY target variable R. R gets its values from R := a stored record (Assign), R := a temporary copy (AssignTmp),
//   R.TransferFields(Src, false) (Transfer), R.TransferFields(Src, true) (TransferKey), RecordRef.GetTable(Src) then RecordRef.SetTable(R) (SetTable), the same with a
//   temporary Src (SetTableTmp) or direct field assignments (Control); with row 1 inserted before the write and R.Init() after it (After1_Init), without Init (After1_NoReset),
//   or with no row before (Fresh_NoReset); then key 2, Insert(true) and Delete(true). Trg_* log Rec, the inline xRec and the xRec passed by value in all six insert and delete
//   triggers of the extension in another app; Proc_* also call the table procedure ReadX from OnInsert and OnDelete.
//   Result: in every cell all six triggers run, and in each of them the xRec (inline, by value and in the table procedure) holds the same fields as Rec: the record being inserted or deleted,
//   whatever the write before. Nothing is written to the table (the stored table keeps only the source row); the temporary rows are row 1 (when inserted) and, until the delete, row 2.
//   XT_*: Validate(Field, 'n') on a record that Get(1) read (Val 'a' (stored as 'A'), Description 'd1') with a view line (no line, SetRange(Val, 'a'), SetCurrentKey(Val) with Ascending(false),
//   Mark(true) and MarkedOnly(true)), for a stored and a temporary record, on Description (extension OnBeforeValidate and OnAfterValidate in another app, the before trigger assigns Rec.Val;
//   subscribers of both events), on Aux (subscribers only) and on ExtF (a field of the extension with an OnValidate, subscribers of both events in the extension's app).
//   Result: the order is the BeforeValidate event, the extension OnBeforeValidate, the extension OnAfterValidate, then the AfterValidate event (a field of the extension with its own OnValidate: BeforeValidate event, OnValidate, AfterValidate event); xRec holds the
//   before image of the fields in all of them (also after the extension assigns Rec.Val); its VIEW in every one of them is the view of Rec for a stored record (filters, current key and
//   direction, marked only, marks and the count) and the default view for a temporary record (no filter, key 'Entry No.', ascending, all rows), whatever view Rec has; the table procedure
//   called from the extension's triggers and the subscribers sees the same xRec.
// BC versions: 27, 28, 29

codeunit 94472 "LT XWT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XWT Log";

    local procedure Initialize()
    var
        Row: Record "XA XWT Line";
    begin
        Row.DeleteAll(false);
        Log.Reset();
        Log.SetMode('');
    end;

    local procedure SeedSource()
    var
        Src: Record "XA XWT Line";
    begin
        Src.Init();
        Src."Entry No." := 9;
        Src.Kind := 'D';
        Src."No." := 'NO-D';
        Src.Description := 'DS';
        Src.Extra := 'EXTRA';
        Src.Insert();
    end;

    local procedure SeedRows(var R: Record "XA XWT Line")
    begin
        R.Init();
        R."Entry No." := 1;
        R.Val := 'a';
        R.Description := 'd1';
        R.Insert();
        R.Init();
        R."Entry No." := 2;
        R.Val := 'b';
        R.Description := 'd2';
        R.Insert();
        R.Init();
        R."Entry No." := 3;
        R.Val := 'a';
        R.Description := 'd3';
        R.Insert();
        R.Reset();
    end;

    local procedure ShowTemp(var T: Record "XA XWT Line" temporary; EntryNo: Integer): Text
    var
        C: Record "XA XWT Line" temporary;
    begin
        C.Copy(T, true);
        if not C.Get(EntryNo) then
            exit('missing');
        exit(Format(C."Entry No.") + '|' + C.Kind + '|' + C.Val + '|' + C."No." + '|' + C.Description + '|' + C.Extra + '|' + C.Aux);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XA XWT Line";
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        Observer.Observe('stored_rows', Format(Row.Count()));
    end;

    [Test]
    procedure TMP_Trg_Assign_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R := Src;
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Assign_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R := Src;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Assign_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R := Src;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_AssignTmp_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        R := SrcT;
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_AssignTmp_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        R := SrcT;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_AssignTmp_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        SrcT := Src;
        R := SrcT;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Transfer_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, false);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Transfer_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, false);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Transfer_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.TransferFields(Src, false);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_TransferKey_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_TransferKey_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_TransferKey_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.TransferFields(Src, true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_SetTable_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        RecRef.GetTable(Src);
        RecRef.SetTable(R);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_SetTable_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        RecRef.GetTable(Src);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_SetTable_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        RecRef.GetTable(Src);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_SetTableTmp_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        RecRef.GetTable(SrcT);
        RecRef.SetTable(R);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_SetTableTmp_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        RecRef.GetTable(SrcT);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_SetTableTmp_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        SrcT := Src;
        RecRef.GetTable(SrcT);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Control_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Kind := 'D';
        R."No." := 'NO-D';
        R.Extra := 'EXTRA';
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2||||D2||');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l2', 'B.I r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l3', 'B.AI r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l4', 'B.BD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l5', 'B.D r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('l6', 'B.AD r=2||||D2|| x=2||||D2|| v=2||||D2||');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Control_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Kind := 'D';
        R."No." := 'NO-D';
        R.Extra := 'EXTRA';
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', '1||||D1||');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Trg_Control_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Kind := 'D';
        R."No." := 'NO-D';
        R.Extra := 'EXTRA';
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
        Observer.Expect('row2', '2|D||NO-D|D2|EXTRA|');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.BI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l2', 'B.I r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l3', 'B.AI r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l4', 'B.BD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l5', 'B.D r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('l6', 'B.AD r=2|D||NO-D|D2|EXTRA| x=2|D||NO-D|D2|EXTRA| v=2|D||NO-D|D2|EXTRA|');
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Assign_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R := Src;
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Assign_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R := Src;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Assign_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R := Src;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_AssignTmp_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        R := SrcT;
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_AssignTmp_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        R := SrcT;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_AssignTmp_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        SrcT := Src;
        R := SrcT;
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Transfer_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, false);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Transfer_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, false);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Transfer_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.TransferFields(Src, false);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_TransferKey_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, true);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_TransferKey_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.TransferFields(Src, true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_TransferKey_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.TransferFields(Src, true);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_SetTable_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        RecRef.GetTable(Src);
        RecRef.SetTable(R);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_SetTable_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        RecRef.GetTable(Src);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_SetTable_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        RecRef.GetTable(Src);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_SetTableTmp_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        RecRef.GetTable(SrcT);
        RecRef.SetTable(R);
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_SetTableTmp_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        SrcT := Src;
        RecRef.GetTable(SrcT);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_SetTableTmp_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        SrcT := Src;
        RecRef.GetTable(SrcT);
        RecRef.SetTable(R);
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Control_After1_Init()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Kind := 'D';
        R."No." := 'NO-D';
        R.Extra := 'EXTRA';
        R.Init();
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Control_After1_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Init();
        R."Entry No." := 1;
        R.Description := 'D1';
        R.Insert(true);
        R.Kind := 'D';
        R."No." := 'NO-D';
        R.Extra := 'EXTRA';
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '1');
        Observer.Verify();
    end;

    [Test]
    procedure TMP_Proc_Control_Fresh_NoReset()
    var
        R: Record "XA XWT Line" temporary;
        SrcT: Record "XA XWT Line" temporary;
        Src: Record "XA XWT Line";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedSource();
        Src.Get(9);
        R.Kind := 'D';
        R."No." := 'NO-D';
        R.Extra := 'EXTRA';
        R."Entry No." := 2;
        R.Description := 'D2';
        Log.Reset();
        Log.SetMode('PROC');
        R.Insert(true);
        Observer.Observe('row1', ShowTemp(R, 1));
        Observer.Observe('row2', ShowTemp(R, 2));
        R.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('temp_rows_after_delete', Format(R.Count()));
        Observer.Expect('row1', 'missing');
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
        Observer.Expect('stored_rows', '1');
        Observer.Expect('temp_rows_after_delete', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_None_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_Filter_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetRange(Val, 'a');
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_KeyDesc_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_MarkedOnly_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_None_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_Filter_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetRange(Val, 'a');
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_KeyDesc_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_MarkedOnly_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_None_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_Filter_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetRange(Val, 'a');
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_KeyDesc_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_MarkedOnly_Stored()
    var
        R: Record "XA XWT Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('stored_rows', '3');
        Observer.Expect('after', '[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_None_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[] k=Entry No. asc=Yes mo=No mk=No n=3 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_Filter_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetRange(Val, 'a');
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_KeyDesc_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Description_MarkedOnly_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        Log.Reset();
        R.Validate(Description, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/n/');
        Observer.Expect('l2', 'E.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/n/');
        Observer.Expect('l3', 'E.BV set x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Expect('l4', 'E.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Expect('l5', 'E.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l6', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Expect('l7', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/X/n/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_None_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_Filter_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetRange(Val, 'a');
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_KeyDesc_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_Aux_MarkedOnly_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        Log.Reset();
        R.Validate(Aux, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/N');
        Observer.Expect('l2', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/N');
        Observer.Expect('l3', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/N');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_None_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_Filter_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetRange(Val, 'a');
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[Val: A] k=Entry No. asc=Yes mo=No mk=No n=2 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_KeyDesc_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 1/A/d1/');
        Observer.Verify();
    end;

    [Test]
    procedure XT_ExtF_MarkedOnly_Temp()
    var
        R: Record "XA XWT Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedRows(R);
        R.Get(1);
        R.Mark(true);
        R.MarkedOnly(true);
        Log.Reset();
        R.Validate(ExtF, 'n');
        ObserveLog(Observer);
        Observer.Observe('after', Log.View(R));
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l2', 'E.F.V x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l3', 'E.F.V proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('l4', 'S.AV x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/ | r=[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Expect('l5', 'S.AV proc x=[] k=Entry No. asc=Yes mo=No mk=No n=3 1/A/d1/');
        Observer.Expect('stored_rows', '0');
        Observer.Expect('after', '[Marked: Yes] k=Entry No. asc=Yes mo=Yes mk=Yes n=1 1/A/d1/');
        Observer.Verify();
    end;
}
