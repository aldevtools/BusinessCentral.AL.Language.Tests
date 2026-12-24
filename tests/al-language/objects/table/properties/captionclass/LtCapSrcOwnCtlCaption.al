// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own page 97710 over table 97703; translation units in the de-DE and nl-NL files
// TestPage field Caption() of a page field control with its own Caption (O) or CaptionML (M)
// The page is opened under one language and read under the same or another one (En 1033, De 1031, Fr 1036).
// Each assert names its cell: Page_<control>_<open language>_<read language>.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97803 "LT CapSrc Own Ctl Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Out: Text;

    [Test]
    procedure TestPageField_Caption_OwnCaption_OpenEn_ReadEn()
    begin
        Ctl(41, 1033, 1033);
        Check('OBS|PG=OCPlain own', 'Page_OCPlain_1033_1033');
        Ctl(42, 1033, 1033);
        Check('OBS|PG=CL3 three', 'Page_OCL3_1033_1033');
        Ctl(43, 1033, 1033);
        Check('OBS|PG=', 'Page_OCL3e_1033_1033');
        Ctl(44, 1033, 1033);
        Check('OBS|PG=OCLEmpty own', 'Page_OCLEmpty_1033_1033');
        Ctl(45, 1033, 1033);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_OCL2_1033_1033');
        Ctl(46, 1033, 1033);
        Check('OBS|PG=answer CLSub 1033', 'Page_OCLSub_1033_1033');
        Ctl(47, 1033, 1033);
        Check('OBS|PG=', 'Page_OCLSubE_1033_1033');
        Ctl(48, 1033, 1033);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_OCLNone_1033_1033');
        Ctl(49, 1033, 1033);
        Check('OBS|PG=CLText nocomma', 'Page_OCLText_1033_1033');
        Ctl(50, 1033, 1033);
        Check('OBS|PG=CX3 three', 'Page_OCX3_1033_1033');
        Ctl(51, 1033, 1033);
        Check('OBS|PG=', 'Page_OCX3e_1033_1033');
        Ctl(52, 1033, 1033);
        Check('OBS|PG=', 'Page_OCXEmpty_1033_1033');
        Ctl(53, 1033, 1033);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_OCX2_1033_1033');
        Ctl(54, 1033, 1033);
        Check('OBS|PG=answer CXSub 1033', 'Page_OCXSub_1033_1033');
        Ctl(55, 1033, 1033);
        Check('OBS|PG=', 'Page_OCXSubE_1033_1033');
        Ctl(56, 1033, 1033);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_OCXNone_1033_1033');
        Ctl(57, 1033, 1033);
        Check('OBS|PG=CXText nocomma', 'Page_OCXText_1033_1033');
    end;

    [Test]
    procedure TestPageField_Caption_OwnCaption_OpenDe_ReadDe()
    begin
        Ctl(41, 1031, 1031);
        Check('OBS|PG=OCPlain own [DE]', 'Page_OCPlain_1031_1031');
        Ctl(42, 1031, 1031);
        Check('OBS|PG=CL3 three', 'Page_OCL3_1031_1031');
        Ctl(43, 1031, 1031);
        Check('OBS|PG=', 'Page_OCL3e_1031_1031');
        Ctl(44, 1031, 1031);
        Check('OBS|PG=OCLEmpty own [DE]', 'Page_OCLEmpty_1031_1031');
        Ctl(45, 1031, 1031);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_OCL2_1031_1031');
        Ctl(46, 1031, 1031);
        Check('OBS|PG=answer CLSub 1031', 'Page_OCLSub_1031_1031');
        Ctl(47, 1031, 1031);
        Check('OBS|PG=', 'Page_OCLSubE_1031_1031');
        Ctl(48, 1031, 1031);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_OCLNone_1031_1031');
        Ctl(49, 1031, 1031);
        Check('OBS|PG=CLText nocomma', 'Page_OCLText_1031_1031');
        Ctl(50, 1031, 1031);
        Check('OBS|PG=CX3 three', 'Page_OCX3_1031_1031');
        Ctl(51, 1031, 1031);
        Check('OBS|PG=', 'Page_OCX3e_1031_1031');
        Ctl(52, 1031, 1031);
        Check('OBS|PG=', 'Page_OCXEmpty_1031_1031');
        Ctl(53, 1031, 1031);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_OCX2_1031_1031');
        Ctl(54, 1031, 1031);
        Check('OBS|PG=answer CXSub 1031', 'Page_OCXSub_1031_1031');
        Ctl(55, 1031, 1031);
        Check('OBS|PG=', 'Page_OCXSubE_1031_1031');
        Ctl(56, 1031, 1031);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_OCXNone_1031_1031');
        Ctl(57, 1031, 1031);
        Check('OBS|PG=CXText nocomma', 'Page_OCXText_1031_1031');
    end;

    [Test]
    procedure TestPageField_Caption_OwnCaption_OpenFr_ReadFr()
    begin
        Ctl(41, 1036, 1036);
        Check('OBS|PG=OCPlain own', 'Page_OCPlain_1036_1036');
        Ctl(42, 1036, 1036);
        Check('OBS|PG=CL3 three', 'Page_OCL3_1036_1036');
        Ctl(43, 1036, 1036);
        Check('OBS|PG=', 'Page_OCL3e_1036_1036');
        Ctl(44, 1036, 1036);
        Check('OBS|PG=OCLEmpty own', 'Page_OCLEmpty_1036_1036');
        Ctl(45, 1036, 1036);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_OCL2_1036_1036');
        Ctl(46, 1036, 1036);
        Check('OBS|PG=answer CLSub 1036', 'Page_OCLSub_1036_1036');
        Ctl(47, 1036, 1036);
        Check('OBS|PG=', 'Page_OCLSubE_1036_1036');
        Ctl(48, 1036, 1036);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_OCLNone_1036_1036');
        Ctl(49, 1036, 1036);
        Check('OBS|PG=CLText nocomma', 'Page_OCLText_1036_1036');
        Ctl(50, 1036, 1036);
        Check('OBS|PG=CX3 three', 'Page_OCX3_1036_1036');
        Ctl(51, 1036, 1036);
        Check('OBS|PG=', 'Page_OCX3e_1036_1036');
        Ctl(52, 1036, 1036);
        Check('OBS|PG=', 'Page_OCXEmpty_1036_1036');
        Ctl(53, 1036, 1036);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_OCX2_1036_1036');
        Ctl(54, 1036, 1036);
        Check('OBS|PG=answer CXSub 1036', 'Page_OCXSub_1036_1036');
        Ctl(55, 1036, 1036);
        Check('OBS|PG=', 'Page_OCXSubE_1036_1036');
        Ctl(56, 1036, 1036);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_OCXNone_1036_1036');
        Ctl(57, 1036, 1036);
        Check('OBS|PG=CXText nocomma', 'Page_OCXText_1036_1036');
    end;

    [Test]
    procedure TestPageField_Caption_OwnCaption_OpenEn_ReadDe()
    begin
        Ctl(41, 1033, 1031);
        Check('OBS|PG=OCPlain own', 'Page_OCPlain_1033_1031');
        Ctl(42, 1033, 1031);
        Check('OBS|PG=CL3 three', 'Page_OCL3_1033_1031');
        Ctl(43, 1033, 1031);
        Check('OBS|PG=', 'Page_OCL3e_1033_1031');
        Ctl(44, 1033, 1031);
        Check('OBS|PG=OCLEmpty own', 'Page_OCLEmpty_1033_1031');
        Ctl(45, 1033, 1031);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_OCL2_1033_1031');
        Ctl(46, 1033, 1031);
        Check('OBS|PG=answer CLSub 1033', 'Page_OCLSub_1033_1031');
        Ctl(47, 1033, 1031);
        Check('OBS|PG=', 'Page_OCLSubE_1033_1031');
        Ctl(48, 1033, 1031);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_OCLNone_1033_1031');
        Ctl(49, 1033, 1031);
        Check('OBS|PG=CLText nocomma', 'Page_OCLText_1033_1031');
        Ctl(50, 1033, 1031);
        Check('OBS|PG=CX3 three', 'Page_OCX3_1033_1031');
        Ctl(51, 1033, 1031);
        Check('OBS|PG=', 'Page_OCX3e_1033_1031');
        Ctl(52, 1033, 1031);
        Check('OBS|PG=', 'Page_OCXEmpty_1033_1031');
        Ctl(53, 1033, 1031);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_OCX2_1033_1031');
        Ctl(54, 1033, 1031);
        Check('OBS|PG=answer CXSub 1033', 'Page_OCXSub_1033_1031');
        Ctl(55, 1033, 1031);
        Check('OBS|PG=', 'Page_OCXSubE_1033_1031');
        Ctl(56, 1033, 1031);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_OCXNone_1033_1031');
        Ctl(57, 1033, 1031);
        Check('OBS|PG=CXText nocomma', 'Page_OCXText_1033_1031');
    end;

    [Test]
    procedure TestPageField_Caption_OwnCaption_OpenDe_ReadEn()
    begin
        Ctl(41, 1031, 1033);
        Check('OBS|PG=OCPlain own [DE]', 'Page_OCPlain_1031_1033');
        Ctl(42, 1031, 1033);
        Check('OBS|PG=CL3 three', 'Page_OCL3_1031_1033');
        Ctl(43, 1031, 1033);
        Check('OBS|PG=', 'Page_OCL3e_1031_1033');
        Ctl(44, 1031, 1033);
        Check('OBS|PG=OCLEmpty own [DE]', 'Page_OCLEmpty_1031_1033');
        Ctl(45, 1031, 1033);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_OCL2_1031_1033');
        Ctl(46, 1031, 1033);
        Check('OBS|PG=answer CLSub 1031', 'Page_OCLSub_1031_1033');
        Ctl(47, 1031, 1033);
        Check('OBS|PG=', 'Page_OCLSubE_1031_1033');
        Ctl(48, 1031, 1033);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_OCLNone_1031_1033');
        Ctl(49, 1031, 1033);
        Check('OBS|PG=CLText nocomma', 'Page_OCLText_1031_1033');
        Ctl(50, 1031, 1033);
        Check('OBS|PG=CX3 three', 'Page_OCX3_1031_1033');
        Ctl(51, 1031, 1033);
        Check('OBS|PG=', 'Page_OCX3e_1031_1033');
        Ctl(52, 1031, 1033);
        Check('OBS|PG=', 'Page_OCXEmpty_1031_1033');
        Ctl(53, 1031, 1033);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_OCX2_1031_1033');
        Ctl(54, 1031, 1033);
        Check('OBS|PG=answer CXSub 1031', 'Page_OCXSub_1031_1033');
        Ctl(55, 1031, 1033);
        Check('OBS|PG=', 'Page_OCXSubE_1031_1033');
        Ctl(56, 1031, 1033);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_OCXNone_1031_1033');
        Ctl(57, 1031, 1033);
        Check('OBS|PG=CXText nocomma', 'Page_OCXText_1031_1033');
    end;

    [Test]
    procedure TestPageField_Caption_CaptionML_OpenEn_ReadEn()
    begin
        Ctl(58, 1033, 1033);
        Check('OBS|PG=MCPlain enu', 'Page_MCPlain_1033_1033');
        Ctl(59, 1033, 1033);
        Check('OBS|PG=CL3 three', 'Page_MCL3_1033_1033');
        Ctl(60, 1033, 1033);
        Check('OBS|PG=', 'Page_MCL3e_1033_1033');
        Ctl(61, 1033, 1033);
        Check('OBS|PG=MCLEmpty enu', 'Page_MCLEmpty_1033_1033');
        Ctl(62, 1033, 1033);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_MCL2_1033_1033');
        Ctl(63, 1033, 1033);
        Check('OBS|PG=answer CLSub 1033', 'Page_MCLSub_1033_1033');
        Ctl(64, 1033, 1033);
        Check('OBS|PG=', 'Page_MCLSubE_1033_1033');
        Ctl(65, 1033, 1033);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_MCLNone_1033_1033');
        Ctl(66, 1033, 1033);
        Check('OBS|PG=CLText nocomma', 'Page_MCLText_1033_1033');
        Ctl(67, 1033, 1033);
        Check('OBS|PG=CX3 three', 'Page_MCX3_1033_1033');
        Ctl(68, 1033, 1033);
        Check('OBS|PG=', 'Page_MCX3e_1033_1033');
        Ctl(69, 1033, 1033);
        Check('OBS|PG=', 'Page_MCXEmpty_1033_1033');
        Ctl(70, 1033, 1033);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_MCX2_1033_1033');
        Ctl(71, 1033, 1033);
        Check('OBS|PG=answer CXSub 1033', 'Page_MCXSub_1033_1033');
        Ctl(72, 1033, 1033);
        Check('OBS|PG=', 'Page_MCXSubE_1033_1033');
        Ctl(73, 1033, 1033);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_MCXNone_1033_1033');
        Ctl(74, 1033, 1033);
        Check('OBS|PG=CXText nocomma', 'Page_MCXText_1033_1033');
    end;

    [Test]
    procedure TestPageField_Caption_CaptionML_OpenDe_ReadDe()
    begin
        Ctl(58, 1031, 1031);
        Check('OBS|PG=MCPlain deu', 'Page_MCPlain_1031_1031');
        Ctl(59, 1031, 1031);
        Check('OBS|PG=CL3 three', 'Page_MCL3_1031_1031');
        Ctl(60, 1031, 1031);
        Check('OBS|PG=', 'Page_MCL3e_1031_1031');
        Ctl(61, 1031, 1031);
        Check('OBS|PG=MCLEmpty deu', 'Page_MCLEmpty_1031_1031');
        Ctl(62, 1031, 1031);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_MCL2_1031_1031');
        Ctl(63, 1031, 1031);
        Check('OBS|PG=answer CLSub 1031', 'Page_MCLSub_1031_1031');
        Ctl(64, 1031, 1031);
        Check('OBS|PG=', 'Page_MCLSubE_1031_1031');
        Ctl(65, 1031, 1031);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_MCLNone_1031_1031');
        Ctl(66, 1031, 1031);
        Check('OBS|PG=CLText nocomma', 'Page_MCLText_1031_1031');
        Ctl(67, 1031, 1031);
        Check('OBS|PG=CX3 three', 'Page_MCX3_1031_1031');
        Ctl(68, 1031, 1031);
        Check('OBS|PG=', 'Page_MCX3e_1031_1031');
        Ctl(69, 1031, 1031);
        Check('OBS|PG=', 'Page_MCXEmpty_1031_1031');
        Ctl(70, 1031, 1031);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_MCX2_1031_1031');
        Ctl(71, 1031, 1031);
        Check('OBS|PG=answer CXSub 1031', 'Page_MCXSub_1031_1031');
        Ctl(72, 1031, 1031);
        Check('OBS|PG=', 'Page_MCXSubE_1031_1031');
        Ctl(73, 1031, 1031);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_MCXNone_1031_1031');
        Ctl(74, 1031, 1031);
        Check('OBS|PG=CXText nocomma', 'Page_MCXText_1031_1031');
    end;

    [Test]
    procedure TestPageField_Caption_CaptionML_OpenFr_ReadFr()
    begin
        Ctl(58, 1036, 1036);
        Check('OBS|PG=MCPlain enu', 'Page_MCPlain_1036_1036');
        Ctl(59, 1036, 1036);
        Check('OBS|PG=CL3 three', 'Page_MCL3_1036_1036');
        Ctl(60, 1036, 1036);
        Check('OBS|PG=', 'Page_MCL3e_1036_1036');
        Ctl(61, 1036, 1036);
        Check('OBS|PG=MCLEmpty enu', 'Page_MCLEmpty_1036_1036');
        Ctl(62, 1036, 1036);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_MCL2_1036_1036');
        Ctl(63, 1036, 1036);
        Check('OBS|PG=answer CLSub 1036', 'Page_MCLSub_1036_1036');
        Ctl(64, 1036, 1036);
        Check('OBS|PG=', 'Page_MCLSubE_1036_1036');
        Ctl(65, 1036, 1036);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_MCLNone_1036_1036');
        Ctl(66, 1036, 1036);
        Check('OBS|PG=CLText nocomma', 'Page_MCLText_1036_1036');
        Ctl(67, 1036, 1036);
        Check('OBS|PG=CX3 three', 'Page_MCX3_1036_1036');
        Ctl(68, 1036, 1036);
        Check('OBS|PG=', 'Page_MCX3e_1036_1036');
        Ctl(69, 1036, 1036);
        Check('OBS|PG=', 'Page_MCXEmpty_1036_1036');
        Ctl(70, 1036, 1036);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_MCX2_1036_1036');
        Ctl(71, 1036, 1036);
        Check('OBS|PG=answer CXSub 1036', 'Page_MCXSub_1036_1036');
        Ctl(72, 1036, 1036);
        Check('OBS|PG=', 'Page_MCXSubE_1036_1036');
        Ctl(73, 1036, 1036);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_MCXNone_1036_1036');
        Ctl(74, 1036, 1036);
        Check('OBS|PG=CXText nocomma', 'Page_MCXText_1036_1036');
    end;

    [Test]
    procedure TestPageField_Caption_CaptionML_OpenEn_ReadDe()
    begin
        Ctl(58, 1033, 1031);
        Check('OBS|PG=MCPlain enu', 'Page_MCPlain_1033_1031');
        Ctl(59, 1033, 1031);
        Check('OBS|PG=CL3 three', 'Page_MCL3_1033_1031');
        Ctl(60, 1033, 1031);
        Check('OBS|PG=', 'Page_MCL3e_1033_1031');
        Ctl(61, 1033, 1031);
        Check('OBS|PG=MCLEmpty enu', 'Page_MCLEmpty_1033_1031');
        Ctl(62, 1033, 1031);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_MCL2_1033_1031');
        Ctl(63, 1033, 1031);
        Check('OBS|PG=answer CLSub 1033', 'Page_MCLSub_1033_1031');
        Ctl(64, 1033, 1031);
        Check('OBS|PG=', 'Page_MCLSubE_1033_1031');
        Ctl(65, 1033, 1031);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_MCLNone_1033_1031');
        Ctl(66, 1033, 1031);
        Check('OBS|PG=CLText nocomma', 'Page_MCLText_1033_1031');
        Ctl(67, 1033, 1031);
        Check('OBS|PG=CX3 three', 'Page_MCX3_1033_1031');
        Ctl(68, 1033, 1031);
        Check('OBS|PG=', 'Page_MCX3e_1033_1031');
        Ctl(69, 1033, 1031);
        Check('OBS|PG=', 'Page_MCXEmpty_1033_1031');
        Ctl(70, 1033, 1031);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_MCX2_1033_1031');
        Ctl(71, 1033, 1031);
        Check('OBS|PG=answer CXSub 1033', 'Page_MCXSub_1033_1031');
        Ctl(72, 1033, 1031);
        Check('OBS|PG=', 'Page_MCXSubE_1033_1031');
        Ctl(73, 1033, 1031);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_MCXNone_1033_1031');
        Ctl(74, 1033, 1031);
        Check('OBS|PG=CXText nocomma', 'Page_MCXText_1033_1031');
    end;

    [Test]
    procedure TestPageField_Caption_CaptionML_OpenDe_ReadEn()
    begin
        Ctl(58, 1031, 1033);
        Check('OBS|PG=MCPlain deu', 'Page_MCPlain_1031_1033');
        Ctl(59, 1031, 1033);
        Check('OBS|PG=CL3 three', 'Page_MCL3_1031_1033');
        Ctl(60, 1031, 1033);
        Check('OBS|PG=', 'Page_MCL3e_1031_1033');
        Ctl(61, 1031, 1033);
        Check('OBS|PG=MCLEmpty deu', 'Page_MCLEmpty_1031_1033');
        Ctl(62, 1031, 1033);
        Check('OBS|PG=CL2 two Excl. VAT', 'Page_MCL2_1031_1033');
        Ctl(63, 1031, 1033);
        Check('OBS|PG=answer CLSub 1031', 'Page_MCLSub_1031_1033');
        Ctl(64, 1031, 1033);
        Check('OBS|PG=', 'Page_MCLSubE_1031_1033');
        Ctl(65, 1031, 1033);
        Check('OBS|PG=LTCSQ,CLNone', 'Page_MCLNone_1031_1033');
        Ctl(66, 1031, 1033);
        Check('OBS|PG=CLText nocomma', 'Page_MCLText_1031_1033');
        Ctl(67, 1031, 1033);
        Check('OBS|PG=CX3 three', 'Page_MCX3_1031_1033');
        Ctl(68, 1031, 1033);
        Check('OBS|PG=', 'Page_MCX3e_1031_1033');
        Ctl(69, 1031, 1033);
        Check('OBS|PG=', 'Page_MCXEmpty_1031_1033');
        Ctl(70, 1031, 1033);
        Check('OBS|PG=CX2 two Excl. VAT', 'Page_MCX2_1031_1033');
        Ctl(71, 1031, 1033);
        Check('OBS|PG=answer CXSub 1031', 'Page_MCXSub_1031_1033');
        Ctl(72, 1031, 1033);
        Check('OBS|PG=', 'Page_MCXSubE_1031_1033');
        Ctl(73, 1031, 1033);
        Check('OBS|PG=LTCSQ,CXNone', 'Page_MCXNone_1031_1033');
        Ctl(74, 1031, 1033);
        Check('OBS|PG=CXText nocomma', 'Page_MCXText_1031_1033');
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
            41:
                exit(P.OCPlain.Caption());
            42:
                exit(P.OCL3.Caption());
            43:
                exit(P.OCL3e.Caption());
            44:
                exit(P.OCLEmpty.Caption());
            45:
                exit(P.OCL2.Caption());
            46:
                exit(P.OCLSub.Caption());
            47:
                exit(P.OCLSubE.Caption());
            48:
                exit(P.OCLNone.Caption());
            49:
                exit(P.OCLText.Caption());
            50:
                exit(P.OCX3.Caption());
            51:
                exit(P.OCX3e.Caption());
            52:
                exit(P.OCXEmpty.Caption());
            53:
                exit(P.OCX2.Caption());
            54:
                exit(P.OCXSub.Caption());
            55:
                exit(P.OCXSubE.Caption());
            56:
                exit(P.OCXNone.Caption());
            57:
                exit(P.OCXText.Caption());
            58:
                exit(P.MCPlain.Caption());
            59:
                exit(P.MCL3.Caption());
            60:
                exit(P.MCL3e.Caption());
            61:
                exit(P.MCLEmpty.Caption());
            62:
                exit(P.MCL2.Caption());
            63:
                exit(P.MCLSub.Caption());
            64:
                exit(P.MCLSubE.Caption());
            65:
                exit(P.MCLNone.Caption());
            66:
                exit(P.MCLText.Caption());
            67:
                exit(P.MCX3.Caption());
            68:
                exit(P.MCX3e.Caption());
            69:
                exit(P.MCXEmpty.Caption());
            70:
                exit(P.MCX2.Caption());
            71:
                exit(P.MCXSub.Caption());
            72:
                exit(P.MCXSubE.Caption());
            73:
                exit(P.MCXNone.Caption());
            74:
                exit(P.MCXText.Caption());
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
