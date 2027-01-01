// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORTObjects.al, LTORFObjects.al (table "LT ORF Row")
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts: a page stands on the row it opened on, a header control filters and calls CurrPage.Update(false), then an action
//   runs. The page is a trapped or a handled List, a List over a temporary table that opens on its last row, a Worksheet
//   over a database table, or a modal Worksheet over a temporary table that opens on the first, a middle or the last row
//   and has no filter at open.
// Method names: `<page><rows>_AllMoves`. Each test opens the page once per move and checks it: the filter keeps the row,
//   leaves only rows after it, only rows before it, or none, and none followed by the opening view (in this order).
// Each text: `o=` open, `m=` the move, `x=` the action; each part is `<triggers up to the value read>|<No.>/<Batch>`.
// Not measured: a modal Worksheet whose filter moves to filter group 2, and Reset() in the header control.
// BC versions: 27 - 29

codeunit 79699 "LT ORT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORT Log";
        HandlerMove: Integer;
        HandlerResult: Text;
        Kept03Txt: Label 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1', Locked = true;
        Below03Txt: Label 'o=O;K1-3;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3', Locked = true;
        Above03Txt: Label 'o=O;K1-3;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4', Locked = true;
        Empty03Txt: Label 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0', Locked = true;
        Back03Txt: Label 'o=O;K1-3;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-3;K1;N;|/0 x=R_;A;K1;K1-3;K1;N;|/0', Locked = true;
        Kept20Txt: Label 'o=O;K1-20;K1;|K001/1 m=V;v;K1-20;K1;A3-1;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001/1', Locked = true;
        Below20Txt: Label 'o=O;K1-20;K1;|K001/1 m=V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3', Locked = true;
        Above20Txt: Label 'o=O;K1-20;K1;|K001/1 m=V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4', Locked = true;
        Empty20Txt: Label 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;|/0 x=A;N;N;|/0', Locked = true;
        Back21Txt: Label 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-20;K1;K20-21;N;|/0 x=R_;A;K1;K1-20;K1;K20-21;N;|/0', Locked = true;
        Back41Txt: Label 'o=O;K1-20;K1;|K001/1 m=V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1 x=K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1', Locked = true;

    local procedure Part(Value: Text; Value2: Text): Text
    begin
        // the values were read by the caller: the triggers of those reads are in this part's log
        exit(Log.Take() + '|' + Value + '/' + Value2);
    end;

    // Move: 2, 3, 4, 9 = the value set in the header control; 91 = 9, a read, then 1
    local procedure Trapped(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORT Base";
        R: Text;
    begin
        Log.Start(Rows);
        P.Trap();
        Page.Run(Page::"LT ORT Base");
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
        Check(Move, Expected, R);
    end;

    local procedure Handled(Rows: Integer; Move: Integer; Expected: Text)
    begin
        Log.Start(Rows);
        HandlerMove := Move;
        Page.Run(Page::"LT ORT Base");
        Check(Move, Expected, HandlerResult);
    end;

    local procedure SheetDb(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORT SheetDb";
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
        Check(Move, Expected, R);
    end;

    local procedure TempList(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORT TempList";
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
        Check(Move, Expected, R);
    end;

    // Open = the number of the row the caller stands on
    local procedure Modal(Rows: Integer; Open: Integer; Move: Integer; Expected: Text)
    var
        TempRow: Record "LT ORF Row" temporary;
        Sheet: Page "LT ORT SheetModal";
        N: Integer;
    begin
        Log.Start(0);
        for N := 1 to Rows do begin
            TempRow."No." := Log.Code3('K', N);
            TempRow.Batch := 1;
            TempRow.Insert();
        end;
        TempRow.Get(Log.Code3('K', Open));
        HandlerMove := Move;
        Sheet.Share(TempRow);
        Sheet.RunModal();
        Check(Move, Expected, HandlerResult);
    end;

    local procedure Check(Move: Integer; Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, StrSubstNo('move %1', Move));
        Log.Clean();
    end;

    [PageHandler]
    procedure ListHandler(var P: TestPage "LT ORT Base")
    begin
        HandlerResult := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if HandlerMove = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(HandlerMove);
        HandlerResult += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        HandlerResult += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
    end;

    [ModalPageHandler]
    procedure SheetHandler(var P: TestPage "LT ORT SheetModal")
    begin
        HandlerResult := 'o=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        if HandlerMove = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(HandlerMove);
        HandlerResult += ' m=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        HandlerResult += ' x=' + Part(P.NoCtl.Value(), P.BatchCtl.Value());
    end;

    [Test]
    procedure TrapList03_AllMoves()
    begin
        Trapped(3, 2, Kept03Txt);
        Trapped(3, 3, Below03Txt);
        Trapped(3, 4, Above03Txt);
        Trapped(3, 9, Empty03Txt);
        Trapped(3, 91, Back03Txt);
    end;

    [Test]
    procedure TrapList41_AllMoves()
    begin
        Trapped(41, 2, Kept20Txt);
        Trapped(41, 3, Below20Txt);
        Trapped(41, 4, Above20Txt);
        Trapped(41, 9, Empty20Txt);
        Trapped(41, 91, Back41Txt);
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure HandlerList03_AllMoves()
    begin
        Handled(3, 2, Kept03Txt);
        Handled(3, 3, Below03Txt);
        Handled(3, 4, Above03Txt);
        Handled(3, 9, Empty03Txt);
        Handled(3, 91, Back03Txt);
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure HandlerList41_AllMoves()
    begin
        Handled(41, 2, Kept20Txt);
        Handled(41, 3, Below20Txt);
        Handled(41, 4, Above20Txt);
        Handled(41, 9, Empty20Txt);
        Handled(41, 91, Back41Txt);
    end;

    [Test]
    procedure DbSheet03_AllMoves()
    begin
        SheetDb(3, 2, Kept03Txt);
        SheetDb(3, 3, Below03Txt);
        SheetDb(3, 4, Above03Txt);
        SheetDb(3, 9, Empty03Txt);
        SheetDb(3, 91, Back03Txt);
    end;

    [Test]
    procedure DbSheet21_AllMoves()
    begin
        SheetDb(21, 2, Kept20Txt);
        SheetDb(21, 3, Below20Txt);
        SheetDb(21, 4, Above20Txt);
        SheetDb(21, 9, Empty20Txt);
        SheetDb(21, 91, Back21Txt);
    end;

    [Test]
    procedure TempList03_AllMoves()
    begin
        TempList(3, 2, 'o=O;K3-1;|K003/1 m=K3;V;v;K3-1;A3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;A3-1;|K003/1');
        TempList(3, 3, 'o=O;K3-1;|K003/1 m=K3;V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
        TempList(3, 4, 'o=O;K3-1;|K003/1 m=K3;V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
        TempList(3, 9, 'o=O;K3-1;|K003/1 m=K3;V;v;N;N;|/0 x=A;N;N;|/0');
        TempList(3, 91, 'o=O;K3-1;|K003/1 m=K3;V;v;N;N;V;v;K3;K3-1;N;|/0 x=R_;A;K3;K3-1;N;|/0');
    end;

    [Test]
    procedure TempList21_AllMoves()
    begin
        TempList(21, 2, 'o=O;K21-1;|K021/1 m=K21;V;v;K21-1;K21;K1;A3-1;|K021/1 x=K21;K21;AK021;K21;K21-1;K21;K1;A3-1;|K021/1');
        TempList(21, 3, 'o=O;K21-1;|K021/1 m=K21;V;v;P1-3;P1;|P001/3 x=P1;AP001;P1;P1-3;P1;|P001/3');
        TempList(21, 4, 'o=O;K21-1;|K021/1 m=K21;V;v;A3-1;|A003/4 x=A3;A3;AA003;A3;A3-1;|A003/4');
        TempList(21, 9, 'o=O;K21-1;|K021/1 m=K21;V;v;N;N;|/0 x=A;N;N;|/0');
        TempList(21, 91, 'o=O;K21-1;|K021/1 m=K21;V;v;N;N;V;v;K21;K21-1;N;|/0 x=R_;A;K21;K21-1;N;|/0');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure ModalFirst03_AllMoves()
    begin
        Modal(3, 1, 2, 'o=O;K1-3;K1;|K001/1 m=V;v;K2-3;K2;|K002/1 x=K2;AK002;K2;K2-3;K2;|K002/1');
        Modal(3, 1, 3, 'o=O;K1-3;K1;|K001/1 m=V;v;K2-3;K2;|K002/1 x=K2;AK002;K2;K2-3;K2;|K002/1');
        Modal(3, 1, 4, 'o=O;K1-3;K1;|K001/1 m=V;v;K1-3;K1;|K001/1 x=K1;AK001;K1;K1-3;K1;|K001/1');
        Modal(3, 1, 9, 'o=O;K1-3;K1;|K001/1 m=V;v;N;|/ x=AZ;N;|/');
        Modal(3, 1, 91, 'o=O;K1-3;K1;|K001/1 m=V;v;N;V;v;K3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;|K003/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure ModalMiddle03_AllMoves()
    begin
        Modal(3, 2, 2, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;K2-3;K2;|K002/1 x=K2;AK002;K2;K2-3;K2;|K002/1');
        Modal(3, 2, 3, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;K3;|K003/1 x=K3;AK003;K3;K3;|K003/1');
        Modal(3, 2, 4, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;K2-3;K2-1;|K002/1 x=K2;K2;AK002;K2;K2-3;K2-1;|K002/1');
        Modal(3, 2, 9, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;N;|/ x=AZ;N;|/');
        Modal(3, 2, 91, 'o=O;K2-3;K2-1;|K002/1 m=K2;V;v;N;V;v;K3-1;|K003/1 x=K3;K3;AK003;K3;K3-1;|K003/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure ModalMiddle21_AllMoves()
    begin
        Modal(21, 11, 2, 'o=O;K11-21;K11-1;|K011/1 m=K11;V;v;K11-21;K11-2;|K011/1 x=K11;K11;AK011;K11;K11-21;K11-2;|K011/1');
        Modal(21, 11, 3, 'o=O;K11-21;K11-1;|K011/1 m=K11;V;v;K12-21;K12;|K012/1 x=K12;AK012;K12;K12-21;K12;|K012/1');
        Modal(21, 11, 4, 'o=O;K11-21;K11-1;|K011/1 m=K11;V;v;K11-21;K11-1;|K011/1 x=K11;K11;AK011;K11;K11-21;K11-1;|K011/1');
        Modal(21, 11, 9, 'o=O;K11-21;K11-1;|K011/1 m=K11;V;v;N;|/ x=AZ;N;|/');
        Modal(21, 11, 91, 'o=O;K11-21;K11-1;|K011/1 m=K11;V;v;N;V;v;K21-1;|K021/1 x=K21;K21;AK021;K21;K21-1;|K021/1');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure ModalLast21_AllMoves()
    begin
        Modal(21, 21, 2, 'o=O;K21-1;|K021/1 m=K21;V;v;K21-2;|K021/1 x=K21;K21;AK021;K21;K21-2;|K021/1');
        Modal(21, 21, 3, 'o=O;K21-1;|K021/1 m=K21;V;v;N;|/ x=A;N;|/');
        Modal(21, 21, 4, 'o=O;K21-1;|K021/1 m=K21;V;v;K21-1;|K021/1 x=K21;K21;AK021;K21;K21-1;|K021/1');
        Modal(21, 21, 9, 'o=O;K21-1;|K021/1 m=K21;V;v;N;|/ x=AZ;N;|/');
        Modal(21, 21, 91, 'o=O;K21-1;|K021/1 m=K21;V;v;N;V;v;K21-1;|K021/1 x=K21;K21;AK021;K21;K21-1;|K021/1');
    end;
}
