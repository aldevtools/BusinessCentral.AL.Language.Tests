page 97140 "DQ Dflt List"
{
    PageType = List;
    SourceTable = "DQ Dflt";

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97141 "DQ View List"
{
    PageType = List;
    SourceTable = "DQ Dflt";
    SourceTableView = sorting(Amt) where(Kind = const(A));

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97142 "DQ LPlus"
{
    PageType = ListPlus;
    SourceTable = "DQ Dflt";

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97143 "DQ Wsheet"
{
    PageType = Worksheet;
    SourceTable = "DQ Dflt";

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97144 "DQ CardTgt"
{
    PageType = Card;
    SourceTable = "DQ Dflt";

    layout
    {
        area(Content)
        {
            group(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97145 "DQ LkOnly List"
{
    PageType = List;
    SourceTable = "DQ LkOnly";

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97146 "DQ Bare List"
{
    PageType = List;
    SourceTable = "DQ Bare";

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97147 "DQ Temp List"
{
    PageType = List;
    SourceTable = "DQ Dflt";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(G) { field("No."; Rec."No.") { } field(Grp; Rec.Grp) { } field(Kind; Rec.Kind) { } field(Amt; Rec.Amt) { } }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('open cur=' + Format(Rec."No.") + ' cped=' + Format(CurrPage.Editable()) + ' look=' + Format(CurrPage.LookupMode()) + ' f=' + Filters());
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('gcr=' + Format(Rec."No."));
    end;

    local procedure Filters() Result: Text
    var
        Group: Integer;
    begin
        for Group := 0 to 4 do begin
            Rec.FilterGroup(Group);
            if Rec.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '[' + Rec.GetFilters() + ']';
        end;
        Rec.FilterGroup(0);
    end;
}

page 97148 "DQ Card"
{
    PageType = Card;
    SourceTable = "DQ Hdr";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Code; Rec.Code) { }
                field(PCod; Rec.CV) { DrillDownPageId = "DQ View List"; }
                field(PInt; Rec.IV) { DrillDownPageId = "DQ View List"; }
                field(PTxt; Rec.TV) { DrillDownPageId = "DQ View List"; }
                field(PDec; Rec.NV) { DrillDownPageId = "DQ View List"; }
                field(PBoo; Rec.BV) { DrillDownPageId = "DQ View List"; }
                field(POpt; Rec.OV) { DrillDownPageId = "DQ View List"; }
                field(PDat; Rec.DV) { DrillDownPageId = "DQ View List"; }
                field(PRel; Rec.RV) { DrillDownPageId = "DQ View List"; }
                field(PGui; Rec.GV) { DrillDownPageId = "DQ View List"; }
                field(PCodLP; Rec.CV) { DrillDownPageId = "DQ LPlus"; }
                field(PCodWS; Rec.CV) { DrillDownPageId = "DQ Wsheet"; }
                field(PCodC; Rec.CV) { DrillDownPageId = "DQ CardTgt"; }
                field(PCodT; Rec.CV) { DrillDownPageId = "DQ Temp List"; }
                field(PCodNE; Rec.CV) { DrillDownPageId = "DQ View List"; Editable = false; }
                field(PCodOn; Rec.CV) { DrillDownPageId = "DQ View List"; DrillDown = true; }
                field(PIntNE; Rec.IV) { DrillDownPageId = "DQ View List"; Editable = false; }
                field(CntLkNo; Rec.CntLk) {  }
                field(CntBareNo; Rec.CntBare) {  }
                field(CntBareCtl; Rec.CntBare) { DrillDownPageId = "DQ Bare List"; }
                field(CntOnFFNo; Rec.CntOnFF) {  }
                field(CntOther; Rec.Cnt) { DrillDownPageId = "DQ Bare List"; }
                field(CntTemp; Rec.Cnt) { DrillDownPageId = "DQ Temp List"; }
                field(NegNo; Rec.NegSum) {  }
                field(CntOff; Rec.Cnt) { DrillDown = false; }
                field(RelL; Rec.RV) { LookupPageId = "DQ View List"; }
                field(RelLP; Rec.RV) { LookupPageId = "DQ LPlus"; }
                field(RelWS; Rec.RV) { LookupPageId = "DQ Wsheet"; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('hget');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('hcur');
    end;
}

page 97149 "DQ Host List"
{
    PageType = List;
    SourceTable = "DQ Hdr";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(Code; Rec.Code) { }
                field(PCod; Rec.CV) { DrillDownPageId = "DQ View List"; }
                field(PInt; Rec.IV) { DrillDownPageId = "DQ View List"; }
                field(CntLkNo; Rec.CntLk) {  }
                field(CntOnFFNo; Rec.CntOnFF) {  }
                field(NegNo; Rec.NegSum) {  }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('hget');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "DP Log";
    begin
        Log.Add('hcur');
    end;
}
