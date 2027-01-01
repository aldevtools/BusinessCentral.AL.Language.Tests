// Fixtures of "ASN Numbering Key Types": pages with AutoSplitKey over a BigInteger and a Decimal line number.

table 94405 "ASN Big Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(2; "Line No."; BigInteger) { }
        field(3; Name; Text[30]) { }
        field(4; Tag; Code[10]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 94406 "ASN Big Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; BigInteger) { }
        field(3; Name; Text[30]) { }
        field(4; Tag; Code[10]) { }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

table 94407 "ASN Decimal Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(2; "Line No."; Decimal) { }
        field(3; Name; Text[30]) { }
        field(4; Tag; Code[10]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 94408 "ASN Decimal Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; Decimal) { }
        field(3; Name; Text[30]) { }
        field(4; Tag; Code[10]) { }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

page 94408 "ASN Big List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Big Row";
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
}

page 94409 "ASN Decimal List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Decimal Row";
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
}

page 94424 "ASN Big Two Key List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Big Line";
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Head; Rec."Head Code") { }
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Tag; Rec.Tag) { }
            }
        }
    }
}

page 94425 "ASN Decimal Two Key List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ASN Decimal Line";
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Head; Rec."Head Code") { }
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Tag; Rec.Tag) { }
            }
        }
    }
}

page 94426 "ASN Big Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "ASN Big Line";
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
}

page 94427 "ASN Decimal Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "ASN Decimal Line";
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
}

page 94428 "ASN Big Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "ASN Head";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(Lines; "ASN Big Part") { SubPageLink = "Head Code" = field(Code); }
        }
    }
}

page 94429 "ASN Decimal Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "ASN Head";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(Lines; "ASN Decimal Part") { SubPageLink = "Head Code" = field(Code); }
        }
    }
}
