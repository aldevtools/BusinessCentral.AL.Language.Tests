// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of RtpObjects.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; the corpus CI legs run BC 27, 28 and 29.
// Facts:
//   - a report with InherentPermissions = X, InherentEntitlements = X or both runs as its twin without them, for Report.Run and for
//     Report.SaveAs as Xml with the result used, whatever TestPermissions the test codeunit has (none, Restrictive, NonRestrictive,
//     InheritFromTestCodeunit, Disabled) and whatever [TestPermissions] the test method has (the same five).
//   - the equality holds for the rights the host gives each of these tests. No cell shows that a setting lowered a right: the rights
//     are taken out of the twin's trace before it is compared with the fixed text.
// BC versions: 27 - 29

codeunit 61960 "LT RTP Absent"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Compare: Codeunit "LT RTP Compare";

    [Test]
    procedure RTP_Absent_MethodAbsent_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    procedure RTP_Absent_MethodAbsent_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_Absent_MethodRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_Absent_MethodRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_Absent_MethodNonRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_Absent_MethodNonRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_Absent_MethodInheritFromTestCodeunit_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_Absent_MethodInheritFromTestCodeunit_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_Absent_MethodDisabled_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_Absent_MethodDisabled_Save()
    begin
        Compare.Save(Observer);
    end;
}

codeunit 61961 "LT RTP Restrictive"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Observer: Codeunit "Probe Observer";
        Compare: Codeunit "LT RTP Compare";

    [Test]
    procedure RTP_Restrictive_MethodAbsent_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    procedure RTP_Restrictive_MethodAbsent_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_Restrictive_MethodRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_Restrictive_MethodRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_Restrictive_MethodNonRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_Restrictive_MethodNonRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_Restrictive_MethodInheritFromTestCodeunit_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_Restrictive_MethodInheritFromTestCodeunit_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_Restrictive_MethodDisabled_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_Restrictive_MethodDisabled_Save()
    begin
        Compare.Save(Observer);
    end;
}

codeunit 61962 "LT RTP NonRestrictive"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Compare: Codeunit "LT RTP Compare";

    [Test]
    procedure RTP_NonRestrictive_MethodAbsent_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    procedure RTP_NonRestrictive_MethodAbsent_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_NonRestrictive_MethodRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_NonRestrictive_MethodRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_NonRestrictive_MethodNonRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_NonRestrictive_MethodNonRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_NonRestrictive_MethodInheritFromTestCodeunit_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_NonRestrictive_MethodInheritFromTestCodeunit_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_NonRestrictive_MethodDisabled_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_NonRestrictive_MethodDisabled_Save()
    begin
        Compare.Save(Observer);
    end;
}

codeunit 61963 "LT RTP Inherit"
{
    Subtype = Test;
    TestPermissions = InheritFromTestCodeunit;

    var
        Observer: Codeunit "Probe Observer";
        Compare: Codeunit "LT RTP Compare";

    [Test]
    procedure RTP_InheritFromTestCodeunit_MethodAbsent_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    procedure RTP_InheritFromTestCodeunit_MethodAbsent_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_InheritFromTestCodeunit_MethodRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_InheritFromTestCodeunit_MethodRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_InheritFromTestCodeunit_MethodNonRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_InheritFromTestCodeunit_MethodNonRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_InheritFromTestCodeunit_MethodInheritFromTestCodeunit_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_InheritFromTestCodeunit_MethodInheritFromTestCodeunit_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_InheritFromTestCodeunit_MethodDisabled_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_InheritFromTestCodeunit_MethodDisabled_Save()
    begin
        Compare.Save(Observer);
    end;
}

codeunit 61964 "LT RTP Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Compare: Codeunit "LT RTP Compare";

    [Test]
    procedure RTP_Disabled_MethodAbsent_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    procedure RTP_Disabled_MethodAbsent_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_Disabled_MethodRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Restrictive)]
    procedure RTP_Disabled_MethodRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_Disabled_MethodNonRestrictive_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure RTP_Disabled_MethodNonRestrictive_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_Disabled_MethodInheritFromTestCodeunit_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure RTP_Disabled_MethodInheritFromTestCodeunit_Save()
    begin
        Compare.Save(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_Disabled_MethodDisabled_Run()
    begin
        Compare.Run(Observer);
    end;

    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure RTP_Disabled_MethodDisabled_Save()
    begin
        Compare.Save(Observer);
    end;
}
