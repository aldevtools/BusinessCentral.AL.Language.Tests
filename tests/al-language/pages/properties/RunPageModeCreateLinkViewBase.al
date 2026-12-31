table 65315 "LT CLV Host"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(4; Kind; Option) { OptionMembers = Quote,Order; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65316 "LT CLV Doc"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; "Ship Code"; Code[10]) { }
        field(5; Name; Text[30]) { }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

codeunit 65315 "LT CLV Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        FlowHost: Boolean;

    procedure Reset(NewFlowHost: Boolean)
    begin
        Entries.Clear();
        FlowHost := NewFlowHost;
    end;

    procedure HostFilter(var Rec: Record "LT CLV Host")
    begin
        if FlowHost then
            Rec.SetRange("Date Filter", 0D, 20250101D);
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

    procedure Doc(Step: Text; var Rec: Record "LT CLV Doc")
    var
        Old: Integer;
        G: Integer;
        Filters: Text;
    begin
        Old := Rec.FilterGroup();
        for G := 0 to 4 do begin
            Rec.FilterGroup(G);
            if Rec.GetFilters() <> '' then
                Filters += StrSubstNo(' g%1{%2}', G, Rec.GetFilters());
        end;
        Rec.FilterGroup(Old);
        Add(StrSubstNo('%1 [%2,%3,%4,%5,%6] fg=%7%8', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", Rec."Ship Code", Rec.Name, Old, Filters));
    end;

    procedure Hst(Step: Text; var Rec: Record "LT CLV Host")
    var
        Old: Integer;
        G: Integer;
        Filters: Text;
    begin
        Old := Rec.FilterGroup();
        for G := 0 to 4 do begin
            Rec.FilterGroup(G);
            if Rec.GetFilters() <> '' then
                Filters += StrSubstNo(' g%1{%2}', G, Rec.GetFilters());
        end;
        Rec.FilterGroup(Old);
        Add(StrSubstNo('%1 [%2,%3,%4] fg=%5%6', Step, Rec.Kind, Rec."No.", Rec.Name, Old, Filters));
    end;
}

page 65315 "LT CLV HBase"
{
    PageType = Card;
    SourceTable = "LT CLV Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(LV) { ApplicationArea = All; RunObject = page "LT CLV T0"; RunPageLink = "Sell-to No." = field("No."); RunPageView = where(Name = const('view')); RunPageMode = Create; }
            action(LVR) { ApplicationArea = All; RunObject = page "LT CLV T0R"; RunPageLink = "Sell-to No." = field("No."); RunPageView = where(Name = const('view')); RunPageMode = Create; }
            action(OnR) { ApplicationArea = All; RunObject = page "LT CLV R0"; RunPageOnRec = true; RunPageMode = Create; }
            action(OnRR) { ApplicationArea = All; RunObject = page "LT CLV R0R"; RunPageOnRec = true; RunPageMode = Create; }
            action(V1) { ApplicationArea = All; RunObject = page "LT CLV V1"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(V2) { ApplicationArea = All; RunObject = page "LT CLV V2"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(V3) { ApplicationArea = All; RunObject = page "LT CLV V3"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(V4) { ApplicationArea = All; RunObject = page "LT CLV V4"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(V5) { ApplicationArea = All; RunObject = page "LT CLV V5"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(V6) { ApplicationArea = All; RunObject = page "LT CLV V6"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(V7) { ApplicationArea = All; RunObject = page "LT CLV V7"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT CLV Log";
    begin
        Log.HostFilter(Rec);
    end;
}

page 65316 "LT CLV HRefresh"
{
    PageType = Card;
    SourceTable = "LT CLV Host";
    RefreshOnActivate = true;

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(LV) { ApplicationArea = All; RunObject = page "LT CLV T0"; RunPageLink = "Sell-to No." = field("No."); RunPageView = where(Name = const('view')); RunPageMode = Create; }
            action(LVR) { ApplicationArea = All; RunObject = page "LT CLV T0R"; RunPageLink = "Sell-to No." = field("No."); RunPageView = where(Name = const('view')); RunPageMode = Create; }
            action(OnR) { ApplicationArea = All; RunObject = page "LT CLV R0"; RunPageOnRec = true; RunPageMode = Create; }
            action(OnRR) { ApplicationArea = All; RunObject = page "LT CLV R0R"; RunPageOnRec = true; RunPageMode = Create; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT CLV Log";
    begin
        Log.HostFilter(Rec);
    end;
}
