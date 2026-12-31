// Fixtures of R12427ListViewTests.al: lists without a card, one per trigger shape.
codeunit 87240 "RV Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() R: Text
    begin
        R := '[' + Entries + ']';
        Entries := '';
    end;
}

table 87243 "RV Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 87244 "RV FLine"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Description; Text[30]) { }
        field(3; Lines; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("RV Line" where("Line No." = field("Line No.")));
        }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

// OnAfterGetRecord on the page.
page 87240 "RV Agr Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }

    var
        Log: Codeunit "RV Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;
}

// The only row trigger is in the page extension.
page 87241 "RV Ext Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }
}

pageextension 87240 "RV Ext Lines Ext" extends "RV Ext Lines"
{
    var
        Log: Codeunit "RV Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('ext agr');
    end;
}

// The only code at the open is a subscriber of the platform event OnOpenPageEvent.
page 87242 "RV Sub Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

codeunit 87241 "RV Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"RV Sub Lines", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpenPage(var Rec: Record "RV Line")
    var
        Log: Codeunit "RV Log";
    begin
        Log.Add('sub open');
    end;
}

// A control with an expression as its source.
page 87245 "RV Expr Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Shown; Format(Rec.Description)) { }
            }
        }
    }
}

page 87257 "RV Plain Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }
}

// A FlowField and no trigger.
page 87258 "RV Plain FLines"
{
    PageType = List;
    SourceTable = "RV FLine";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Lines; Rec.Lines) { }
            }
        }
    }
}

// A FlowField and all row triggers.
page 87259 "RV FLines"
{
    PageType = List;
    SourceTable = "RV FLine";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Lines; Rec.Lines) { }
            }
        }
    }

    var
        Log: Codeunit "RV Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

// All row triggers, and a page variable that counts the opens.
page 87269 "RV Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Opens; OpenCount)
                {
                    ApplicationArea = All;
                    Caption = 'Opens';
                    Editable = false;
                }
            }
        }
    }

    var
        Log: Codeunit "RV Log";
        OpenCount: Integer;

    trigger OnOpenPage()
    begin
        OpenCount += 1;
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

#if BC29PLUS
// As "RV Lines", with the user-name FlowField that exists since BC 29.
page 87270 "RV User Lines"
{
    PageType = List;
    SourceTable = "RV Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Opens; OpenCount)
                {
                    ApplicationArea = All;
                    Caption = 'Opens';
                    Editable = false;
                }
                field(CreatedByName; Rec.SystemCreatedByUserName) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RV Log";
        OpenCount: Integer;

    trigger OnOpenPage()
    begin
        OpenCount += 1;
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}
#endif
