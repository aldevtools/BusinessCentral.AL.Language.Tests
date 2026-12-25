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
}
