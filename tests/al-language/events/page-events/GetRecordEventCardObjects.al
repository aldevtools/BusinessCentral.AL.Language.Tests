// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: tables 78031 and 78032 (GetRecordEventTables.al)
// Fixture: Card pages, the pages of the extension and calculated-field cells, their log and their subscribers.
//   _None_ = the page does not declare the trigger the subscriber listens to, _Empty_ = it declares it without code, _Log_ = its trigger logs.
// local object: the trigger declarations of the pages are what the tests check.
// Used by: GetRecordEventCardTests.al

page 78045 "PGE Card G None"
{
    PageType = Card;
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

page 78046 "PGE Card G Empty"
{
    PageType = Card;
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

page 78047 "PGE Card C None"
{
    PageType = Card;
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

page 78048 "PGE Card C Empty"
{
    PageType = Card;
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

page 78049 "PGE Card G Log"
{
    PageType = Card;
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

    var
        Log: Codeunit "PGE Card Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('t' + Rec."No.");
    end;
}

page 78050 "PGE Card G Ext"
{
    PageType = Card;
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

page 78051 "PGE Card Both None"
{
    PageType = Card;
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

page 78052 "PGE Card Mix None"
{
    PageType = Card;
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

page 78053 "PGE Card Calc None"
{
    PageType = Card;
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
                field(Shown; ShownText()) { ApplicationArea = All; }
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
        Log: Codeunit "PGE Card Log";

    local procedure ShownText(): Text
    begin
        exit(Log.Last());
    end;
}

page 78054 "PGE Card Both Empty"
{
    PageType = Card;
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

    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78055 "PGE Card Mix Empty"
{
    PageType = Card;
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

    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78056 "PGE Card Calc Empty"
{
    PageType = Card;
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
                field(Shown; ShownText()) { ApplicationArea = All; }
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
        Log: Codeunit "PGE Card Log";

    trigger OnAfterGetRecord()
    begin
    end;

    local procedure ShownText(): Text
    begin
        exit(Log.Last());
    end;
}

pageextension 78031 "PGE Card G Ext Trigger" extends "PGE Card G Ext"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('x' + Rec."No.");
    end;

    var
        Log: Codeunit "PGE Card Log";
}

codeunit 78036 "PGE Card Log"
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

codeunit 78037 "PGE Card Subscribers"
{
    var
        Log: Codeunit "PGE Card Log";

    [EventSubscriber(ObjectType::Page, Page::"PGE Card G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub1(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub2(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub3(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub4(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card G Log", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub5(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card G Ext", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub6(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Both None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub7(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Both None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub8(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Mix None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub9(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Calc None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub10(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Both Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub11(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Both Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub12(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Mix Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub13(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Card Calc Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub14(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;
}
