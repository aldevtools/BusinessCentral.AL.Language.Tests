// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: pages P00, P01, P02, P03, P04, P05, P06, P07: see SpPropertyPages.al.
// Object ids 64170.
// BC versions: 27, 28, 29

codeunit 64170 "LT SP Property Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // P00: control: the plain page (header group, DelayedInsert, only OnAfterGetCurrRecord).
    [Test]
    procedure SP_P00_Edit_G0Before()
    begin
        CellsP00(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P00_View_G0Before()
    begin
        CellsP00(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P00_Edit_G2Before()
    begin
        CellsP00(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P00_View_G2Before()
    begin
        CellsP00(true, 1);
        Observer.Finish();
    end;

    // P01: OnInit sets page variables.
    [Test]
    procedure SP_P01_Edit_G0Before()
    begin
        CellsP01(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P01_View_G0Before()
    begin
        CellsP01(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P01_Edit_G2Before()
    begin
        CellsP01(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P01_View_G2Before()
    begin
        CellsP01(true, 1);
        Observer.Finish();
    end;

    // P02: OnInit reads CurrPage.LookupMode.
    [Test]
    procedure SP_P02_Edit_G0Before()
    begin
        CellsP02(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P02_View_G0Before()
    begin
        CellsP02(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P02_Edit_G2Before()
    begin
        CellsP02(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P02_View_G2Before()
    begin
        CellsP02(true, 1);
        Observer.Finish();
    end;

    // P03: OnOpenPage declared with an empty body.
    [Test]
    procedure SP_P03_Edit_G0Before()
    begin
        CellsP03(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P03_View_G0Before()
    begin
        CellsP03(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P03_Edit_G2Before()
    begin
        CellsP03(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P03_View_G2Before()
    begin
        CellsP03(true, 1);
        Observer.Finish();
    end;

    // P04: OnOpenPage sets a filter and calls CurrPage.Update(false).
    [Test]
    procedure SP_P04_Edit_G0Before()
    begin
        CellsP04(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P04_View_G0Before()
    begin
        CellsP04(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P04_Edit_G2Before()
    begin
        CellsP04(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P04_View_G2Before()
    begin
        CellsP04(true, 1);
        Observer.Finish();
    end;

    // P05: OnOpenPage sets a filter, no Update.
    [Test]
    procedure SP_P05_Edit_G0Before()
    begin
        CellsP05(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P05_View_G0Before()
    begin
        CellsP05(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P05_Edit_G2Before()
    begin
        CellsP05(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P05_View_G2Before()
    begin
        CellsP05(true, 1);
        Observer.Finish();
    end;

    // P06: OnOpenPage calls only CurrPage.Update(false).
    [Test]
    procedure SP_P06_Edit_G0Before()
    begin
        CellsP06(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P06_View_G0Before()
    begin
        CellsP06(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P06_Edit_G2Before()
    begin
        CellsP06(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P06_View_G2Before()
    begin
        CellsP06(true, 1);
        Observer.Finish();
    end;

    // P07: Editable expression over a variable that OnAfterGetCurrRecord sets.
    [Test]
    procedure SP_P07_Edit_G0Before()
    begin
        CellsP07(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P07_View_G0Before()
    begin
        CellsP07(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P07_Edit_G2Before()
    begin
        CellsP07(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P07_View_G2Before()
    begin
        CellsP07(true, 1);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetP00(var Lst: TestPage "LT SP P00"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP00(var Lst: TestPage "LT SP P00"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP00(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P00";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP00(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP00(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP00(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP00(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP00(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P00";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP00(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP00(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP00(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP00(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP00(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP00(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP00(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP00(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP01(var Lst: TestPage "LT SP P01"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP01(var Lst: TestPage "LT SP P01"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP01(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P01";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP01(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP01(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP01(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP01(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP01(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P01";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP01(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP01(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP01(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP01(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP01(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP01(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP01(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP01(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP02(var Lst: TestPage "LT SP P02"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP02(var Lst: TestPage "LT SP P02"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP02(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P02";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP02(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP02(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP02(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP02(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP02(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P02";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP02(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP02(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP02(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP02(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP02(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP02(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP02(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP02(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP03(var Lst: TestPage "LT SP P03"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP03(var Lst: TestPage "LT SP P03"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP03(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P03";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP03(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP03(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP03(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP03(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP03(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P03";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP03(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP03(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP03(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP03(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP03(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP03(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP03(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP03(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP04(var Lst: TestPage "LT SP P04"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP04(var Lst: TestPage "LT SP P04"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP04(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P04";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP04(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP04(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP04(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP04(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP04(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P04";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP04(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP04(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP04(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP04(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP04(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP04(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP04(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP04(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP05(var Lst: TestPage "LT SP P05"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP05(var Lst: TestPage "LT SP P05"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP05(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P05";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP05(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP05(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP05(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP05(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP05(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P05";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP05(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP05(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP05(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP05(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP05(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP05(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP05(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP05(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP06(var Lst: TestPage "LT SP P06"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP06(var Lst: TestPage "LT SP P06"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP06(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P06";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP06(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP06(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP06(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP06(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP06(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P06";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP06(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP06(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP06(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP06(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP06(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP06(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP06(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP06(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP07(var Lst: TestPage "LT SP P07"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP07(var Lst: TestPage "LT SP P07"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP07(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P07";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP07(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP07(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP07(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP07(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP07(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P07";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP07(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP07(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP07(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP07(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP07(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP07(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP07(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP07(ViewMode));
    end;

}
