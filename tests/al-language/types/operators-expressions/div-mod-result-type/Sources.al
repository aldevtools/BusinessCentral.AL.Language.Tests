// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Helper of the div / mod operand source probes (Sources*.al in this folder): a table with one field of each operand type that a table field can have (Integer, Decimal, BigInteger, Enum, Duration, Option; Byte and Char are no table field types).
table 66218 "LT DMR Src"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dec; Decimal) { }
        field(3; Int; Integer) { }
        field(4; Big; BigInteger) { }
        field(5; Kind; Enum "LT DMR Enum") { }
        field(6; Dur; Duration) { }
        field(7; Opt; Option) { OptionMembers = A,B,C,D,E,F,G,H; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
