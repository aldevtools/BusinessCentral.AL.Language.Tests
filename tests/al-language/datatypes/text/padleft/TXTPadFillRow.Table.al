table 78095 "TXT Pad Fill Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PrimaryKey; Integer) { }
        field(2; IntegerValue; Integer) { }
        field(3; DecimalValue; Decimal) { }
        field(4; BigIntegerValue; BigInteger) { }
        field(5; TextValue; Text[20]) { }
        field(6; BooleanValue; Boolean) { }
        field(7; OptionValue; Option) { OptionMembers = A,B; }
        field(8; EnumValue; Enum "TXT Pad Fill Enum") { }
        field(9; CodeValue; Code[20]) { }
        field(10; DurationValue; Duration) { }
    }

    keys
    {
        key(PK; PrimaryKey) { Clustered = true; }
    }
}
