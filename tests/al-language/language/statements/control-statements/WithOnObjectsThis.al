// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: WithOnObjectsThisFixtures.al, test codeunit 86113, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every expected value is what that tier produced.
// Facts: "with this do" in a codeunit, page, report, xmlport and table. In a codeunit the members are the public and
// internal procedures: they win over a caller local and over an outer "with" subject. Global variables and local
// procedures are not members, so a caller local or parameter of the same name wins, and an outer subject wins.
// Not measured: "with this do" in an interface default body (the BC 28.5 compiler rejects a procedure body in an
// interface, AL0413); other BC versions.
codeunit 86113 "WOBThis"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure H01_GlobalVariable()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('5', S.GlobalVariable(), 'H01');
    end;

    [Test]
    procedure H02_GlobalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('gproc', S.GlobalProcedure(), 'H02');
    end;

    [Test]
    procedure H03_LocalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('lproc', S.LocalProcedure(), 'H03');
    end;

    [Test]
    procedure H04_LocalVsGlobalVariable()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('1/7/100', S.LocalVsGlobalVariable(), 'H04');
    end;

    [Test]
    procedure H05_ParameterVsGlobalVariable()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('1/7/100', S.ParameterVsGlobalVariable(), 'H05');
    end;

    [Test]
    procedure H06_LocalVsGlobalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('gproc/gproc', S.LocalVsGlobalProcedure(), 'H06');
    end;

    [Test]
    procedure H07_LocalVsLocalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('local/lproc', S.LocalVsLocalProcedure(), 'H07');
    end;

    [Test]
    procedure H08_NamesThisLacks()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('mine/global', S.NamesThisLacks(), 'H08');
    end;

    [Test]
    procedure H09_ThisInsideOuter()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('501/subonly', S.ThisInsideOuter(), 'H09');
    end;

    [Test]
    procedure H10_OuterInsideThis()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('2/gproc', S.OuterInsideThis(), 'H10');
    end;

    [Test]
    procedure H11_PageThis()
    var
        P: Page "WOBThisPage";
    begin
        Assert.AreEqual('7/100/local/member', P.PageThis(), 'H11');
    end;

    [Test]
    procedure H12_ReportThis()
    var
        R: Report "WOBThisReport";
    begin
        Assert.AreEqual('7/100', R.ReportThis(), 'H12');
    end;

    [Test]
    procedure H13_XmlPortThis()
    var
        X: XmlPort "WOBThisPort";
    begin
        Assert.AreEqual('7/100', X.PortThis(), 'H13');
    end;

    [Test]
    procedure H14_TableThis()
    var
        Row: Record "WOBThisRow";
    begin
        Assert.AreEqual('local/member', Row.ThisField(), 'H14');
    end;

    [Test]
    procedure H15_OuterVsThisLocalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('outer', S.OuterVsThisLocalProcedure(), 'H15');
    end;

    [Test]
    procedure H16_OuterVsThisGlobalVariable()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('outer', S.OuterVsThisGlobalVariable(), 'H16');
    end;

    [Test]
    procedure H17_OuterVsThisInternalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('this', S.OuterVsThisInternalProcedure(), 'H17');
    end;

    [Test]
    procedure H18_LocalVsInternalProcedure()
    var
        S: Codeunit "WOBThisSelf";
    begin
        Assert.AreEqual('this', S.LocalVsInternalProcedure(), 'H18');
    end;
}
