// @expect AL0196 | The call is ambiguous between the method 'Format(Joker, [Integer], [Integer])' defined in Class 'System' by the extension '' and the method 'Format(Joker, Integer, Text)' defined in Class 'System' by the extension ''.
// A Variant as the standard number (the third argument) of Format is ambiguous between the number and the format string overload. A Variant as the
// length (the second argument) with a number or a format string compiles, and so does a Decimal or an Integer variable as the number
// (tests/al-language/types/operators-expressions/div-mod-result-type/ArgVariantFormat.al, ArgDecFormat.al; al-runner issue 10643).
codeunit 50026 "MNC Format Variant Number"
{
    procedure Cells()
    var
        V: Variant;
        Res: Text;
    begin
        Res := Format(1234.5, 0, V);
    end;
}
