// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Helper of the div / mod result type probes in this folder: the enum with ordinals 0 to 7 and the codeunit that describes a Variant (the Is* flags that are true, Format(V), Format(V, 0, 9)).
enum 50401 "LT DMR Enum"
{
    value(0; V0) { }
    value(1; V1) { }
    value(2; V2) { }
    value(3; V3) { }
    value(4; V4) { }
    value(5; V5) { }
    value(6; V6) { }
    value(7; V7) { }
}

codeunit 50400 "LT DMR Kind"
{
    procedure Flags(V: Variant): Text
    var
        Kinds: Text;
    begin
        if V.IsInteger then
            Kinds += 'Integer,';
        if V.IsBigInteger then
            Kinds += 'BigInteger,';
        if V.IsDecimal then
            Kinds += 'Decimal,';
        if V.IsOption then
            Kinds += 'Option,';
        if V.IsChar then
            Kinds += 'Char,';
        if V.IsDuration then
            Kinds += 'Duration,';
        if V.IsByte then
            Kinds += 'Byte,';
        if V.IsBoolean then
            Kinds += 'Boolean,';
        if V.IsText then
            Kinds += 'Text,';
        if V.IsCode then
            Kinds += 'Code,';
        exit(Kinds);
    end;

    procedure Describe(V: Variant): Text
    begin
        exit(StrSubstNo('%1|%2|%3', Flags(V), Format(V), Format(V, 0, 9)));
    end;

    [TryFunction]
    procedure TryDescribe(V: Variant; var Result: Text)
    begin
        Result := Describe(V);
    end;
}
