// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of codeunit "LT XSM Tests" (XRecMsTablesTests.al, section "A list part as the caller"): list parts on Location, the table that the Location extensions of XApp B, XApp C, XApp D and
// the main app ("LT XSM Location Ext", XRecMsTablesObjects.al) extend, and their host pages on Country/Region. The insert triggers of those extensions
// log Rec and xRec into "XA XSM Log" of XApp A (line format: XRecMsTablesTests.al). The parts log PAGE.NR (OnNewRecord) and PAGE.IR (OnInsertRecord).
// local object: the page type of the host, DelayedInsert and the triggers of the part are the thing under test.
// - "LT XPT Lines Plain" (51636): a part without triggers (no DelayedInsert).
// - "LT XPT Lines Delayed" (51637): a part with DelayedInsert = true.
// - "LT XPT Lines New" (51638): a part whose OnNewRecord sets Name to DEF (no DelayedInsert).
// - "LT XPT Lines Trig" (51639): a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert).
// - "LT XPT Lines Update" (51640): a part with DelayedInsert = true whose Name control calls CurrPage.Update(true) in OnValidate.
// - "LT XPT Lines Save" (51641): a part with DelayedInsert = true whose Name control calls CurrPage.SaveRecord() in OnValidate.
// - "LT XPT Lines Var" (51642): a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false).

page 51636 "LT XPT Lines Plain"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 51637 "LT XPT Lines Delayed"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 51638 "LT XPT Lines New"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.NR r=' + Rec.Code + '|' + Rec.Name + '|' + Rec."Country/Region Code" + ' x=' + xRec.Code + '|' + xRec.Name + '|' + xRec."Country/Region Code");
        Rec.Name := 'DEF';
    end;
}

page 51639 "LT XPT Lines Trig"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.IR r=' + Rec.Code + '|' + Rec.Name + '|' + Rec."Country/Region Code" + ' x=' + xRec.Code + '|' + xRec.Name + '|' + xRec."Country/Region Code");
        Rec.Name := 'TRIG';
        exit(true);
    end;
}

page 51640 "LT XPT Lines Update"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
                field(NameF; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Update(true);
                    end;
                }
            }
        }
    }
}

page 51641 "LT XPT Lines Save"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
                field(NameF; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                    end;
                }
            }
        }
    }
}

page 51642 "LT XPT Lines Var"
{
    PageType = ListPart;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NameF; NameFValue)
                {
                    ApplicationArea = All;
                    Caption = 'NameF';

                    trigger OnValidate()
                    begin
                        Rec.Validate(Name, NameFValue);
                        CurrPage.Update(true);
                    end;
                }
                field(Name2F; Name2FValue)
                {
                    ApplicationArea = All;
                    Caption = 'Name2F';

                    trigger OnValidate()
                    begin
                        Rec.Validate("Name 2", Name2FValue);
                        CurrPage.Update(true);
                    end;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        NameFValue := Rec.Name;
        Name2FValue := Rec."Name 2";
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.NR r=' + Rec.Code + '|' + Rec.Name + '|' + Rec."Country/Region Code" + ' x=' + xRec.Code + '|' + xRec.Name + '|' + xRec."Country/Region Code");
        NameFValue := '';
        Name2FValue := '';
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.IR r=' + Rec.Code + '|' + Rec.Name + '|' + Rec."Country/Region Code" + ' x=' + xRec.Code + '|' + xRec.Name + '|' + xRec."Country/Region Code");
        Rec.Code := NextCode();
        CurrPage.Update(false);
        exit(true);
    end;

    var
        NameFValue: Text[100];
        Name2FValue: Text[50];

    local procedure NextCode(): Code[10]
    var
        Loc: Record Location;
    begin
        Loc.SetFilter(Code, 'XPT*');
        if Loc.FindLast() then
            exit(IncStr(Loc.Code));
        exit('XPT1');
    end;
}

page 51643 "LT XPT Card Plain"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Plain")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51644 "LT XPT Card Delayed"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Delayed")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51645 "LT XPT Card New"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines New")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51646 "LT XPT Card Trig"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Trig")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51647 "LT XPT Card Update"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Update")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51648 "LT XPT Card Save"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Save")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51649 "LT XPT Card Var"
{
    PageType = Card;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Var")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51650 "LT XPT Document Plain"
{
    PageType = Document;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Plain")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}

page 51651 "LT XPT Document Var"
{
    PageType = Document;
    SourceTable = "Country/Region";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "LT XPT Lines Var")
            {
                ApplicationArea = All;
                SubPageLink = "Country/Region Code" = field(Code);
            }
        }
    }
}
