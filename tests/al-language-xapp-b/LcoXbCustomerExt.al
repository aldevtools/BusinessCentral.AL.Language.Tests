// Lookup-close-only probe (tests/al-language/pages/lookup-close-only/): a table extension of Customer from a second app: one field with an OnValidate that logs
// to the log of fixture A. The main test app reads the log after a lookup into the page "Customer Lookup".
tableextension 61388 "XB LCO Cust Ext" extends Customer
{
    fields
    {
        field(61389; "XB LCO Mark"; Text[20])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "XA LCO Log";
            begin
                Log.Add('B:mark validate');
            end;
        }
    }
}
