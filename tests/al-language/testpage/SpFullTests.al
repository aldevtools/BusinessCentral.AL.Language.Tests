// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: the all-together page (FA, FE).
// Object ids 64175.
// BC versions: 27, 28, 29

codeunit 64175 "LT SP Full Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // FA: all properties and the header fields in one page.
    [Test]
    procedure SP_FA_Edit_G0Before()
    begin
        CellsFA(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_View_G0Before()
    begin
        CellsFA(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_Edit_G2Before()
    begin
        CellsFA(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_View_G2Before()
    begin
        CellsFA(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_Edit_G0After()
    begin
        CellsFA(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_View_G0After()
    begin
        CellsFA(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_Edit_G2After()
    begin
        CellsFA(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FA_View_G2After()
    begin
        CellsFA(true, 3);
        Observer.Finish();
    end;

    // FE: all properties on the base page, the header fields from a page extension.
    [Test]
    procedure SP_FE_Edit_G0Before()
    begin
        CellsFE(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_View_G0Before()
    begin
        CellsFE(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_Edit_G2Before()
    begin
        CellsFE(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_View_G2Before()
    begin
        CellsFE(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_Edit_G0After()
    begin
        CellsFE(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_View_G0After()
    begin
        CellsFE(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_Edit_G2After()
    begin
        CellsFE(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_FE_View_G2After()
    begin
        CellsFE(true, 3);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetFA(var Lst: TestPage "LT SP FA"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstFA(var Lst: TestPage "LT SP FA"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellFA(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP FA";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstFA(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetFA(Lst, Mode, GroupCode) then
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
        OpenLstFA(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetFA(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenFA(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP FA";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstFA(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsFA(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellFA(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellFA(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellFA(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellFA(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellFA(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenFA(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetFE(var Lst: TestPage "LT SP FE Base"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstFE(var Lst: TestPage "LT SP FE Base"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellFE(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP FE Base";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstFE(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetFE(Lst, Mode, GroupCode) then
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
        OpenLstFE(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetFE(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenFE(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP FE Base";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstFE(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsFE(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellFE(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellFE(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellFE(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellFE(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellFE(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenFE(ViewMode));
    end;

}
