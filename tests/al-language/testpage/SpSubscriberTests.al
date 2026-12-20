// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: subscribers to the page triggers.
// Object ids 64176.
// BC versions: 27, 28, 29

codeunit 64176 "LT SP Subscriber Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // S1: subscribers to OnOpenPage and OnAfterGetCurrRecord of the page.
    [Test]
    procedure SP_S1_Edit_G0Before()
    begin
        CellsS1(false, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_View_G0Before()
    begin
        CellsS1(true, 0);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_Edit_G2Before()
    begin
        CellsS1(false, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_View_G2Before()
    begin
        CellsS1(true, 1);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_Edit_G0After()
    begin
        CellsS1(false, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_View_G0After()
    begin
        CellsS1(true, 2);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_Edit_G2After()
    begin
        CellsS1(false, 3);
        Observer.Finish();
    end;

    [Test]
    procedure SP_S1_View_G2After()
    begin
        CellsS1(true, 3);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetS1(var Lst: TestPage "LT SP S1"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstS1(var Lst: TestPage "LT SP S1"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellS1(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP S1";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstS1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetS1(Lst, Mode, GroupCode) then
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
        OpenLstS1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetS1(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenS1(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP S1";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstS1(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsS1(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellS1(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellS1(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellS1(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellS1(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellS1(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenS1(ViewMode));
    end;

}
