// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: pages P22, P23, P25, P26: see SpPropertyPages.al.
// Object ids 64173.
// BC versions: 27, 28, 29

codeunit 64173 "LT SP Property Tests 4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // P22: OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true.
    [Test]
    procedure SP_P22_Edit_G0Before()
    begin
        CellsP22(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P22_View_G0Before()
    begin
        CellsP22(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P22_Edit_G2Before()
    begin
        CellsP22(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P22_View_G2Before()
    begin
        CellsP22(true, 1);
        Observer.Finish();
    end;

    // P23: OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'.
    [Test]
    procedure SP_P23_Edit_G0Before()
    begin
        CellsP23(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P23_View_G0Before()
    begin
        CellsP23(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P23_Edit_G2Before()
    begin
        CellsP23(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P23_View_G2Before()
    begin
        CellsP23(true, 1);
        Observer.Finish();
    end;

    // P25: OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter).
    [Test]
    procedure SP_P25_Edit_G0Before()
    begin
        CellsP25(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P25_View_G0Before()
    begin
        CellsP25(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P25_Edit_G2Before()
    begin
        CellsP25(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P25_View_G2Before()
    begin
        CellsP25(true, 1);
        Observer.Finish();
    end;

    // P26: OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter).
    [Test]
    procedure SP_P26_Edit_G0Before()
    begin
        CellsP26(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P26_View_G0Before()
    begin
        CellsP26(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P26_Edit_G2Before()
    begin
        CellsP26(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_P26_View_G2Before()
    begin
        CellsP26(true, 1);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetP22(var Lst: TestPage "LT SP P22"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP22(var Lst: TestPage "LT SP P22"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP22(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P22";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP22(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP22(Lst, Mode, GroupCode) then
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
        OpenLstP22(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP22(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP22(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P22";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP22(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP22(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP22(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP22(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP22(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP22(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP22(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP22(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP23(var Lst: TestPage "LT SP P23"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP23(var Lst: TestPage "LT SP P23"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP23(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P23";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP23(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP23(Lst, Mode, GroupCode) then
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
        OpenLstP23(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP23(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP23(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P23";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP23(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP23(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP23(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP23(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP23(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP23(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP23(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP23(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP25(var Lst: TestPage "LT SP P25"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP25(var Lst: TestPage "LT SP P25"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP25(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P25";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP25(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP25(Lst, Mode, GroupCode) then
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
        OpenLstP25(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP25(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP25(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P25";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP25(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP25(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP25(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP25(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP25(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP25(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP25(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP25(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP26(var Lst: TestPage "LT SP P26"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP26(var Lst: TestPage "LT SP P26"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP26(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P26";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP26(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP26(Lst, Mode, GroupCode) then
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
        OpenLstP26(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP26(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP26(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P26";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP26(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP26(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP26(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP26(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP26(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP26(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP26(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP26(ViewMode));
    end;

}
