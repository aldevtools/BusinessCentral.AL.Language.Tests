// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixture of tests/al-language/localization/app-xliff/LOCXlfSourceMarkup.Codeunit.al: as LocXlfFileOrder.al of AL Language Twin Alpha, for
// what an extension of another app adds: a field, an enum value and the caption of a page.
// local object: the captions of the extensions are what the translation files of this app change.
tableextension 62067 "LOC XlfOrd RowX" extends "LOC XlfOrd Row"
{
    fields
    {
        field(62067; "X DSPE"; Integer) { Caption = 'DSPE XC'; }
        field(62068; "X DPE"; Integer) { Caption = 'DPE XC'; }
        field(62069; "X DE"; Integer) { Caption = 'DE XC'; }
        field(62070; "X D"; Integer) { Caption = 'D XC'; }
        field(62071; "X PE"; Integer) { Caption = 'PE XC'; }
        field(62072; "X None"; Integer) { Caption = 'None XC'; }
    }
}

enumextension 62068 "LOC XlfOrd EnumX" extends "LOC XlfOrd Enum"
{
    value(62067; "X DSPE") { Caption = 'DSPE XE'; }
    value(62068; "X DPE") { Caption = 'DPE XE'; }
    value(62069; "X DE") { Caption = 'DE XE'; }
    value(62070; "X D") { Caption = 'D XE'; }
    value(62071; "X PE") { Caption = 'PE XE'; }
    value(62072; "X None") { Caption = 'None XE'; }
}

pageextension 62069 "LOC XlfOrd ExtX DPE" extends "LOC XlfOrd Ext DPE"
{
    Caption = 'DPE XPage';
}

pageextension 62070 "LOC XlfOrd ExtX D" extends "LOC XlfOrd Ext D"
{
    Caption = 'D XPage';
}
