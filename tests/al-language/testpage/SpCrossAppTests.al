// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); pages 93972 and 93973 and the log of app A (tests/al-language-xapp-a/SpCrossAppFixtures.al)
// Probe: a page extension in the main test app of a base page in app A (X1, X2).
// Object ids 64177.
// BC versions: 27, 28, 29

codeunit 64177 "LT SP Cross App Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SP XA Log Mgt";

    // X1: the four header fields from a page extension of app A's page.
    [Test]
    procedure SP_X1_Edit_G0Before()
    begin
        CellsX1(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_View_G0Before()
    begin
        CellsX1(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_Edit_G2Before()
    begin
        CellsX1(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_View_G2Before()
    begin
        CellsX1(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_Edit_G0After()
    begin
        CellsX1(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_View_G0After()
    begin
        CellsX1(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_Edit_G2After()
    begin
        CellsX1(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X1_View_G2After()
    begin
        CellsX1(true, 3);
        Observer.Finish();
    end;

    // X2: the same, the extension adds OnOpenPage and OnAfterGetCurrRecord.
    [Test]
    procedure SP_X2_Edit_G0Before()
    begin
        CellsX2(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_View_G0Before()
    begin
        CellsX2(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_Edit_G2Before()
    begin
        CellsX2(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_View_G2Before()
    begin
        CellsX2(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_Edit_G0After()
    begin
        CellsX2(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_View_G0After()
    begin
        CellsX2(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_Edit_G2After()
    begin
        CellsX2(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_X2_View_G2After()
    begin
        CellsX2(true, 3);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetX1(var Lst: TestPage "LT SP XA Base 1"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstX1(var Lst: TestPage "LT SP XA Base 1"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellX1(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP XA Base 1";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetX1(Lst, Mode, GroupCode) then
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
        OpenLstX1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetX1(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenX1(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP XA Base 1";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX1(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsX1(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellX1(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellX1(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellX1(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellX1(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellX1(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenX1(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetX2(var Lst: TestPage "LT SP XA Base 2"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstX2(var Lst: TestPage "LT SP XA Base 2"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellX2(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP XA Base 2";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX2(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetX2(Lst, Mode, GroupCode) then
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
        OpenLstX2(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetX2(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenX2(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP XA Base 2";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX2(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsX2(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellX2(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellX2(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellX2(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellX2(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellX2(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenX2(ViewMode));
    end;

}
