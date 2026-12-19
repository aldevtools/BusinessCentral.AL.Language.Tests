table 87500 "LT QW Tern Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Name; Text[30]) { }
        field(4; Amount; Decimal) { }
        field(5; Qty; Integer) { }
        field(6; D; Date) { }
        field(7; Opt; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(8; E; Enum "Sales Document Type") { }
        field(9; Flag2; Boolean) { }
        field(10; Name2; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
