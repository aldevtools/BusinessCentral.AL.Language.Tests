// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORMObjects.al
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts: a page stands on the row it opened on and a header control filters and calls CurrPage.Update(false). Here the
//   step after it is TestPage First, Previous, Next or Last, the value is set before anything was read, the opening view
//   holds 1 to 41 rows, or the filter is a range, alternatives, or on the key, a FlowField or a FlowFilter.
// Method names: `<step or filter><rows of the opening view>_<move>`; RowKept, RowsBelow, RowsAbove, Empty = the filter
//   keeps the row, leaves only rows after it, only rows before it, or none; `_EmptyBack` = none, then the opening view.
// Each text: the triggers up to the value read, then `|<No.>/<Batch>`. `true:` / `false:` = the result of the step.
// Not measured: First, Previous, Next and Last with other rows between the opening view and the step.
// BC versions: 27 - 29

codeunit 79693 "LT ORM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORM Log";
        AlternativeTxt: Label 'V;v;P1-3;P1;A3-1;|P001/3', Locked = true;
        AlternativeActTxt: Label 'P1;P1;AP001;P1;P1-3;P1;A3-1;|P001/3', Locked = true;
        KeptTxt: Label 'V;v;K1-3;K1;|K001/1', Locked = true;
        KeptActTxt: Label 'K1;AK001;K1;K1-3;K1;|K001/1', Locked = true;
        Kept41Txt: Label 'V;v;K1-20;K1;|K001/1', Locked = true;
        Kept41ActTxt: Label 'K1;AK001;K1;K1-20;K1;|K001/1', Locked = true;
        NoRowTxt: Label 'V;v;N;N;|/0', Locked = true;
        NoRowActTxt: Label 'A;N;N;|/0', Locked = true;

    local procedure Part(Value: Text; Value2: Text): Text
    begin
        // the values were read by the caller: the triggers of those reads are in this part's log
        exit(Log.Take() + '|' + Value + '/' + Value2);
    end;

    // Move: 2, 3, 4, 9 = the value set in the header control; 91 = 9, a read, then 1
    local procedure SetMove(var P: TestPage "LT ORM Base"; Move: Integer)
    begin
        if Move = 91 then begin
            P.SelCtl.SetValue(9);
            P.NoCtl.Value();
            P.SelCtl.SetValue(1);
        end else
            P.SelCtl.SetValue(Move);
    end;

    // what the move alone does, for 3 and 41 rows in the opening view
    local procedure Moved(Rows: Integer; Move: Integer): Text
    var
        Seen: Integer;
    begin
        Seen := 3;
        if Rows > 20 then
            Seen := 20;
        case Move of
            2:
                exit(StrSubstNo('V;v;K1-%1;K1;A3-1;|K001/1', Seen));
            3:
                exit('V;v;P1-3;P1;|P001/3');
            4:
                exit('V;v;A3-1;|A003/4');
            9:
                exit(NoRowTxt);
        end;
        if Rows > 20 then
            exit('V;v;N;N;V;v;K1;K1-20;K1;K20-40;|K001/1');
        exit('V;v;N;N;V;v;K1;K1-3;K1;N;|/0');
    end;

    local procedure Step(Rows: Integer; Name: Text; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORM Base";
        M: Text;
        Ok: Boolean;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        P.NoCtl.Value();
        Log.Take();
        SetMove(P, Move);
        M := Part(P.NoCtl.Value(), P.BatchCtl.Value());
        case Name of
            'first':
                Ok := P.First();
            'prev':
                Ok := P.Previous();
            'next':
                Ok := P.Next();
            'last':
                Ok := P.Last();
        end;
        Assert.AreEqual(Moved(Rows, Move), M, 'the move');
        Assert.AreEqual(Expected, Format(Ok, 0, 9) + ':' + Part(P.NoCtl.Value(), P.BatchCtl.Value()), 'the step');
        P.Close();
        Log.Clean();
    end;

    // the value is set directly after OpenEdit, nothing was read
    local procedure NoRead(Rows: Integer; Move: Integer; ExpectedAct: Text)
    var
        P: TestPage "LT ORM Base";
        M: Text;
        Seen: Integer;
    begin
        Seen := 3;
        if Rows > 20 then
            Seen := 20;
        Log.Start(Rows);
        P.OpenEdit();
        SetMove(P, Move);
        M := Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        Assert.AreEqual(StrSubstNo('O;K1-%1;K1;', Seen) + Moved(Rows, Move), M, 'the move');
        Assert.AreEqual(ExpectedAct, Part(P.NoCtl.Value(), P.BatchCtl.Value()), 'the action');
        P.Close();
        Log.Clean();
    end;

    // to the empty view, then to the opening view again
    local procedure RowCount(Rows: Integer; ExpectedBack: Text; ExpectedAct: Text)
    var
        P: TestPage "LT ORM Base";
        M: Text;
        B: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        P.NoCtl.Value();
        Log.Take();
        P.SelCtl.SetValue(9);
        M := Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.SelCtl.SetValue(1);
        B := Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        Assert.AreEqual(NoRowTxt, M, 'the empty view');
        Assert.AreEqual(ExpectedBack, B, 'back');
        Assert.AreEqual(ExpectedAct, Part(P.NoCtl.Value(), P.BatchCtl.Value()), 'the action');
        P.Close();
        Log.Clean();
    end;

    local procedure Filtered(Rows: Integer; Sel: Integer; Expected: Text; ExpectedAct: Text)
    var
        P: TestPage "LT ORM Base";
        M: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        P.NoCtl.Value();
        Log.Take();
        P.SelCtl.SetValue(Sel);
        M := Part(P.NoCtl.Value(), P.BatchCtl.Value());
        P.Noop.Invoke();
        Assert.AreEqual(Expected, M, 'the filter');
        Assert.AreEqual(ExpectedAct, Part(P.NoCtl.Value(), P.BatchCtl.Value()), 'the action');
        P.Close();
        Log.Clean();
    end;

    [Test]
    procedure First03_RowKept()
    begin
        Step(3, 'first', 2, 'true:|A001/4');
    end;

    [Test]
    procedure First03_RowsBelow()
    begin
        Step(3, 'first', 3, 'true:|P001/3');
    end;

    [Test]
    procedure First03_RowsAbove()
    begin
        Step(3, 'first', 4, 'true:|A001/4');
    end;

    [Test]
    procedure First03_Empty()
    begin
        Step(3, 'first', 9, 'false:|/0');
    end;

    [Test]
    procedure First03_EmptyBack()
    begin
        Step(3, 'first', 91, 'true:|K001/1');
    end;

    [Test]
    procedure First41_RowKept()
    begin
        Step(41, 'first', 2, 'true:|A001/4');
    end;

    [Test]
    procedure First41_RowsBelow()
    begin
        Step(41, 'first', 3, 'true:|P001/3');
    end;

    [Test]
    procedure First41_RowsAbove()
    begin
        Step(41, 'first', 4, 'true:|A001/4');
    end;

    [Test]
    procedure First41_Empty()
    begin
        Step(41, 'first', 9, 'false:|/0');
    end;

    [Test]
    procedure First41_EmptyBack()
    begin
        Step(41, 'first', 91, 'true:|K001/1');
    end;

    [Test]
    procedure Next03_RowKept()
    begin
        Step(3, 'next', 2, 'true:|K002/1');
    end;

    [Test]
    procedure Next03_RowsBelow()
    begin
        Step(3, 'next', 3, 'true:|P002/3');
    end;

    [Test]
    procedure Next03_RowsAbove()
    begin
        Step(3, 'next', 4, 'true:N;|/0');
    end;

    [Test]
    procedure Next03_Empty()
    begin
        Step(3, 'next', 9, 'false:|/0');
    end;

    [Test]
    procedure Next03_EmptyBack()
    begin
        Step(3, 'next', 91, 'false:|/0');
    end;

    [Test]
    procedure Next41_RowKept()
    begin
        Step(41, 'next', 2, 'true:|K002/1');
    end;

    [Test]
    procedure Next41_RowsBelow()
    begin
        Step(41, 'next', 3, 'true:|P002/3');
    end;

    [Test]
    procedure Next41_RowsAbove()
    begin
        Step(41, 'next', 4, 'true:N;|/0');
    end;

    [Test]
    procedure Next41_Empty()
    begin
        Step(41, 'next', 9, 'false:|/0');
    end;

    [Test]
    procedure Next41_EmptyBack()
    begin
        Step(41, 'next', 91, 'true:|K002/1');
    end;

    [Test]
    procedure Previous03_RowKept()
    begin
        Step(3, 'prev', 2, 'true:|A003/4');
    end;

    [Test]
    procedure Previous03_RowsBelow()
    begin
        Step(3, 'prev', 3, 'false:|P001/3');
    end;

    [Test]
    procedure Previous03_RowsAbove()
    begin
        Step(3, 'prev', 4, 'true:|A002/4');
    end;

    [Test]
    procedure Previous03_Empty()
    begin
        Step(3, 'prev', 9, 'false:|/0');
    end;

    [Test]
    procedure Previous03_EmptyBack()
    begin
        Step(3, 'prev', 91, 'true:|K003/1');
    end;

    [Test]
    procedure Previous41_RowKept()
    begin
        Step(41, 'prev', 2, 'true:|A003/4');
    end;

    [Test]
    procedure Previous41_RowsBelow()
    begin
        Step(41, 'prev', 3, 'false:|P001/3');
    end;

    [Test]
    procedure Previous41_RowsAbove()
    begin
        Step(41, 'prev', 4, 'true:|A002/4');
    end;

    [Test]
    procedure Previous41_Empty()
    begin
        Step(41, 'prev', 9, 'false:|/0');
    end;

    [Test]
    procedure Previous41_EmptyBack()
    begin
        Step(41, 'prev', 91, 'false:|K001/1');
    end;

    [Test]
    procedure Last03_RowKept()
    begin
        Step(3, 'last', 2, 'true:N;|K003/1');
    end;

    [Test]
    procedure Last03_RowsBelow()
    begin
        Step(3, 'last', 3, 'true:N;|P003/3');
    end;

    [Test]
    procedure Last03_RowsAbove()
    begin
        Step(3, 'last', 4, 'true:N;|A003/4');
    end;

    [Test]
    procedure Last03_Empty()
    begin
        Step(3, 'last', 9, 'false:N;N;|/0');
    end;

    [Test]
    procedure Last03_EmptyBack()
    begin
        Step(3, 'last', 91, 'true:N;N;|K003/1');
    end;

    [Test]
    procedure Last41_RowKept()
    begin
        Step(41, 'last', 2, 'true:K1;K20-41;N;|K041/1');
    end;

    [Test]
    procedure Last41_RowsBelow()
    begin
        Step(41, 'last', 3, 'true:N;|P003/3');
    end;

    [Test]
    procedure Last41_RowsAbove()
    begin
        Step(41, 'last', 4, 'true:N;|A003/4');
    end;

    [Test]
    procedure Last41_Empty()
    begin
        Step(41, 'last', 9, 'false:N;N;|/0');
    end;

    [Test]
    procedure Last41_EmptyBack()
    begin
        Step(41, 'last', 91, 'true:K1;K40-41;N;|K041/1');
    end;

    [Test]
    procedure NoRead03_RowKept()
    begin
        NoRead(3, 2, 'K1;K1;AK001;K1;K1-3;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoRead03_RowsBelow()
    begin
        NoRead(3, 3, 'P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoRead03_RowsAbove()
    begin
        NoRead(3, 4, 'A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoRead03_Empty()
    begin
        NoRead(3, 9, NoRowActTxt);
    end;

    [Test]
    procedure NoRead03_EmptyBack()
    begin
        NoRead(3, 91, 'R_;A;K1;K1-3;K1;N;|/0');
    end;

    [Test]
    procedure NoRead41_RowKept()
    begin
        NoRead(41, 2, 'K1;K1;AK001;K1;K1-20;K1;A3-1;|K001/1');
    end;

    [Test]
    procedure NoRead41_RowsBelow()
    begin
        NoRead(41, 3, 'P1;AP001;P1;P1-3;P1;|P001/3');
    end;

    [Test]
    procedure NoRead41_RowsAbove()
    begin
        NoRead(41, 4, 'A3;A3;AA003;A3;A3-1;|A003/4');
    end;

    [Test]
    procedure NoRead41_Empty()
    begin
        NoRead(41, 9, NoRowActTxt);
    end;

    [Test]
    procedure NoRead41_EmptyBack()
    begin
        NoRead(41, 91, 'K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure RowCount01_EmptyBack()
    begin
        RowCount(1, 'V;v;K1;K1;N;|/0', 'R_;A;K1;K1;N;|/0');
    end;

    [Test]
    procedure RowCount02_EmptyBack()
    begin
        RowCount(2, 'V;v;K1;K1-2;K1;N;|/0', 'R_;A;K1;K1-2;K1;N;|/0');
    end;

    [Test]
    procedure RowCount03_EmptyBack()
    begin
        RowCount(3, 'V;v;K1;K1-3;K1;N;|/0', 'R_;A;K1;K1-3;K1;N;|/0');
    end;

    [Test]
    procedure RowCount20_EmptyBack()
    begin
        RowCount(20, 'V;v;K1;K1-20;K1;N;|/0', 'R_;A;K1;K1-20;K1;N;|/0');
    end;

    [Test]
    procedure RowCount21_EmptyBack()
    begin
        RowCount(21, 'V;v;K1;K1-20;K1;K20-21;N;|/0', 'R_;A;K1;K1-20;K1;K20-21;N;|/0');
    end;

    [Test]
    procedure RowCount22_EmptyBack()
    begin
        RowCount(22, 'V;v;K1;K1-20;K1;K20-22;N;|/0', 'R_;A;K1;K1-20;K1;K20-22;N;|/0');
    end;

    [Test]
    procedure RowCount30_EmptyBack()
    begin
        RowCount(30, 'V;v;K1;K1-20;K1;K20-30;N;|/0', 'R_;A;K1;K1-20;K1;K20-30;N;|/0');
    end;

    [Test]
    procedure RowCount39_EmptyBack()
    begin
        RowCount(39, 'V;v;K1;K1-20;K1;K20-39;N;|/0', 'R_;A;K1;K1-20;K1;K20-39;N;|/0');
    end;

    [Test]
    procedure RowCount40_EmptyBack()
    begin
        RowCount(40, 'V;v;K1;K1-20;K1;K20-40;|K001/1', 'K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure RowCount41_EmptyBack()
    begin
        RowCount(41, 'V;v;K1;K1-20;K1;K20-40;|K001/1', 'K1;K1;AK001;K1;K1-20;K1;K20-40;|K001/1');
    end;

    [Test]
    procedure RangeOrValue03()
    begin
        Filtered(3, 20, AlternativeTxt, AlternativeActTxt);
    end;

    [Test]
    procedure RangeOrValue41()
    begin
        Filtered(41, 20, AlternativeTxt, AlternativeActTxt);
    end;

    [Test]
    procedure ValueOrOpenRange03()
    begin
        Filtered(3, 21, 'V;v;K1-3;Q1-3;K1;B3-1;A3-1;|K001/1', 'K1;K1;AK001;K1;K1-3;Q1-3;K1;B3-1;A3-1;|K001/1');
    end;

    [Test]
    procedure ValueOrOpenRange41()
    begin
        Filtered(41, 21, 'V;v;K1-20;K1;B3-1;A3-1;|K001/1', 'K1;K1;AK001;K1;K1-20;K1;B3-1;A3-1;|K001/1');
    end;

    [Test]
    procedure TextWildcardOrValue03()
    begin
        Filtered(3, 22, KeptTxt, KeptActTxt);
    end;

    [Test]
    procedure TextWildcardOrValue41()
    begin
        Filtered(41, 22, Kept41Txt, Kept41ActTxt);
    end;

    [Test]
    procedure Range03()
    begin
        Filtered(3, 23, AlternativeTxt, AlternativeActTxt);
    end;

    [Test]
    procedure Range41()
    begin
        Filtered(41, 23, AlternativeTxt, AlternativeActTxt);
    end;

    [Test]
    procedure FlowFieldMatchesRow03()
    begin
        Filtered(3, 24, KeptTxt, KeptActTxt);
    end;

    [Test]
    procedure FlowFieldMatchesRow41()
    begin
        Filtered(41, 24, Kept41Txt, Kept41ActTxt);
    end;

    [Test]
    procedure FlowFieldDropsRow03()
    begin
        Filtered(3, 25, NoRowTxt, NoRowActTxt);
    end;

    [Test]
    procedure FlowFieldDropsRow41()
    begin
        Filtered(41, 25, NoRowTxt, NoRowActTxt);
    end;

    [Test]
    procedure FlowFilter03()
    begin
        Filtered(3, 26, KeptTxt, KeptActTxt);
    end;

    [Test]
    procedure FlowFilter41()
    begin
        Filtered(41, 26, Kept41Txt, Kept41ActTxt);
    end;

    [Test]
    procedure KeyWildcard03()
    begin
        Filtered(3, 27, NoRowTxt, NoRowActTxt);
    end;

    [Test]
    procedure KeyWildcard41()
    begin
        Filtered(41, 27, NoRowTxt, NoRowActTxt);
    end;

    [Test]
    procedure KeyAlternatives03()
    begin
        Filtered(3, 28, KeptTxt, KeptActTxt);
    end;

    [Test]
    procedure KeyAlternatives41()
    begin
        Filtered(41, 28, Kept41Txt, Kept41ActTxt);
    end;

    [Test]
    procedure FlowFieldNoRow03()
    begin
        Filtered(3, 29, NoRowTxt, NoRowActTxt);
    end;

    [Test]
    procedure FlowFieldNoRow41()
    begin
        Filtered(41, 29, NoRowTxt, NoRowActTxt);
    end;
}
