// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: the four header fields come from a page extension of the base page (E1 to E6).
// Object ids 64174.
// BC versions: 27, 28, 29

codeunit 64174 "LT SP Extension Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // E1: a page extension that only adds the four header fields (no trigger).
    [Test]
    procedure SP_E1_Edit_G0Before()
    begin
        CellsE1(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_View_G0Before()
    begin
        CellsE1(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_Edit_G2Before()
    begin
        CellsE1(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_View_G2Before()
    begin
        CellsE1(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_Edit_G0After()
    begin
        CellsE1(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_View_G0After()
    begin
        CellsE1(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_Edit_G2After()
    begin
        CellsE1(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E1_View_G2After()
    begin
        CellsE1(true, 3);
        Observer.Finish();
    end;

    // E2: the extension adds OnOpenPage (logs X:open).
    [Test]
    procedure SP_E2_Edit_G0Before()
    begin
        CellsE2(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_View_G0Before()
    begin
        CellsE2(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_Edit_G2Before()
    begin
        CellsE2(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_View_G2Before()
    begin
        CellsE2(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_Edit_G0After()
    begin
        CellsE2(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_View_G0After()
    begin
        CellsE2(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_Edit_G2After()
    begin
        CellsE2(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E2_View_G2After()
    begin
        CellsE2(true, 3);
        Observer.Finish();
    end;

    // E3: the extension adds OnAfterGetCurrRecord (logs X:<key>).
    [Test]
    procedure SP_E3_Edit_G0Before()
    begin
        CellsE3(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_View_G0Before()
    begin
        CellsE3(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_Edit_G2Before()
    begin
        CellsE3(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_View_G2Before()
    begin
        CellsE3(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_Edit_G0After()
    begin
        CellsE3(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_View_G0After()
    begin
        CellsE3(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_Edit_G2After()
    begin
        CellsE3(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E3_View_G2After()
    begin
        CellsE3(true, 3);
        Observer.Finish();
    end;

    // E4: the extension adds OnAfterGetRecord (logs X:<key>).
    [Test]
    procedure SP_E4_Edit_G0Before()
    begin
        CellsE4(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_View_G0Before()
    begin
        CellsE4(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_Edit_G2Before()
    begin
        CellsE4(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_View_G2Before()
    begin
        CellsE4(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_Edit_G0After()
    begin
        CellsE4(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_View_G0After()
    begin
        CellsE4(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_Edit_G2After()
    begin
        CellsE4(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E4_View_G2After()
    begin
        CellsE4(true, 3);
        Observer.Finish();
    end;

    // E5: the extension adds OnOpenPage that sets a No. filter and calls CurrPage.Update(false).
    [Test]
    procedure SP_E5_Edit_G0Before()
    begin
        CellsE5(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_View_G0Before()
    begin
        CellsE5(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_Edit_G2Before()
    begin
        CellsE5(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_View_G2Before()
    begin
        CellsE5(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_Edit_G0After()
    begin
        CellsE5(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_View_G0After()
    begin
        CellsE5(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_Edit_G2After()
    begin
        CellsE5(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E5_View_G2After()
    begin
        CellsE5(true, 3);
        Observer.Finish();
    end;

    // E6: the extension adds OnAfterValidate to the four header fields of its base page.
    [Test]
    procedure SP_E6_Edit_G0Before()
    begin
        CellsE6(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_View_G0Before()
    begin
        CellsE6(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_Edit_G2Before()
    begin
        CellsE6(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_View_G2Before()
    begin
        CellsE6(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_Edit_G0After()
    begin
        CellsE6(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_View_G0After()
    begin
        CellsE6(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_Edit_G2After()
    begin
        CellsE6(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_E6_View_G2After()
    begin
        CellsE6(true, 3);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetE1(var Lst: TestPage "LT SP E1 Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstE1(var Lst: TestPage "LT SP E1 Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellE1(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP E1 Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetE1(Lst, Mode, GroupCode) then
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
        OpenLstE1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetE1(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenE1(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP E1 Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE1(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsE1(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellE1(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellE1(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellE1(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellE1(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellE1(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenE1(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetE2(var Lst: TestPage "LT SP E2 Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstE2(var Lst: TestPage "LT SP E2 Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellE2(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP E2 Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE2(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetE2(Lst, Mode, GroupCode) then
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
        OpenLstE2(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetE2(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenE2(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP E2 Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE2(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsE2(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellE2(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellE2(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellE2(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellE2(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellE2(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenE2(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetE3(var Lst: TestPage "LT SP E3 Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstE3(var Lst: TestPage "LT SP E3 Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellE3(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP E3 Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE3(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetE3(Lst, Mode, GroupCode) then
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
        OpenLstE3(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetE3(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenE3(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP E3 Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE3(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsE3(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellE3(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellE3(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellE3(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellE3(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellE3(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenE3(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetE4(var Lst: TestPage "LT SP E4 Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstE4(var Lst: TestPage "LT SP E4 Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellE4(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP E4 Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE4(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetE4(Lst, Mode, GroupCode) then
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
        OpenLstE4(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetE4(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenE4(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP E4 Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE4(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsE4(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellE4(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellE4(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellE4(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellE4(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellE4(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenE4(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetE5(var Lst: TestPage "LT SP E5 Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstE5(var Lst: TestPage "LT SP E5 Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellE5(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP E5 Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE5(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetE5(Lst, Mode, GroupCode) then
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
        OpenLstE5(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetE5(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenE5(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP E5 Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE5(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsE5(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellE5(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellE5(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellE5(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellE5(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellE5(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenE5(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetE6(var Lst: TestPage "LT SP E6 Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstE6(var Lst: TestPage "LT SP E6 Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellE6(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP E6 Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE6(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetE6(Lst, Mode, GroupCode) then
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
        OpenLstE6(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetE6(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenE6(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP E6 Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstE6(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsE6(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellE6(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellE6(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellE6(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellE6(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellE6(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenE6(ViewMode));
    end;

}
