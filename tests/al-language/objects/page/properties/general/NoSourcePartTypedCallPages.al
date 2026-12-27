// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: ALT Universal (60000), SH Trace (53001)
//
// The pages of NoSourcePartTypedCall.al (codeunit 62580): a sourceless CardPart, in the content or in the FactBoxes of a
// Card, a ListPlus and a Document host whose OnModifyRecord logs.

// local object: the part without a source table is the shape under test.
page 62582 "LT NSC Part"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(PartNote; PartNote) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        PartNote := 'note';
    end;

    var
        PartNote: Text;
}

// local object: the host type, the area of its part and its OnModifyRecord are under test.
page 62583 "LT NSC Card Content"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the host type, the area of its part and its OnModifyRecord are under test.
page 62584 "LT NSC Card FactBox"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the host type, the area of its part and its OnModifyRecord are under test.
page 62585 "LT NSC ListPlus Content"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the host type, the area of its part and its OnModifyRecord are under test.
page 62586 "LT NSC ListPlus FactBox"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the host type, the area of its part and its OnModifyRecord are under test.
page 62587 "LT NSC Document Content"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the host type, the area of its part and its OnModifyRecord are under test.
page 62588 "LT NSC Document FactBox"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}
