// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-translations-overview
// A label, a field caption, an option caption, an enum value caption and a control caption per case, and a table and a page caption for
// three of the cases, of which translation files of this app hold the unit, and how. The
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
        field(30; OptAll; Option) { OptionMembers = First,Second; OptionCaption = 'Source All,x'; }
        field(31; OptMain; Option) { OptionMembers = First,Second; OptionCaption = 'Source Main,x'; }
        field(32; OptEnglish; Option) { OptionMembers = First,Second; OptionCaption = 'Source English,x'; }
        field(33; OptNone; Option) { OptionMembers = First,Second; OptionCaption = 'Source None,x'; }
        field(34; OptOld; Option) { OptionMembers = First,Second; OptionCaption = 'Source Old,x'; }
        field(35; OptNoAttr; Option) { OptionMembers = First,Second; OptionCaption = 'Source NoAttr,x'; }
        field(36; OptNo; Option) { OptionMembers = First,Second; OptionCaption = 'Source No,x'; }
        field(37; OptOldOnly; Option) { OptionMembers = First,Second; OptionCaption = 'Source OldOnly,x'; }
        field(38; OptOldEnglish; Option) { OptionMembers = First,Second; OptionCaption = 'Source OldEnglish,x'; }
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

// local object: control captions with a unit in this app's translation files
page 65194 "LT XO Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT XO Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(All; Rec.Id) { Caption = 'Source All'; }
            field(Main; Rec.Id) { Caption = 'Source Main'; }
            field(English; Rec.Id) { Caption = 'Source English'; }
            field("None"; Rec.Id) { Caption = 'Source None'; }
            field(Old; Rec.Id) { Caption = 'Source Old'; }
            field(NoAttr; Rec.Id) { Caption = 'Source NoAttr'; }
            field(No; Rec.Id) { Caption = 'Source No'; }
            field(OldOnly; Rec.Id) { Caption = 'Source OldOnly'; }
            field(OldEnglish; Rec.Id) { Caption = 'Source OldEnglish'; }
        }
    }
}

// local object: query columns over the fields of "LT XO Row", whose captions have a unit in this app's translation files
query 65194 "LT XO Columns"
{
    elements
    {
        dataitem(Row; "LT XO Main")
        {
            column(ColAll; All) { }
            column(ColMain; Main) { }
            column(ColEnglish; English) { }
            column(ColNone; "None") { }
            column(ColOld; Old) { }
            column(ColNoAttr; NoAttr) { }
            column(ColNo; No) { }
            column(ColOldOnly; OldOnly) { }
            column(ColOldEnglish; OldEnglish) { }
        }
    }
}

// local object: a table caption and a page caption with a unit in this app's translation files
table 65194 "LT XO Main"
{
    Caption = 'Source Main';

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

page 65195 "LT XO Main"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'Source Main';
}

// local object: a table caption and a page caption with a unit in this app's translation files
table 65196 "LT XO English"
{
    Caption = 'Source English';

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

page 65196 "LT XO English"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'Source English';
}

// local object: a table caption and a page caption with a unit in this app's translation files
table 65199 "LT XO Old"
{
    Caption = 'Source Old';

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

page 65197 "LT XO Old"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'Source Old';
}
