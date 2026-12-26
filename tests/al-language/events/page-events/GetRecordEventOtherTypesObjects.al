// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: tables 78031 and 78032 (GetRecordEventTables.al)
// Fixture: Document, ListPlus, Worksheet, NavigatePage and StandardDialog pages, their log and their subscribers.
//   _None_ = the page does not declare the trigger the subscriber listens to, _Empty_ = it declares it without code, _Log_ = its trigger logs.
// local object: the trigger declarations of the pages are what the tests check.
// Used by: GetRecordEventOtherTypesTests.al

page 78059 "PGE Document G None"
{
    PageType = Document;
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

page 78060 "PGE Document G Empty"
{
    PageType = Document;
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

page 78061 "PGE Document C None"
{
    PageType = Document;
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

page 78062 "PGE Document C Empty"
{
    PageType = Document;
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

page 78063 "PGE ListPlus G None"
{
    PageType = ListPlus;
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

page 78064 "PGE ListPlus G Empty"
{
    PageType = ListPlus;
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

page 78065 "PGE ListPlus C None"
{
    PageType = ListPlus;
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

page 78066 "PGE ListPlus C Empty"
{
    PageType = ListPlus;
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

page 78067 "PGE Worksheet G None"
{
    PageType = Worksheet;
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

page 78068 "PGE Worksheet G Empty"
{
    PageType = Worksheet;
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

page 78069 "PGE Worksheet C None"
{
    PageType = Worksheet;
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

page 78070 "PGE Worksheet C Empty"
{
    PageType = Worksheet;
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

page 78071 "PGE Navigate G None"
{
    PageType = NavigatePage;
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

page 78072 "PGE Navigate G Empty"
{
    PageType = NavigatePage;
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

page 78073 "PGE Dialog G None"
{
    PageType = StandardDialog;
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

page 78074 "PGE Dialog G Empty"
{
    PageType = StandardDialog;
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

codeunit 78039 "PGE Other Log"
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

codeunit 78040 "PGE Other Subscribers"
{
    var
        Log: Codeunit "PGE Other Log";

    [EventSubscriber(ObjectType::Page, Page::"PGE Document G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub1(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Document G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub2(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Document C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub3(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Document C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub4(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPlus G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub5(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPlus G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub6(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPlus C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub7(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE ListPlus C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub8(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Worksheet G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub9(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Worksheet G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub10(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Worksheet C None", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub11(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Worksheet C Empty", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure Sub12(var Rec: Record "PGE Row")
    begin
        Log.Handle('C', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Navigate G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub13(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Navigate G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub14(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Dialog G None", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub15(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGE Dialog G Empty", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Sub16(var Rec: Record "PGE Row")
    begin
        Log.Handle('G', Rec);
    end;
}
