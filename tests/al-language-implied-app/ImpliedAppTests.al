// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the fixture apps tests/al-language-implied-a .. -e2b (objects 62750..62819).
// Probe: al-runner issue 10121, the review matrix of al-runner PR 10138. An app whose app.json sets `platform` and `application` and
//   declares System Application and other apps, but not Base Application, compiles against Base Application, Business Foundation and
//   System Application (the `Application` app and what it depends on). Each fixture flips one fact of corpus fixture Login E
//   (corpus PR 1869): the number of corpus apps, a chain of such apps, an app over the empty-list form, an app over an app that
//   declares Base Application, a Business Foundation and a System object, an `application` floor of 1.0.0.0 and 24.0.0.0. This test
//   app is itself in the form (it declares System Application, the main coverage app and the fixtures).
// Facts (BC 27.5, 28.5 and 29.0, standalone apps and this corpus case):
//   - every fixture and this app compile and publish; the Base Application, Business Foundation and System objects they use run.
//   - NavApp.GetModuleInfo(X).Dependencies lists the declared dependencies and, for an app with `application`, one more entry:
//     the app "Application" (Microsoft). It does not list Base Application, Business Foundation or System for such an app. The
//     list is in the order of the dependency ids (guid order), not in the declared order.
//   - the subscribers of one event across the apps run in the order the Subscribers test pins.
// Not in this case (measured with the compiler only, see the PR): `application` above the build (30.0.0.0) does not compile
//   (AL1022, no Application package of that version); runtime 12.0 and 15.0 compile (CI patches every app's runtime, so a fixture
//   cannot pin it); an app with `platform` only that uses Base Application does not compile (AL0185).
// BC versions: 27 - 29

codeunit 62820 "IA Implied App Tests"
{
    Subtype = Test;

    [Test]
    procedure Deps_A_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('d173f49a-6f20-573f-846d-6324bc38509d'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_B_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('9ac9119b-d37d-5174-975f-fc7ffe263cfb'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_D_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('e9010298-2812-5527-bdbe-f4ecaebc2639'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('86d8281f-d510-5d81-a42b-9375f00cdccc'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E4_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('6f32701f-19b6-57e7-8842-3bd22857cee3'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_C_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('6c4103c4-4b74-5610-a591-2709e8d7699e'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E5_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('3f8a914b-bc06-5863-9efb-ddf99e932c5d'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_P_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('7de344e5-227b-53ff-b61a-3d678d446e90'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E5P_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('35c58278-ca60-5eab-9213-07fe14e8ea84'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_H_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('f7af68b9-19c8-5ca0-a8c6-2ce4dcb6f819'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E6_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('19d0a408-9681-5655-91a9-cb7e700fd8a2'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E8_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('ba1e026c-cc41-51d4-8365-e12d65f13d14'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E2a_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('18b42421-a6f1-55dd-9f00-7536f71051c2'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_E2b_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('fd3c3078-93a6-5527-aaab-816323098cd7'));
        Observer.Finish();
    end;

    [Test]
    procedure Deps_TestApp_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('5772ed3a-b946-5994-aed8-152c3ead5007'));
        Observer.Finish();
    end;

    [Test]
    procedure Subscribers_AcrossApps_Order()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "IA A Pub";
    begin
        Observer.Observe('order', Pub.Ping());
        Observer.Finish();
    end;

    [Test]
    procedure Use_BaseApplication_FromEveryFixture()
    var
        Observer: Codeunit "Probe Observer";
        UE: Codeunit "IA E Use";
        UE4: Codeunit "IA E4 Use";
        UC: Codeunit "IA C Use";
        UE5: Codeunit "IA E5 Use";
        UP: Codeunit "IA P Use";
        UE5P: Codeunit "IA E5P Use";
        UE6: Codeunit "IA E6 Use";
        UE8: Codeunit "IA E8 Use";
        UE2a: Codeunit "IA E2a Use";
        UE2b: Codeunit "IA E2b Use";
    begin
        Observer.Observe('E', UE.UseBase());
        Observer.Observe('E4', UE4.UseBase());
        Observer.Observe('C', UC.UseBase());
        Observer.Observe('E5', UE5.UseBase());
        Observer.Observe('P', UP.UseBase());
        Observer.Observe('E5P', UE5P.UseBase());
        Observer.Observe('E6', UE6.UseBase());
        Observer.Observe('E8', UE8.UseBase());
        Observer.Observe('E2a', UE2a.UseBase());
        Observer.Observe('E2b', UE2b.UseBase());
        Observer.Finish();
    end;

    [Test]
    procedure Use_FoundationAndSystem_E6E8()
    var
        Observer: Codeunit "Probe Observer";
        E6: Codeunit "IA E6 Use";
        E8: Codeunit "IA E8 Use";
    begin
        Observer.Observe('E6 foundation', E6.UseFoundation());
        Observer.Observe('E6 system', E6.UseSystem());
        Observer.Observe('E8 foundation', E8.UseFoundation());
        Observer.Observe('E8 system', E8.UseSystem());
        Observer.Finish();
    end;

    [Test]
    procedure Use_BaseApplication_InTestApp()
    var
        Observer: Codeunit "Probe Observer";
        CompanyInformation: Record "Company Information";
    begin
        Observer.Observe('caption', CompanyInformation.TableCaption());
        Observer.Finish();
    end;

    local procedure DepsOf(AppId: Guid): Text
    var
        Info: ModuleInfo;
        D: ModuleDependencyInfo;
        Out: Text;
    begin
        NavApp.GetModuleInfo(AppId, Info);
        foreach D in Info.Dependencies() do
            Out += D.Name() + ' (' + D.Publisher() + '); ';
        exit(Out);
    end;
}
