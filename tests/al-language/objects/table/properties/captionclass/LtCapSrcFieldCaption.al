// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own table 97703; translation units in the de-DE and nl-NL files
// FieldCaption and FieldRef.Caption of a field, by the source of its own caption and the kind of its CaptionClass
// Read under 1033, 1031 (the app has a translation file) and 1036 (it has none). Each assert names its cell:
// Cap_<field>_<language>. FC = FieldCaption, FR = FieldRef.Caption.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97704 "LT CapSrc Field Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Out: Text;

    [Test]
    procedure Field_Caption_OwnCaption_Lang1033()
    begin
        Cap(10, 1033);
        Check('OBS|FC=CPlain cap|FR=CPlain cap', 'Cap_CPlain_1033');
        Cap(11, 1033);
        Check('OBS|FC=CL3 three|FR=CL3 three', 'Cap_CL3_1033');
        Cap(12, 1033);
        Check('OBS|FC=CL3e cap|FR=CL3e cap', 'Cap_CL3e_1033');
        Cap(13, 1033);
        Check('OBS|FC=CLEmpty cap|FR=CLEmpty cap', 'Cap_CLEmpty_1033');
        Cap(14, 1033);
        Check('OBS|FC=CL2 two Excl. VAT|FR=CL2 two Excl. VAT', 'Cap_CL2_1033');
        Cap(15, 1033);
        Check('OBS|FC=answer CLSub 1033|FR=answer CLSub 1033', 'Cap_CLSub_1033');
        Cap(16, 1033);
        Check('OBS|FC=CLSubE cap|FR=CLSubE cap', 'Cap_CLSubE_1033');
        Cap(17, 1033);
        Check('OBS|FC=LTCSQ,CLNone|FR=LTCSQ,CLNone', 'Cap_CLNone_1033');
        Cap(18, 1033);
        Check('OBS|FC=CLText nocomma|FR=CLText nocomma', 'Cap_CLText_1033');
        Cap(19, 1033);
        Check('OBS|FC=CX3 three|FR=CX3 three', 'Cap_CX3_1033');
        Cap(20, 1033);
        Check('OBS|FC=CX3e cap|FR=CX3e cap', 'Cap_CX3e_1033');
        Cap(21, 1033);
        Check('OBS|FC=CXEmpty cap|FR=CXEmpty cap', 'Cap_CXEmpty_1033');
        Cap(22, 1033);
        Check('OBS|FC=CX2 two Excl. VAT|FR=CX2 two Excl. VAT', 'Cap_CX2_1033');
        Cap(23, 1033);
        Check('OBS|FC=answer CXSub 1033|FR=answer CXSub 1033', 'Cap_CXSub_1033');
        Cap(24, 1033);
        Check('OBS|FC=CXSubE cap|FR=CXSubE cap', 'Cap_CXSubE_1033');
        Cap(25, 1033);
        Check('OBS|FC=LTCSQ,CXNone|FR=LTCSQ,CXNone', 'Cap_CXNone_1033');
        Cap(26, 1033);
        Check('OBS|FC=CXText nocomma|FR=CXText nocomma', 'Cap_CXText_1033');
    end;

    [Test]
    procedure Field_Caption_OwnCaption_Lang1031()
    begin
        Cap(10, 1031);
        Check('OBS|FC=CPlain cap [DE]|FR=CPlain cap [DE]', 'Cap_CPlain_1031');
        Cap(11, 1031);
        Check('OBS|FC=CL3 three|FR=CL3 three', 'Cap_CL3_1031');
        Cap(12, 1031);
        Check('OBS|FC=CL3e cap [DE]|FR=CL3e cap [DE]', 'Cap_CL3e_1031');
        Cap(13, 1031);
        Check('OBS|FC=CLEmpty cap [DE]|FR=CLEmpty cap [DE]', 'Cap_CLEmpty_1031');
        Cap(14, 1031);
        Check('OBS|FC=CL2 two Excl. VAT|FR=CL2 two Excl. VAT', 'Cap_CL2_1031');
        Cap(15, 1031);
        Check('OBS|FC=answer CLSub 1031|FR=answer CLSub 1031', 'Cap_CLSub_1031');
        Cap(16, 1031);
        Check('OBS|FC=CLSubE cap [DE]|FR=CLSubE cap [DE]', 'Cap_CLSubE_1031');
        Cap(17, 1031);
        Check('OBS|FC=LTCSQ,CLNone|FR=LTCSQ,CLNone', 'Cap_CLNone_1031');
        Cap(18, 1031);
        Check('OBS|FC=CLText nocomma|FR=CLText nocomma', 'Cap_CLText_1031');
        Cap(19, 1031);
        Check('OBS|FC=CX3 three|FR=CX3 three', 'Cap_CX3_1031');
        Cap(20, 1031);
        Check('OBS|FC=CX3e cap [DE]|FR=CX3e cap [DE]', 'Cap_CX3e_1031');
        Cap(21, 1031);
        Check('OBS|FC=CXEmpty cap [DE]|FR=CXEmpty cap [DE]', 'Cap_CXEmpty_1031');
        Cap(22, 1031);
        Check('OBS|FC=CX2 two Excl. VAT|FR=CX2 two Excl. VAT', 'Cap_CX2_1031');
        Cap(23, 1031);
        Check('OBS|FC=answer CXSub 1031|FR=answer CXSub 1031', 'Cap_CXSub_1031');
        Cap(24, 1031);
        Check('OBS|FC=CXSubE cap [DE]|FR=CXSubE cap [DE]', 'Cap_CXSubE_1031');
        Cap(25, 1031);
        Check('OBS|FC=LTCSQ,CXNone|FR=LTCSQ,CXNone', 'Cap_CXNone_1031');
        Cap(26, 1031);
        Check('OBS|FC=CXText nocomma|FR=CXText nocomma', 'Cap_CXText_1031');
    end;

    [Test]
    procedure Field_Caption_OwnCaption_Lang1036()
    begin
        Cap(10, 1036);
        Check('OBS|FC=CPlain cap|FR=CPlain cap', 'Cap_CPlain_1036');
        Cap(11, 1036);
        Check('OBS|FC=CL3 three|FR=CL3 three', 'Cap_CL3_1036');
        Cap(12, 1036);
        Check('OBS|FC=CL3e cap|FR=CL3e cap', 'Cap_CL3e_1036');
        Cap(13, 1036);
        Check('OBS|FC=CLEmpty cap|FR=CLEmpty cap', 'Cap_CLEmpty_1036');
        Cap(14, 1036);
        Check('OBS|FC=CL2 two Excl. VAT|FR=CL2 two Excl. VAT', 'Cap_CL2_1036');
        Cap(15, 1036);
        Check('OBS|FC=answer CLSub 1036|FR=answer CLSub 1036', 'Cap_CLSub_1036');
        Cap(16, 1036);
        Check('OBS|FC=CLSubE cap|FR=CLSubE cap', 'Cap_CLSubE_1036');
        Cap(17, 1036);
        Check('OBS|FC=LTCSQ,CLNone|FR=LTCSQ,CLNone', 'Cap_CLNone_1036');
        Cap(18, 1036);
        Check('OBS|FC=CLText nocomma|FR=CLText nocomma', 'Cap_CLText_1036');
        Cap(19, 1036);
        Check('OBS|FC=CX3 three|FR=CX3 three', 'Cap_CX3_1036');
        Cap(20, 1036);
        Check('OBS|FC=CX3e cap|FR=CX3e cap', 'Cap_CX3e_1036');
        Cap(21, 1036);
        Check('OBS|FC=CXEmpty cap|FR=CXEmpty cap', 'Cap_CXEmpty_1036');
        Cap(22, 1036);
        Check('OBS|FC=CX2 two Excl. VAT|FR=CX2 two Excl. VAT', 'Cap_CX2_1036');
        Cap(23, 1036);
        Check('OBS|FC=answer CXSub 1036|FR=answer CXSub 1036', 'Cap_CXSub_1036');
        Cap(24, 1036);
        Check('OBS|FC=CXSubE cap|FR=CXSubE cap', 'Cap_CXSubE_1036');
        Cap(25, 1036);
        Check('OBS|FC=LTCSQ,CXNone|FR=LTCSQ,CXNone', 'Cap_CXNone_1036');
        Cap(26, 1036);
        Check('OBS|FC=CXText nocomma|FR=CXText nocomma', 'Cap_CXText_1036');
    end;

    [Test]
    procedure Field_Caption_CaptionML_Lang1033()
    begin
        Cap(27, 1033);
        Check('OBS|FC=MPlain enu|FR=MPlain enu', 'Cap_MPlain_1033');
        Cap(28, 1033);
        Check('OBS|FC=ML3 three|FR=ML3 three', 'Cap_ML3_1033');
        Cap(29, 1033);
        Check('OBS|FC=ML3e enu|FR=ML3e enu', 'Cap_ML3e_1033');
        Cap(30, 1033);
        Check('OBS|FC=MLEmpty enu|FR=MLEmpty enu', 'Cap_MLEmpty_1033');
        Cap(31, 1033);
        Check('OBS|FC=ML2 two Excl. VAT|FR=ML2 two Excl. VAT', 'Cap_ML2_1033');
        Cap(32, 1033);
        Check('OBS|FC=answer MLSub 1033|FR=answer MLSub 1033', 'Cap_MLSub_1033');
        Cap(33, 1033);
        Check('OBS|FC=MLSubE enu|FR=MLSubE enu', 'Cap_MLSubE_1033');
        Cap(34, 1033);
        Check('OBS|FC=LTCSQ,MLNone|FR=LTCSQ,MLNone', 'Cap_MLNone_1033');
        Cap(35, 1033);
        Check('OBS|FC=MLText nocomma|FR=MLText nocomma', 'Cap_MLText_1033');
        Cap(36, 1033);
        Check('OBS|FC=MX3 three|FR=MX3 three', 'Cap_MX3_1033');
        Cap(37, 1033);
        Check('OBS|FC=MX3e enu|FR=MX3e enu', 'Cap_MX3e_1033');
        Cap(38, 1033);
        Check('OBS|FC=MXEmpty enu|FR=MXEmpty enu', 'Cap_MXEmpty_1033');
        Cap(39, 1033);
        Check('OBS|FC=MX2 two Excl. VAT|FR=MX2 two Excl. VAT', 'Cap_MX2_1033');
        Cap(40, 1033);
        Check('OBS|FC=answer MXSub 1033|FR=answer MXSub 1033', 'Cap_MXSub_1033');
        Cap(41, 1033);
        Check('OBS|FC=MXSubE enu|FR=MXSubE enu', 'Cap_MXSubE_1033');
        Cap(42, 1033);
        Check('OBS|FC=LTCSQ,MXNone|FR=LTCSQ,MXNone', 'Cap_MXNone_1033');
        Cap(43, 1033);
        Check('OBS|FC=MXText nocomma|FR=MXText nocomma', 'Cap_MXText_1033');
    end;

    [Test]
    procedure Field_Caption_CaptionML_Lang1031()
    begin
        Cap(27, 1031);
        Check('OBS|FC=MPlain deu|FR=MPlain deu', 'Cap_MPlain_1031');
        Cap(28, 1031);
        Check('OBS|FC=ML3 three|FR=ML3 three', 'Cap_ML3_1031');
        Cap(29, 1031);
        Check('OBS|FC=ML3e deu|FR=ML3e deu', 'Cap_ML3e_1031');
        Cap(30, 1031);
        Check('OBS|FC=MLEmpty deu|FR=MLEmpty deu', 'Cap_MLEmpty_1031');
        Cap(31, 1031);
        Check('OBS|FC=ML2 two Excl. VAT|FR=ML2 two Excl. VAT', 'Cap_ML2_1031');
        Cap(32, 1031);
        Check('OBS|FC=answer MLSub 1031|FR=answer MLSub 1031', 'Cap_MLSub_1031');
        Cap(33, 1031);
        Check('OBS|FC=MLSubE deu|FR=MLSubE deu', 'Cap_MLSubE_1031');
        Cap(34, 1031);
        Check('OBS|FC=LTCSQ,MLNone|FR=LTCSQ,MLNone', 'Cap_MLNone_1031');
        Cap(35, 1031);
        Check('OBS|FC=MLText nocomma|FR=MLText nocomma', 'Cap_MLText_1031');
        Cap(36, 1031);
        Check('OBS|FC=MX3 three|FR=MX3 three', 'Cap_MX3_1031');
        Cap(37, 1031);
        Check('OBS|FC=MX3e deu|FR=MX3e deu', 'Cap_MX3e_1031');
        Cap(38, 1031);
        Check('OBS|FC=MXEmpty deu|FR=MXEmpty deu', 'Cap_MXEmpty_1031');
        Cap(39, 1031);
        Check('OBS|FC=MX2 two Excl. VAT|FR=MX2 two Excl. VAT', 'Cap_MX2_1031');
        Cap(40, 1031);
        Check('OBS|FC=answer MXSub 1031|FR=answer MXSub 1031', 'Cap_MXSub_1031');
        Cap(41, 1031);
        Check('OBS|FC=MXSubE deu|FR=MXSubE deu', 'Cap_MXSubE_1031');
        Cap(42, 1031);
        Check('OBS|FC=LTCSQ,MXNone|FR=LTCSQ,MXNone', 'Cap_MXNone_1031');
        Cap(43, 1031);
        Check('OBS|FC=MXText nocomma|FR=MXText nocomma', 'Cap_MXText_1031');
    end;

    [Test]
    procedure Field_Caption_CaptionML_Lang1036()
    begin
        Cap(27, 1036);
        Check('OBS|FC=MPlain enu|FR=MPlain enu', 'Cap_MPlain_1036');
        Cap(28, 1036);
        Check('OBS|FC=ML3 three|FR=ML3 three', 'Cap_ML3_1036');
        Cap(29, 1036);
        Check('OBS|FC=ML3e enu|FR=ML3e enu', 'Cap_ML3e_1036');
        Cap(30, 1036);
        Check('OBS|FC=MLEmpty enu|FR=MLEmpty enu', 'Cap_MLEmpty_1036');
        Cap(31, 1036);
        Check('OBS|FC=ML2 two Excl. VAT|FR=ML2 two Excl. VAT', 'Cap_ML2_1036');
        Cap(32, 1036);
        Check('OBS|FC=answer MLSub 1036|FR=answer MLSub 1036', 'Cap_MLSub_1036');
        Cap(33, 1036);
        Check('OBS|FC=MLSubE enu|FR=MLSubE enu', 'Cap_MLSubE_1036');
        Cap(34, 1036);
        Check('OBS|FC=LTCSQ,MLNone|FR=LTCSQ,MLNone', 'Cap_MLNone_1036');
        Cap(35, 1036);
        Check('OBS|FC=MLText nocomma|FR=MLText nocomma', 'Cap_MLText_1036');
        Cap(36, 1036);
        Check('OBS|FC=MX3 three|FR=MX3 three', 'Cap_MX3_1036');
        Cap(37, 1036);
        Check('OBS|FC=MX3e enu|FR=MX3e enu', 'Cap_MX3e_1036');
        Cap(38, 1036);
        Check('OBS|FC=MXEmpty enu|FR=MXEmpty enu', 'Cap_MXEmpty_1036');
        Cap(39, 1036);
        Check('OBS|FC=MX2 two Excl. VAT|FR=MX2 two Excl. VAT', 'Cap_MX2_1036');
        Cap(40, 1036);
        Check('OBS|FC=answer MXSub 1036|FR=answer MXSub 1036', 'Cap_MXSub_1036');
        Cap(41, 1036);
        Check('OBS|FC=MXSubE enu|FR=MXSubE enu', 'Cap_MXSubE_1036');
        Cap(42, 1036);
        Check('OBS|FC=LTCSQ,MXNone|FR=LTCSQ,MXNone', 'Cap_MXNone_1036');
        Cap(43, 1036);
        Check('OBS|FC=MXText nocomma|FR=MXText nocomma', 'Cap_MXText_1036');
    end;

    [Test]
    procedure Field_Caption_NoCaption_Lang1033()
    begin
        Cap(44, 1033);
        Check('OBS|FC=NPlain|FR=NPlain', 'Cap_NPlain_1033');
        Cap(45, 1033);
        Check('OBS|FC=NL3e|FR=NL3e', 'Cap_NL3e_1033');
        Cap(46, 1033);
        Check('OBS|FC=NLEmpty|FR=NLEmpty', 'Cap_NLEmpty_1033');
        Cap(47, 1033);
        Check('OBS|FC=NLSubE|FR=NLSubE', 'Cap_NLSubE_1033');
        Cap(48, 1033);
        Check('OBS|FC=NX3e|FR=NX3e', 'Cap_NX3e_1033');
        Cap(49, 1033);
        Check('OBS|FC=NXEmpty|FR=NXEmpty', 'Cap_NXEmpty_1033');
        Cap(50, 1033);
        Check('OBS|FC=NXSubE|FR=NXSubE', 'Cap_NXSubE_1033');
    end;

    [Test]
    procedure Field_Caption_NoCaption_Lang1031()
    begin
        Cap(44, 1031);
        Check('OBS|FC=NPlain [DE]|FR=NPlain [DE]', 'Cap_NPlain_1031');
        Cap(45, 1031);
        Check('OBS|FC=NL3e [DE]|FR=NL3e [DE]', 'Cap_NL3e_1031');
        Cap(46, 1031);
        Check('OBS|FC=NLEmpty [DE]|FR=NLEmpty [DE]', 'Cap_NLEmpty_1031');
        Cap(47, 1031);
        Check('OBS|FC=NLSubE [DE]|FR=NLSubE [DE]', 'Cap_NLSubE_1031');
        Cap(48, 1031);
        Check('OBS|FC=NX3e [DE]|FR=NX3e [DE]', 'Cap_NX3e_1031');
        Cap(49, 1031);
        Check('OBS|FC=NXEmpty [DE]|FR=NXEmpty [DE]', 'Cap_NXEmpty_1031');
        Cap(50, 1031);
        Check('OBS|FC=NXSubE [DE]|FR=NXSubE [DE]', 'Cap_NXSubE_1031');
    end;

    [Test]
    procedure Field_Caption_NoCaption_Lang1036()
    begin
        Cap(44, 1036);
        Check('OBS|FC=NPlain|FR=NPlain', 'Cap_NPlain_1036');
        Cap(45, 1036);
        Check('OBS|FC=NL3e|FR=NL3e', 'Cap_NL3e_1036');
        Cap(46, 1036);
        Check('OBS|FC=NLEmpty|FR=NLEmpty', 'Cap_NLEmpty_1036');
        Cap(47, 1036);
        Check('OBS|FC=NLSubE|FR=NLSubE', 'Cap_NLSubE_1036');
        Cap(48, 1036);
        Check('OBS|FC=NX3e|FR=NX3e', 'Cap_NX3e_1036');
        Cap(49, 1036);
        Check('OBS|FC=NXEmpty|FR=NXEmpty', 'Cap_NXEmpty_1036');
        Cap(50, 1036);
        Check('OBS|FC=NXSubE|FR=NXSubE', 'Cap_NXSubE_1036');
    end;

    local procedure Cap(No: Integer; L: Integer)
    var
        R: Record "LT CapSrc Row";
        RecRef: RecordRef;
    begin
        Init();
        R.FindFirst();
        RecRef.GetTable(R);
        GlobalLanguage(L);
        Out := 'OBS|FC=' + FC(R, No) + '|FR=' + RecRef.Field(No).Caption();
        GlobalLanguage(1033);
    end;

    local procedure FC(var R: Record "LT CapSrc Row"; No: Integer): Text
    begin
        case No of
            10:
                exit(R.FieldCaption(CPlain));
            11:
                exit(R.FieldCaption(CL3));
            12:
                exit(R.FieldCaption(CL3e));
            13:
                exit(R.FieldCaption(CLEmpty));
            14:
                exit(R.FieldCaption(CL2));
            15:
                exit(R.FieldCaption(CLSub));
            16:
                exit(R.FieldCaption(CLSubE));
            17:
                exit(R.FieldCaption(CLNone));
            18:
                exit(R.FieldCaption(CLText));
            19:
                exit(R.FieldCaption(CX3));
            20:
                exit(R.FieldCaption(CX3e));
            21:
                exit(R.FieldCaption(CXEmpty));
            22:
                exit(R.FieldCaption(CX2));
            23:
                exit(R.FieldCaption(CXSub));
            24:
                exit(R.FieldCaption(CXSubE));
            25:
                exit(R.FieldCaption(CXNone));
            26:
                exit(R.FieldCaption(CXText));
            27:
                exit(R.FieldCaption(MPlain));
            28:
                exit(R.FieldCaption(ML3));
            29:
                exit(R.FieldCaption(ML3e));
            30:
                exit(R.FieldCaption(MLEmpty));
            31:
                exit(R.FieldCaption(ML2));
            32:
                exit(R.FieldCaption(MLSub));
            33:
                exit(R.FieldCaption(MLSubE));
            34:
                exit(R.FieldCaption(MLNone));
            35:
                exit(R.FieldCaption(MLText));
            36:
                exit(R.FieldCaption(MX3));
            37:
                exit(R.FieldCaption(MX3e));
            38:
                exit(R.FieldCaption(MXEmpty));
            39:
                exit(R.FieldCaption(MX2));
            40:
                exit(R.FieldCaption(MXSub));
            41:
                exit(R.FieldCaption(MXSubE));
            42:
                exit(R.FieldCaption(MXNone));
            43:
                exit(R.FieldCaption(MXText));
            44:
                exit(R.FieldCaption(NPlain));
            45:
                exit(R.FieldCaption(NL3e));
            46:
                exit(R.FieldCaption(NLEmpty));
            47:
                exit(R.FieldCaption(NLSubE));
            48:
                exit(R.FieldCaption(NX3e));
            49:
                exit(R.FieldCaption(NXEmpty));
            50:
                exit(R.FieldCaption(NXSubE));
        end;
    end;

    local procedure Init()
    var
        R: Record "LT CapSrc Row";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
        R."No." := 'A';
        R.Insert();
        Commit();
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
