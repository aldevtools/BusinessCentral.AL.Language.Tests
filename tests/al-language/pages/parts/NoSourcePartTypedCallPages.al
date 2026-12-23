// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// The pages of NoSourcePartTypedCall.al (codeunit 62580): a sourceless CardPart, in the content or in the FactBoxes of a
// Card, a ListPlus and a Document host whose OnModifyRecord logs.

codeunit 62581 "LT NSC Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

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
        Log: Codeunit "LT NSC Log";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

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
        Log: Codeunit "LT NSC Log";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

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
        Log: Codeunit "LT NSC Log";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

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
        Log: Codeunit "LT NSC Log";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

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
        Log: Codeunit "LT NSC Log";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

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
        Log: Codeunit "LT NSC Log";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}
