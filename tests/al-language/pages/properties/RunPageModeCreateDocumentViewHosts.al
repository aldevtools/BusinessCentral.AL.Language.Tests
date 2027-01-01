page 86730 "LT CDD HBase"
{
    PageType = Card;
    SourceTable = "LT CDD Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(N0) { ApplicationArea = All; RunObject = page "LT CDD T0"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N1) { ApplicationArea = All; RunObject = page "LT CDD T1"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N2) { ApplicationArea = All; RunObject = page "LT CDD T2"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N3) { ApplicationArea = All; RunObject = page "LT CDD T3"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N4) { ApplicationArea = All; RunObject = page "LT CDD T4"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N5) { ApplicationArea = All; RunObject = page "LT CDD T5"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N6) { ApplicationArea = All; RunObject = page "LT CDD T6"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N7) { ApplicationArea = All; RunObject = page "LT CDD T7"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N8) { ApplicationArea = All; RunObject = page "LT CDD T8"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N9) { ApplicationArea = All; RunObject = page "LT CDD T9"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 86731 "LT CDD HParts"
{
    PageType = Card;
    SourceTable = "LT CDD Host";

    layout
    {
        area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } }
        area(FactBoxes) { part(Info; "LT CDD Info Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); } }
    }

    actions
    {
        area(Processing)
        {
            action(N0) { ApplicationArea = All; RunObject = page "LT CDD T0"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 86732 "LT CDD HRefresh"
{
    PageType = Card;
    SourceTable = "LT CDD Host";
    RefreshOnActivate = true;

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(N0) { ApplicationArea = All; RunObject = page "LT CDD T0"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 86733 "LT CDD HFlow"
{
    PageType = Card;
    SourceTable = "LT CDD Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(N0) { ApplicationArea = All; RunObject = page "LT CDD T0"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}

page 86734 "LT CDD HFull"
{
    PageType = Card;
    SourceTable = "LT CDD Host";
    RefreshOnActivate = true;

    layout
    {
        area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } }
        area(FactBoxes) { part(Info; "LT CDD Info Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); } }
    }

    actions
    {
        area(Processing)
        {
            action(N0) { ApplicationArea = All; RunObject = page "LT CDD T0"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(N9) { ApplicationArea = All; RunObject = page "LT CDD T9"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}
