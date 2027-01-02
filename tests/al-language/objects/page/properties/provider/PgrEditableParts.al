// The parts, subscribers and hosts of codeunit "PGR Provider Part Tests".
// The linked part is editable.
page 94091 "PGR Det Edit"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Info; Rec.Info) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Trig('act', Rec);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Trig('find', Rec);
        exit(Rec.Find(Which));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";
}

// The linked part is read-only and has OnNewRecord, subscribers and an action.
page 94092 "PGR Det New"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Info; Rec.Info) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Trig('act', Rec);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";
}

codeunit 94052 "PGR Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"PGR Det New", OnNewRecordEvent, '', false, false)]
    local procedure DetNewOnNewRecord(var Rec: Record "PGR Detail"; BelowxRec: Boolean; var xRec: Record "PGR Detail")
    var
        Log: Codeunit "PGR Log";
    begin
        Log.Trig('new-event', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGR Det New", OnAfterGetCurrRecordEvent, '', false, false)]
    local procedure DetNewOnAfterGetCurrRecord(var Rec: Record "PGR Detail")
    var
        Log: Codeunit "PGR Log";
    begin
        Log.Trig('curr-event', Rec);
    end;
}

page 94093 "PGR Card New"
{
    PageType = CardPart;
    SourceTable = "PGR Detail";
    Editable = false;
    layout
    {
        area(Content)
        {
            field(Info; Rec.Info) { ApplicationArea = All; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Trig('find', Rec);
        exit(Rec.Find(Which));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";
}

page 94094 "PGR Card Edit"
{
    PageType = CardPart;
    SourceTable = "PGR Detail";
    layout
    {
        area(Content)
        {
            field(Info; Rec.Info) { ApplicationArea = All; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Trig('find', Rec);
        exit(Rec.Find(Which));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";
}

// A CardPart as the Provider.
page 94095 "PGR Line Card"
{
    PageType = CardPart;
    SourceTable = "PGR Line";
    layout
    {
        area(Content)
        {
            field(LineNo; Rec."Line No.") { ApplicationArea = All; }
        }
    }
}

page 94096 "PGR Host Det Edit"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Edit")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94097 "PGR Host Det Edit Content"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
            part(Det; "PGR Det Edit")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94098 "PGR Host Det New"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det New")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94099 "PGR Host Card New"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Card New")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94100 "PGR Host Card Edit"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Card Edit")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94101 "PGR Host Card Provider"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Line Card") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94102 "PGR Host Edit Provider FB"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGR Lines Edit") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}
