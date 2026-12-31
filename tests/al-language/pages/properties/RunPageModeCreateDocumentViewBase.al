table 93100 "LT CDD Host"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 93101 "LT CDD Doc"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; "Ship Code"; Code[10]) { }
        field(5; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

table 93102 "LT CDD Line"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "Doc No."; Code[10]) { }
        field(3; "Line No."; Integer) { }
    }
    keys { key(PK; "Doc Type", "Doc No.", "Line No.") { Clustered = true; } }
}

table 93103 "LT CDD Info"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Info; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 93100 "LT CDD Log"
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

    procedure Doc(Step: Text; var Rec: Record "LT CDD Doc")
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
        Add(StrSubstNo('%1 [%2,%3,%4,%5] fg=%6%7', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", Rec."Ship Code", Old, Filters));
    end;

    procedure FillFromFilter(var Rec: Record "LT CDD Doc")
    var
        Old: Integer;
        G: Integer;
        Value: Code[10];
        Found: Integer;
    begin
        Old := Rec.FilterGroup();
        Found := -1;
        for G := 0 to 4 do begin
            Rec.FilterGroup(G);
            if (Found < 0) and (Rec.GetFilter("Sell-to No.") <> '') then begin
                Value := Rec.GetRangeMin("Sell-to No.");
                Found := G;
            end;
        end;
        Rec.FilterGroup(Old);
        Add(StrSubstNo('fill group=%1 value=%2', Found, Value));
        if Found >= 0 then
            Rec.Validate("Sell-to No.", Value);
    end;
}

page 93120 "LT CDD Lines Part"
{
    PageType = ListPart;
    SourceTable = "LT CDD Line";

    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    begin
        Log.Add('lines:OnOpenPage');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('lines:OnAfterGetCurrRecord [%1,%2] %3', Rec."Doc Type", Rec."Doc No.", Rec.GetFilters()));
    end;

    var
        Log: Codeunit "LT CDD Log";
}

page 93121 "LT CDD Info Part"
{
    PageType = CardPart;
    SourceTable = "LT CDD Info";

    layout { area(Content) { field(Info; Rec.Info) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    begin
        Log.Add('info:OnOpenPage');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('info:OnAfterGetCurrRecord [%1] %2', Rec."No.", Rec.GetFilters()));
    end;

    var
        Log: Codeunit "LT CDD Log";
}
