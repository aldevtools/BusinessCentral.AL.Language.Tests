// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Pages of the page-caller chain tests in XRecMsTablesTests.al (al-runner issue 11090): pages on Location, the table that the Location
// extensions of XApp B, XApp C, XApp D and the main app ("LT XSM Location Ext", XRecMsTablesObjects.al) extend.
// - "LT XPH Card" (54205): card with Code and Name, the action DeleteTrue (Rec.Delete(true)) and the action InsertWithCode (inits Rec,
//   sets Code to XSMCB and Name to ACT and calls Rec.Insert(true)).
// - "LT XPH Card Def" (54206): card whose OnNewRecord sets Name to DEF.
// - "LT XPH List" (54207): list with Code and Name and the action DeleteTrue (Rec.Delete(true)).
// - "LT XPH Card Self" (54208): card whose OnInsertRecord sets Name to SELF, calls Rec.Insert(true) and exits false.

page 54205 "LT XPH Card"
{
    PageType = Card;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
            action(InsertWithCode)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Init();
                    Rec.Code := 'XSMCB';
                    Rec.Name := 'ACT';
                    Rec.Insert(true);
                end;
            }
        }
    }
}

page 54206 "LT XPH Card Def"
{
    PageType = Card;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'DEF';
    end;
}

page 54207 "LT XPH List"
{
    PageType = List;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }
}

page 54208 "LT XPH Card Self"
{
    PageType = Card;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec.Name := 'SELF';
        Rec.Insert(true);
        exit(false);
    end;
}
