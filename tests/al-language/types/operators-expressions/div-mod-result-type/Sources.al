// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Helper of the div / mod operand source probes (Sources*.al in this folder): a table with one field of each operand type.
table 50485 "LT DMR Src"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dec; Decimal) { }
        field(3; Int; Integer) { }
        field(4; Big; BigInteger) { }
        field(5; Kind; Enum "LT DMR Enum") { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
