// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own table 97725, its card page; translation units in the de-DE, nl-NL, da-DK and en-GB files (none for fields ending in N)
// A field's own caption (Caption, CaptionML, none; with and without `CaptionClass = '3,'`) by session language
// Languages 1033, 1031, 1036 (no file), 1030, 1043, 2057, 2055 (de-CH) and 3079 (de-AT).
// Each assert names its cell: Lang_<field>_<language>. FC = FieldCaption, FR = FieldRef.Caption, PG = TestPage field.
// local object: the caption properties of each field are what the tests check.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

table 97725 "LT CapPg Lang"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; CapU; Code[20]) { Caption = 'CapU cap'; }
        field(11; CapN; Code[20]) { Caption = 'CapN cap'; }
        field(12; NoneU; Code[20]) {  }
        field(13; NoneN; Code[20]) {  }
        field(14; MlTwo; Code[20]) { CaptionML = ENU = 'MlTwo enu', DEU = 'MlTwo deu'; }
        field(15; MlAll; Code[20]) { CaptionML = ENU = 'MlAll enu', DEU = 'MlAll deu', DAN = 'MlAll dan', NLD = 'MlAll nld', ENG = 'MlAll eng', DES = 'MlAll des', DEA = 'MlAll dea', FRA = 'MlAll fra'; }
        field(16; MlDeu; Code[20]) { CaptionML = DEU = 'MlDeu deu'; }
        field(17; CapU3; Code[20]) { Caption = 'CapU3 cap'; CaptionClass = '3,'; }
        field(18; NoneU3; Code[20]) { CaptionClass = '3,'; }
        field(19; None3N; Code[20]) { CaptionClass = '3,'; }
        field(20; MlTwo3; Code[20]) { CaptionML = ENU = 'MlTwo3 enu', DEU = 'MlTwo3 deu'; CaptionClass = '3,'; }
        field(21; MlAll3; Code[20]) { CaptionML = ENU = 'MlAll3 enu', DEU = 'MlAll3 deu', DAN = 'MlAll3 dan', NLD = 'MlAll3 nld', ENG = 'MlAll3 eng', DES = 'MlAll3 des', DEA = 'MlAll3 dea', FRA = 'MlAll3 fra'; CaptionClass = '3,'; }
    }
}

page 97752 "LT CapPg Lang Card"
{
    PageType = Card;
    SourceTable = "LT CapPg Lang";
    Caption = 'CapPg Lang Card';

    layout
    {
        area(Content)
        {
            field(CapU; Rec.CapU) { ApplicationArea = All; }
            field(CapN; Rec.CapN) { ApplicationArea = All; }
            field(NoneU; Rec.NoneU) { ApplicationArea = All; }
            field(NoneN; Rec.NoneN) { ApplicationArea = All; }
            field(MlTwo; Rec.MlTwo) { ApplicationArea = All; }
            field(MlAll; Rec.MlAll) { ApplicationArea = All; }
            field(MlDeu; Rec.MlDeu) { ApplicationArea = All; }
            field(CapU3; Rec.CapU3) { ApplicationArea = All; }
            field(NoneU3; Rec.NoneU3) { ApplicationArea = All; }
            field(None3N; Rec.None3N) { ApplicationArea = All; }
            field(MlTwo3; Rec.MlTwo3) { ApplicationArea = All; }
            field(MlAll3; Rec.MlAll3) { ApplicationArea = All; }
        }
    }
}

