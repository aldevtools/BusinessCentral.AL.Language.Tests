page 99954 "Repro Shade Picker"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(ShadeCode; ShadeCode)
            {
                ApplicationArea = All;
                TableRelation = "Repro Shade"."Code";
            }
        }
    }

    var
        ShadeCode: Code[10];
}
