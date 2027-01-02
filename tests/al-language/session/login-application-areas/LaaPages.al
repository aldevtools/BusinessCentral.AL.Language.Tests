// The pages of "LT LAA Page Tests" (90835). A control, action or part with no ApplicationArea of its own takes its
// page's; on a page without one it has none.
page 90836 "LT LAA Sub"
{
    PageType = CardPart;

    layout
    {
        area(Content)
        {
            field(SubNone; V) { Caption = 'SubNone'; }
            field(SubAll; V) { ApplicationArea = All; Caption = 'SubAll'; }
        }
    }

    var
        V: Text;
}

page 90837 "LT LAA No Area"
{
    PageType = Card;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoneCtl; A) { Caption = 'NoneCtl'; }
            field(AllCtl; B) { ApplicationArea = All; Caption = 'AllCtl'; }
            field(SuiteCtl; C) { ApplicationArea = Suite; Caption = 'SuiteCtl'; }
            field(AdvCtl; D) { ApplicationArea = Advanced; Caption = 'AdvCtl'; }
            group(PlainGroup)
            {
                field(GrpNone; E) { Caption = 'GrpNone'; }
                field(GrpAll; F) { ApplicationArea = All; Caption = 'GrpAll'; }
            }
            part(NonePart; "LT LAA Sub") { }
            part(AllPart; "LT LAA Sub") { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(NoneAct)
            {
                Caption = 'NoneAct';
                trigger OnAction()
                begin
                    A := 'ran';
                end;
            }
            action(AllAct)
            {
                ApplicationArea = All;
                Caption = 'AllAct';
                trigger OnAction()
                begin
                    A := 'ran';
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        A := 'a';
        B := 'b';
        C := 'c';
        D := 'd';
        E := 'e';
        F := 'f';
    end;

    var
        A: Text;
        B: Text;
        C: Text;
        D: Text;
        E: Text;
        F: Text;
}

page 90838 "LT LAA Suite Area"
{
    PageType = Card;
    ApplicationArea = Suite;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoneCtl; A) { Caption = 'NoneCtl'; }
            field(AdvCtl; D) { ApplicationArea = Advanced; Caption = 'AdvCtl'; }
            group(PlainGroup)
            {
                field(GrpNone; E) { Caption = 'GrpNone'; }
                field(GrpAll; F) { ApplicationArea = All; Caption = 'GrpAll'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        A := 'a';
        D := 'd';
        E := 'e';
        F := 'f';
    end;

    var
        A: Text;
        D: Text;
        E: Text;
        F: Text;
}

page 90839 "LT LAA Adv Area"
{
    PageType = Card;
    ApplicationArea = Advanced;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoneCtl; A) { Caption = 'NoneCtl'; }
            field(AllCtl; B) { ApplicationArea = All; Caption = 'AllCtl'; }
        }
    }

    trigger OnOpenPage()
    begin
        A := 'a';
        B := 'b';
    end;

    var
        A: Text;
        B: Text;
}

page 90840 "LT LAA List"
{
    PageType = List;
    SourceTable = "Payment Terms";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoneCtl; Rec.Code) { }
                field(AllCtl; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}

page 90841 "LT LAA All Area"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoneCtl; V) { Caption = 'NoneCtl'; }
            field(AllCtl; V) { ApplicationArea = All; Caption = 'AllCtl'; }
            field(BasicCtl; V) { ApplicationArea = Basic; Caption = 'BasicCtl'; }
            field(SuiteCtl; V) { ApplicationArea = Suite; Caption = 'SuiteCtl'; }
            field(AdvancedCtl; V) { ApplicationArea = Advanced; Caption = 'AdvancedCtl'; }
            field(OwnCtl; V) { ApplicationArea = LTLAAOwn; Caption = 'OwnCtl'; }
        }
    }

    var
        V: Text;
}

pageextension 90830 "LT LAA Terms" extends "Payment Terms"
{
    layout
    {
        addlast(Content)
        {
            field(LTLAANone; 'x') { Caption = 'LTLAANone'; }
            field(LTLAAAll; 'x') { ApplicationArea = All; Caption = 'LTLAAAll'; }
        }
    }
}
