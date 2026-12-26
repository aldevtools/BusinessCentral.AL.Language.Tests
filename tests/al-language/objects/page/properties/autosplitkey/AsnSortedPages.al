// Fixtures of "ASN Numbering Sorted": pages with AutoSplitKey that list their rows in another order than the primary key.

table 94403 "ASN Sorted Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(2; "Line No."; Integer) { }
        field(3; Name; Text[30]) { }
        field(5; "Seq No."; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
        key(Seq; "Seq No.") { }
    }
}

table 94404 "ASN Sorted Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Name; Text[30]) { }
        field(5; "Seq No."; Integer) { }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
        key(Seq; "Head Code", "Seq No.") { }
    }
}

page 94401 "ASN List Seq Ascending"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Sorted Row";
    SourceTableView = sorting("Seq No.") order(ascending);
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 94402 "ASN List Seq Descending"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Sorted Row";
    SourceTableView = sorting("Seq No.") order(descending);
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 94403 "ASN List Key Descending"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Sorted Row";
    SourceTableView = sorting("Line No.") order(descending);
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 94404 "ASN Sorted Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "ASN Sorted Line";
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 94405 "ASN Card Seq Ascending"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "ASN Head";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(Lines; "ASN Sorted Part")
            {
                SubPageLink = "Head Code" = field(Code);
                SubPageView = sorting("Head Code", "Seq No.") order(ascending);
            }
        }
    }
}

page 94406 "ASN Card Seq Descending"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "ASN Head";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(Lines; "ASN Sorted Part")
            {
                SubPageLink = "Head Code" = field(Code);
                SubPageView = sorting("Head Code", "Seq No.") order(descending);
            }
        }
    }
}

page 94407 "ASN Card Key Descending"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "ASN Head";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(Lines; "ASN Sorted Part")
            {
                SubPageLink = "Head Code" = field(Code);
                SubPageView = sorting("Head Code", "Line No.") order(descending);
            }
        }
    }
}
