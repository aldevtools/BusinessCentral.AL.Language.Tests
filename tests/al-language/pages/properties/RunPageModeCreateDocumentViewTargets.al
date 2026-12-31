page 86710 "LT CDD T0"
{
    PageType = Card;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.")
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Doc('page:OnValidate', Rec);
                end;
            }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86711 "LT CDD T1"
{
    PageType = Document;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86712 "LT CDD T2"
{
    PageType = Document;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
            part(Lines; "LT CDD Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."); }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86713 "LT CDD T3"
{
    PageType = Document;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Info; "LT CDD Info Part") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86714 "LT CDD T4"
{
    PageType = Card;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86715 "LT CDD T5"
{
    PageType = Card;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86716 "LT CDD T6"
{
    PageType = Card;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('RecordId=' + Format(Rec.RecordId()));
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86717 "LT CDD T7"
{
    PageType = Card;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.")
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Doc('page:OnValidate', Rec);
                end;
            }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
        Log.FillFromFilter(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 86718 "LT CDD T8"
{
    PageType = Card;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
        }
    }
}

page 86719 "LT CDD T9"
{
    PageType = Document;
    SourceTable = "LT CDD Doc";
    SourceTableView = where("Doc Type" = filter(Order));
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.")
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Doc('page:OnValidate', Rec);
                end;
            }
            field(Ship; Rec."Ship Code") { ApplicationArea = All; }
            part(Lines; "LT CDD Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Info; "LT CDD Info Part") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnInit()
    begin
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
        Log.Add('RecordId=' + Format(Rec.RecordId()));
        Log.Doc('OnOpenPage', Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Doc('OnNewRecord', Rec);
        Log.FillFromFilter(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Doc('OnInsertRecord', Rec);
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Doc('OnAfterGetRecord', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Doc('OnAfterGetCurrRecord', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec);
        exit(true);
    end;

    var
        Log: Codeunit "LT CDD Log";
}
