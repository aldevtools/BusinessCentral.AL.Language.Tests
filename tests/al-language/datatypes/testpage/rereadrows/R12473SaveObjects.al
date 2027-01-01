table 87518 "RVQ S Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { } }
}

codeunit 87511 "RVQ S Log"
{
    SingleInstance = true;

    var
        Raising: Integer;
        Subs: Integer;
        Acted: Integer;

    // 1 FieldError, 2 failed Get, 3 Error('boom'), 4 TestField, 5 Error('')
    procedure SetRaise(Kind: Integer)
    begin
        Raising := Kind;
        Subs := 0;
        Acted := 0;
    end;

    procedure Raise()
    var
        Row: Record "RVQ S Row";
    begin
        case Raising of
            1:
                Row.FieldError(Txt);
            2:
                Row.Get('NONE');
            3:
                Error('boom');
            4:
                Row.TestField(Txt);
            5:
                Error('');
        end;
    end;

    procedure Sub()
    begin
        Subs += 1;
        Raise();
    end;

    procedure Act()
    begin
        Acted += 1;
    end;

    procedure Counts(): Text
    begin
        exit(StrSubstNo('subs=%1 acted=%2', Subs, Acted));
    end;
}

codeunit 87512 "RVQ S Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"RVQ S Sub Card", OnModifyRecordEvent, '', false, false)]
    local procedure CardModify(var Rec: Record "RVQ S Row")
    var
        Log: Codeunit "RVQ S Log";
    begin
        Log.Sub();
    end;

    [EventSubscriber(ObjectType::Page, Page::"RVQ S Sub List", OnModifyRecordEvent, '', false, false)]
    local procedure ListModify(var Rec: Record "RVQ S Row")
    var
        Log: Codeunit "RVQ S Log";
    begin
        Log.Sub();
    end;
}

page 87518 "RVQ S Card"
{
    PageType = Card;
    SourceTable = "RVQ S Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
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
                    Log.Act();
                end;
            }
        }
    }

    var
        Log: Codeunit "RVQ S Log";

    trigger OnModifyRecord(): Boolean
    begin
        Log.Raise();
    end;
}

page 87519 "RVQ S List"
{
    PageType = List;
    SourceTable = "RVQ S Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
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
                    Log.Act();
                end;
            }
        }
    }

    var
        Log: Codeunit "RVQ S Log";

    trigger OnModifyRecord(): Boolean
    begin
        Log.Raise();
    end;
}

page 87520 "RVQ S Sub Card"
{
    PageType = Card;
    SourceTable = "RVQ S Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }
}

page 87521 "RVQ S Sub List"
{
    PageType = List;
    SourceTable = "RVQ S Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }
}

page 87522 "RVQ S Other"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RVQ S Log";
                begin
                    Log.Act();
                end;
            }
        }
    }
}
