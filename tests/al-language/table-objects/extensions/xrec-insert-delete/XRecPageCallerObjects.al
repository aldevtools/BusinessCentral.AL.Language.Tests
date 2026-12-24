// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the page-caller tests in XRecMsTablesTests.al (al-runner issue 6924, page as caller): pages on Location, the table that the Location extensions of
// XApp B, XApp C, XApp D and the main app ("LT XSM Location Ext", XRecMsTablesObjects.al) extend. Their insert and delete triggers log Rec and
// xRec into "XA XSM Log" of XApp A (see XRecMsTablesTests.al for the line format).
// - "LT XPC Card" (54230): card with the fields Code, Name and the action DeleteTrue (Rec.Delete(true)).
// - "LT XPC Card Def" (54231): card whose OnNewRecord logs Rec and sets Name to DEF.
// - "LT XPC List" (54232): list with the fields Code, Name and the action DeleteTrue (Rec.Delete(true)).
// - "LT XPC Card Trig" (54233): card whose OnInsertRecord logs Rec and xRec, sets Name to TRIG and lets the page insert.
// - "LT XPC Card Self" (54234): card whose OnInsertRecord logs Rec and xRec, sets Name to SELF, calls Rec.Insert(true) and exits false.
// - "LT XPC Card Delayed" (54237): card with DelayedInsert = true and the action Noop (does nothing).
// - "LT XPC Card OnNew Key" (54238): card whose OnNewRecord sets Code to XPC1 (the key is set by the page, not typed), action Noop.
// - "LT XPC Card Del OnNew Key" (54239): as 54238 with DelayedInsert = true.
// - "LT XPC Card Act" (54235): card with the action InsertWithCode (inits Rec, sets Code to XPB and Name to ACT and calls Rec.Insert(true)).

page 54230 "LT XPC Card"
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
        }
    }
}

page 54231 "LT XPC Card Def"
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
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.NR r=' + Rec.Code + '|' + Rec.Name);
        Rec.Name := 'DEF';
    end;
}

page 54232 "LT XPC List"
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

page 54233 "LT XPC Card Trig"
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
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.IR r=' + Rec.Code + '|' + Rec.Name + ' x=' + xRec.Code + '|' + xRec.Name);
        Rec.Name := 'TRIG';
        exit(true);
    end;
}

page 54234 "LT XPC Card Self"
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
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('PAGE.IR r=' + Rec.Code + '|' + Rec.Name + ' x=' + xRec.Code + '|' + xRec.Name);
        Rec.Name := 'SELF';
        Rec.Insert(true);
        exit(false);
    end;
}

page 54235 "LT XPC Card Act"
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
            action(InsertWithCode)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Init();
                    Rec.Code := 'XPB';
                    Rec.Name := 'ACT';
                    Rec.Insert(true);
                end;
            }
        }
    }
}

page 54237 "LT XPC Card Delayed"
{
    PageType = Card;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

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
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 54238 "LT XPC Card OnNew Key"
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
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Code := 'XPC1';
    end;
}

page 54239 "LT XPC Card Del OnNew Key"
{
    PageType = Card;
    SourceTable = Location;
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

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
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Code := 'XPC1';
    end;
}
