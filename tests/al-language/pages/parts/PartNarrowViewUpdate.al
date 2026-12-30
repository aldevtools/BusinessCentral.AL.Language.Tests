// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// Facts: a ListPart narrows its own Rec with SetRange and calls CurrPage.Update; the host page calls that procedure (aldevtools/BusinessCentral.AL.Runner#8328).
// Rows 10000 (A), 20000 (B), 30000 (B). The part has InsertAllowed = false and DeleteAllowed = false.
// Not measured: Page.Run with Trap, OpenView, sorting other than the key, a current row dropped from the middle, a PageHandler, a part with InsertAllowed.
// BC versions: 27, 28, 29

// local object: the rows the parts list; the narrowed field is Tag.
table 55201 "LT PNVHead"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 55202 "LT PNVLine"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Tag; Code[10]) { }
    }
    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

// local object: the part's own filter and update call are under test.
page 55203 "LT PNVLines"
{
    PageType = ListPart;
    InsertAllowed = false;
    DeleteAllowed = false;
    SourceTable = "LT PNVLine";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    procedure Narrow(NewTag: Code[10]; Save: Boolean)
    begin
        if NewTag = '' then
            Rec.SetRange(Tag)
        else
            Rec.SetRange(Tag, NewTag);
        CurrPage.Update(Save);
    end;
}

// local object: the same part over a temporary source.
page 55204 "LT PNVTemp Lines"
{
    PageType = ListPart;
    InsertAllowed = false;
    DeleteAllowed = false;
    SourceTable = "LT PNVLine";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Line: Record "LT PNVLine";
    begin
        if Line.FindSet() then
            repeat
                Rec := Line;
                Rec.Insert();
            until Line.Next() = 0;
        if Rec.FindFirst() then;
    end;

    procedure Narrow(NewTag: Code[10]; Save: Boolean)
    begin
        if NewTag = '' then
            Rec.SetRange(Tag)
        else
            Rec.SetRange(Tag, NewTag);
        CurrPage.Update(Save);
    end;
}

// local object: host of the linked part; a field validation or an action calls the part.
page 55205 "LT PNVCard"
{
    PageType = Card;
    SourceTable = "LT PNVHead";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Scan; Scan)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.Narrow(Scan, false);
                end;
            }
            field(ScanSave; ScanSave)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.Narrow(ScanSave, true);
                end;
            }
            part(Lines; "LT PNVLines")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NarrowB)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Narrow('B', false);
                end;
            }
        }
    }

    var
        Scan: Code[10];
        ScanSave: Code[10];
}

// local object: host of the part without SubPageLink.
page 55206 "LT PNVCard NoLink"
{
    PageType = Card;
    SourceTable = "LT PNVHead";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Scan; Scan)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.Narrow(Scan, false);
                end;
            }
            part(Lines; "LT PNVLines") { ApplicationArea = All; }
        }
    }

    var
        Scan: Code[10];
}

// local object: host of the temporary part.
page 55207 "LT PNVCard Temp"
{
    PageType = Card;
    SourceTable = "LT PNVHead";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Scan; Scan)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Lines.Page.Narrow(Scan, false);
                end;
            }
            part(Lines; "LT PNVTemp Lines") { ApplicationArea = All; }
        }
    }

    var
        Scan: Code[10];
}
