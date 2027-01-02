// D1: SourceTableView on a key field, only a lines part.
page 91877 "LT CPH D1"
{
    PageType = Document;
    SourceTable = "LT CPH Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(MemoV; Rec.Memo) { ApplicationArea = All; trigger OnValidate() begin Log.Doc('MemoV:OnValidate', Rec); end; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(SellV; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('SellV:OnValidate', Rec); end; }
            part(Lines; "LT CPH Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('OnModifyRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CPH Log";
}

// D4: the same with a FactBox linked to a field outside the key.
page 91878 "LT CPH D4"
{
    PageType = Document;
    SourceTable = "LT CPH Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(MemoV; Rec.Memo) { ApplicationArea = All; trigger OnValidate() begin Log.Doc('MemoV:OnValidate', Rec); end; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(SellV; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('SellV:OnValidate', Rec); end; }
            part(Lines; "LT CPH Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Info; "LT CPH Info Part") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('OnModifyRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CPH Log";
}

// D5: as D4 without a SourceTableView.
page 91879 "LT CPH D5"
{
    PageType = Document;
    SourceTable = "LT CPH Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(MemoV; Rec.Memo) { ApplicationArea = All; trigger OnValidate() begin Log.Doc('MemoV:OnValidate', Rec); end; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(SellV; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('SellV:OnValidate', Rec); end; }
            part(Lines; "LT CPH Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Info; "LT CPH Info Part") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('OnModifyRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CPH Log";
}

// D6: the lines part linked by the view's field alone, the FactBox linked to a field OnNewRecord sets.
page 91880 "LT CPH D6"
{
    PageType = Document;
    SourceTable = "LT CPH Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(MemoV; Rec.Memo) { ApplicationArea = All; trigger OnValidate() begin Log.Doc('MemoV:OnValidate', Rec); end; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(SellV; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('SellV:OnValidate', Rec); end; }
            part(Lines; "LT CPH Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"); }
        }
        area(FactBoxes)
        {
            part(Info; "LT CPH Info Part") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('OnModifyRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CPH Log";
}

page 91881 "LT CPH Host"
{
    PageType = Card;
    SourceTable = "LT CPH Cust";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(C_D1) { ApplicationArea = All; RunObject = page "LT CPH D1"; RunPageMode = Create; }
            action(C_D4) { ApplicationArea = All; RunObject = page "LT CPH D4"; RunPageMode = Create; }
            action(C_D5) { ApplicationArea = All; RunObject = page "LT CPH D5"; RunPageMode = Create; }
            action(C_D6) { ApplicationArea = All; RunObject = page "LT CPH D6"; RunPageMode = Create; }
            action(L_D1) { ApplicationArea = All; RunObject = page "LT CPH D1"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(L_D4) { ApplicationArea = All; RunObject = page "LT CPH D4"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(L_D5) { ApplicationArea = All; RunObject = page "LT CPH D5"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}
