// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-ternary-operator
// Scope: in-scope
// Fixtures used: none
// Moved here from tests/al-language/types/Y81LabelVariant.al (the app of the held objects, see tests/al-language-held/app.json). BC 29.0's server-side C# compile fails for this
// codeunit, and every recompile of that failure slowed each publish of al-language.app.
// Not a test codeunit: nothing runs it. Loading it (calling any procedure of it) ends the session on SaaS BC 29.
codeunit 94259 "LT Y81 Label Variant Held"
{
    var
        LblA: Label 'Label A';

    procedure Suspect_ReturnLabelOrLiteral(Cond: Boolean): Variant
    begin
        exit(Cond ? LblA : 'literal');
    end;

    procedure Suspect_ArgumentLabelOrLiteral(Cond: Boolean): Text
    begin
        exit(Describe(Cond ? LblA : 'literal'));
    end;

    local procedure Describe(V: Variant): Text
    begin
        exit(Format(V.IsText()));
    end;
}