codeunit 97727 "LT CapPg Field Own Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Out: Text;

    [Test]
    procedure Field_Caption_OwnSources_Lang1033()
    begin
        OpenInLang(10, 1033);
        Check('OBS|FC=CapU cap|FR=CapU cap|PG=CapU cap', 'Lang_CapU_1033');
        OpenInLang(11, 1033);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_1033');
        OpenInLang(12, 1033);
        Check('OBS|FC=NoneU|FR=NoneU|PG=NoneU', 'Lang_NoneU_1033');
        OpenInLang(13, 1033);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_1033');
        OpenInLang(14, 1033);
        Check('OBS|FC=MlTwo enu|FR=MlTwo enu|PG=MlTwo enu', 'Lang_MlTwo_1033');
        OpenInLang(15, 1033);
        Check('OBS|FC=MlAll enu|FR=MlAll enu|PG=MlAll enu', 'Lang_MlAll_1033');
        OpenInLang(16, 1033);
        Check('OBS|FC=MlDeu|FR=MlDeu|PG=MlDeu', 'Lang_MlDeu_1033');
        OpenInLang(17, 1033);
        Check('OBS|FC=CapU3 cap|FR=CapU3 cap|PG=', 'Lang_CapU3_1033');
        OpenInLang(18, 1033);
        Check('OBS|FC=NoneU3|FR=NoneU3|PG=', 'Lang_NoneU3_1033');
        OpenInLang(19, 1033);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_1033');
        OpenInLang(20, 1033);
        Check('OBS|FC=MlTwo3 enu|FR=MlTwo3 enu|PG=', 'Lang_MlTwo3_1033');
        OpenInLang(21, 1033);
        Check('OBS|FC=MlAll3 enu|FR=MlAll3 enu|PG=', 'Lang_MlAll3_1033');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang1031()
    begin
        OpenInLang(10, 1031);
        Check('OBS|FC=CapU cap [DE]|FR=CapU cap [DE]|PG=CapU cap [DE]', 'Lang_CapU_1031');
        OpenInLang(11, 1031);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_1031');
        OpenInLang(12, 1031);
        Check('OBS|FC=NoneU [DE]|FR=NoneU [DE]|PG=NoneU [DE]', 'Lang_NoneU_1031');
        OpenInLang(13, 1031);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_1031');
        OpenInLang(14, 1031);
        Check('OBS|FC=MlTwo deu|FR=MlTwo deu|PG=MlTwo deu', 'Lang_MlTwo_1031');
        OpenInLang(15, 1031);
        Check('OBS|FC=MlAll deu|FR=MlAll deu|PG=MlAll deu', 'Lang_MlAll_1031');
        OpenInLang(16, 1031);
        Check('OBS|FC=MlDeu deu|FR=MlDeu deu|PG=MlDeu deu', 'Lang_MlDeu_1031');
        OpenInLang(17, 1031);
        Check('OBS|FC=CapU3 cap [DE]|FR=CapU3 cap [DE]|PG=', 'Lang_CapU3_1031');
        OpenInLang(18, 1031);
        Check('OBS|FC=NoneU3 [DE]|FR=NoneU3 [DE]|PG=', 'Lang_NoneU3_1031');
        OpenInLang(19, 1031);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_1031');
        OpenInLang(20, 1031);
        Check('OBS|FC=MlTwo3 deu|FR=MlTwo3 deu|PG=', 'Lang_MlTwo3_1031');
        OpenInLang(21, 1031);
        Check('OBS|FC=MlAll3 deu|FR=MlAll3 deu|PG=', 'Lang_MlAll3_1031');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang1036()
    begin
        OpenInLang(10, 1036);
        Check('OBS|FC=CapU cap|FR=CapU cap|PG=CapU cap', 'Lang_CapU_1036');
        OpenInLang(11, 1036);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_1036');
        OpenInLang(12, 1036);
        Check('OBS|FC=NoneU|FR=NoneU|PG=NoneU', 'Lang_NoneU_1036');
        OpenInLang(13, 1036);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_1036');
        OpenInLang(14, 1036);
        Check('OBS|FC=MlTwo enu|FR=MlTwo enu|PG=MlTwo enu', 'Lang_MlTwo_1036');
        OpenInLang(15, 1036);
        Check('OBS|FC=MlAll fra|FR=MlAll fra|PG=MlAll fra', 'Lang_MlAll_1036');
        OpenInLang(16, 1036);
        Check('OBS|FC=MlDeu|FR=MlDeu|PG=MlDeu', 'Lang_MlDeu_1036');
        OpenInLang(17, 1036);
        Check('OBS|FC=CapU3 cap|FR=CapU3 cap|PG=', 'Lang_CapU3_1036');
        OpenInLang(18, 1036);
        Check('OBS|FC=NoneU3|FR=NoneU3|PG=', 'Lang_NoneU3_1036');
        OpenInLang(19, 1036);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_1036');
        OpenInLang(20, 1036);
        Check('OBS|FC=MlTwo3 enu|FR=MlTwo3 enu|PG=', 'Lang_MlTwo3_1036');
        OpenInLang(21, 1036);
        Check('OBS|FC=MlAll3 fra|FR=MlAll3 fra|PG=', 'Lang_MlAll3_1036');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang1030()
    begin
        OpenInLang(10, 1030);
        Check('OBS|FC=CapU cap [DK]|FR=CapU cap [DK]|PG=CapU cap [DK]', 'Lang_CapU_1030');
        OpenInLang(11, 1030);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_1030');
        OpenInLang(12, 1030);
        Check('OBS|FC=NoneU [DK]|FR=NoneU [DK]|PG=NoneU [DK]', 'Lang_NoneU_1030');
        OpenInLang(13, 1030);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_1030');
        OpenInLang(14, 1030);
        Check('OBS|FC=MlTwo enu|FR=MlTwo enu|PG=MlTwo enu', 'Lang_MlTwo_1030');
        OpenInLang(15, 1030);
        Check('OBS|FC=MlAll dan|FR=MlAll dan|PG=MlAll dan', 'Lang_MlAll_1030');
        OpenInLang(16, 1030);
        Check('OBS|FC=MlDeu|FR=MlDeu|PG=MlDeu', 'Lang_MlDeu_1030');
        OpenInLang(17, 1030);
        Check('OBS|FC=CapU3 cap [DK]|FR=CapU3 cap [DK]|PG=', 'Lang_CapU3_1030');
        OpenInLang(18, 1030);
        Check('OBS|FC=NoneU3 [DK]|FR=NoneU3 [DK]|PG=', 'Lang_NoneU3_1030');
        OpenInLang(19, 1030);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_1030');
        OpenInLang(20, 1030);
        Check('OBS|FC=MlTwo3 enu|FR=MlTwo3 enu|PG=', 'Lang_MlTwo3_1030');
        OpenInLang(21, 1030);
        Check('OBS|FC=MlAll3 dan|FR=MlAll3 dan|PG=', 'Lang_MlAll3_1030');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang1043()
    begin
        OpenInLang(10, 1043);
        Check('OBS|FC=CapU cap [NL]|FR=CapU cap [NL]|PG=CapU cap [NL]', 'Lang_CapU_1043');
        OpenInLang(11, 1043);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_1043');
        OpenInLang(12, 1043);
        Check('OBS|FC=NoneU [NL]|FR=NoneU [NL]|PG=NoneU [NL]', 'Lang_NoneU_1043');
        OpenInLang(13, 1043);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_1043');
        OpenInLang(14, 1043);
        Check('OBS|FC=MlTwo enu|FR=MlTwo enu|PG=MlTwo enu', 'Lang_MlTwo_1043');
        OpenInLang(15, 1043);
        Check('OBS|FC=MlAll nld|FR=MlAll nld|PG=MlAll nld', 'Lang_MlAll_1043');
        OpenInLang(16, 1043);
        Check('OBS|FC=MlDeu|FR=MlDeu|PG=MlDeu', 'Lang_MlDeu_1043');
        OpenInLang(17, 1043);
        Check('OBS|FC=CapU3 cap [NL]|FR=CapU3 cap [NL]|PG=', 'Lang_CapU3_1043');
        OpenInLang(18, 1043);
        Check('OBS|FC=NoneU3 [NL]|FR=NoneU3 [NL]|PG=', 'Lang_NoneU3_1043');
        OpenInLang(19, 1043);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_1043');
        OpenInLang(20, 1043);
        Check('OBS|FC=MlTwo3 enu|FR=MlTwo3 enu|PG=', 'Lang_MlTwo3_1043');
        OpenInLang(21, 1043);
        Check('OBS|FC=MlAll3 nld|FR=MlAll3 nld|PG=', 'Lang_MlAll3_1043');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang2057()
    begin
        OpenInLang(10, 2057);
        Check('OBS|FC=CapU cap [GB]|FR=CapU cap [GB]|PG=CapU cap [GB]', 'Lang_CapU_2057');
        OpenInLang(11, 2057);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_2057');
        OpenInLang(12, 2057);
        Check('OBS|FC=NoneU [GB]|FR=NoneU [GB]|PG=NoneU [GB]', 'Lang_NoneU_2057');
        OpenInLang(13, 2057);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_2057');
        OpenInLang(14, 2057);
        Check('OBS|FC=MlTwo enu|FR=MlTwo enu|PG=MlTwo enu', 'Lang_MlTwo_2057');
        OpenInLang(15, 2057);
        Check('OBS|FC=MlAll eng|FR=MlAll eng|PG=MlAll eng', 'Lang_MlAll_2057');
        OpenInLang(16, 2057);
        Check('OBS|FC=MlDeu|FR=MlDeu|PG=MlDeu', 'Lang_MlDeu_2057');
        OpenInLang(17, 2057);
        Check('OBS|FC=CapU3 cap [GB]|FR=CapU3 cap [GB]|PG=', 'Lang_CapU3_2057');
        OpenInLang(18, 2057);
        Check('OBS|FC=NoneU3 [GB]|FR=NoneU3 [GB]|PG=', 'Lang_NoneU3_2057');
        OpenInLang(19, 2057);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_2057');
        OpenInLang(20, 2057);
        Check('OBS|FC=MlTwo3 enu|FR=MlTwo3 enu|PG=', 'Lang_MlTwo3_2057');
        OpenInLang(21, 2057);
        Check('OBS|FC=MlAll3 eng|FR=MlAll3 eng|PG=', 'Lang_MlAll3_2057');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang2055()
    begin
        OpenInLang(10, 2055);
        Check('OBS|FC=CapU cap [DE]|FR=CapU cap [DE]|PG=CapU cap [DE]', 'Lang_CapU_2055');
        OpenInLang(11, 2055);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_2055');
        OpenInLang(12, 2055);
        Check('OBS|FC=NoneU [DE]|FR=NoneU [DE]|PG=NoneU [DE]', 'Lang_NoneU_2055');
        OpenInLang(13, 2055);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_2055');
        OpenInLang(14, 2055);
        Check('OBS|FC=MlTwo deu|FR=MlTwo deu|PG=MlTwo deu', 'Lang_MlTwo_2055');
        OpenInLang(15, 2055);
        Check('OBS|FC=MlAll des|FR=MlAll des|PG=MlAll des', 'Lang_MlAll_2055');
        OpenInLang(16, 2055);
        Check('OBS|FC=MlDeu deu|FR=MlDeu deu|PG=MlDeu deu', 'Lang_MlDeu_2055');
        OpenInLang(17, 2055);
        Check('OBS|FC=CapU3 cap [DE]|FR=CapU3 cap [DE]|PG=', 'Lang_CapU3_2055');
        OpenInLang(18, 2055);
        Check('OBS|FC=NoneU3 [DE]|FR=NoneU3 [DE]|PG=', 'Lang_NoneU3_2055');
        OpenInLang(19, 2055);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_2055');
        OpenInLang(20, 2055);
        Check('OBS|FC=MlTwo3 deu|FR=MlTwo3 deu|PG=', 'Lang_MlTwo3_2055');
        OpenInLang(21, 2055);
        Check('OBS|FC=MlAll3 des|FR=MlAll3 des|PG=', 'Lang_MlAll3_2055');
    end;

    [Test]
    procedure Field_Caption_OwnSources_Lang3079()
    begin
        OpenInLang(10, 3079);
        Check('OBS|FC=CapU cap [DE]|FR=CapU cap [DE]|PG=CapU cap [DE]', 'Lang_CapU_3079');
        OpenInLang(11, 3079);
        Check('OBS|FC=CapN cap|FR=CapN cap|PG=CapN cap', 'Lang_CapN_3079');
        OpenInLang(12, 3079);
        Check('OBS|FC=NoneU [DE]|FR=NoneU [DE]|PG=NoneU [DE]', 'Lang_NoneU_3079');
        OpenInLang(13, 3079);
        Check('OBS|FC=NoneN|FR=NoneN|PG=NoneN', 'Lang_NoneN_3079');
        OpenInLang(14, 3079);
        Check('OBS|FC=MlTwo deu|FR=MlTwo deu|PG=MlTwo deu', 'Lang_MlTwo_3079');
        OpenInLang(15, 3079);
        Check('OBS|FC=MlAll dea|FR=MlAll dea|PG=MlAll dea', 'Lang_MlAll_3079');
        OpenInLang(16, 3079);
        Check('OBS|FC=MlDeu deu|FR=MlDeu deu|PG=MlDeu deu', 'Lang_MlDeu_3079');
        OpenInLang(17, 3079);
        Check('OBS|FC=CapU3 cap [DE]|FR=CapU3 cap [DE]|PG=', 'Lang_CapU3_3079');
        OpenInLang(18, 3079);
        Check('OBS|FC=NoneU3 [DE]|FR=NoneU3 [DE]|PG=', 'Lang_NoneU3_3079');
        OpenInLang(19, 3079);
        Check('OBS|FC=None3N|FR=None3N|PG=', 'Lang_None3N_3079');
        OpenInLang(20, 3079);
        Check('OBS|FC=MlTwo3 deu|FR=MlTwo3 deu|PG=', 'Lang_MlTwo3_3079');
        OpenInLang(21, 3079);
        Check('OBS|FC=MlAll3 dea|FR=MlAll3 dea|PG=', 'Lang_MlAll3_3079');
    end;

    local procedure OpenInLang(No: Integer; L: Integer)
    var
        G: Record "LT CapPg Lang";
        P: TestPage "LT CapPg Lang Card";
        RecRef: RecordRef;
    begin
        Init();
        G.FindFirst();
        RecRef.GetTable(G);
        GlobalLanguage(L);
        case No of
            10:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(CapU) + '|FR=' + RecRef.Field(10).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.CapU.Caption();
                    P.Close();
                end;
            11:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(CapN) + '|FR=' + RecRef.Field(11).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.CapN.Caption();
                    P.Close();
                end;
            12:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(NoneU) + '|FR=' + RecRef.Field(12).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.NoneU.Caption();
                    P.Close();
                end;
            13:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(NoneN) + '|FR=' + RecRef.Field(13).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.NoneN.Caption();
                    P.Close();
                end;
            14:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(MlTwo) + '|FR=' + RecRef.Field(14).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.MlTwo.Caption();
                    P.Close();
                end;
            15:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(MlAll) + '|FR=' + RecRef.Field(15).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.MlAll.Caption();
                    P.Close();
                end;
            16:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(MlDeu) + '|FR=' + RecRef.Field(16).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.MlDeu.Caption();
                    P.Close();
                end;
            17:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(CapU3) + '|FR=' + RecRef.Field(17).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.CapU3.Caption();
                    P.Close();
                end;
            18:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(NoneU3) + '|FR=' + RecRef.Field(18).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.NoneU3.Caption();
                    P.Close();
                end;
            19:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(None3N) + '|FR=' + RecRef.Field(19).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.None3N.Caption();
                    P.Close();
                end;
            20:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(MlTwo3) + '|FR=' + RecRef.Field(20).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.MlTwo3.Caption();
                    P.Close();
                end;
            21:
                begin
                    Out := 'OBS|FC=' + G.FieldCaption(MlAll3) + '|FR=' + RecRef.Field(21).Caption();
                    P.OpenView();
                    Out += '|PG=' + P.MlAll3.Caption();
                    P.Close();
                end;
        end;
        GlobalLanguage(1033);
    end;

    local procedure Init()
    var
        G: Record "LT CapPg Lang";
    begin
        GlobalLanguage(1033);
        G.DeleteAll();
        G."No." := 'A';
        G.Insert();
        Commit();
        SelectLatestVersion();
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
