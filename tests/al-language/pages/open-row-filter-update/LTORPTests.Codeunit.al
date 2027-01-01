// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORPObjects.al, LTORFObjects.al (table "LT ORF Row")
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts: a page stands on the row it opened on and a header control filters and calls CurrPage.Update(false). Here the
//   action after it writes the row or filters again, the page is not editable or does not allow inserting, the opening view
//   holds 30 or 40 rows, or the page is a modal Worksheet over a temporary table that does not allow inserting.
// Method names: `<variant><rows of the opening view>_<move>`; `_EmptyBack` = the empty view, then the opening view again.
// Each text: `o=` open, `m=` the move, `x=` the action, `b=` back to the opening view; each part is
//   `<triggers up to the value read>|<No.>/<Batch>`. Mod and Refilter start at `m=`, and `x=true:` there is the fixed
//   marker of an action that ran.
//   `Group...` and `Save...` tests add `c=` (triggers at Close): the filters of OnOpenPage and OnValidate in filter group
//   2, 4, 10, or in 0 and 2 (`BothGroups`), and CurrPage.Update() instead of Update(false) (`Save`).
// Not measured: Update() on a Worksheet page over a database table here; group 1; groups 3, 5 to 9 and -1; a header
//   filter without an OnOpenPage filter; FilterGroup left at 2 after the trigger; InsertAllowed = false on a database table.
// BC versions: 27 - 29

