// @expect AL0156 | 'Byte' is not a valid field type. Use basic types (Text, Integer, Decimal, etc.) or reference custom types (Record, Enum, etc.).
// @expect AL0156 | 'Char' is not a valid field type. Use basic types (Text, Integer, Decimal, etc.) or reference custom types (Record, Enum, etc.).
// A table field cannot be a Byte or a Char: the source "table field" of div and mod exists for the other operand types of the div-mod-result-type probes
// (tests/al-language/types/operators-expressions/div-mod-result-type, Sources*.al), but not for these two.
table 50020 "MNC Byte Char Field"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; B; Byte) { }
        field(3; C; Char) { }
    }
}
