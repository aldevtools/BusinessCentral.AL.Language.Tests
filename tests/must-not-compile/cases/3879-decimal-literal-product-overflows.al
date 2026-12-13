// @expect AL0371 | The operation overflows at compile time.
// The largest Decimal literal times the Integer literal 10, assigned to a Decimal (al-runner issue 9520). The same literal
// times 1 compiles: tests/al-language/types/decimal-integer/DecimalOverflowMore.al.
codeunit 53879 "MNC Decimal Literal Product"
{
    procedure P()
    var
        D: Decimal;
    begin
        D := 79228162514264337593543950335.0 * 10;
    end;
}