codeunit 77017"LT ORP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORP Log";
        SheetMove: Integer;
        SheetResult: Text;

    local procedure Part(Value: Text; Value2: Text): Text
    begin
        // the values were read by the caller: the triggers of those reads are in this part's log
        exit(Log.Take() + '|' + Value + '/' + Value2);
    end;

    // Move: 2, 3, 4, 9 = the value set in the header control; 91 = 9, a read, then 1
    local procedure Action(Rows: Integer; Refilter: Boolean; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORP Base";
        R: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        P.NoCtl.Value();
        Log.Take();
        if Move = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(Move);
        R := 'm=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if Refilter then
            P.Refilter.Invoke()
        else
            P.ModRow.Invoke();
        R += ' x=true:' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Close();
        Assert.AreEqual(Expected, R, 'triggers and rows');
    end;

    local procedure NoEdit(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORP NoEdit";
        R: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if Move = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        R += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Close();
        Assert.AreEqual(Expected, R, 'triggers and rows');
    end;

    local procedure NoInsert(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORP NoInsert";
        R: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if Move = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        R += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Close();
        Assert.AreEqual(Expected, R, 'triggers and rows');
    end;

    local procedure NoBoth(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORP NoBoth";
        R: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if Move = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        R += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Close();
        Assert.AreEqual(Expected, R, 'triggers and rows');
    end;

    local procedure Back(Rows: Integer; Expected: Text)
    var
        P: TestPage "LT ORP Base";
        R: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        P.NoCtl.Value();
        Log.Take();
        P.SelCtl.SetValue(9);
        R := 'm=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.SelCtl.SetValue(1);
        R += ' b=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        R += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Close();
        Assert.AreEqual(Expected, R, 'triggers and rows');
    end;

    // the temporary table holds K001..K003, the modal page opens on K001 and shares the table
    local procedure SheetFirst(Move: Integer; Expected: Text)
    var
        TempRow: Record "LT ORF Row" temporary;
        Sheet: Page "LT ORP Sheet";
        N: Integer;
    begin
        Log.Clean();
        for N := 1 to 3 do begin
            TempRow."No." := Log.Code3('K', N);
            TempRow.Batch := 1;
            TempRow.Insert();
        end;
        TempRow.Get(Log.Code3('K', 1));
        SheetMove := Move;
        SheetResult := '';
        Sheet.Share(TempRow);
        Sheet.RunModal();
        Assert.AreEqual(Expected, SheetResult, 'triggers and rows');
    end;

    [ModalPageHandler]
    procedure SheetHandler(var P: TestPage "LT ORP Sheet")
    begin
        SheetResult := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if SheetMove = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(SheetMove);
        SheetResult += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        SheetResult += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
    end;

    [Test]
    procedure Mod03_Kept()
    begin
        Action(3, false, 2, 'm=V;v;K1-3;K1;A3-1;|K001/1 x=true:K1;K1;MK001;ok;K1;K1-3;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure Mod03_Next()
    begin
        Action(3, false, 3, 'm=V;v;P1-3;P1;|P001/3 x=true:P1;MP001;ok;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure Mod03_Previous()
    begin
        Action(3, false, 4, 'm=V;v;A3-1;|A003/4 x=true:A3;A3;MA003;ok;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure Mod03_Empty()
    begin
        Action(3, false, 9, 'm=V;v;N;N;|/0 x=true:M;N;N;|/0');
    end;

    [Test]
    procedure Mod03_EmptyBack()
    begin
        Action(3, false, 91, 'm=V;v;N;N;V;v;K1;K1-3;K1;N;|/0 x=true:R_;M;K1-3;K1;|K001/1');
    end;

    [Test]
    procedure Mod41_Kept()
    begin
        Action(41, false, 2, 'm=V;v;K1-20;K1;A3-1;|K001/1 x=true:K1;K1;MK001;ok;K1;K1-20;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure Mod41_Next()
    begin
        Action(41, false, 3, 'm=V;v;P1-3;P1;|P001/3 x=true:P1;MP001;ok;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure Mod41_Previous()
    begin
        Action(41, false, 4, 'm=V;v;A3-1;|A003/4 x=true:A3;A3;MA003;ok;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure Mod41_Empty()
    begin
        Action(41, false, 9, 'm=V;v;N;N;|/0 x=true:M;N;N;|/0');
    end;

    [Test]
    procedure Mod41_EmptyBack()
    begin
        Action(41, false, 91, 'm=V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1 x=true:K1;K1;MK001;ok;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure Refilter03_Kept()
    begin
        Action(3, true, 2, 'm=V;v;K1-3;K1;A3-1;|K001/1 x=true:K1;K1;FK001;f;K1;K1-3;K1;|K001/1');
    end;

    [Test]
    procedure Refilter03_Next()
    begin
        Action(3, true, 3, 'm=V;v;P1-3;P1;|P001/3 x=true:P1;FP001;f;K3;K3-1;|K003/1');
    end;

    [Test]
    procedure Refilter03_Previous()
    begin
        Action(3, true, 4, 'm=V;v;A3-1;|A003/4 x=true:A3;A3;FA003;f;K1;K1-3;K1;|K001/1');
    end;

    [Test]
    procedure Refilter03_Empty()
    begin
        Action(3, true, 9, 'm=V;v;N;N;|/0 x=true:F;f;K1;K1-3;K1;N;|/0');
    end;

    [Test]
    procedure Refilter03_EmptyBack()
    begin
        Action(3, true, 91, 'm=V;v;N;N;V;v;K1;K1-3;K1;N;|/0 x=true:R_;F;f;K1;K1-3;K1;N;|/0');
    end;

    [Test]
    procedure Refilter41_Kept()
    begin
        Action(41, true, 2, 'm=V;v;K1-20;K1;A3-1;|K001/1 x=true:K1;K1;FK001;f;K1;K1-20;K1;|K001/1');
    end;

    [Test]
    procedure Refilter41_Next()
    begin
        Action(41, true, 3, 'm=V;v;P1-3;P1;|P001/3 x=true:P1;FP001;f;K41;K41-21;K41;K21-1;|K041/1');
    end;

    [Test]
    procedure Refilter41_Previous()
    begin
        Action(41, true, 4, 'm=V;v;A3-1;|A003/4 x=true:A3;A3;FA003;f;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure Refilter41_Empty()
    begin
        Action(41, true, 9, 'm=V;v;N;N;|/0 x=true:F;f;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure Refilter41_EmptyBack()
    begin
        Action(41, true, 91, 'm=V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1 x=true:K1;K1;FK001;f;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure NoEdit03_Kept()
    begin
        NoEdit(3, 2, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoEdit03_Next()
    begin
        NoEdit(3, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoEdit03_Previous()
    begin
        NoEdit(3, 4, 'o=O;K1-3;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoEdit03_Empty()
    begin
        NoEdit(3, 9, 'o=O;K1-3;K1;|K001/1 m=V;v;|/ x=A;|/');
    end;

    [Test]
    procedure NoEdit03_EmptyBack()
    begin
        NoEdit(3, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1');
    end;

    [Test]
    procedure NoEdit41_Kept()
    begin
        NoEdit(41, 2, 'o=O;K1-20;K1;|K001/1 m=V;v;K1-20;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoEdit41_Next()
    begin
        NoEdit(41, 3, 'o=O;K1-20;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoEdit41_Previous()
    begin
        NoEdit(41, 4, 'o=O;K1-20;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoEdit41_Empty()
    begin
        NoEdit(41, 9, 'o=O;K1-20;K1;|K001/1 m=V;v;|/ x=A;|/');
    end;

    [Test]
    procedure NoEdit41_EmptyBack()
    begin
        NoEdit(41, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;V;v;K1-20;K1;|K001/1 x=K1;AK001;K1;K1-20;K1;|K001/1');
    end;

    [Test]
    procedure NoInsert03_Kept()
    begin
        NoInsert(3, 2, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoInsert03_Next()
    begin
        NoInsert(3, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoInsert03_Previous()
    begin
        NoInsert(3, 4, 'o=O;K1-3;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoInsert03_Empty()
    begin
        NoInsert(3, 9, 'o=O;K1-3;K1;|K001/1 m=V;v;N;|/ x=A;N;|/');
    end;

    [Test]
    procedure NoInsert03_EmptyBack()
    begin
        NoInsert(3, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1');
    end;

    [Test]
    procedure NoInsert41_Kept()
    begin
        NoInsert(41, 2, 'o=O;K1-20;K1;|K001/1 m=V;v;K1-20;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoInsert41_Next()
    begin
        NoInsert(41, 3, 'o=O;K1-20;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoInsert41_Previous()
    begin
        NoInsert(41, 4, 'o=O;K1-20;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoInsert41_Empty()
    begin
        NoInsert(41, 9, 'o=O;K1-20;K1;|K001/1 m=V;v;N;|/ x=A;N;|/');
    end;

    [Test]
    procedure NoInsert41_EmptyBack()
    begin
        NoInsert(41, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;V;v;K1-20;K1;|K001/1 x=K1;AK001;K1;K1-20;K1;|K001/1');
    end;

    [Test]
    procedure NoBoth03_Kept()
    begin
        NoBoth(3, 2, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoBoth03_Next()
    begin
        NoBoth(3, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoBoth03_Previous()
    begin
        NoBoth(3, 4, 'o=O;K1-3;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoBoth03_Empty()
    begin
        NoBoth(3, 9, 'o=O;K1-3;K1;|K001/1 m=V;v;|/ x=A;|/');
    end;

    [Test]
    procedure NoBoth03_EmptyBack()
    begin
        NoBoth(3, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1');
    end;

    [Test]
    procedure NoBoth41_Kept()
    begin
        NoBoth(41, 2, 'o=O;K1-20;K1;|K001/1 m=V;v;K1-20;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoBoth41_Next()
    begin
        NoBoth(41, 3, 'o=O;K1-20;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoBoth41_Previous()
    begin
        NoBoth(41, 4, 'o=O;K1-20;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoBoth41_Empty()
    begin
        NoBoth(41, 9, 'o=O;K1-20;K1;|K001/1 m=V;v;|/ x=A;|/');
    end;

    [Test]
    procedure NoBoth41_EmptyBack()
    begin
        NoBoth(41, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;V;v;K1-20;K1;|K001/1 x=K1;AK001;K1;K1-20;K1;|K001/1');
    end;

    [Test]
    procedure Back30_EmptyBack()
    begin
        Back(30, 'm=V;v;N;N;|/0 b=V;v;K1;K1-20;K1;K20-30;N;|/0 x=R_;A;K1;K1-20;K1;K20-30;N;|/0');
    end;

    [Test]
    procedure Back40_EmptyBack()
    begin
        Back(40, 'm=V;v;N;N;|/0 b=V;v;K1;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure SheetFirst03_AfterFirstKey()
    begin
        SheetFirst(2, 'o=O;K1-3;K1;|K001/1 m=V;v;K2-3;K2;|K002/1 x=K2;AK002;K2;K2-3;K2;|K002/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure SheetFirst03_AfterOpenedRow()
    begin
        SheetFirst(3, 'o=O;K1-3;K1;|K001/1 m=V;v;K2-3;K2;|K002/1 x=K2;AK002;K2;K2-3;K2;|K002/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure SheetFirst03_SameFilters()
    begin
        SheetFirst(4, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure SheetFirst03_Empty()
    begin
        SheetFirst(9, 'o=O;K1-3;K1;|K001/1 m=V;v;N;|/ x=AZ;N;|/');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure SheetFirst03_EmptyBack()
    begin
        SheetFirst(91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;V;v;K3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;|K003/1');
    end;

    // The filter groups of OnOpenPage and OnValidate, a header filter on Batch or on "No.", Save = CurrPage.Update().
    // `c=` = the triggers that run at Close.
    local procedure Group(Rows: Integer; OpenGroup: Integer; ValGroup: Integer; OnKey: Boolean; Save: Boolean; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORP Group";
        R: Text;
    begin
        Log.StartGroups(Rows, OpenGroup, ValGroup, OnKey, Save);
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if Move = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        R += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Close();
        R += ' c=' + Log.Take();
        Assert.AreEqual(Expected, R, 'triggers and rows');
    end;

    // As Group, on a modal page over a temporary copy of the rows that opens on K002
    local procedure GroupModal(Rows: Integer; OpenGroup: Integer; ValGroup: Integer; OnKey: Boolean; Save: Boolean; Move: Integer; Expected: Text)
    var
        Row: Record "LT ORF Row";
        TempRow: Record "LT ORF Row" temporary;
        Modal: Page "LT ORP Group Modal";
    begin
        Log.StartGroups(Rows, OpenGroup, ValGroup, OnKey, Save);
        Row.FindSet();
        repeat
            TempRow := Row;
            TempRow.Insert();
        until Row.Next() = 0;
        TempRow.Get('K002');
        SheetMove := Move;
        SheetResult := '';
        Modal.Share(TempRow);
        Modal.RunModal();
        SheetResult += ' c=' + Log.Take();
        Assert.AreEqual(Expected, SheetResult, 'triggers and rows');
    end;

    [ModalPageHandler]
    procedure GroupModalHandler(var P: TestPage "LT ORP Group Modal")
    begin
        SheetResult := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if SheetMove = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(SheetMove);
        SheetResult += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        SheetResult += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
    end;

    [Test]
    procedure Group2List03_RowKept()
    begin
        Group(3, 2, 2, false, false, 2, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1 c=K1;');
    end;

    [Test]
    procedure Group2List03_RowsBelow()
    begin
        Group(3, 2, 2, false, false, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3 c=');
    end;

    [Test]
    procedure Group2List03_RowsAbove()
    begin
        Group(3, 2, 2, false, false, 4, 'o=O;K1-3;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4 c=A3;');
    end;

    [Test]
    procedure Group2List03_Empty()
    begin
        Group(3, 2, 2, false, false, 9, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0 c=');
    end;

    [Test]
    procedure Group2List03_EmptyBack()
    begin
        Group(3, 2, 2, false, false, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-3;K1;N;|/0 x=R_;A;K1;K1-3;K1;N;|/0 c=');
    end;

    [Test]
    procedure Group2List41_EmptyBack()
    begin
        Group(41, 2, 2, false, false, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1 c=K1;');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2Modal03_RowKept()
    begin
        GroupModal(3, 2, 2, false, false, 2, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;K2-3;K2-1;A3-1;|K002/1 x=K2;K2;AK002;K2;K2-3;K2-1;A3-1;|K002/1 c=K2;');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2Modal03_RowsBelow()
    begin
        GroupModal(3, 2, 2, false, false, 3, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3 c=');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2Modal03_RowsAbove()
    begin
        GroupModal(3, 2, 2, false, false, 4, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4 c=A3;');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2Modal03_Empty()
    begin
        GroupModal(3, 2, 2, false, false, 9, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;N;|/ x=A;N;|/ c=');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2Modal03_EmptyBack()
    begin
        GroupModal(3, 2, 2, false, false, 91, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;N;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1 c=');
    end;

    [Test]
    procedure SaveList03_EmptyBack()
    begin
        Group(3, 0, 0, false, true, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1 c=');
    end;

    [Test]
    procedure SaveList41_EmptyBack()
    begin
        Group(41, 0, 0, false, true, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1 c=K1;');
    end;

    [Test]
    procedure SaveKeyList03_EmptyBack()
    begin
        Group(3, 0, 0, true, true, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;|K003/1 c=K3;');
    end;

    [Test]
    procedure SaveKeyList41_EmptyBack()
    begin
        Group(41, 0, 0, true, true, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K41-21;K41;K21-1;|K041/1 x=K41;K41;AK041;K41;K41-21;K41;K21-1;K41;K1;|K041/1 c=');
    end;

    [Test]
    procedure Group2SaveList03_EmptyBack()
    begin
        Group(3, 2, 2, false, true, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1 c=');
    end;

    [Test]
    procedure Group2SaveList41_EmptyBack()
    begin
        Group(41, 2, 2, false, true, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1 c=K1;');
    end;

    [Test]
    procedure Group2SaveKeyList03_EmptyBack()
    begin
        Group(3, 2, 2, true, true, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;|K003/1 c=K3;');
    end;

    [Test]
    procedure Group2SaveKeyList41_EmptyBack()
    begin
        Group(41, 2, 2, true, true, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K41-21;K41;K21-1;|K041/1 x=K41;K41;AK041;K41;K41-21;K41;K21-1;K41;K1;|K041/1 c=');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2SaveModal03_EmptyBack()
    begin
        GroupModal(3, 2, 2, false, true, 91, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;N;V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1 c=');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2SaveModal41_EmptyBack()
    begin
        GroupModal(41, 2, 2, false, true, 91, 'o=O;K2-21;K2-1;|K002/1 m=K2;V;v;N;V;v;K1-20;K1;|K001/1 x=K1;AK001;K1;K1-20;K1;|K001/1 c=');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2SaveKeyModal03_EmptyBack()
    begin
        GroupModal(3, 2, 2, true, true, 91, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;N;V;v;K3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;|K003/1 c=K3;');
    end;

    [Test]
    [HandlerFunctions('GroupModalHandler')]
    procedure Group2SaveKeyModal41_EmptyBack()
    begin
        GroupModal(41, 2, 2, true, true, 91, 'o=O;K2-21;K2-1;|K002/1 m=K2;V;v;N;V;v;K41-21;|K041/1 x=K41;K41;AK041;K41;K41-21;|K041/1 c=K41;');
    end;

    [Test]
    procedure BothGroupsList03_RowsBelow()
    begin
        Group(3, 0, 2, false, false, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0 c=');
    end;

    [Test]
    procedure BothGroupsList41_RowsBelow()
    begin
        Group(41, 0, 2, false, false, 3, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0 c=');
    end;

    [Test]
    procedure BothGroupsKeyList03_RowsBelow()
    begin
        Group(3, 0, 2, true, false, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0 c=');
    end;

    [Test]
    procedure Group4List03_EmptyBack()
    begin
        Group(3, 4, 4, false, false, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-3;K1;N;|/0 x=R_;A;K1;K1-3;K1;N;|/0 c=');
    end;

    [Test]
    procedure Group10List03_EmptyBack()
    begin
        Group(3, 10, 10, false, false, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-3;K1;N;|/0 x=R_;A;K1;K1-3;K1;N;|/0 c=');
    end;

    // the other four moves of group 4 and of group 10, the same texts as in group 2
    local procedure OtherMoves(FilterGroupNo: Integer)
    begin
        Group(3, FilterGroupNo, FilterGroupNo, false, false, 2, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1 c=K1;');
        Group(3, FilterGroupNo, FilterGroupNo, false, false, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3 c=');
        Group(3, FilterGroupNo, FilterGroupNo, false, false, 4, 'o=O;K1-3;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4 c=A3;');
        Group(3, FilterGroupNo, FilterGroupNo, false, false, 9, 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0 c=');
    end;

    [Test]
    procedure Group4List03_OtherMoves()
    begin
        OtherMoves(4);
    end;

    [Test]
    procedure Group10List03_OtherMoves()
    begin
        OtherMoves(10);
    end;

    [Test]
    procedure Group4List41_EmptyBack()
    begin
        Group(41, 4, 4, false, false, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1 c=K1;');
    end;

    [Test]
    procedure Group10List41_EmptyBack()
    begin
        Group(41, 10, 10, false, false, 91, 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1 c=K1;');
    end;
}
