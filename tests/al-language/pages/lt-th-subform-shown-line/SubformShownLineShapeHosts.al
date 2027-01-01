// Host pages for SubformShownLineShapeTests.al. H1 both row triggers on the part, H2 OnAfterGetRecord only, H3 H2 + FactBox,
// H4 H1 + FactBox, H5/H6 two/three OnAfterGetRecord-only parts, H7 two parts with both triggers.

page 80866 "LT SL Shp H1"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
            action(ActUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); CurrPage.Update(); Log.Add('E'); end; }
            action(ActUpdT) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); CurrPage.Update(true); Log.Add('E'); end; }
            action(ActUpdF) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); CurrPage.Update(false); Log.Add('E'); end; }
            action(NoCode) { ApplicationArea = All; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('M' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

pageextension 80850 "LT SL Shp H1 Ext" extends "LT SL Shp H1"
{
    actions
    {
        modify(NoCode)
        {
            trigger OnAfterAction()
            var
                Log: Codeunit "LT SL Shp Log";
            begin
                Log.Add('A');
                Log.Apply();
                CurrPage.Update();
                Log.Add('E');
            end;
        }
    }
}

page 80867 "LT SL Shp H2"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL Shp AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
            action(ActUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); CurrPage.Update(); Log.Add('E'); end; }
            action(ActUpdT) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); CurrPage.Update(true); Log.Add('E'); end; }
            action(ActUpdF) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); CurrPage.Update(false); Log.Add('E'); end; }
            action(NoCode) { ApplicationArea = All; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('M' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

pageextension 80851 "LT SL Shp H2 Ext" extends "LT SL Shp H2"
{
    actions
    {
        modify(NoCode)
        {
            trigger OnAfterAction()
            var
                Log: Codeunit "LT SL Shp Log";
            begin
                Log.Add('A');
                Log.Apply();
                CurrPage.Update();
                Log.Add('E');
            end;
        }
    }
}

page 80868 "LT SL Shp H3"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Fact; "LT SL Shp Fact") { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80869 "LT SL Shp H4"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Fact; "LT SL Shp Fact") { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80870 "LT SL Shp H5"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Lines2; "LT SL Shp AGR B") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80871 "LT SL Shp H6"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp AGR") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Lines2; "LT SL Shp AGR B") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Lines3; "LT SL Shp AGR C") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80872 "LT SL Shp H7"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
            part(Lines2; "LT SL Shp Lines B") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80873 "LT SL Shp HView"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); SubPageView = sorting(Qty); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80874 "LT SL Shp HVis"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); Visible = Shw; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
            action(Hide) { ApplicationArea = All; trigger OnAction() begin Shw := false; end; }
            action(Show) { ApplicationArea = All; trigger OnAction() begin Shw := true; end; }
        }
    }
    trigger OnOpenPage() begin Shw := Log.GetShow(); end;
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
        Shw: Boolean;
}

page 80875 "LT SL Shp HNoAGR"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80876 "LT SL Shp HTemp"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnOpenPage()
    var
        Doc: Record "LT SL Shp Doc";
    begin
        if Doc.FindSet() then
            repeat
                Rec := Doc;
                Rec.Insert();
            until Doc.Next() = 0;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80877 "LT SL Shp HFind"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('F' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}

page 80878 "LT SL Shp HConst"
{
    PageType = Document;
    SourceTable = "LT SL Shp Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Shp Lines") { ApplicationArea = All; SubPageLink = "Doc No." = const('D1'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Log.Apply(); Log.Add('E'); end; }
        }
    }
    trigger OnAfterGetRecord() begin Log.Add('R' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Rec."No."); end;

    var
        Log: Codeunit "LT SL Shp Log";
}
