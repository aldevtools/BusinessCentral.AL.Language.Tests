// A translated Label with MaxLength whose unit is in this app's da-DK, de-DE and nl-NL translation files (Translations/AL Language XApp
// C.da-DK.xlf, .de-DE.xlf and .nl-NL.xlf), read by LabelGen_SecondTranslationFile and LabelGen_ThirdTranslationFile in
// tests/al-language/localization/app-xliff/LabelMaxLengthGeneralDa.al (al-runner issue 10099). It lives here, not in the main test
// app, so the main app ships no de-DE file and its tests under 1031 keep reading a language without a translation file.
codeunit 61123 "LOC LabelGen Lang"
{
    var
        LanguageLbl: Label 'Lg', MaxLength = 3;

    procedure Language(): Text
    begin
        exit(LanguageLbl);
    end;
}
