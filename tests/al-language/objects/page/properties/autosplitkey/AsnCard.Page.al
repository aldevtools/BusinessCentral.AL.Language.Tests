page 94397 "ASN Card"
{
    PageType = Card;
    SourceTable = "ASN Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "ASN Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Code);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoNothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            action(UpdatePage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(UpdateAndSave)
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
