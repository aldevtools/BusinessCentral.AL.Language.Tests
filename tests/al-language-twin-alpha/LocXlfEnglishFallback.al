// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixture of tests/al-language/localization/app-xliff/LOCXlfSourceMarkup.Codeunit.al: a field caption, an enum caption and a label, each with a
// unit in the regular en-US file and in the de-DE and fr-FR files of this app, which BC does not read.
// local object: the captions of the field, the enum value, the label and the columns are what the translation files change.
// `First` has the units, `None` has none.
table 62039 "LOC XlfEn Row"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; "First"; Text[30]) { Caption = 'First C'; }
        field(3; "None"; Text[30]) { Caption = 'None C'; }
    }
    keys
    {
        key(PK; K) { }
    }
}

table 62040 "LOC XlfEn Host"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; "H First"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfEn Row"."First");
        }
        field(3; "H None"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfEn Row"."None");
        }
    }
    keys
    {
        key(PK; K) { }
    }
}

enum 62041 "LOC XlfEn Enum"
{
    value(0; "First") { Caption = 'First E'; }
    value(1; "None") { Caption = 'None E'; }
}

query 62042 "LOC XlfEn Flow"
{
    elements
    {
        dataitem(D; "LOC XlfEn Host")
        {
            column(cFirst; "H First") { }
            column(cNone; "H None") { }
        }
    }
}

query 62043 "LOC XlfEn Normal"
{
    elements
    {
        dataitem(D; "LOC XlfEn Row")
        {
            column(cFirst; "First") { }
            column(cNone; "None") { }
        }
    }
}

codeunit 62044 "LOC XlfEn Labels"
{
    var
        FirstLbl: Label 'First L';
        NoneLbl: Label 'None L';

    procedure Texts(): Text
    begin
        exit(FirstLbl + ' | ' + NoneLbl);
    end;
}
