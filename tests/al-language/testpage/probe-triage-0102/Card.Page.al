page 99951 "Repro Explode Card"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Explode; Explode)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.PlanLines.Page.ShowRows(Explode);
                end;
            }
            part(PlanLines; "Repro Explode Subform") { ApplicationArea = All; }
        }
    }

    var
        Explode: Boolean;
}
