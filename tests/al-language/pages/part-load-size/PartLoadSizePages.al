page 60999 "PLS Part RC"
{
    PageType = ListPart;
    SourceTable = "PLS Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Line No.");
    end;

    var
        Log: Codeunit "PLS Log";
}

page 60988 "PLS Part R"
{
    PageType = ListPart;
    SourceTable = "PLS Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r', Rec."Line No.");
    end;

    var
        Log: Codeunit "PLS Log R";
}

page 60982 "PLS Host RC"
{
    PageType = Card;
    SourceTable = "PLS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "PLS Part RC")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("Link Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Ok)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Chg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Link Code" := 'D2';
                    Rec.Modify();
                end;
            }
            action(Back)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Link Code" := 'D1';
                    Rec.Modify();
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('boom');
                end;
            }
            action(ChgFail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Link Code" := 'D2';
                    Rec.Modify();
                    Commit();
                    Error('boom');
                end;
            }
            action(Ins)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "PLS Line";
                    Cfg: Codeunit "PLS Cfg";
                begin
                    Line."Line No." := Cfg.Get();
                    Line."Doc No." := 'D1';
                    Line.Insert();
                end;
            }
        }
    }
}

page 60980 "PLS Host R"
{
    PageType = Card;
    SourceTable = "PLS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "PLS Part R")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("Link Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Ok)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Chg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Link Code" := 'D2';
                    Rec.Modify();
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('boom');
                end;
            }
            action(ChgFail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Link Code" := 'D2';
                    Rec.Modify();
                    Commit();
                    Error('boom');
                end;
            }
        }
    }
}
