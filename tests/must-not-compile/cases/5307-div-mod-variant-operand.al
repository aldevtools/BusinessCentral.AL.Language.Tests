// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Variant Enum"' and 'Variant'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Enum "MNC Variant Enum"' and 'Variant'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Integer' and 'Variant'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Integer' and 'Variant'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Variant' and 'Enum "MNC Variant Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Variant' and 'Enum "MNC Variant Enum"'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Variant' and 'Integer'
// @expect AL0175 | Operator 'div' cannot be applied to operands of type 'Variant' and 'Integer'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Variant Enum"' and 'Variant'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Variant Enum"' and 'Variant'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Integer' and 'Variant'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Integer' and 'Variant'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Variant' and 'Enum "MNC Variant Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Variant' and 'Enum "MNC Variant Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Variant' and 'Integer'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Variant' and 'Integer'
// A Variant is no operand of div or mod, whatever the other operand is: an Enum table field, an Enum variable and an Integer variable, on the left and on the right, (the compiler reads the static type Variant, not the value it holds). (The variable and field sources of the Enum with other operand types are cases 5300, 5301, 5304, 5305.)
enum 50021 "MNC Variant Enum"
{
    value(0; A) { }
    value(1; B) { }
}

table 50022 "MNC Variant Table"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Enum "MNC Variant Enum") { }
        field(3; Int; Integer) { }
    }
}

codeunit 50023 "MNC Variant Operand"
{
    procedure Cells()
    var
        R: Record "MNC Variant Table";
        E: Enum "MNC Variant Enum";
        i: Integer;
        Q: Variant;
        V: Variant;
    begin
        V := R.Kind div Q;
        V := Q div R.Kind;
        V := R.Kind mod Q;
        V := Q mod R.Kind;
        V := E div Q;
        V := Q div E;
        V := E mod Q;
        V := Q mod E;
        V := R.Int div Q;
        V := Q div R.Int;
        V := R.Int mod Q;
        V := Q mod R.Int;
        V := i div Q;
        V := Q div i;
        V := i mod Q;
        V := Q mod i;
    end;
}
