table 91875 "LT CPH Cust"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 91876 "LT CPH Doc"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; Memo; Text[30]) { }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

table 91877 "LT CPH Line"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "Doc No."; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(4; Txt; Text[30]) { }
    }
    keys { key(PK; "Doc Type", "Doc No.", "Line No.") { Clustered = true; } }
}

codeunit 91875 "LT CPH Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Reset()
    begin
        Entries.Clear();
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "LT CPH Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5]', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", Rec.Memo));
    end;

    procedure Line(Step: Text; var Rec: Record "LT CPH Line")
    var
        Filters: Text;
    begin
        Rec.FilterGroup(4);
        Filters := Rec.GetFilters();
        Rec.FilterGroup(0);
        Add(StrSubstNo('%1 [%2,%3,%4,%5] g4{%6}', Step, Rec."Doc Type", Rec."Doc No.", Rec."Line No.", Rec.Txt, Filters));
    end;
}

page 91875 "LT CPH Lines Part"
{
    PageType = ListPart;
    SourceTable = "LT CPH Line";
    AutoSplitKey = true;

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetCurrRecord() begin Log.Line('lines', Rec); end;

    var
        Log: Codeunit "LT CPH Log";
}

page 91876 "LT CPH Info Part"
{
    PageType = CardPart;
    SourceTable = "LT CPH Cust";

    layout { area(Content) { field(Name; Rec.Name) { ApplicationArea = All; } } }

    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('info [%1]', Rec."No.")); end;

    var
        Log: Codeunit "LT CPH Log";
}

codeunit 91876 "LT CPH Cell"
{
    var
        Log: Codeunit "LT CPH Log";
        D1: TestPage "LT CPH D1";
        D4: TestPage "LT CPH D4";
        D5: TestPage "LT CPH D5";
        D6: TestPage "LT CPH D6";
        Host: TestPage "LT CPH Host";

    procedure Run(Opening: Text; Target: Text; Op: Text; Rows: Boolean): Text
    var
        I: Integer;
    begin
        Seed(Rows);
        OpenTarget(Opening, Target);
        Log.Add('OPENED');
        for I := 1 to StrLen(Op) do
            case Target of
                'D1':
                    SetD1(CopyStr(Op, I, 1));
                'D4':
                    SetD4(CopyStr(Op, I, 1));
                'D5':
                    SetD5(CopyStr(Op, I, 1));
                'D6':
                    SetD6(CopyStr(Op, I, 1));
            end;
        Log.Add('CLOSING');
        case Target of
            'D1':
                D1.Close();
            'D4':
                D4.Close();
            'D5':
                D5.Close();
            'D6':
                D6.Close();
        end;
        if Opening <> 'O' then
            Host.Close();
        exit(Finish());
    end;

    local procedure OpenTarget(Opening: Text; Target: Text)
    begin
        if Opening = 'O' then begin
            case Target of
                'D1':
                    D1.OpenNew();
                'D4':
                    D4.OpenNew();
                'D5':
                    D5.OpenNew();
                'D6':
                    D6.OpenNew();
            end;
            exit;
        end;
        Host.OpenEdit();
        Host.GoToKey('H2');
        case Target of
            'D1':
                D1.Trap();
            'D4':
                D4.Trap();
            'D5':
                D5.Trap();
            'D6':
                D6.Trap();
        end;
        case Opening + Target of
            'CD1':
                Host.C_D1.Invoke();
            'CD4':
                Host.C_D4.Invoke();
            'CD5':
                Host.C_D5.Invoke();
            'CD6':
                Host.C_D6.Invoke();
            'LD1':
                Host.L_D1.Invoke();
            'LD4':
                Host.L_D4.Invoke();
            'LD5':
                Host.L_D5.Invoke();
        end;
    end;

    local procedure SetD1(Op: Text)
    begin
        case Op of
            '0':
                exit;
            'U':
                D1.Memo.SetValue('m');
            'V':
                D1.MemoV.SetValue('m');
            'S':
                D1.Sell.SetValue('H1');
            'W':
                D1.SellV.SetValue('H1');
            'N':
                D1."No.".SetValue('X1');
        end;
        Log.Add('SET');
    end;

    local procedure SetD4(Op: Text)
    begin
        case Op of
            '0':
                exit;
            'U':
                D4.Memo.SetValue('m');
            'V':
                D4.MemoV.SetValue('m');
            'S':
                D4.Sell.SetValue('H1');
            'W':
                D4.SellV.SetValue('H1');
            'N':
                D4."No.".SetValue('X1');
        end;
        Log.Add('SET');
    end;

    local procedure SetD5(Op: Text)
    begin
        case Op of
            '0':
                exit;
            'U':
                D5.Memo.SetValue('m');
            'V':
                D5.MemoV.SetValue('m');
            'S':
                D5.Sell.SetValue('H1');
            'W':
                D5.SellV.SetValue('H1');
            'N':
                D5."No.".SetValue('X1');
        end;
        Log.Add('SET');
    end;

    local procedure SetD6(Op: Text)
    begin
        case Op of
            '0':
                exit;
            'U':
                D6.Memo.SetValue('m');
            'V':
                D6.MemoV.SetValue('m');
            'S':
                D6.Sell.SetValue('H1');
            'W':
                D6.SellV.SetValue('H1');
            'N':
                D6."No.".SetValue('X1');
        end;
        Log.Add('SET');
    end;

    local procedure Seed(Rows: Boolean)
    var
        Doc: Record "LT CPH Doc";
        Line: Record "LT CPH Line";
        Cust: Record "LT CPH Cust";
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        Cust.DeleteAll();
        Cust."No." := 'H1';
        Cust.Insert();
        Cust."No." := 'H2';
        Cust.Insert();
        if Rows then begin
            AddLine(Line."Doc Type"::Quote, '');
            AddLine(Line."Doc Type"::Order, '');
            AddLine(Line."Doc Type"::Quote, 'X1');
            AddLine(Line."Doc Type"::Order, 'X1');
        end;
        Commit();
        Log.Reset();
    end;

    local procedure AddLine(DocType: Option; DocNo: Code[10])
    var
        Line: Record "LT CPH Line";
    begin
        Line."Doc Type" := DocType;
        Line."Doc No." := DocNo;
        Line."Line No." := 10000;
        Line.Txt := 'row';
        Line.Insert();
    end;

    local procedure Finish(): Text
    var
        Doc: Record "LT CPH Doc";
    begin
        if Doc.FindSet() then
            repeat
                Log.Doc('row', Doc);
            until Doc.Next() = 0;
        exit(Log.Get());
    end;
}
