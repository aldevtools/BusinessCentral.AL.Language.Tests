// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 70481, table extension 70482, page 70483 and OnResolveCaptionClass
//   subscriber 70484; translation units in Translations/AL Language Coverage Tests.de-DE.xlf and .nl-NL.xlf.
// Probe (al-runner issue 11286): the caption of a table field with a CaptionClass while the session language is one for which this app
//   ships a translation file (1031, 1043), a sublanguage of it (2055, 3079, 2067), or one without units for these objects (1033, whose file has none, and 1036, no file). Readers:
//   FieldCaption, FieldRef.Caption, the caption of a TestPage field control, the TestField error text.
//   A CaptionClass that gives a text wins over the field's translated Caption; an empty CaptionClass, and for FieldCaption an empty
//   result, give the translated Caption; a Label used by the table procedure or by the subscriber is translated.
// BC versions: 27.0+

table 70481 "LT CapLang Row"
{
    fields
    {
        field(1; "No."; Code[10]) { Caption = 'CapLang Row No'; }
        field(2; "Other Text"; Text[30]) { Caption = 'CapLang Other'; }
        field(10; Plain; Decimal) { Caption = 'Plain cap'; }
        field(11; Cc3; Decimal) { Caption = 'Cc3 cap'; CaptionClass = '3,Cc3 literal'; }
        field(12; CcEmpty3; Decimal) { Caption = 'CcEmpty3 cap'; CaptionClass = '3,'; }
        field(13; Cc2; Decimal) { Caption = 'Cc2 cap'; CaptionClass = '2,0,Cc2 amount'; }
        field(14; CcSub; Decimal) { Caption = 'CcSub cap'; CaptionClass = 'LTCLS,sub'; }
        field(15; CcSubBlank; Decimal) { Caption = 'CcSubBlank cap'; CaptionClass = 'LTCLB,sub'; }
        field(16; CcNoArea; Decimal) { Caption = 'CcNoArea cap'; CaptionClass = 'LTCLQ,nobody'; }
        field(17; CcEmpty; Decimal) { Caption = 'CcEmpty cap'; CaptionClass = ''; }
        field(18; CcField; Decimal) { Caption = 'CcField cap'; CaptionClass = FieldCc(); }
        field(19; CcLabel; Decimal) { Caption = 'CcLabel cap'; CaptionClass = LabelCc(); }
        field(20; NoCapCc3; Decimal) { CaptionClass = '3,NoCap literal'; }
        field(21; NoCapNoArea; Decimal) { CaptionClass = 'LTCLQ,nocap'; }
        field(22; MPlain; Decimal) { Caption = 'MPlain cap'; }
        field(23; MCc3; Decimal) { Caption = 'MCc3 cap'; CaptionClass = '3,MCc3 literal'; }
        field(24; MNoArea; Decimal) { Caption = 'MNoArea cap'; CaptionClass = 'LTCLQ,mod'; }
        field(25; MEmpty; Decimal) { Caption = 'MEmpty cap'; CaptionClass = ''; }
        field(26; MSub; Decimal) { Caption = 'MSub cap'; CaptionClass = 'LTCLS,mod'; }
        field(27; MAdd; Decimal) { Caption = 'MAdd cap'; }
        field(28; MChg; Decimal) { Caption = 'MChg cap'; CaptionClass = '3,MChg orig'; }
        field(29; MBoth; Decimal) { Caption = 'MBoth cap'; CaptionClass = '3,MBoth orig'; }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    procedure FieldCc(): Text
    begin
        exit('3,Other is ' + Rec."Other Text");
    end;

    procedure LabelCc(): Text
    var
        CcLbl: Label 'Label text';
    begin
        exit('3,' + CcLbl);
    end;
}

tableextension 70482 "LT CapLang Row Ext" extends "LT CapLang Row"
{
    fields
    {
        field(100; XPlain; Decimal) { Caption = 'XPlain cap'; }
        field(101; XCc3; Decimal) { Caption = 'XCc3 cap'; CaptionClass = '3,XCc3 literal'; }
        field(102; XSub; Decimal) { Caption = 'XSub cap'; CaptionClass = 'LTCLS,ext'; }
        field(103; XNoArea; Decimal) { Caption = 'XNoArea cap'; CaptionClass = 'LTCLQ,ext'; }
        field(104; XEmpty; Decimal) { Caption = 'XEmpty cap'; CaptionClass = ''; }
        field(105; XLabel; Decimal) { Caption = 'XLabel cap'; CaptionClass = ExtLabelCc(); }
        modify(MPlain) { Caption = 'MPlain modcap'; }
        modify(MCc3) { Caption = 'MCc3 modcap'; }
        modify(MNoArea) { Caption = 'MNoArea modcap'; }
        modify(MEmpty) { Caption = 'MEmpty modcap'; }
        modify(MSub) { Caption = 'MSub modcap'; }
        modify(MAdd) { CaptionClass = '3,MAdd added'; }
        modify(MChg) { CaptionClass = '3,MChg changed'; }
        modify(MBoth) { Caption = 'MBoth modcap'; CaptionClass = 'LTCLQ,changed'; }
    }

    procedure ExtLabelCc(): Text
    var
        ExtLbl: Label 'Ext label text';
    begin
        exit('3,' + ExtLbl);
    end;
}

page 70483 "LT CapLang Card"
{
    PageType = Card;
    SourceTable = "LT CapLang Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Rec.Plain) { ApplicationArea = All; }
            field(Cc3; Rec.Cc3) { ApplicationArea = All; }
            field(CcEmpty3; Rec.CcEmpty3) { ApplicationArea = All; }
            field(Cc2; Rec.Cc2) { ApplicationArea = All; }
            field(CcSub; Rec.CcSub) { ApplicationArea = All; }
            field(CcSubBlank; Rec.CcSubBlank) { ApplicationArea = All; }
            field(CcNoArea; Rec.CcNoArea) { ApplicationArea = All; }
            field(CcEmpty; Rec.CcEmpty) { ApplicationArea = All; }
            field(CcField; Rec.CcField) { ApplicationArea = All; }
            field(CcLabel; Rec.CcLabel) { ApplicationArea = All; }
            field(NoCapCc3; Rec.NoCapCc3) { ApplicationArea = All; }
            field(NoCapNoArea; Rec.NoCapNoArea) { ApplicationArea = All; }
            field(MPlain; Rec.MPlain) { ApplicationArea = All; }
            field(MCc3; Rec.MCc3) { ApplicationArea = All; }
            field(MNoArea; Rec.MNoArea) { ApplicationArea = All; }
            field(MEmpty; Rec.MEmpty) { ApplicationArea = All; }
            field(MSub; Rec.MSub) { ApplicationArea = All; }
            field(MAdd; Rec.MAdd) { ApplicationArea = All; }
            field(MChg; Rec.MChg) { ApplicationArea = All; }
            field(MBoth; Rec.MBoth) { ApplicationArea = All; }
            field(XPlain; Rec.XPlain) { ApplicationArea = All; }
            field(XCc3; Rec.XCc3) { ApplicationArea = All; }
            field(XSub; Rec.XSub) { ApplicationArea = All; }
            field(XNoArea; Rec.XNoArea) { ApplicationArea = All; }
            field(XEmpty; Rec.XEmpty) { ApplicationArea = All; }
            field(XLabel; Rec.XLabel) { ApplicationArea = All; }
        }
    }
}

