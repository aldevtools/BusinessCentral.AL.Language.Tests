// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property after an enum value ends the enum: the trigger and the value without a number after it give nothing.
enum 55699 "MNC TN Enum 6362"
{
    value(0; Zero) { }
    Extensible = true;

    trigger OnFoo()
    begin
    end;

    value(One) { }
}
