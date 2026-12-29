// Lookup-close-only probe (tests/al-language/pages/lookup-close-only/): a page extension of the page "Customer Lookup" (33) from another app: it adds one field of
// Customer and has no trigger.
pageextension 61362 "XC LCO Cust Lookup Ext" extends "Customer Lookup"
{
    layout
    {
        addlast(Group)
        {
            field("XC LCO E-Mail"; Rec."E-Mail")
            {
                ApplicationArea = All;
            }
        }
    }
}
