// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: table "LT MC Close Row" (ModalCloseRow.al), codeunit "LT MCW Log" (ModalCloseWalkLog.al)
// local object: the close walk needs host pages of every kind with 0 to 3 parts where every page has its own OnQueryClosePage and
//   OnClosePage, one page extension with both triggers and two subscribers per close event. No shared fixture has them.
// Pages of ModalCloseWalkTests.al. Name "LT MCW <host><part count>": C Card, L List (parts in FactBoxes), Q ListPlus, N Card without a
//   source table, D Document, W Worksheet (parts in FactBoxes), F Card with parts in FactBoxes. Parts: "LT MCW PA" ListPart,
//   "LT MCW PB" CardPart without a source table, "LT MCW PC" ListPart.

page 70020 "LT MCW PA"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('A.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('A.c', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
}

pageextension 70000 "LT MCW PA X" extends "LT MCW PA"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('A.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('A.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70021 "LT MCW PB"
{
    PageType = CardPart;

    layout
    {
        area(Content) { field(F; Txt) { ApplicationArea = All; } }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('B.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('B.c', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
}

pageextension 70001 "LT MCW PB X" extends "LT MCW PB"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('B.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('B.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70022 "LT MCW PC"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('C.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('C.c', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
}

pageextension 70002 "LT MCW PC X" extends "LT MCW PC"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('C.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('C.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70023 "LT MCW C0"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70003 "LT MCW C0 X" extends "LT MCW C0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70024 "LT MCW C1"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70004 "LT MCW C1 X" extends "LT MCW C1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70025 "LT MCW C2"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70005 "LT MCW C2 X" extends "LT MCW C2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70026 "LT MCW C3"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70006 "LT MCW C3 X" extends "LT MCW C3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70027 "LT MCW L0"
{
    PageType = List;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70007 "LT MCW L0 X" extends "LT MCW L0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70028 "LT MCW L1"
{
    PageType = List;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70008 "LT MCW L1 X" extends "LT MCW L1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70029 "LT MCW L2"
{
    PageType = List;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70009 "LT MCW L2 X" extends "LT MCW L2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70030 "LT MCW L3"
{
    PageType = List;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70010 "LT MCW L3 X" extends "LT MCW L3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70031 "LT MCW Q0"
{
    PageType = ListPlus;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70011 "LT MCW Q0 X" extends "LT MCW Q0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70032 "LT MCW Q1"
{
    PageType = ListPlus;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70012 "LT MCW Q1 X" extends "LT MCW Q1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70033 "LT MCW Q2"
{
    PageType = ListPlus;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70013 "LT MCW Q2 X" extends "LT MCW Q2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70034 "LT MCW Q3"
{
    PageType = ListPlus;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70014 "LT MCW Q3 X" extends "LT MCW Q3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70035 "LT MCW N0"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Gr) { field(F; Txt) { ApplicationArea = All; } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70015 "LT MCW N0 X" extends "LT MCW N0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70036 "LT MCW N1"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Gr) { field(F; Txt) { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70016 "LT MCW N1 X" extends "LT MCW N1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70037 "LT MCW N2"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Gr) { field(F; Txt) { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70017 "LT MCW N2 X" extends "LT MCW N2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70038 "LT MCW N3"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Gr) { field(F; Txt) { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70018 "LT MCW N3 X" extends "LT MCW N3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70039 "LT MCW D0"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70019 "LT MCW D0 X" extends "LT MCW D0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70040 "LT MCW D1"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70020 "LT MCW D1 X" extends "LT MCW D1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70041 "LT MCW D2"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70021 "LT MCW D2 X" extends "LT MCW D2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70042 "LT MCW D3"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content)
        {
            group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70022 "LT MCW D3 X" extends "LT MCW D3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70043 "LT MCW W0"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70023 "LT MCW W0 X" extends "LT MCW W0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70044 "LT MCW W1"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70024 "LT MCW W1 X" extends "LT MCW W1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70045 "LT MCW W2"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70025 "LT MCW W2 X" extends "LT MCW W2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70046 "LT MCW W3"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70026 "LT MCW W3 X" extends "LT MCW W3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70047 "LT MCW F1"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70027 "LT MCW F1 X" extends "LT MCW F1"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70048 "LT MCW F2"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70028 "LT MCW F2 X" extends "LT MCW F2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

page 70049 "LT MCW F3"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";

    layout
    {
        area(Content) { group(Gr) { field("No."; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes)
        {
            part(A; "LT MCW PA") { ApplicationArea = All; }
            part(B; "LT MCW PB") { ApplicationArea = All; }
            part(C; "LT MCW PC") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Error('AERR');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1;
        exit(Log.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1;
        Log.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Log: Codeunit "LT MCW Log";
        Txt: Text;
        G: Integer;
}

pageextension 70029 "LT MCW F3 X" extends "LT MCW F3"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.cx', '');
    end;

    var
        Log: Codeunit "LT MCW Log";
}

codeunit 70013 "LT MCW Subs 1"
{
    var
        Log: Codeunit "LT MCW Log";

    local procedure Fmt(B: Boolean): Text
    begin
        if B then
            exit('(1)');
        exit('(0)');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PA", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWPAQ(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('A.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PA", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWPAC(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('A.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PB", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWPBQ(var AllowClose: Boolean)
    begin
        if not Log.Hit('B.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PB", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWPBC()
    begin
        Log.Hit('B.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWPCQ(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('C.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PC", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWPCC(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('C.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN0Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN0C()
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN1Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN1C()
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN2Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN2C()
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN3Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN3C()
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWF1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWF1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWF2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWF2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWF3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWF3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.ce', '');
    end;
}

codeunit 70014 "LT MCW Subs 2"
{
    var
        Log: Codeunit "LT MCW Log";

    local procedure Fmt(B: Boolean): Text
    begin
        if B then
            exit('(1)');
        exit('(0)');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PA", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWPAQ(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('A.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PA", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWPAC(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('A.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PB", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWPBQ(var AllowClose: Boolean)
    begin
        if not Log.Hit('B.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PB", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWPBC()
    begin
        Log.Hit('B.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWPCQ(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('C.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW PC", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWPCC(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('C.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWC3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW C3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWC3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWL3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW L3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWL3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWQ3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW Q3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWQ3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN0Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN0C()
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN1Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN1C()
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN2Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN2C()
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWN3Q(var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW N3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWN3C()
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWD3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW D3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWD3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW0Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW0C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWW3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW W3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWW3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWF1Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F1", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWF1C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWF2Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWF2C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F3", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCWF3Q(var Rec: Record "LT MC Close Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCW F3", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCWF3C(var Rec: Record "LT MC Close Row")
    begin
        Log.Hit('H.cf', '');
    end;
}
