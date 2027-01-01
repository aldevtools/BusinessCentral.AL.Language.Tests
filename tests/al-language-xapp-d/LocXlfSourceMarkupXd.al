// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixture of tests/al-language/localization/app-xliff/LOCXlfSourceMarkup.Codeunit.al: a table whose field captions the files in
// Translations/ of this app translate, a table with FlowFields over it, and a query over each.
// local object: the captions of its fields, and the FlowFields and columns over them, are what the translation files change.
// Every file has a unit for `First`, and most also for `Odd` and `Last`; `None` has one only in the de-CH file and in the
// first da-DK file, whose target must never show.
table 62032 "LOC XlfSrc Row"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; "First"; Text[30]) { Caption = 'First C'; }
        field(3; "Odd"; Text[30]) { Caption = 'Odd C'; }
        field(4; "Last"; Text[30]) { Caption = 'Last C'; }
        field(5; "None"; Text[30]) { Caption = 'None C'; }
    }
    keys
    {
        key(PK; K) { }
    }
}

table 62033 "LOC XlfSrc Host"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; "H First"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfSrc Row"."First");
        }
        field(3; "H Odd"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfSrc Row"."Odd");
        }
        field(4; "H Last"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfSrc Row"."Last");
        }
        field(5; "H None"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfSrc Row"."None");
        }
    }
    keys
    {
        key(PK; K) { }
    }
}

query 62034 "LOC XlfSrc Flow"
{
    elements
    {
        dataitem(D; "LOC XlfSrc Host")
        {
            column(cFirst; "H First") { }
            column(cOdd; "H Odd") { }
            column(cLast; "H Last") { }
            column(cNone; "H None") { }
        }
    }
}

query 62035 "LOC XlfSrc Normal"
{
    elements
    {
        dataitem(D; "LOC XlfSrc Row")
        {
            column(cFirst; "First") { }
            column(cOdd; "Odd") { }
            column(cLast; "Last") { }
            column(cNone; "None") { }
        }
    }
}
