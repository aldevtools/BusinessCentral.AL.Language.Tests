// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// @expect AL0370 | Division by constant zero.
// A constant divisor of zero is a compile error only when the dividend is a constant too (a variable dividend with a literal 0 compiles and raises at run time:
// tests/al-language/types/operators-expressions/div-mod-result-type, the *Zero tests). All nine literal pairs, div and mod.
codeunit 50001 "MNC Div Mod Zero"
{
    procedure Cells()
    var
        V: Variant;
    begin
        V := 7 div 0;
        V := 7 div 0L;
        V := 7 div 0.0;
        V := 7L div 0;
        V := 7L div 0L;
        V := 7L div 0.0;
        V := 7.0 div 0;
        V := 7.0 div 0L;
        V := 7.0 div 0.0;
        V := 7 mod 0;
        V := 7 mod 0L;
        V := 7 mod 0.0;
        V := 7L mod 0;
        V := 7L mod 0L;
        V := 7L mod 0.0;
        V := 7.0 mod 0;
        V := 7.0 mod 0L;
        V := 7.0 mod 0.0;
    end;
}
