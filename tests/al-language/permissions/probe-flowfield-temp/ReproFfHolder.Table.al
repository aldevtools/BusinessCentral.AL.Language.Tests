using Microsoft.Purchases.Document;

table 99700 "Repro FF Holder"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Purchase Lines"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Purchase Line" where("Document No." = field("Code")));
        }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}
