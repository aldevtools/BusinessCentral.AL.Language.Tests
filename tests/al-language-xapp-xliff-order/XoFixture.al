// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-translations-overview
// A label, a field caption and an enum value caption per case of which translation files of this app hold its unit, and how. The
// files: de-AT, de-DE, nl, nl-NL and en-US, written for this app, fr-FR, whose `original` names another app, and it-IT without
// `original`. tests/al-language/localization/app-xliff/XliffSiblingCulture.al reads them. The cases, as units in de-AT and nl / in
// de-DE, nl-NL, fr-FR and it-IT / in en-US:
//   All: a unit / a unit / a unit
//   Main: no unit / a unit / a unit
//   English: no unit / no unit / a unit
//   None: no unit / no unit / no unit
//   Old: no unit / a unit whose source is an older text / a unit
//   NoAttr: no unit / a unit without the translate attribute / a unit
//   No: no unit / a unit with translate="no" / a unit
//   OldOnly: no unit / a unit whose source is an older text / no unit
//   OldEnglish: no unit / no unit / a unit whose source is an older text

// local object: a translation unit belongs to an object of the app that ships the file
codeunit 65194 "LT XO Labels"
{
    var
        AllLbl: Label 'Source All';
        MainLbl: Label 'Source Main';
        EnglishLbl: Label 'Source English';
        NoneLbl: Label 'Source None';
        OldLbl: Label 'Source Old';
        NoAttrLbl: Label 'Source NoAttr';
        NoLbl: Label 'Source No';
        OldOnlyLbl: Label 'Source OldOnly';
        OldEnglishLbl: Label 'Source OldEnglish';

    /// Every label, as `<case>=<text>|`.
    procedure ReadLabels(): Text
    begin
        exit('All=' + AllLbl + '|' +
            'Main=' + MainLbl + '|' +
            'English=' + EnglishLbl + '|' +
            'None=' + NoneLbl + '|' +
            'Old=' + OldLbl + '|' +
            'NoAttr=' + NoAttrLbl + '|' +
            'No=' + NoLbl + '|' +
            'OldOnly=' + OldOnlyLbl + '|' +
            'OldEnglish=' + OldEnglishLbl + '|');
    end;
}

// local object: field captions with a unit in this app's translation files
table 65198 "LT XO Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(10; All; Integer) { Caption = 'Source All'; }
        field(11; Main; Integer) { Caption = 'Source Main'; }
        field(12; English; Integer) { Caption = 'Source English'; }
        field(13; "None"; Integer) { Caption = 'Source None'; }
        field(14; Old; Integer) { Caption = 'Source Old'; }
        field(15; NoAttr; Integer) { Caption = 'Source NoAttr'; }
        field(16; No; Integer) { Caption = 'Source No'; }
        field(17; OldOnly; Integer) { Caption = 'Source OldOnly'; }
        field(18; OldEnglish; Integer) { Caption = 'Source OldEnglish'; }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: enum value captions with a unit in this app's translation files
enum 65196 "LT XO Kind"
{
    value(0; All) { Caption = 'Source All'; }
    value(1; Main) { Caption = 'Source Main'; }
    value(2; English) { Caption = 'Source English'; }
    value(3; None) { Caption = 'Source None'; }
    value(4; Old) { Caption = 'Source Old'; }
    value(5; NoAttr) { Caption = 'Source NoAttr'; }
    value(6; No) { Caption = 'Source No'; }
    value(7; OldOnly) { Caption = 'Source OldOnly'; }
    value(8; OldEnglish) { Caption = 'Source OldEnglish'; }
}
