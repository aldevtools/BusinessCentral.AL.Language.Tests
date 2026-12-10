// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Div Mod Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'BigInteger' and 'Enum "MNC Div Mod Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Div Mod Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Decimal' and 'Enum "MNC Div Mod Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Duration' and 'Enum "MNC Div Mod Enum"'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Div Mod Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Div Mod Enum"' and 'BigInteger'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Div Mod Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Div Mod Enum"' and 'Decimal'
// @expect AL0175 | Operator 'mod' cannot be applied to operands of type 'Enum "MNC Div Mod Enum"' and 'Duration'
// An Enum operand of div / mod only combines with Integer, Char, Option and Enum operands (Integer literal included): a BigInteger, a Decimal or a Duration
// operand, as variable or literal and on either side, gives AL0175. The compiling pairs are measured in tests/al-language/types/operators-expressions/div-mod-result-type.
enum 50000 "MNC Div Mod Enum"
{
    value(0; A) { }
    value(1; B) { }
}

codeunit 50001 "MNC Div Mod Enum mod"
{
    procedure Cells()
    var
        E: Enum "MNC Div Mod Enum";
        b: BigInteger;
        d: Decimal;
        u: Duration;
        V: Variant;
    begin
        V := b mod E;
        V := d mod E;
        V := E mod b;
        V := E mod d;
        V := E mod u;
        V := u mod E;
        V := 7L mod E;
        V := 7.0 mod E;
        V := E mod 7L;
        V := E mod 7.0;
    end;
}
