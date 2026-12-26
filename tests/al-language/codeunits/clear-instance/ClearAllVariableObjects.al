// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: none
// Facts: see ClearAllVariableTests.al. A table, a page and a report with their own globals, and the codeunits
//   that hold a page variable, a report variable, a Dialog, two temporary records and an Integer.

table 62604 "CTY Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 62601 "CTY Page"
{
    PageType = Card;
    SourceTable = "CTY Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;

    procedure Mark()
    begin
        Num += 1;
        TempRow."No." := Num;
        TempRow.Insert();
    end;

    procedure State(): Text
    begin
        exit('num=' + Format(Num) + ' rows=' + Format(TempRow.Count()));
    end;
}

report 62601 "CTY Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    var
        TempRow: Record "CTY Row" temporary;
        Num: Integer;

    procedure Mark()
    begin
        Num += 1;
        TempRow."No." := Num;
        TempRow.Insert();
    end;

    procedure State(): Text
    begin
        exit('num=' + Format(Num) + ' rows=' + Format(TempRow.Count()));
    end;
}

codeunit 62667 "CTY Store"
{
    var
        TempRow: Record "CTY Row" temporary;
        TempOther: Record "CTY Row" temporary;
        Pg: Page "CTY Page";
        Rp: Report "CTY Report";
        Dlg: Dialog;
        Num: Integer;

    procedure Prepare()
    begin
        if TryClose() then;
        ClearLastError();
        Clear(Pg);
        Clear(Rp);
        TempRow.Reset();
        TempRow.DeleteAll();
        TempOther.Reset();
        TempOther.DeleteAll();
        TempRow."No." := 1;
        TempRow.Insert();
        TempOther."No." := 1;
        TempOther.Insert();
        TempOther."No." := 2;
        TempOther.Insert();
        Num := 7;
    end;

    procedure UseIt(What: Integer)
    begin
        case What of
            2:
                Pg.Mark();
            4:
                Rp.Mark();
            6:
                Dlg.Open('x');
            7:
                begin
                    Dlg.Open('x');
                    Dlg.Close();
                end;
        end;
    end;

    local procedure Plain(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' other=' + Format(TempOther.Count()) + ' num=' + Format(Num));
    end;

    procedure Before(What: Integer): Text
    begin
        case What of
            2:
                exit(Plain() + ' page: ' + Pg.State());
            4:
                exit(Plain() + ' report: ' + Rp.State());
        end;
        exit(Plain());
    end;

    procedure After(What: Integer): Text
    var
        Result: Text;
    begin
        Result := Plain();
        case What of
            1, 2:
                begin
                    Result += ' page: ' + Pg.State();
                    Pg.Mark();
                    exit(Result + ' marked again: ' + Pg.State());
                end;
            3, 4:
                begin
                    Result += ' report: ' + Rp.State();
                    Rp.Mark();
                    exit(Result + ' marked again: ' + Rp.State());
                end;
        end;
        exit(Result + ' ' + DialogState());
    end;

    local procedure DialogState() Result: Text
    begin
        if TryUpdate() then
            Result := 'update: ok'
        else
            Result := 'update: ' + GetLastErrorText();
        ClearLastError();
        if TryClose() then
            Result += ', close: ok'
        else
            Result += ', close: ' + GetLastErrorText();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryUpdate()
    begin
        Dlg.Update();
    end;

    [TryFunction]
    local procedure TryClose()
    begin
        Dlg.Close();
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;
}

codeunit 62668 "CTY SI Store"
{
    SingleInstance = true;

    var
        TempRow: Record "CTY Row" temporary;
        TempOther: Record "CTY Row" temporary;
        Pg: Page "CTY Page";
        Rp: Report "CTY Report";
        Dlg: Dialog;
        Num: Integer;

    procedure Prepare()
    begin
        if TryClose() then;
        ClearLastError();
        Clear(Pg);
        Clear(Rp);
        TempRow.Reset();
        TempRow.DeleteAll();
        TempOther.Reset();
        TempOther.DeleteAll();
        TempRow."No." := 1;
        TempRow.Insert();
        TempOther."No." := 1;
        TempOther.Insert();
        TempOther."No." := 2;
        TempOther.Insert();
        Num := 7;
    end;

    procedure UseIt(What: Integer)
    begin
        case What of
            2:
                Pg.Mark();
            4:
                Rp.Mark();
            6:
                Dlg.Open('x');
            7:
                begin
                    Dlg.Open('x');
                    Dlg.Close();
                end;
        end;
    end;

    local procedure Plain(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' other=' + Format(TempOther.Count()) + ' num=' + Format(Num));
    end;

    procedure Before(What: Integer): Text
    begin
        case What of
            2:
                exit(Plain() + ' page: ' + Pg.State());
            4:
                exit(Plain() + ' report: ' + Rp.State());
        end;
        exit(Plain());
    end;

    procedure After(What: Integer): Text
    var
        Result: Text;
    begin
        Result := Plain();
        case What of
            1, 2:
                begin
                    Result += ' page: ' + Pg.State();
                    Pg.Mark();
                    exit(Result + ' marked again: ' + Pg.State());
                end;
            3, 4:
                begin
                    Result += ' report: ' + Rp.State();
                    Rp.Mark();
                    exit(Result + ' marked again: ' + Rp.State());
                end;
        end;
        exit(Result + ' ' + DialogState());
    end;

    local procedure DialogState() Result: Text
    begin
        if TryUpdate() then
            Result := 'update: ok'
        else
            Result := 'update: ' + GetLastErrorText();
        ClearLastError();
        if TryClose() then
            Result += ', close: ok'
        else
            Result += ', close: ' + GetLastErrorText();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryUpdate()
    begin
        Dlg.Update();
    end;

    [TryFunction]
    local procedure TryClose()
    begin
        Dlg.Close();
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;
}

codeunit 62669 "CTY Holder"
{
    var
        Store: Codeunit "CTY Store";

    procedure Prepare()
    begin
        Store.Prepare();
    end;

    procedure UseIt(What: Integer)
    begin
        Store.UseIt(What);
    end;

    procedure Before(What: Integer): Text
    begin
        exit(Store.Before(What));
    end;

    procedure After(What: Integer): Text
    begin
        exit(Store.After(What));
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;
}

codeunit 62670 "CTY SI Holder"
{
    SingleInstance = true;

    var
        Store: Codeunit "CTY Store";

    procedure Prepare()
    begin
        Store.Prepare();
    end;

    procedure UseIt(What: Integer)
    begin
        Store.UseIt(What);
    end;

    procedure Before(What: Integer): Text
    begin
        exit(Store.Before(What));
    end;

    procedure After(What: Integer): Text
    begin
        exit(Store.After(What));
    end;

    procedure ClearMe()
    begin
        ClearAll();
    end;
}
