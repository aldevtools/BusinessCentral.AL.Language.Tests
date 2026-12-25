// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Helper of the Format length probes (ArgVariantFld.al): a table with a Decimal field that has the property DecimalPlaces 2:5.
table 66266 "LT DMR Fld"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; DecField; Decimal) { DecimalPlaces = 2 : 5; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
