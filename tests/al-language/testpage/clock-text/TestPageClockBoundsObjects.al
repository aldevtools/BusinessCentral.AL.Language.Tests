// Further page kinds over table 94271 "CTX Clock Route", used by codeunit 94278 only.

page 94313 "CTX Clock Route Document"
{
    PageType = Document;
    SourceTable = "CTX Clock Route";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(DT; Rec.DT) { ApplicationArea = All; }
        }
    }
}

page 94314 "CTX Clock Route Worksheet"
{
    PageType = Worksheet;
    SourceTable = "CTX Clock Route";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(DT; Rec.DT) { ApplicationArea = All; }
            }
        }
    }
}

page 94315 "CTX Clock Route ListPlus"
{
    PageType = ListPlus;
    SourceTable = "CTX Clock Route";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(DT; Rec.DT) { ApplicationArea = All; }
            }
        }
    }
}

page 94316 "CTX Clock Route Dialog"
{
    PageType = StandardDialog;
    SourceTable = "CTX Clock Route";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(DT; Rec.DT) { ApplicationArea = All; }
        }
    }
}

page 94317 "CTX Clock Route CardPart"
{
    PageType = CardPart;
    SourceTable = "CTX Clock Route";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(DT; Rec.DT) { ApplicationArea = All; }
        }
    }
}

page 94318 "CTX Clock Route CardPart Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Sub; "CTX Clock Route CardPart") { ApplicationArea = All; }
        }
    }
}

report 94319 "CTX Clock Route Rec Request"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "CTX Clock Route";

        layout
        {
            area(Content)
            {
                field(GT; GT)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "CTX Clock Route Log";
                    begin
                        Text := Log.Lookup();
                        exit(true);
                    end;
                }
                field(GDT; GDT)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "CTX Clock Route Log";
                    begin
                        Text := Log.Lookup();
                        exit(true);
                    end;
                }
                field(T; Rec.T)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "CTX Clock Route Log";
                    begin
                        Text := Log.Lookup();
                        exit(true);
                    end;
                }
                field(DT; Rec.DT)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "CTX Clock Route Log";
                    begin
                        Text := Log.Lookup();
                        exit(true);
                    end;
                }
            }
        }
    }

    var
        GT: Time;
        GDT: DateTime;
}

page 94320 "CTX Clock Route Vars List"
{
    PageType = List;
    SourceTable = "CTX Clock Route";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(GT; GT)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "CTX Clock Route Log";
                    begin
                        Text := Log.Lookup();
                        exit(true);
                    end;
                }
                field(GDT; GDT)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "CTX Clock Route Log";
                    begin
                        Text := Log.Lookup();
                        exit(true);
                    end;
                }
            }
        }
    }

    var
        GT: Time;
        GDT: DateTime;
}
