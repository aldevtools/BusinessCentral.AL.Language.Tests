// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: "CTY Row", "CTY Page" and "CTY Report" of ClearAllVariableObjects.al
// Facts: see ClearAllVariableKindTests.al. A report with a data item, and codeunits that hold temporary rows and an
//   Integer next to one more kind of variable each; "CTZ Mixed Store" holds many kinds at once.

report 62602 "CTZ Line Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Line; "CTY Row") { }
    }

    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;

    procedure Mark()
    begin
        Num += 1;
        TempRow."No." := Num;
        TempRow.Insert();
        Line."No." := 10 + Num;
        Line.SetRange("No.", 1, 3);
    end;

    procedure State(): Text
    begin
        exit('num=' + Format(Num) + ' rows=' + Format(TempRow.Count()) + ' line=' + Format(Line."No.") + ' filter=' + Line.GetFilters());
    end;
}

codeunit 62679 "CTZ Report Array Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;
        Rps: array[2] of Report "CTY Report";

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
        if What in [1, 2] then
            Rps[1].Mark();
        if What = 2 then
            Rps[2].Mark();
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num) + ' first: ' + Rps[1].State() + ' second: ' + Rps[2].State());
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;

    procedure Again(): Text
    begin
        Rps[1].Mark();
        exit(State());
    end;
}

codeunit 62680 "CTZ Page Array Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;
        Pgs: array[2] of Page "CTY Page";

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
        if What in [1, 2] then
            Pgs[1].Mark();
        if What = 2 then
            Pgs[2].Mark();
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num) + ' first: ' + Pgs[1].State() + ' second: ' + Pgs[2].State());
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;

    procedure Again(): Text
    begin
        Pgs[1].Mark();
        exit(State());
    end;
}

codeunit 62681 "CTZ Line Report Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;
        Rp: Report "CTZ Line Report";

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
        if What = 1 then
            Rp.Mark();
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num) + ' report: ' + Rp.State());
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;

    procedure Again(): Text
    begin
        Rp.Mark();
        exit(State());
    end;
}

codeunit 62682 "CTZ Dialog Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;
        Dlg: Dialog;

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
        Dlg.Open('Row #1###', Num);
        Dlg.Update(1, 5);
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num));
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;

    procedure DialogState() Result: Text
    begin
        Result := 'update: ' + Outcome(TryUpdate());
        Result += ', close: ' + Outcome(TryClose());
        Result += ', open: ' + Outcome(TryOpen());
        Result += ', update: ' + Outcome(TryUpdate());
        Result += ', close: ' + Outcome(TryClose());
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit(GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryOpen()
    begin
        Dlg.Open('Row #1###', Num);
    end;

    [TryFunction]
    local procedure TryUpdate()
    begin
        Dlg.Update(1, 5);
    end;

    [TryFunction]
    local procedure TryClose()
    begin
        Dlg.Close();
    end;
}

codeunit 62683 "CTZ Boolean Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;
        Flags: List of [Boolean];
        ByNumber: Dictionary of [Integer, Boolean];
        ByText: Dictionary of [Text, Boolean];
        ByCode: Dictionary of [Code[20], Boolean];

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
        Flags.Add(true);
        Flags.Add(false);
        ByNumber.Add(1, true);
        ByText.Add('a', true);
        ByCode.Add('A', true);
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num) + ' list=' + Format(Flags.Count()) + ' by number=' + Format(ByNumber.Count()) + ' by text=' + Format(ByText.Count()) + ' by code=' + Format(ByCode.Count()));
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;

    procedure Again(): Text
    begin
        Flags.Add(true);
        ByNumber.Add(1, false);
        ByText.Add('a', false);
        ByCode.Add('A', false);
        exit(State());
    end;
}

codeunit 62684 "CTZ Mixed Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;
        Caption: Label 'store';
        Rps: array[2] of Report "CTY Report";
        Rp: Report "CTZ Line Report";
        Pg: Page "CTY Page";
        Dlg: Dialog;
        Flags: List of [Boolean];
        ByCode: Dictionary of [Code[20], Boolean];
        Ref: RecordRef;
        Names: array[2] of Text;

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
        Rps[2].Mark();
        Rp.Mark();
        Pg.Mark();
        Dlg.Open('Row #1###', Num);
        Flags.Add(true);
        ByCode.Add('A', true);
        Ref.Open(Database::"CTY Row");
        Names[2] := 'x';
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num) + ' label=' + Caption + ' first: ' + Rps[1].State() + ' second: ' + Rps[2].State() + ' report: ' + Rp.State() + ' page: ' + Pg.State()
            + ' list=' + Format(Flags.Count()) + ' by code=' + Format(ByCode.Count()) + ' ref=' + Format(Ref.Number()) + ' name=' + Names[2]);
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;

    procedure DialogState() Result: Text
    begin
        Result := 'update: ' + Outcome(TryUpdate());
        Result += ', close: ' + Outcome(TryClose());
        Result += ', open: ' + Outcome(TryOpen());
        Result += ', update: ' + Outcome(TryUpdate());
        Result += ', close: ' + Outcome(TryClose());
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit(GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryOpen()
    begin
        Dlg.Open('Row #1###', Num);
    end;

    [TryFunction]
    local procedure TryUpdate()
    begin
        Dlg.Update(1, 5);
    end;

    [TryFunction]
    local procedure TryClose()
    begin
        Dlg.Close();
    end;
}

codeunit 62685 "CTZ Row Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;

    procedure UseIt(What: Integer)
    begin
        TempRow."No." := 1;
        TempRow.Insert();
        TempRow."No." := 2;
        TempRow.Insert();
        Num := 7;
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' num=' + Format(Num));
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;
}
