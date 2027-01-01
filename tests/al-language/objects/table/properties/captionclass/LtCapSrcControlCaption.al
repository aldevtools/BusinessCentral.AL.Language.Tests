// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own page 97710 over table 97703; translation units in the de-DE and nl-NL files
// TestPage field Caption() of a page field control without a Caption of its own
// The page is opened under one language and read under the same or another one (En 1033, De 1031, Fr 1036).
// Each assert names its cell: Page_<control>_<open language>_<read language>.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97706 "LT CapSrc Control Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Out: Text;

    [Test]
    procedure TestPageField_Caption_FieldSource_OpenEn_ReadEn()
    begin
        Ctl(0, 1033, 1033);
        Check('OBS|PG=CPlain cap', 'Page_DCPlain_1033_1033');
        Ctl(1, 1033, 1033);
        Check('OBS|PG=CL3 three', 'Page_DCL3_1033_1033');
        Ctl(2, 1033, 1033);
        Check('OBS|PG=', 'Page_DCL3e_1033_1033');
        Ctl(3, 1033, 1033);
        Check('OBS|PG=CLEmpty cap', 'Page_DCLEmpty_1033_1033');
        Ctl(4, 1033, 1033);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_DCL2_1033_1033');
        Ctl(5, 1033, 1033);
        Check('OBS|PG=answer CLSub 1033', 'Page_DCLSub_1033_1033');
        Ctl(6, 1033, 1033);
        Check('OBS|PG=', 'Page_DCLSubE_1033_1033');
        Ctl(7, 1033, 1033);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_DCLNone_1033_1033');
        Ctl(8, 1033, 1033);
        Check('OBS|PG=CLText nocomma', 'Page_DCLText_1033_1033');
        Ctl(9, 1033, 1033);
        Check('OBS|PG=CX3 three', 'Page_DCX3_1033_1033');
        Ctl(10, 1033, 1033);
        Check('OBS|PG=', 'Page_DCX3e_1033_1033');
        Ctl(11, 1033, 1033);
        Check('OBS|PG=', 'Page_DCXEmpty_1033_1033');
        Ctl(12, 1033, 1033);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_DCX2_1033_1033');
        Ctl(13, 1033, 1033);
        Check('OBS|PG=answer CXSub 1033', 'Page_DCXSub_1033_1033');
        Ctl(14, 1033, 1033);
        Check('OBS|PG=', 'Page_DCXSubE_1033_1033');
        Ctl(15, 1033, 1033);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_DCXNone_1033_1033');
        Ctl(16, 1033, 1033);
        Check('OBS|PG=CXText nocomma', 'Page_DCXText_1033_1033');
        Ctl(17, 1033, 1033);
        Check('OBS|PG=MPlain enu', 'Page_DMPlain_1033_1033');
        Ctl(18, 1033, 1033);
        Check('OBS|PG=ML3 three', 'Page_DML3_1033_1033');
        Ctl(19, 1033, 1033);
        Check('OBS|PG=', 'Page_DML3e_1033_1033');
        Ctl(20, 1033, 1033);
        Check('OBS|PG=MLEmpty enu', 'Page_DMLEmpty_1033_1033');
        Ctl(21, 1033, 1033);
        Check('OBS|PG=ML2 two Excl. VAT', 'Page_DML2_1033_1033');
        Ctl(22, 1033, 1033);
        Check('OBS|PG=answer MLSub 1033', 'Page_DMLSub_1033_1033');
        Ctl(23, 1033, 1033);
        Check('OBS|PG=', 'Page_DMLSubE_1033_1033');
        Ctl(24, 1033, 1033);
        Check('OBS|PG=LTCSQ,MLNone', 'Page_DMLNone_1033_1033');
        Ctl(25, 1033, 1033);
        Check('OBS|PG=MLText nocomma', 'Page_DMLText_1033_1033');
        Ctl(26, 1033, 1033);
        Check('OBS|PG=MX3 three', 'Page_DMX3_1033_1033');
        Ctl(27, 1033, 1033);
        Check('OBS|PG=', 'Page_DMX3e_1033_1033');
        Ctl(28, 1033, 1033);
        Check('OBS|PG=', 'Page_DMXEmpty_1033_1033');
        Ctl(29, 1033, 1033);
        Check('OBS|PG=MX2 two Excl. VAT', 'Page_DMX2_1033_1033');
        Ctl(30, 1033, 1033);
        Check('OBS|PG=answer MXSub 1033', 'Page_DMXSub_1033_1033');
        Ctl(31, 1033, 1033);
        Check('OBS|PG=', 'Page_DMXSubE_1033_1033');
        Ctl(32, 1033, 1033);
        Check('OBS|PG=LTCSQ,MXNone', 'Page_DMXNone_1033_1033');
        Ctl(33, 1033, 1033);
        Check('OBS|PG=MXText nocomma', 'Page_DMXText_1033_1033');
        Ctl(34, 1033, 1033);
        Check('OBS|PG=NPlain', 'Page_DNPlain_1033_1033');
        Ctl(35, 1033, 1033);
        Check('OBS|PG=', 'Page_DNL3e_1033_1033');
        Ctl(36, 1033, 1033);
        Check('OBS|PG=NLEmpty', 'Page_DNLEmpty_1033_1033');
        Ctl(37, 1033, 1033);
        Check('OBS|PG=', 'Page_DNLSubE_1033_1033');
        Ctl(38, 1033, 1033);
        Check('OBS|PG=', 'Page_DNX3e_1033_1033');
        Ctl(39, 1033, 1033);
        Check('OBS|PG=', 'Page_DNXEmpty_1033_1033');
        Ctl(40, 1033, 1033);
        Check('OBS|PG=', 'Page_DNXSubE_1033_1033');
    end;

    [Test]
    procedure TestPageField_Caption_FieldSource_OpenDe_ReadDe()
    begin
        Ctl(0, 1031, 1031);
        Check('OBS|PG=CPlain cap [DE]', 'Page_DCPlain_1031_1031');
        Ctl(1, 1031, 1031);
        Check('OBS|PG=CL3 three', 'Page_DCL3_1031_1031');
        Ctl(2, 1031, 1031);
        Check('OBS|PG=', 'Page_DCL3e_1031_1031');
        Ctl(3, 1031, 1031);
        Check('OBS|PG=CLEmpty cap [DE]', 'Page_DCLEmpty_1031_1031');
        Ctl(4, 1031, 1031);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_DCL2_1031_1031');
        Ctl(5, 1031, 1031);
        Check('OBS|PG=answer CLSub 1031', 'Page_DCLSub_1031_1031');
        Ctl(6, 1031, 1031);
        Check('OBS|PG=', 'Page_DCLSubE_1031_1031');
        Ctl(7, 1031, 1031);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_DCLNone_1031_1031');
        Ctl(8, 1031, 1031);
        Check('OBS|PG=CLText nocomma', 'Page_DCLText_1031_1031');
        Ctl(9, 1031, 1031);
        Check('OBS|PG=CX3 three', 'Page_DCX3_1031_1031');
        Ctl(10, 1031, 1031);
        Check('OBS|PG=', 'Page_DCX3e_1031_1031');
        Ctl(11, 1031, 1031);
        Check('OBS|PG=', 'Page_DCXEmpty_1031_1031');
        Ctl(12, 1031, 1031);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_DCX2_1031_1031');
        Ctl(13, 1031, 1031);
        Check('OBS|PG=answer CXSub 1031', 'Page_DCXSub_1031_1031');
        Ctl(14, 1031, 1031);
        Check('OBS|PG=', 'Page_DCXSubE_1031_1031');
        Ctl(15, 1031, 1031);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_DCXNone_1031_1031');
        Ctl(16, 1031, 1031);
        Check('OBS|PG=CXText nocomma', 'Page_DCXText_1031_1031');
        Ctl(17, 1031, 1031);
        Check('OBS|PG=MPlain deu', 'Page_DMPlain_1031_1031');
        Ctl(18, 1031, 1031);
        Check('OBS|PG=ML3 three', 'Page_DML3_1031_1031');
        Ctl(19, 1031, 1031);
        Check('OBS|PG=', 'Page_DML3e_1031_1031');
        Ctl(20, 1031, 1031);
        Check('OBS|PG=MLEmpty deu', 'Page_DMLEmpty_1031_1031');
        Ctl(21, 1031, 1031);
        Check('OBS|PG=ML2 two Excl. VAT', 'Page_DML2_1031_1031');
        Ctl(22, 1031, 1031);
        Check('OBS|PG=answer MLSub 1031', 'Page_DMLSub_1031_1031');
        Ctl(23, 1031, 1031);
        Check('OBS|PG=', 'Page_DMLSubE_1031_1031');
        Ctl(24, 1031, 1031);
        Check('OBS|PG=LTCSQ,MLNone', 'Page_DMLNone_1031_1031');
        Ctl(25, 1031, 1031);
        Check('OBS|PG=MLText nocomma', 'Page_DMLText_1031_1031');
        Ctl(26, 1031, 1031);
        Check('OBS|PG=MX3 three', 'Page_DMX3_1031_1031');
        Ctl(27, 1031, 1031);
        Check('OBS|PG=', 'Page_DMX3e_1031_1031');
        Ctl(28, 1031, 1031);
        Check('OBS|PG=', 'Page_DMXEmpty_1031_1031');
        Ctl(29, 1031, 1031);
        Check('OBS|PG=MX2 two Excl. VAT', 'Page_DMX2_1031_1031');
        Ctl(30, 1031, 1031);
        Check('OBS|PG=answer MXSub 1031', 'Page_DMXSub_1031_1031');
        Ctl(31, 1031, 1031);
        Check('OBS|PG=', 'Page_DMXSubE_1031_1031');
        Ctl(32, 1031, 1031);
        Check('OBS|PG=LTCSQ,MXNone', 'Page_DMXNone_1031_1031');
        Ctl(33, 1031, 1031);
        Check('OBS|PG=MXText nocomma', 'Page_DMXText_1031_1031');
        Ctl(34, 1031, 1031);
        Check('OBS|PG=NPlain [DE]', 'Page_DNPlain_1031_1031');
        Ctl(35, 1031, 1031);
        Check('OBS|PG=', 'Page_DNL3e_1031_1031');
        Ctl(36, 1031, 1031);
        Check('OBS|PG=NLEmpty [DE]', 'Page_DNLEmpty_1031_1031');
        Ctl(37, 1031, 1031);
        Check('OBS|PG=', 'Page_DNLSubE_1031_1031');
        Ctl(38, 1031, 1031);
        Check('OBS|PG=', 'Page_DNX3e_1031_1031');
        Ctl(39, 1031, 1031);
        Check('OBS|PG=', 'Page_DNXEmpty_1031_1031');
        Ctl(40, 1031, 1031);
        Check('OBS|PG=', 'Page_DNXSubE_1031_1031');
    end;

    [Test]
    procedure TestPageField_Caption_FieldSource_OpenFr_ReadFr()
    begin
        Ctl(0, 1036, 1036);
        Check('OBS|PG=CPlain cap', 'Page_DCPlain_1036_1036');
        Ctl(1, 1036, 1036);
        Check('OBS|PG=CL3 three', 'Page_DCL3_1036_1036');
        Ctl(2, 1036, 1036);
        Check('OBS|PG=', 'Page_DCL3e_1036_1036');
        Ctl(3, 1036, 1036);
        Check('OBS|PG=CLEmpty cap', 'Page_DCLEmpty_1036_1036');
        Ctl(4, 1036, 1036);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_DCL2_1036_1036');
        Ctl(5, 1036, 1036);
        Check('OBS|PG=answer CLSub 1036', 'Page_DCLSub_1036_1036');
        Ctl(6, 1036, 1036);
        Check('OBS|PG=', 'Page_DCLSubE_1036_1036');
        Ctl(7, 1036, 1036);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_DCLNone_1036_1036');
        Ctl(8, 1036, 1036);
        Check('OBS|PG=CLText nocomma', 'Page_DCLText_1036_1036');
        Ctl(9, 1036, 1036);
        Check('OBS|PG=CX3 three', 'Page_DCX3_1036_1036');
        Ctl(10, 1036, 1036);
        Check('OBS|PG=', 'Page_DCX3e_1036_1036');
        Ctl(11, 1036, 1036);
        Check('OBS|PG=', 'Page_DCXEmpty_1036_1036');
        Ctl(12, 1036, 1036);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_DCX2_1036_1036');
        Ctl(13, 1036, 1036);
        Check('OBS|PG=answer CXSub 1036', 'Page_DCXSub_1036_1036');
        Ctl(14, 1036, 1036);
        Check('OBS|PG=', 'Page_DCXSubE_1036_1036');
        Ctl(15, 1036, 1036);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_DCXNone_1036_1036');
        Ctl(16, 1036, 1036);
        Check('OBS|PG=CXText nocomma', 'Page_DCXText_1036_1036');
        Ctl(17, 1036, 1036);
        Check('OBS|PG=MPlain enu', 'Page_DMPlain_1036_1036');
        Ctl(18, 1036, 1036);
        Check('OBS|PG=ML3 three', 'Page_DML3_1036_1036');
        Ctl(19, 1036, 1036);
        Check('OBS|PG=', 'Page_DML3e_1036_1036');
        Ctl(20, 1036, 1036);
        Check('OBS|PG=MLEmpty enu', 'Page_DMLEmpty_1036_1036');
        Ctl(21, 1036, 1036);
        Check('OBS|PG=ML2 two Excl. VAT', 'Page_DML2_1036_1036');
        Ctl(22, 1036, 1036);
        Check('OBS|PG=answer MLSub 1036', 'Page_DMLSub_1036_1036');
        Ctl(23, 1036, 1036);
        Check('OBS|PG=', 'Page_DMLSubE_1036_1036');
        Ctl(24, 1036, 1036);
        Check('OBS|PG=LTCSQ,MLNone', 'Page_DMLNone_1036_1036');
        Ctl(25, 1036, 1036);
        Check('OBS|PG=MLText nocomma', 'Page_DMLText_1036_1036');
        Ctl(26, 1036, 1036);
        Check('OBS|PG=MX3 three', 'Page_DMX3_1036_1036');
        Ctl(27, 1036, 1036);
        Check('OBS|PG=', 'Page_DMX3e_1036_1036');
        Ctl(28, 1036, 1036);
        Check('OBS|PG=', 'Page_DMXEmpty_1036_1036');
        Ctl(29, 1036, 1036);
        Check('OBS|PG=MX2 two Excl. VAT', 'Page_DMX2_1036_1036');
        Ctl(30, 1036, 1036);
        Check('OBS|PG=answer MXSub 1036', 'Page_DMXSub_1036_1036');
        Ctl(31, 1036, 1036);
        Check('OBS|PG=', 'Page_DMXSubE_1036_1036');
        Ctl(32, 1036, 1036);
        Check('OBS|PG=LTCSQ,MXNone', 'Page_DMXNone_1036_1036');
        Ctl(33, 1036, 1036);
        Check('OBS|PG=MXText nocomma', 'Page_DMXText_1036_1036');
        Ctl(34, 1036, 1036);
        Check('OBS|PG=NPlain', 'Page_DNPlain_1036_1036');
        Ctl(35, 1036, 1036);
        Check('OBS|PG=', 'Page_DNL3e_1036_1036');
        Ctl(36, 1036, 1036);
        Check('OBS|PG=NLEmpty', 'Page_DNLEmpty_1036_1036');
        Ctl(37, 1036, 1036);
        Check('OBS|PG=', 'Page_DNLSubE_1036_1036');
        Ctl(38, 1036, 1036);
        Check('OBS|PG=', 'Page_DNX3e_1036_1036');
        Ctl(39, 1036, 1036);
        Check('OBS|PG=', 'Page_DNXEmpty_1036_1036');
        Ctl(40, 1036, 1036);
        Check('OBS|PG=', 'Page_DNXSubE_1036_1036');
    end;

    [Test]
    procedure TestPageField_Caption_FieldSource_OpenEn_ReadDe()
    begin
        Ctl(0, 1033, 1031);
        Check('OBS|PG=CPlain cap', 'Page_DCPlain_1033_1031');
        Ctl(1, 1033, 1031);
        Check('OBS|PG=CL3 three', 'Page_DCL3_1033_1031');
        Ctl(2, 1033, 1031);
        Check('OBS|PG=', 'Page_DCL3e_1033_1031');
        Ctl(3, 1033, 1031);
        Check('OBS|PG=CLEmpty cap', 'Page_DCLEmpty_1033_1031');
        Ctl(4, 1033, 1031);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_DCL2_1033_1031');
        Ctl(5, 1033, 1031);
        Check('OBS|PG=answer CLSub 1033', 'Page_DCLSub_1033_1031');
        Ctl(6, 1033, 1031);
        Check('OBS|PG=', 'Page_DCLSubE_1033_1031');
        Ctl(7, 1033, 1031);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_DCLNone_1033_1031');
        Ctl(8, 1033, 1031);
        Check('OBS|PG=CLText nocomma', 'Page_DCLText_1033_1031');
        Ctl(9, 1033, 1031);
        Check('OBS|PG=CX3 three', 'Page_DCX3_1033_1031');
        Ctl(10, 1033, 1031);
        Check('OBS|PG=', 'Page_DCX3e_1033_1031');
        Ctl(11, 1033, 1031);
        Check('OBS|PG=', 'Page_DCXEmpty_1033_1031');
        Ctl(12, 1033, 1031);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_DCX2_1033_1031');
        Ctl(13, 1033, 1031);
        Check('OBS|PG=answer CXSub 1033', 'Page_DCXSub_1033_1031');
        Ctl(14, 1033, 1031);
        Check('OBS|PG=', 'Page_DCXSubE_1033_1031');
        Ctl(15, 1033, 1031);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_DCXNone_1033_1031');
        Ctl(16, 1033, 1031);
        Check('OBS|PG=CXText nocomma', 'Page_DCXText_1033_1031');
        Ctl(17, 1033, 1031);
        Check('OBS|PG=MPlain enu', 'Page_DMPlain_1033_1031');
        Ctl(18, 1033, 1031);
        Check('OBS|PG=ML3 three', 'Page_DML3_1033_1031');
        Ctl(19, 1033, 1031);
        Check('OBS|PG=', 'Page_DML3e_1033_1031');
        Ctl(20, 1033, 1031);
        Check('OBS|PG=MLEmpty enu', 'Page_DMLEmpty_1033_1031');
        Ctl(21, 1033, 1031);
        Check('OBS|PG=ML2 two Excl. VAT', 'Page_DML2_1033_1031');
        Ctl(22, 1033, 1031);
        Check('OBS|PG=answer MLSub 1033', 'Page_DMLSub_1033_1031');
        Ctl(23, 1033, 1031);
        Check('OBS|PG=', 'Page_DMLSubE_1033_1031');
        Ctl(24, 1033, 1031);
        Check('OBS|PG=LTCSQ,MLNone', 'Page_DMLNone_1033_1031');
        Ctl(25, 1033, 1031);
        Check('OBS|PG=MLText nocomma', 'Page_DMLText_1033_1031');
        Ctl(26, 1033, 1031);
        Check('OBS|PG=MX3 three', 'Page_DMX3_1033_1031');
        Ctl(27, 1033, 1031);
        Check('OBS|PG=', 'Page_DMX3e_1033_1031');
        Ctl(28, 1033, 1031);
        Check('OBS|PG=', 'Page_DMXEmpty_1033_1031');
        Ctl(29, 1033, 1031);
        Check('OBS|PG=MX2 two Excl. VAT', 'Page_DMX2_1033_1031');
        Ctl(30, 1033, 1031);
        Check('OBS|PG=answer MXSub 1033', 'Page_DMXSub_1033_1031');
        Ctl(31, 1033, 1031);
        Check('OBS|PG=', 'Page_DMXSubE_1033_1031');
        Ctl(32, 1033, 1031);
        Check('OBS|PG=LTCSQ,MXNone', 'Page_DMXNone_1033_1031');
        Ctl(33, 1033, 1031);
        Check('OBS|PG=MXText nocomma', 'Page_DMXText_1033_1031');
        Ctl(34, 1033, 1031);
        Check('OBS|PG=NPlain', 'Page_DNPlain_1033_1031');
        Ctl(35, 1033, 1031);
        Check('OBS|PG=', 'Page_DNL3e_1033_1031');
        Ctl(36, 1033, 1031);
        Check('OBS|PG=NLEmpty', 'Page_DNLEmpty_1033_1031');
        Ctl(37, 1033, 1031);
        Check('OBS|PG=', 'Page_DNLSubE_1033_1031');
        Ctl(38, 1033, 1031);
        Check('OBS|PG=', 'Page_DNX3e_1033_1031');
        Ctl(39, 1033, 1031);
        Check('OBS|PG=', 'Page_DNXEmpty_1033_1031');
        Ctl(40, 1033, 1031);
        Check('OBS|PG=', 'Page_DNXSubE_1033_1031');
    end;

    [Test]
    procedure TestPageField_Caption_FieldSource_OpenDe_ReadEn()
    begin
        Ctl(0, 1031, 1033);
        Check('OBS|PG=CPlain cap [DE]', 'Page_DCPlain_1031_1033');
        Ctl(1, 1031, 1033);
        Check('OBS|PG=CL3 three', 'Page_DCL3_1031_1033');
        Ctl(2, 1031, 1033);
        Check('OBS|PG=', 'Page_DCL3e_1031_1033');
        Ctl(3, 1031, 1033);
        Check('OBS|PG=CLEmpty cap [DE]', 'Page_DCLEmpty_1031_1033');
        Ctl(4, 1031, 1033);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_DCL2_1031_1033');
        Ctl(5, 1031, 1033);
        Check('OBS|PG=answer CLSub 1031', 'Page_DCLSub_1031_1033');
        Ctl(6, 1031, 1033);
        Check('OBS|PG=', 'Page_DCLSubE_1031_1033');
        Ctl(7, 1031, 1033);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_DCLNone_1031_1033');
        Ctl(8, 1031, 1033);
        Check('OBS|PG=CLText nocomma', 'Page_DCLText_1031_1033');
        Ctl(9, 1031, 1033);
        Check('OBS|PG=CX3 three', 'Page_DCX3_1031_1033');
        Ctl(10, 1031, 1033);
        Check('OBS|PG=', 'Page_DCX3e_1031_1033');
        Ctl(11, 1031, 1033);
        Check('OBS|PG=', 'Page_DCXEmpty_1031_1033');
        Ctl(12, 1031, 1033);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_DCX2_1031_1033');
        Ctl(13, 1031, 1033);
        Check('OBS|PG=answer CXSub 1031', 'Page_DCXSub_1031_1033');
        Ctl(14, 1031, 1033);
        Check('OBS|PG=', 'Page_DCXSubE_1031_1033');
        Ctl(15, 1031, 1033);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_DCXNone_1031_1033');
        Ctl(16, 1031, 1033);
        Check('OBS|PG=CXText nocomma', 'Page_DCXText_1031_1033');
        Ctl(17, 1031, 1033);
        Check('OBS|PG=MPlain deu', 'Page_DMPlain_1031_1033');
        Ctl(18, 1031, 1033);
        Check('OBS|PG=ML3 three', 'Page_DML3_1031_1033');
        Ctl(19, 1031, 1033);
        Check('OBS|PG=', 'Page_DML3e_1031_1033');
        Ctl(20, 1031, 1033);
        Check('OBS|PG=MLEmpty deu', 'Page_DMLEmpty_1031_1033');
        Ctl(21, 1031, 1033);
        Check('OBS|PG=ML2 two Excl. VAT', 'Page_DML2_1031_1033');
        Ctl(22, 1031, 1033);
        Check('OBS|PG=answer MLSub 1031', 'Page_DMLSub_1031_1033');
        Ctl(23, 1031, 1033);
        Check('OBS|PG=', 'Page_DMLSubE_1031_1033');
        Ctl(24, 1031, 1033);
        Check('OBS|PG=LTCSQ,MLNone', 'Page_DMLNone_1031_1033');
        Ctl(25, 1031, 1033);
        Check('OBS|PG=MLText nocomma', 'Page_DMLText_1031_1033');
        Ctl(26, 1031, 1033);
        Check('OBS|PG=MX3 three', 'Page_DMX3_1031_1033');
        Ctl(27, 1031, 1033);
        Check('OBS|PG=', 'Page_DMX3e_1031_1033');
        Ctl(28, 1031, 1033);
        Check('OBS|PG=', 'Page_DMXEmpty_1031_1033');
        Ctl(29, 1031, 1033);
        Check('OBS|PG=MX2 two Excl. VAT', 'Page_DMX2_1031_1033');
        Ctl(30, 1031, 1033);
        Check('OBS|PG=answer MXSub 1031', 'Page_DMXSub_1031_1033');
        Ctl(31, 1031, 1033);
        Check('OBS|PG=', 'Page_DMXSubE_1031_1033');
        Ctl(32, 1031, 1033);
        Check('OBS|PG=LTCSQ,MXNone', 'Page_DMXNone_1031_1033');
        Ctl(33, 1031, 1033);
        Check('OBS|PG=MXText nocomma', 'Page_DMXText_1031_1033');
        Ctl(34, 1031, 1033);
        Check('OBS|PG=NPlain [DE]', 'Page_DNPlain_1031_1033');
        Ctl(35, 1031, 1033);
        Check('OBS|PG=', 'Page_DNL3e_1031_1033');
        Ctl(36, 1031, 1033);
        Check('OBS|PG=NLEmpty [DE]', 'Page_DNLEmpty_1031_1033');
        Ctl(37, 1031, 1033);
        Check('OBS|PG=', 'Page_DNLSubE_1031_1033');
        Ctl(38, 1031, 1033);
        Check('OBS|PG=', 'Page_DNX3e_1031_1033');
        Ctl(39, 1031, 1033);
        Check('OBS|PG=', 'Page_DNXEmpty_1031_1033');
        Ctl(40, 1031, 1033);
        Check('OBS|PG=', 'Page_DNXSubE_1031_1033');
    end;

    local procedure Ctl(No: Integer; OpenIn: Integer; ReadIn: Integer)
    var
        P: TestPage "LT CapSrc Card";
    begin
        Init();
        GlobalLanguage(OpenIn);
        P.OpenView();
        GlobalLanguage(ReadIn);
        Out := 'OBS|PG=' + PC(P, No);
        P.Close();
        GlobalLanguage(1033);
    end;

    local procedure PC(var P: TestPage "LT CapSrc Card"; No: Integer): Text
    begin
        case No of
            0:
                exit(P.DCPlain.Caption());
            1:
                exit(P.DCL3.Caption());
            2:
                exit(P.DCL3e.Caption());
            3:
                exit(P.DCLEmpty.Caption());
            4:
                exit(P.DCL2.Caption());
            5:
                exit(P.DCLSub.Caption());
            6:
                exit(P.DCLSubE.Caption());
            7:
                exit(P.DCLNone.Caption());
            8:
                exit(P.DCLText.Caption());
            9:
                exit(P.DCX3.Caption());
            10:
                exit(P.DCX3e.Caption());
            11:
                exit(P.DCXEmpty.Caption());
            12:
                exit(P.DCX2.Caption());
            13:
                exit(P.DCXSub.Caption());
            14:
                exit(P.DCXSubE.Caption());
            15:
                exit(P.DCXNone.Caption());
            16:
                exit(P.DCXText.Caption());
            17:
                exit(P.DMPlain.Caption());
            18:
                exit(P.DML3.Caption());
            19:
                exit(P.DML3e.Caption());
            20:
                exit(P.DMLEmpty.Caption());
            21:
                exit(P.DML2.Caption());
            22:
                exit(P.DMLSub.Caption());
            23:
                exit(P.DMLSubE.Caption());
            24:
                exit(P.DMLNone.Caption());
            25:
                exit(P.DMLText.Caption());
            26:
                exit(P.DMX3.Caption());
            27:
                exit(P.DMX3e.Caption());
            28:
                exit(P.DMXEmpty.Caption());
            29:
                exit(P.DMX2.Caption());
            30:
                exit(P.DMXSub.Caption());
            31:
                exit(P.DMXSubE.Caption());
            32:
                exit(P.DMXNone.Caption());
            33:
                exit(P.DMXText.Caption());
            34:
                exit(P.DNPlain.Caption());
            35:
                exit(P.DNL3e.Caption());
            36:
                exit(P.DNLEmpty.Caption());
            37:
                exit(P.DNLSubE.Caption());
            38:
                exit(P.DNX3e.Caption());
            39:
                exit(P.DNXEmpty.Caption());
            40:
                exit(P.DNXSubE.Caption());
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