codeunit 70484 "LT CapLang Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        SubLbl: Label 'sublabel';
    begin
        if CaptionArea = 'LTCLS' then begin
            Caption := 'SUB ' + CaptionExpr + ' lang=' + Format(Language) + ' gl=' + Format(GlobalLanguage()) + ' ' + SubLbl;
            Resolved := true;
        end;
        if CaptionArea = 'LTCLB' then begin
            Caption := '';
            Resolved := true;
        end;
    end;
}

codeunit 70485 "LT CapLang Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "LT CapLang Row";
        Blank: Record "LT CapLang Row";
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Card: TestPage "LT CapLang Card";

    [Test]
    procedure FieldCaption_1033()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1033 gl=1033 sublabel');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap');
        Observer.Expect('MSub', 'SUB mod lang=1033 gl=1033 sublabel');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1033 gl=1033 sublabel');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap');
        Observer.Expect('XLabel', 'Ext label text');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_1033()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1033 gl=1033 sublabel');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap');
        Observer.Expect('MSub', 'SUB mod lang=1033 gl=1033 sublabel');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1033 gl=1033 sublabel');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap');
        Observer.Expect('XLabel', 'Ext label text');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_1033()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1033 gl=1033 sublabel');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap');
        Observer.Expect('MSub', 'SUB mod lang=1033 gl=1033 sublabel');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1033 gl=1033 sublabel');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap');
        Observer.Expect('XLabel', 'Ext label text');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_1033()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('Cc3', 'Cc3 literal must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('CcSub', 'SUB sub lang=1033 gl=1033 sublabel must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('CcLabel', 'Label text must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('MBoth', 'LTCLQ,changed must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Expect('XSub', 'SUB ext lang=1033 gl=1033 sublabel must have a value in LT CapLang Row: CapLang Row No=A. It cannot be zero or empty.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_1031()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [DE]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [DE]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_1031()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [DE]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [DE]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_1031()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_1031()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', '''Plain cap [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('Cc3', '''Cc3 literal'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcEmpty3', '''CcEmpty3 cap [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcSub', '''SUB sub lang=1031 gl=1031 sublabel [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcNoArea', '''LTCLQ,nobody'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcLabel', '''Label text [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('MBoth', '''LTCLQ,changed'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('XSub', '''SUB ext lang=1031 gl=1031 sublabel [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_2055()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2055);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [DE]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [DE]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_2055()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2055);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [DE]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [DE]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_2055()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2055);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=2055 gl=2055 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_2055()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2055);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', '''Plain cap [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('Cc3', '''Cc3 literal'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcEmpty3', '''CcEmpty3 cap [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcSub', '''SUB sub lang=2055 gl=2055 sublabel [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcNoArea', '''LTCLQ,nobody'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcLabel', '''Label text [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('MBoth', '''LTCLQ,changed'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('XSub', '''SUB ext lang=2055 gl=2055 sublabel [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_3079()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(3079);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [DE]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [DE]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_3079()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(3079);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [DE]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [DE]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_3079()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(3079);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [DE]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [DE]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [DE]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [DE]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [DE]');
        Observer.Expect('MSub', 'SUB mod lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [DE]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=3079 gl=3079 sublabel [DE]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [DE]');
        Observer.Expect('XLabel', 'Ext label text [DE]');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_3079()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(3079);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', '''Plain cap [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('Cc3', '''Cc3 literal'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcEmpty3', '''CcEmpty3 cap [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcSub', '''SUB sub lang=3079 gl=3079 sublabel [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcNoArea', '''LTCLQ,nobody'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('CcLabel', '''Label text [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('MBoth', '''LTCLQ,changed'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('XSub', '''SUB ext lang=3079 gl=3079 sublabel [DE]'' muss in ''LT CapLang Row'' einen Wert enthalten: ''CapLang Row No [DE]=A''. Der Wert darf nicht null oder leer sein.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_1043()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1043);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [NL]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [NL]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [NL]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [NL]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [NL]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [NL]');
        Observer.Expect('MSub', 'SUB mod lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [NL]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [NL]');
        Observer.Expect('XLabel', 'Ext label text [NL]');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_1043()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1043);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [NL]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [NL]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [NL]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [NL]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [NL]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [NL]');
        Observer.Expect('MSub', 'SUB mod lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [NL]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [NL]');
        Observer.Expect('XLabel', 'Ext label text [NL]');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_1043()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1043);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [NL]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [NL]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [NL]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [NL]');
        Observer.Expect('MSub', 'SUB mod lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [NL]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1043 gl=1043 sublabel [NL]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [NL]');
        Observer.Expect('XLabel', 'Ext label text [NL]');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_1043()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1043);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('Cc3', 'Cc3 literal moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcSub', 'SUB sub lang=1043 gl=1043 sublabel [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcLabel', 'Label text [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('MBoth', 'LTCLQ,changed moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('XSub', 'SUB ext lang=1043 gl=1043 sublabel [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_2067()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [NL]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [NL]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [NL]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [NL]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [NL]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [NL]');
        Observer.Expect('MSub', 'SUB mod lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [NL]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [NL]');
        Observer.Expect('XLabel', 'Ext label text [NL]');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_2067()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [NL]');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap [NL]');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [NL]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [NL]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [NL]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [NL]');
        Observer.Expect('MSub', 'SUB mod lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [NL]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [NL]');
        Observer.Expect('XLabel', 'Ext label text [NL]');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_2067()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL]');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap [NL]');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text [NL]');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap [NL]');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap [NL]');
        Observer.Expect('MSub', 'SUB mod lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap [NL]');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=2067 gl=2067 sublabel [NL]');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap [NL]');
        Observer.Expect('XLabel', 'Ext label text [NL]');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_2067()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('Cc3', 'Cc3 literal moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcSub', 'SUB sub lang=2067 gl=2067 sublabel [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('CcLabel', 'Label text [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('MBoth', 'LTCLQ,changed moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Expect('XSub', 'SUB ext lang=2067 gl=2067 sublabel [NL] moet een waarde hebben in LT CapLang Row: CapLang Row No [NL]=A. Het veld kan niet nul of leeg zijn.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_1036()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1036);
        Observer.Observe('Plain', Row.FieldCaption(Plain));
        Observer.Observe('Cc3', Row.FieldCaption(Cc3));
        Observer.Observe('CcEmpty3', Row.FieldCaption(CcEmpty3));
        Observer.Observe('Cc2', Row.FieldCaption(Cc2));
        Observer.Observe('CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('CcSubBlank', Row.FieldCaption(CcSubBlank));
        Observer.Observe('CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('CcEmpty', Row.FieldCaption(CcEmpty));
        Observer.Observe('CcField', Row.FieldCaption(CcField));
        Observer.Observe('CcLabel', Row.FieldCaption(CcLabel));
        Observer.Observe('NoCapCc3', Row.FieldCaption(NoCapCc3));
        Observer.Observe('NoCapNoArea', Row.FieldCaption(NoCapNoArea));
        Observer.Observe('MPlain', Row.FieldCaption(MPlain));
        Observer.Observe('MCc3', Row.FieldCaption(MCc3));
        Observer.Observe('MNoArea', Row.FieldCaption(MNoArea));
        Observer.Observe('MEmpty', Row.FieldCaption(MEmpty));
        Observer.Observe('MSub', Row.FieldCaption(MSub));
        Observer.Observe('MAdd', Row.FieldCaption(MAdd));
        Observer.Observe('MChg', Row.FieldCaption(MChg));
        Observer.Observe('MBoth', Row.FieldCaption(MBoth));
        Observer.Observe('XPlain', Row.FieldCaption(XPlain));
        Observer.Observe('XCc3', Row.FieldCaption(XCc3));
        Observer.Observe('XSub', Row.FieldCaption(XSub));
        Observer.Observe('XNoArea', Row.FieldCaption(XNoArea));
        Observer.Observe('XEmpty', Row.FieldCaption(XEmpty));
        Observer.Observe('XLabel', Row.FieldCaption(XLabel));
        Observer.Observe('CcField of a blank record', Blank.FieldCaption(CcField));
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1036 gl=1036 sublabel');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap');
        Observer.Expect('MSub', 'SUB mod lang=1036 gl=1036 sublabel');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1036 gl=1036 sublabel');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap');
        Observer.Expect('XLabel', 'Ext label text');
        Observer.Expect('CcField of a blank record', 'Other is ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCaption_1036()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1036);
        RecRef.GetTable(Row);
        Observer.Observe('Plain', RecRef.Field(10).Caption());
        Observer.Observe('Cc3', RecRef.Field(11).Caption());
        Observer.Observe('CcEmpty3', RecRef.Field(12).Caption());
        Observer.Observe('Cc2', RecRef.Field(13).Caption());
        Observer.Observe('CcSub', RecRef.Field(14).Caption());
        Observer.Observe('CcSubBlank', RecRef.Field(15).Caption());
        Observer.Observe('CcNoArea', RecRef.Field(16).Caption());
        Observer.Observe('CcEmpty', RecRef.Field(17).Caption());
        Observer.Observe('CcField', RecRef.Field(18).Caption());
        Observer.Observe('CcLabel', RecRef.Field(19).Caption());
        Observer.Observe('NoCapCc3', RecRef.Field(20).Caption());
        Observer.Observe('NoCapNoArea', RecRef.Field(21).Caption());
        Observer.Observe('MPlain', RecRef.Field(22).Caption());
        Observer.Observe('MCc3', RecRef.Field(23).Caption());
        Observer.Observe('MNoArea', RecRef.Field(24).Caption());
        Observer.Observe('MEmpty', RecRef.Field(25).Caption());
        Observer.Observe('MSub', RecRef.Field(26).Caption());
        Observer.Observe('MAdd', RecRef.Field(27).Caption());
        Observer.Observe('MChg', RecRef.Field(28).Caption());
        Observer.Observe('MBoth', RecRef.Field(29).Caption());
        Observer.Observe('XPlain', RecRef.Field(100).Caption());
        Observer.Observe('XCc3', RecRef.Field(101).Caption());
        Observer.Observe('XSub', RecRef.Field(102).Caption());
        Observer.Observe('XNoArea', RecRef.Field(103).Caption());
        Observer.Observe('XEmpty', RecRef.Field(104).Caption());
        Observer.Observe('XLabel', RecRef.Field(105).Caption());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1036 gl=1036 sublabel');
        Observer.Expect('CcSubBlank', 'CcSubBlank cap');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap');
        Observer.Expect('MSub', 'SUB mod lang=1036 gl=1036 sublabel');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1036 gl=1036 sublabel');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap');
        Observer.Expect('XLabel', 'Ext label text');
        Observer.Verify();
    end;

    [Test]
    procedure PageControlCaption_1036()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1036);
        Card.OpenView();
        Observer.Observe('Plain', Card.Plain.Caption());
        Observer.Observe('Cc3', Card.Cc3.Caption());
        Observer.Observe('CcEmpty3', Card.CcEmpty3.Caption());
        Observer.Observe('Cc2', Card.Cc2.Caption());
        Observer.Observe('CcSub', Card.CcSub.Caption());
        Observer.Observe('CcSubBlank', Card.CcSubBlank.Caption());
        Observer.Observe('CcNoArea', Card.CcNoArea.Caption());
        Observer.Observe('CcEmpty', Card.CcEmpty.Caption());
        Observer.Observe('CcField', Card.CcField.Caption());
        Observer.Observe('CcLabel', Card.CcLabel.Caption());
        Observer.Observe('NoCapCc3', Card.NoCapCc3.Caption());
        Observer.Observe('NoCapNoArea', Card.NoCapNoArea.Caption());
        Observer.Observe('MPlain', Card.MPlain.Caption());
        Observer.Observe('MCc3', Card.MCc3.Caption());
        Observer.Observe('MNoArea', Card.MNoArea.Caption());
        Observer.Observe('MEmpty', Card.MEmpty.Caption());
        Observer.Observe('MSub', Card.MSub.Caption());
        Observer.Observe('MAdd', Card.MAdd.Caption());
        Observer.Observe('MChg', Card.MChg.Caption());
        Observer.Observe('MBoth', Card.MBoth.Caption());
        Observer.Observe('XPlain', Card.XPlain.Caption());
        Observer.Observe('XCc3', Card.XCc3.Caption());
        Observer.Observe('XSub', Card.XSub.Caption());
        Observer.Observe('XNoArea', Card.XNoArea.Caption());
        Observer.Observe('XEmpty', Card.XEmpty.Caption());
        Observer.Observe('XLabel', Card.XLabel.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap');
        Observer.Expect('Cc3', 'Cc3 literal');
        Observer.Expect('CcEmpty3', '');
        Observer.Expect('Cc2', 'Cc2 amount Excl. VAT');
        Observer.Expect('CcSub', 'SUB sub lang=1036 gl=1036 sublabel');
        Observer.Expect('CcSubBlank', '');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('CcEmpty', 'CcEmpty cap');
        Observer.Expect('CcField', 'Other is XY');
        Observer.Expect('CcLabel', 'Label text');
        Observer.Expect('NoCapCc3', 'NoCap literal');
        Observer.Expect('NoCapNoArea', 'LTCLQ,nocap');
        Observer.Expect('MPlain', 'MPlain modcap');
        Observer.Expect('MCc3', 'MCc3 literal');
        Observer.Expect('MNoArea', 'LTCLQ,mod');
        Observer.Expect('MEmpty', 'MEmpty modcap');
        Observer.Expect('MSub', 'SUB mod lang=1036 gl=1036 sublabel');
        Observer.Expect('MAdd', 'MAdd added');
        Observer.Expect('MChg', 'MChg changed');
        Observer.Expect('MBoth', 'LTCLQ,changed');
        Observer.Expect('XPlain', 'XPlain cap');
        Observer.Expect('XCc3', 'XCc3 literal');
        Observer.Expect('XSub', 'SUB ext lang=1036 gl=1036 sublabel');
        Observer.Expect('XNoArea', 'LTCLQ,ext');
        Observer.Expect('XEmpty', 'XEmpty cap');
        Observer.Expect('XLabel', 'Ext label text');
        Observer.Verify();
    end;

    [Test]
    procedure TestFieldError_1036()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1036);
        asserterror Row.TestField(Plain);
        Observer.Observe('Plain', GetLastErrorText());
        asserterror Row.TestField(Cc3);
        Observer.Observe('Cc3', GetLastErrorText());
        asserterror Row.TestField(CcEmpty3);
        Observer.Observe('CcEmpty3', GetLastErrorText());
        asserterror Row.TestField(CcSub);
        Observer.Observe('CcSub', GetLastErrorText());
        asserterror Row.TestField(CcNoArea);
        Observer.Observe('CcNoArea', GetLastErrorText());
        asserterror Row.TestField(CcLabel);
        Observer.Observe('CcLabel', GetLastErrorText());
        asserterror Row.TestField(MBoth);
        Observer.Observe('MBoth', GetLastErrorText());
        asserterror Row.TestField(XSub);
        Observer.Observe('XSub', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('Plain', 'Plain cap doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('Cc3', 'Cc3 literal doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('CcEmpty3', 'CcEmpty3 cap doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('CcSub', 'SUB sub lang=1036 gl=1036 sublabel doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('CcNoArea', 'LTCLQ,nobody doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('CcLabel', 'Label text doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('MBoth', 'LTCLQ,changed doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Expect('XSub', 'SUB ext lang=1036 gl=1036 sublabel doit avoir une valeur dans LT CapLang Row: CapLang Row No=A. Il ne peut pas être vide ou nul.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Switch_1033_1031_1033()
    var
        Saved: Integer;
    begin
        Init();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        GlobalLanguage(1033);
        Observer.Observe('1 CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('1 CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('1 CcLabel', Row.FieldCaption(CcLabel));
        GlobalLanguage(1031);
        Observer.Observe('2 CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('2 CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('2 CcLabel', Row.FieldCaption(CcLabel));
        GlobalLanguage(1033);
        Observer.Observe('3 CcNoArea', Row.FieldCaption(CcNoArea));
        Observer.Observe('3 CcSub', Row.FieldCaption(CcSub));
        Observer.Observe('3 CcLabel', Row.FieldCaption(CcLabel));
        GlobalLanguage(Saved);
        Observer.Expect('1 CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('1 CcSub', 'SUB sub lang=1033 gl=1033 sublabel');
        Observer.Expect('1 CcLabel', 'Label text');
        Observer.Expect('2 CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('2 CcSub', 'SUB sub lang=1031 gl=1031 sublabel [DE]');
        Observer.Expect('2 CcLabel', 'Label text [DE]');
        Observer.Expect('3 CcNoArea', 'LTCLQ,nobody');
        Observer.Expect('3 CcSub', 'SUB sub lang=1033 gl=1033 sublabel');
        Observer.Expect('3 CcLabel', 'Label text');
        Observer.Verify();
    end;

    local procedure Init()
    begin
        Row.DeleteAll();
        Clear(Row);
        Row."No." := 'A';
        Row."Other Text" := 'XY';
        Row.Insert();
        Commit();
    end;
}
