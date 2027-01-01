// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-app-area
// Scope: in-scope
// Fixtures used: Assert (60021), "LT LAA Login Log" (90830).
// Probe: al-runner issues 12841 and 12869. ApplicationArea() where OnRun changes it, under RequiredTestIsolation =
//   Codeunit, and in the subscribers of the session's login. "The list" is explained in LaaValuesTests.Codeunit.al.
// BC result (measured on BC 28.5): what OnRun sets holds in the first test only; the second test starts with the list.
//   RequiredTestIsolation = Codeunit changes nothing: OnRun and the tests start with the list, also after a test set
//   another area. The OnAfterLogin and OnCompanyOpenCompleted subscribers read the list.
// "LT LAA Values Next" (90832) also states that the areas an earlier codeunit set do not reach its OnRun.
#if BC28PLUS
codeunit 90832 "LT LAA Values Next"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;
        OnRunAreas: Text;

    trigger OnRun()
    begin
        OnRunAreas := ApplicationArea();
        ApplicationArea('#Basic');
    end;

    [Test]
    procedure T1_FirstReadsWhatOnRunSet()
    var
        AppAreaMgmt: Codeunit "Application Area Mgmt. Facade";
    begin
        Assert.AreNotEqual('', AppAreaMgmt.GetApplicationAreaSetup(), 'the setup rows must give a list');
        Assert.AreEqual(AppAreaMgmt.GetApplicationAreaSetup(), OnRunAreas, 'ApplicationArea() in OnRun');
        Assert.AreEqual('#Basic', ApplicationArea(), 'ApplicationArea() in the first test');
    end;

    [Test]
    procedure T2_SecondReadsTheList()
    var
        AppAreaMgmt: Codeunit "Application Area Mgmt. Facade";
    begin
        Assert.AreEqual(AppAreaMgmt.GetApplicationAreaSetup(), ApplicationArea(), 'ApplicationArea() in the second test');
    end;
}

codeunit 90833 "LT LAA Values Emptied"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;

    trigger OnRun()
    begin
        ApplicationArea('');
    end;

    [Test]
    procedure T1_FirstReadsEmpty()
    begin
        Assert.AreEqual('', ApplicationArea(), 'ApplicationArea() in the first test');
    end;

    [Test]
    procedure T2_SecondReadsTheList()
    var
        AppAreaMgmt: Codeunit "Application Area Mgmt. Facade";
    begin
        Assert.AreNotEqual('', AppAreaMgmt.GetApplicationAreaSetup(), 'the setup rows must give a list');
        Assert.AreEqual(AppAreaMgmt.GetApplicationAreaSetup(), ApplicationArea(), 'ApplicationArea() in the second test');
    end;
}

codeunit 90834 "LT LAA Values CU Isol"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Assert: Codeunit Assert;
        OnRunAreas: Text;

    trigger OnRun()
    begin
        OnRunAreas := ApplicationArea();
    end;

    local procedure List(): Text
    var
        AppAreaMgmt: Codeunit "Application Area Mgmt. Facade";
        Result: Text;
    begin
        Result := AppAreaMgmt.GetApplicationAreaSetup();
        Assert.AreNotEqual('', Result, 'the setup rows of the test company must give a list');
        exit(Result);
    end;

    [Test]
    procedure T1_OnRunAndFirstTestReadTheList()
    begin
        Assert.AreEqual(List(), OnRunAreas, 'ApplicationArea() in OnRun');
        Assert.AreEqual(List(), ApplicationArea(), 'ApplicationArea() in the first test');
        ApplicationArea('#Suite');
    end;

    [Test]
    procedure T2_AfterASetReadsTheList()
    begin
        Assert.AreEqual(List(), ApplicationArea(), 'after a test that set #Suite');
    end;

    [Test]
    procedure T3_OnAfterLoginSubscriberReadTheList()
    var
        Log: Codeunit "LT LAA Login Log";
    begin
        Assert.AreEqual(List(), Log.AtAfterLogin(), 'ApplicationArea() in the OnAfterLogin subscriber');
    end;

    [Test]
    procedure T4_OnCompanyOpenCompletedSubscriberReadTheList()
    var
        Log: Codeunit "LT LAA Login Log";
    begin
        Assert.AreEqual(List(), Log.AtOpenCompleted(), 'ApplicationArea() in the OnCompanyOpenCompleted subscriber');
    end;
}
#endif
