// Objects of "PLO Tests" (PartLandingOrder.al).
// local object: the page shapes (part area, part and host page types, the triggers a part page declares, a control
// whose source is a function) are what is under test.

table 61802 "PLO Head"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Ref Code"; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 61803 "PLO Line"
{
    fields
    {
        field(1; "Table ID"; Integer) { }
        field(2; "No."; Code[20]) { }
        field(3; "Line No."; Integer) { }
    }
    keys
    {
        key(PK; "Table ID", "No.", "Line No.") { Clustered = true; }
    }
}

codeunit 61800 "PLO Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Reset()
    begin
        Lines := '';
    end;

    procedure Add(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' | ';
        Lines += Line;
    end;

    procedure Get(): Text
    begin
        exit(Lines);
    end;
}

page 61800 "PLO Trace Part"
{
    PageType = ListPart;
    SourceTable = "PLO Line";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field(ExprCtl; GetTid())
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('act=' + Rec."No." + '/' + Format(Rec."Line No."));
                end;
            }
            action(InsLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                end;
            }
            action(InsTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins2');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                    L."Line No." := 2;
                    L.Insert();
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('new=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('agr=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('cur=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    procedure ReadProc()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('host=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    local procedure GetTid(): Text
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('fn=' + Rec."No." + '/' + Format(Rec."Line No."));
        exit('x' + Rec."No." + '/' + Format(Rec."Line No."));
    end;
}

page 61801 "PLO Bare Part"
{
    PageType = ListPart;
    SourceTable = "PLO Line";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field(ExprCtl; GetTid())
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('act=' + Rec."No." + '/' + Format(Rec."Line No."));
                end;
            }
            action(InsLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                end;
            }
            action(InsTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins2');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                    L."Line No." := 2;
                    L.Insert();
                end;
            }
        }
    }

    procedure ReadProc()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('host=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    local procedure GetTid(): Text
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('fn=' + Rec."No." + '/' + Format(Rec."Line No."));
        exit('x' + Rec."No." + '/' + Format(Rec."Line No."));
    end;
}

page 61802 "PLO Tag2 Part"
{
    PageType = ListPart;
    SourceTable = "PLO Line";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('act=' + Rec."No." + '/' + Format(Rec."Line No."));
                end;
            }
            action(InsLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                end;
            }
            action(InsTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins2');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                    L."Line No." := 2;
                    L.Insert();
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('t2new=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('t2agr=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('t2cur=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    procedure ReadProc()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('host=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;
}

page 61803 "PLO Tag1 Part"
{
    PageType = ListPart;
    SourceTable = "PLO Line";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('act=' + Rec."No." + '/' + Format(Rec."Line No."));
                end;
            }
            action(InsLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                end;
            }
            action(InsTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "PLO Line";
                    Log: Codeunit "PLO Log";
                begin
                    Log.Add('ins2');
                    L."Table ID" := Rec."Table ID";
                    L."No." := Rec."No.";
                    L."Line No." := 1;
                    L.Insert();
                    L."Line No." := 2;
                    L.Insert();
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('t1new=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('t1agr=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('t1cur=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    procedure ReadProc()
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('host=' + Rec."No." + '/' + Format(Rec."Line No."));
    end;
}

page 61804 "PLO List Trace"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PLO Trace Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61805 "PLO Card Trace"
{
    PageType = Card;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Box; "PLO Trace Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61806 "PLO List Bare"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PLO Bare Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61807 "PLO Card Bare"
{
    PageType = Card;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Box; "PLO Bare Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61808 "PLO List Content"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Box; "PLO Tag1 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61809 "PLO List Both"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Inl; "PLO Tag1 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "PLO Tag2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61810 "PLO List Two FactBox"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(One; "PLO Tag1 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
            part(Box; "PLO Tag2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61811 "PLO List Two Content"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(One; "PLO Tag1 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
            part(Box; "PLO Tag2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61812 "PLO List Host Expr"
{
    PageType = List;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(ExprH; HostExpr())
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PLO Tag1 Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }

    local procedure HostExpr(): Text
    var
        Log: Codeunit "PLO Log";
    begin
        Log.Add('hx=' + Rec."No.");
        CurrPage.Box.Page.ReadProc();
        exit('x' + Rec."No.");
    end;
}

page 61815 "PLO Card FactBox Trace"
{
    PageType = Card;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PLO Trace Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}

page 61816 "PLO Card FactBox Bare"
{
    PageType = Card;
    SourceTable = "PLO Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(NoCtl; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PLO Bare Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(61802), "No." = field("No.");
            }
        }
    }
}
