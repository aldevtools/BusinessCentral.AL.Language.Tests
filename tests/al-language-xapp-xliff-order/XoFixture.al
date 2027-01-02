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
codeunit 66980 "LT XO Labels"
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
table 66984 "LT XO Row"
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
enum 66982 "LT XO Kind"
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
page 66980 "LT XO Card"
{
    Caption = 'Source LongPage', MaxLength = 8;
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
            field(LongControl; Rec.Id) { Caption = 'Source LongControl', MaxLength = 8; }
        }
    }
}

// local object: query columns over the fields of "LT XO Row", whose captions have a unit in this app's translation files
query 66980 "LT XO Columns"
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
            column(LongCol; LongCol) { }
            column(ChtOnly; ChtOnly) { }
            column(ChsToo; ChsToo) { }
            column(ChtFlow; ChtFlow) { }
        }
    }
}

// local object: a table caption and a page caption with a unit in this app's translation files
table 66980 "LT XO Main"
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
        field(30; LongCol; Integer) { Caption = 'Source LongCol', MaxLength = 8; }
        field(31; ChtOnly; Integer) { CaptionML = ENU = 'Source ChtOnly', CHT = 'CHT entry'; }
        field(32; ChsToo; Integer) { CaptionML = ENU = 'Source ChsToo', CHS = 'CHS entry', CHT = 'CHT entry'; }
        field(33; ChtFlow; Integer) { Caption = 'Source ChtFlow'; FieldClass = FlowField; CalcFormula = max("LT XO Main".ChtOnly); }
    }
    keys
    {
        key(PK; Id) { }
    }
}

page 66981 "LT XO Main"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'Source Main';
}

// local object: a table caption and a page caption with a unit in this app's translation files
table 66982 "LT XO English"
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

page 66982 "LT XO English"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'Source English';
}

// local object: a table caption and a page caption with a unit in this app's translation files
table 66985 "LT XO Old"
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

page 66983 "LT XO Old"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'Source Old';
}

