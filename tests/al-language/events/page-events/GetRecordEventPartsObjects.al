// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: tables 78031 and 78032 (GetRecordEventTables.al)
// Fixture: ListPart and CardPart pages and their host pages, their log and their subscribers.
//   _None_ = the page does not declare the trigger the subscriber listens to, _Empty_ = it declares it without code, _Log_ = its trigger logs.
// local object: the trigger declarations of the pages are what the tests check.
// Used by: GetRecordEventPartsTests.al

page 78075 "PGE ListPart Plain"
{
    PageType = ListPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78076 "PGE ListPart G None"
{
    PageType = ListPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78077 "PGE Host LP G None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78078 "PGE Host Document None"
{
    PageType = Document;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78079 "PGE Host ListPlus None"
{
    PageType = ListPlus;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78080 "PGE Host FactList None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGE ListPart G None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78081 "PGE Host Own None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart Plain") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78082 "PGE ListPart G Empty"
{
    PageType = ListPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
    end;
}

page 78083 "PGE Host LP G Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78084 "PGE Host Document Empty"
{
    PageType = Document;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78085 "PGE Host ListPlus Empty"
{
    PageType = ListPlus;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78086 "PGE Host FactList Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGE ListPart G Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78087 "PGE Host Own Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart Plain") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
    end;
}

page 78088 "PGE ListPart G Log"
{
    PageType = ListPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }

    var
        Log: Codeunit "PGE Part Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('t' + Rec."No.");
    end;
}

page 78089 "PGE Host LP G Log"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart G Log") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78090 "PGE CardPart G None"
{
    PageType = CardPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78091 "PGE Host CP G None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE CardPart G None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78092 "PGE Host FactCard None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGE CardPart G None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78093 "PGE CardPart G Empty"
{
    PageType = CardPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
    end;
}

page 78094 "PGE Host CP G Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE CardPart G Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78098 "PGE Host FactCard Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGE CardPart G Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78099 "PGE ListPart C None"
{
    PageType = ListPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78100 "PGE Host LP C None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart C None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78101 "PGE ListPart C Empty"
{
    PageType = ListPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78102 "PGE Host LP C Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE ListPart C Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78103 "PGE CardPart C None"
{
    PageType = CardPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78104 "PGE Host CP C None"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE CardPart C None") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

page 78105 "PGE CardPart C Empty"
{
    PageType = CardPart;
    SourceTable = "PGE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78106 "PGE Host CP C Empty"
{
    PageType = Card;
    SourceTable = "PGE Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PGE CardPart C Empty") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}

codeunit 78092 "PGE Part Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        LastEntry: Text;
        Mode: Text;
        ModeKey: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
        LastEntry := Entry;
    end;

    // What every subscriber on a page over "PGE Row" does: log, then what the test asked for.
    procedure Handle(Tag: Text; var Row: Record "PGE Row")
    begin
        Add(Tag + Row."No.");
        case Mode of
            'set':
                Row.Qty := 99;
            'err':
                if Row."No." = ModeKey then
                    Error('Raised for %1', Row."No.");
        end;
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries.TrimEnd(' ');
        Entries := '';
    end;

    procedure Last(): Text
    begin
        exit(LastEntry);
    end;

    procedure Forget()
    begin
        Entries := '';
    end;

    procedure SetMode(NewMode: Text; NewKey: Text)
    begin
        Mode := NewMode;
        ModeKey := NewKey;
    end;

    procedure Reset()
    begin
        Entries := '';
        LastEntry := '';
        SetMode('', '');
    end;
}

codeunit 78093 "PGE Part Subscribers"
{
    var
        Log: Codeunit "PGE Part Log";

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPart G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub1(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Host Own None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub2(var Rec: Record "PGE Host")
    begin
        Log.Add('HG' + Rec."No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPart G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub3(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Host Own Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub4(var Rec: Record "PGE Host")
    begin
        Log.Add('HG' + Rec."No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPart G Log", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub5(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE CardPart G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub6(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE CardPart G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub7(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPart C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub8(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPart C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub9(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE CardPart C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub10(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE CardPart C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub11(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;
}
