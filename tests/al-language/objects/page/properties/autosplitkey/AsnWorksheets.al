// Fixtures of "ASN Numbering Worksheet": Worksheet pages with AutoSplitKey whose action stores rows into the page's table.

/// <summary>What the page action "LoadRows" does: how many rows it stores, and whether it then moves Rec or updates the page.</summary>
table 94409 "ASN Load Request"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; "Row Count"; Integer) { }
        field(3; "Find Set"; Boolean) { }
        field(4; "Update Page"; Boolean) { }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }

    /// <summary>Stores the rows 10000, 20000, ... through a second record variable, so Rec of the page stays where it is.</summary>
    procedure StoreRows(var Current: Record "ASN Row")
    var
        Stored: Record "ASN Row";
        TempShared: Record "ASN Row" temporary;
        No: Integer;
    begin
        Get();
        if Current.IsTemporary() then
            TempShared.Copy(Current, true);
        for No := 1 to "Row Count" do
            if Current.IsTemporary() then
                StoreRow(TempShared, No * 10000)
            else
                StoreRow(Stored, No * 10000);
        if "Find Set" then
            Current.FindSet();
    end;

    local procedure StoreRow(var Row: Record "ASN Row"; No: Integer)
    begin
        Row.Init();
        Row."Line No." := No;
        Row.Name := 'r';
        Row.Tag := 'X';
        Row.Insert();
    end;
}

page 94430 "ASN Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "ASN Row";
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadRows)
            {
                trigger OnAction()
                var
                    Request: Record "ASN Load Request";
                begin
                    Request.StoreRows(Rec);
                    if Request."Update Page" then
                        CurrPage.Update(false);
                end;
            }
        }
    }
}

page 94431 "ASN Delayed Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "ASN Row";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadRows)
            {
                trigger OnAction()
                var
                    Request: Record "ASN Load Request";
                begin
                    Request.StoreRows(Rec);
                    if Request."Update Page" then
                        CurrPage.Update(false);
                end;
            }
        }
    }
}

page 94432 "ASN Temporary Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "ASN Row";
    SourceTableTemporary = true;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadRows)
            {
                trigger OnAction()
                var
                    Request: Record "ASN Load Request";
                begin
                    Request.StoreRows(Rec);
                    if Request."Update Page" then
                        CurrPage.Update(false);
                end;
            }
        }
    }
}

page 94433 "ASN Filtered Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "ASN Row";
    SourceTableView = where(Tag = const('X'));
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Tag; Rec.Tag) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadRows)
            {
                trigger OnAction()
                var
                    Request: Record "ASN Load Request";
                begin
                    Request.StoreRows(Rec);
                    if Request."Update Page" then
                        CurrPage.Update(false);
                end;
            }
        }
    }
}
