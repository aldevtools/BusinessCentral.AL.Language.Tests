// @expect AL0408 | The type 'Variant' cannot be used as a type argument in this context.
// @expect AL0408 | The type 'Variant' cannot be used as a type argument in this context.
// List and Dictionary do not take a Variant type argument (AL0408). A Variant that holds a div / mod result is collected in an array of Variant instead:
// tests/al-language/types/operators-expressions/div-mod-result-type (the array_direct and array_variant observations).
codeunit 50001 "MNC Div Mod Variant List"
{
    procedure Cells()
    var
        Lst: List of [Variant];
        Dict: Dictionary of [Integer, Variant];
    begin
    end;
}
