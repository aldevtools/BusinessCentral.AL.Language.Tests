// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: tables 78031 and 78032 (GetRecordEventTables.al)
// Fixture: List pages, the pages of the temporary, extension and calculated-field cells, their log and their subscribers.
//   _None_ = the page does not declare the trigger the subscriber listens to, _Empty_ = it declares it without code, _Log_ = its trigger logs.
// local object: the trigger declarations of the pages are what the tests check.
// Used by: GetRecordEventListTests.al

page 78030 "PGE List G None"
{
    PageType = List;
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

page 78031 "PGE List G Empty"
{
    PageType = List;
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

page 78032 "PGE List C None"
{
    PageType = List;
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

page 78034 "PGE List C Empty"
{
    PageType = List;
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

page 78037 "PGE List G Log"
{
    PageType = List;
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
        Log: Codeunit "PGE List Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('t' + Rec."No.");
    end;
}

page 78038 "PGE List G Ext"
{
    PageType = List;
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

page 78039 "PGE List Both None"
{
    PageType = List;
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

page 78040 "PGE List Mix None"
{
    PageType = List;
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

page 78041 "PGE List Calc None"
{
    PageType = List;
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
        Log: Codeunit "PGE List Log";

    local procedure ShownText(): Text
    begin
        exit(Log.Last());
    end;
}

page 78042 "PGE List Both Empty"
{
    PageType = List;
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

    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78043 "PGE List Mix Empty"
{
    PageType = List;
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

    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78044 "PGE List Calc Empty"
{
    PageType = List;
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
        Log: Codeunit "PGE List Log";

    trigger OnAfterGetRecord()
    begin
    end;

    local procedure ShownText(): Text
    begin
        exit(Log.Last());
    end;
}

page 78057 "PGE List Temp None"
{
    PageType = List;
    SourceTable = "PGE Row";
    SourceTableTemporary = true;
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

    trigger OnOpenPage()
    var
        Stored: Record "PGE Row";
    begin
        if Stored.FindSet() then
            repeat
                Rec := Stored;
                Rec.Insert();
            until Stored.Next() = 0;
        if Rec.FindFirst() then;
    end;
}

page 78058 "PGE List Temp Empty"
{
    PageType = List;
    SourceTable = "PGE Row";
    SourceTableTemporary = true;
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

    trigger OnOpenPage()
    var
        Stored: Record "PGE Row";
    begin
        if Stored.FindSet() then
            repeat
                Rec := Stored;
                Rec.Insert();
            until Stored.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
    end;
}

pageextension 78030 "PGE List G Ext Trigger" extends "PGE List G Ext"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('x' + Rec."No.");
    end;

    var
        Log: Codeunit "PGE List Log";
}

codeunit 78030 "PGE List Log"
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

codeunit 78033 "PGE List Subscribers"
{
    var
        Log: Codeunit "PGE List Log";

    [EventSubscriber(ObjectType::Page, Page::"PGE List G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub1(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub2(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub3(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub4(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List G Log", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub5(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List G Ext", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub6(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Both None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub7(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Both None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub8(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Mix None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub9(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Calc None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub10(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Both Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub11(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Both Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub12(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Mix Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub13(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Calc Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub14(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Temp None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub15(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE List Temp Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub16(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;
}
