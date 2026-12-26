// Fixtures for the GetRecord-after-empty-lookup tests (runner issue 10142): GetRecordPageVarEmpty.al, GetRecordRunModal0Empty.al,
// GetRecordHiddenRows.al and GetRecordGlobalFilter.al. Tables GRL Plain (no trigger), GRL Val (OnValidate of "No." writes
// Descr) and GRL New (its list page's OnNewRecord writes Note), and one List page per table.

table 76590 "GRL Plain"
{
    DataClassification = CustomerContent;
    LookupPageId = "GRL Plain List";

    fields
    {
        field(1; "Doc Type"; Option)
        {
            OptionMembers = Quote,"Order";
        }
        field(3; "No."; Code[20]) { }
        field(4; "Grp Code"; Code[20]) { }
        field(5; Descr; Text[30]) { }
        field(6; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc Type", "No.") { Clustered = true; }
    }
}

table 76591 "GRL Val"
{
    DataClassification = CustomerContent;
    LookupPageId = "GRL Val List";

    fields
    {
        field(1; "Doc Type"; Option)
        {
            OptionMembers = Quote,"Order";
        }
        field(3; "No."; Code[20])
        {
            trigger OnValidate()
            begin
                Descr := 'V-' + "No.";
            end;
        }
        field(4; "Grp Code"; Code[20]) { }
        field(5; Descr; Text[30]) { }
        field(6; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc Type", "No.") { Clustered = true; }
    }
}

table 76592 "GRL New"
{
    DataClassification = CustomerContent;
    LookupPageId = "GRL New List";

    fields
    {
        field(1; "Doc Type"; Option)
        {
            OptionMembers = Quote,"Order";
        }
        field(3; "No."; Code[20]) { }
        field(4; "Grp Code"; Code[20]) { }
        field(5; Descr; Text[30]) { }
        field(6; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc Type", "No.") { Clustered = true; }
    }
}

page 76590 "GRL Plain List"
{
    PageType = List;
    SourceTable = "GRL Plain";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Grp Code"; Rec."Grp Code") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 76591 "GRL Val List"
{
    PageType = List;
    SourceTable = "GRL Val";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Grp Code"; Rec."Grp Code") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 76592 "GRL New List"
{
    PageType = List;
    SourceTable = "GRL New";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Doc Type"; Rec."Doc Type") { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Grp Code"; Rec."Grp Code") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Note := 'N-' + Rec."No.";
    end;
}