// Units in a form the files of a compiler do not have, in sv-SE (written for this app) and pl-PL (whose `original` names another app):
//   GoodOld, OldGood: two units with one id, the one with the older source second / first
//   BareGood, BareBare: two units with one id, the first / both without the translate attribute
//   GoodEmpty: two units with one id, the second with an empty target; NoSource: a unit without a source
//   Blanks, Tab, LineEnd: a target of white space only
// and units in the files for Chinese: ZAll in zh, zh-CN, zh-Hans and zh-TW, ZRegions in the last three, ZHans in the last two, ZTaiwan in
// zh-TW, ZHant in zh-Hant only, ZNone in none.
// Captions with a MaxLength of 8, in sv-SE, pl-PL and en-US: the unit has the whole text as its source, but for LongCut (the cut text) and LongOld
// (an older text); ShortOver is no longer than 8 itself, LongOver and ShortOver have a longer target.
// local object: field captions with a unit in this app's translation files
table 66983 "LT XO Odd"
{
    Caption = 'Source LongTable', MaxLength = 8;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(3; Kind; Enum "LT XO Open") { }
        field(10; GoodOld; Integer) { Caption = 'Source GoodOld'; }
        field(11; OldGood; Integer) { Caption = 'Source OldGood'; }
        field(12; BareGood; Integer) { Caption = 'Source BareGood'; }
        field(13; BareBare; Integer) { Caption = 'Source BareBare'; }
        field(14; GoodEmpty; Integer) { Caption = 'Source GoodEmpty'; }
        field(15; NoSource; Integer) { Caption = 'Source NoSource'; }
        field(16; Blanks; Integer) { Caption = 'Source Blanks'; }
        field(17; Tab; Integer) { Caption = 'Source Tab'; }
        field(18; LineEnd; Integer) { Caption = 'Source LineEnd'; }
        field(19; ZAll; Integer) { Caption = 'Source ZAll'; }
        field(20; ZRegions; Integer) { Caption = 'Source ZRegions'; }
        field(21; ZHans; Integer) { Caption = 'Source ZHans'; }
        field(22; ZTaiwan; Integer) { Caption = 'Source ZTaiwan'; }
        field(23; ZHant; Integer) { Caption = 'Source ZHant'; }
        field(24; ZNone; Integer) { Caption = 'Source ZNone'; }
        field(40; LongFits; Integer) { Caption = 'Source LongFits', MaxLength = 8; }
        field(41; LongOver; Integer) { Caption = 'Source LongOver', MaxLength = 8; }
        field(42; LongCut; Integer) { Caption = 'Source LongCut', MaxLength = 8; }
        field(43; LongOld; Integer) { Caption = 'Source LongOld', MaxLength = 8; }
        field(44; ShortOver; Integer) { Caption = 'Short', MaxLength = 8; }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: a field without a Caption with a unit in this app's translation files
table 66981 "LT XO Plain"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Plain; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: the caption of a field that an extension adds has a unit of its table in this app's translation files
tableextension 66983 "LT XO Odd Ext" extends "LT XO Odd"
{
    fields
    {
        field(66983; Added; Integer) { Caption = 'Source Added'; }
    }
}

// local object: enum value captions with a unit in this app's en-US file, of an enum that an extension extends
enum 66983 "LT XO Open"
{
    Extensible = true;

    value(0; Base) { Caption = 'Source Base'; }
}

// local object: the caption of an enum value that its MaxLength cuts, with a unit in this app's translation files
enum 66981 "LT XO Long"
{
    value(0; LongValue) { Caption = 'Source LongValue', MaxLength = 8; }
    value(1; LongBare) { Caption = 'Source LongBare', MaxLength = 8; }
}

// Added has the unit the compiler writes, under the name of the enum; the unit of ByExtension is under the name of the extension.
enumextension 66983 "LT XO Open Ext" extends "LT XO Open"
{
    value(66983; Added) { Caption = 'Source Added'; }
    value(66984; ByExtension) { Caption = 'Source ByExtension'; }
}

// local object: a translation unit belongs to an object of the app that ships the file
codeunit 66981 "LT XO Odd Labels"
{
    var
        GoodOldLbl: Label 'Source GoodOld';
        OldGoodLbl: Label 'Source OldGood';
        BareGoodLbl: Label 'Source BareGood';
        BareBareLbl: Label 'Source BareBare';
        GoodEmptyLbl: Label 'Source GoodEmpty';
        NoSourceLbl: Label 'Source NoSource';
        BlanksLbl: Label 'Source Blanks';
        TabLbl: Label 'Source Tab';
        LineEndLbl: Label 'Source LineEnd';
        ZAllLbl: Label 'Source ZAll';
        ZRegionsLbl: Label 'Source ZRegions';
        ZHansLbl: Label 'Source ZHans';
        ZTaiwanLbl: Label 'Source ZTaiwan';
        ZHantLbl: Label 'Source ZHant';
        ZNoneLbl: Label 'Source ZNone';
        LongFullLbl: Label 'Source LongFull', MaxLength = 8;
        LongCutLbl: Label 'Source LongCut', MaxLength = 8;

    /// Every label with an odd unit, as `<case>=<text>|`.
    procedure ReadOdd(): Text
    begin
        exit('GoodOld=' + GoodOldLbl + '|' +
            'OldGood=' + OldGoodLbl + '|' +
            'BareGood=' + BareGoodLbl + '|' +
            'BareBare=' + BareBareLbl + '|' +
            'GoodEmpty=' + GoodEmptyLbl + '|' +
            'NoSource=' + NoSourceLbl + '|' +
            'Blanks=' + BlanksLbl + '|' +
            'Tab=' + TabLbl + '|' +
            'LineEnd=' + LineEndLbl + '|');
    end;

    /// Every label with a unit in a file for Chinese, as `<case>=<text>|`.
    procedure ReadChinese(): Text
    begin
        exit('ZAll=' + ZAllLbl + '|' +
            'ZRegions=' + ZRegionsLbl + '|' +
            'ZHans=' + ZHansLbl + '|' +
            'ZTaiwan=' + ZTaiwanLbl + '|' +
            'ZHant=' + ZHantLbl + '|' +
            'ZNone=' + ZNoneLbl + '|');
    end;

    /// The labels that their MaxLength cuts: the unit has the whole text as its source / the cut text.
    procedure ReadLong(): Text
    begin
        exit('Full=' + LongFullLbl + '|Cut=' + LongCutLbl + '|');
    end;

    procedure LocalLabel(): Text
    var
        LocalLbl: Label 'Source Local';
    begin
        exit(LocalLbl);
    end;
}
