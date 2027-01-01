table 91276 "LT CON Doc"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; "Ship Code"; Code[10]) { }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

table 91277 "LT CON Line"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "Doc No."; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(4; Txt; Text[30]) { }
        field(5; "Ship Code"; Code[10]) { }
    }
    keys { key(PK; "Doc Type", "Doc No.", "Line No.") { Clustered = true; } }
}

codeunit 91276 "LT CON Log"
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

    procedure Doc(Step: Text; var Rec: Record "LT CON Doc")
    var
        Ref: RecordRef;
    begin
        Ref.GetTable(Rec);
        Add(StrSubstNo('%1 [%2,%3,%4,%5]%6', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", Rec."Ship Code", Filters(Ref)));
    end;

    procedure Line(Step: Text; var Rec: Record "LT CON Line")
    var
        Ref: RecordRef;
    begin
        Ref.GetTable(Rec);
        Add(StrSubstNo('%1 [%2,%3,%4,%5,%6]%7', Step, Rec."Doc Type", Rec."Doc No.", Rec."Line No.", Rec.Txt, Rec."Ship Code", Filters(Ref)));
    end;

    local procedure Filters(var Ref: RecordRef) Result: Text
    var
        G: Integer;
    begin
        for G := 0 to 4 do begin
            Ref.FilterGroup(G);
            if Ref.GetFilters() <> '' then
                Result += StrSubstNo(' g%1{%2}', G, Ref.GetFilters());
        end;
    end;
}

page 91276 "LT CON Lines Part"
{
    PageType = ListPart;
    SourceTable = "LT CON Line";
    AutoSplitKey = true;

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnOpenPage() begin Log.Line('lines:OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Line('lines:OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Line('lines:OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Line('lines:OnAfterGetRecord', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Line('lines:OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CON Log";
}

// D1: SourceTableView on a key field, lines linked by the key.
page 91277 "LT CON D1"
{
    PageType = Document;
    SourceTable = "LT CON Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            part(Lines; "LT CON Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."); }
        }
    }

    trigger OnOpenPage() begin Log.Doc('OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CON Log";
}

// D2: SourceTableView on a field outside the key, lines linked by it too; OnNewRecord sets a linked field that no view names.
page 91278 "LT CON D2"
{
    PageType = Document;
    SourceTable = "LT CON Doc";
    SourceTableView = where("Ship Code" = const('VIEW'));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            part(Lines; "LT CON Lines Part") { ApplicationArea = All; SubPageLink = "Doc Type" = field("Doc Type"), "Doc No." = field("No."), "Ship Code" = field("Ship Code"); }
        }
    }

    trigger OnOpenPage() begin Log.Doc('OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Doc Type" := Rec."Doc Type"::Order; Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;

    var
        Log: Codeunit "LT CON Log";
}

page 91279 "LT CON Host"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            action(New) { ApplicationArea = All; RunObject = page "LT CON D1"; RunPageMode = Create; }
        }
    }
}
