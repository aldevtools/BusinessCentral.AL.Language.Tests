// Fixtures of codeunit 86116 "WOBMore" (WithOnObjectsMoreSubjects.al).
codeunit 86117 "WOBMoreSub"
{
    procedure Who(): Text
    begin
        exit('sub');
    end;
}

codeunit 86118 "WOBMoreRan"
{
    trigger OnRun()
    begin
        Error('cu ran');
    end;
}

table 86116 "WOBMoreRow"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; B; Blob) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

page 86116 "WOBMorePage"
{
    PageType = Card;
    SourceTable = "WOBMoreRow";

    layout
    {
        area(Content)
        {
            field(Fld; V) { ApplicationArea = All; }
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
                    Message('act');
                end;
            }
        }
    }

    var
        V: Text;
}

page 86117 "WOBMoreHost"
{
    PageType = Card;
    SourceTable = "WOBMoreRow";

    layout
    {
        area(Content)
        {
            part(Sub; "WOBMorePart") { ApplicationArea = All; }
        }
    }
}

page 86118 "WOBMorePart"
{
    PageType = ListPart;
    SourceTable = "WOBMoreRow";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

page 86119 "WOBMoreCurrPage"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Out; R) { ApplicationArea = All; }
        }
    }

    protected var
        Sub: Codeunit "WOBMoreSub";

    var
        R: Text;

    trigger OnOpenPage()
    begin
        with CurrPage.Sub do
            R := Who();
    end;
}

page 86120 "WOBMoreRunPage"
{
    PageType = Card;

    trigger OnOpenPage()
    begin
        Error('page ran');
    end;
}

report 86116 "WOBMoreReport"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Error('report ran');
    end;
}

xmlport 86116 "WOBMorePort"
{
    UseRequestPage = false;

    schema
    {
        textelement(root) { }
    }

    trigger OnPreXmlPort()
    begin
        Error('xmlport ran');
    end;
}

query 86116 "WOBMoreQuery"
{
    elements
    {
        dataitem(D; "WOBMoreRow")
        {
            column(No; "No.") { }
        }
    }
}
