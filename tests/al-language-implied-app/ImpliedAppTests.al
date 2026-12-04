// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the fixture apps tests/al-language-implied-a .. -e2b (objects 62750..62819), -h4 and -p4
//   (objects 62830..62839), -s, -t and -u (objects 62840..62854, al-runner issue 10062).
// Probe: al-runner issue 10121, the review matrix of al-runner PR 10138. An app whose app.json sets `platform` and `application` and
//   declares System Application and other apps, but not Base Application, compiles against Base Application, Business Foundation and
//   System Application (the `Application` app and what it depends on). Each fixture flips one fact of corpus fixture Login E
//   (corpus PR 1869): the number of corpus apps, a chain of such apps, an app over the empty-list form, an app over an app that
//   declares Base Application, a Business Foundation and a System object, an `application` floor of 1.0.0.0 and 24.0.0.0. This test
//   app is itself in the form (it declares System Application, the main coverage app and the fixtures).
// Facts (BC 27.5, 28.5 and 29.0 as standalone apps; BC 29.0 for this corpus case before the PR run):
//   - every fixture and this app compile and publish; the Base Application, Business Foundation and System Application objects
//     they use run (Use_* tests).
//   - NavApp.GetModuleInfo(X).Dependencies lists the declared dependencies and, for an app with `application`, one more entry:
//     the app "Application" (Microsoft). It never lists Base Application, Business Foundation or System for such an app; H, which
//     declares Base Application and has no `application`, lists no "Application". The list is in ascending order of the dependency
//     ids, not in the declared order (Deps_* tests).
//   - the OnPing subscribers across the apps run as `E2a;B;C;D;E4;E;E8;E2b;`: every app in ascending app id, each app's
//     dependencies first (depth first, post-order), the order the corpus subscriber-order probes pin; the `Application` edge
//     does not change it here, because it leads only to Microsoft apps (Subscribers_AcrossApps_Order).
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
        Observer.Expect('dependencies', 'System Application (Microsoft); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_B_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('9ac9119b-d37d-5174-975f-fc7ffe263cfb'));
        Observer.Expect('dependencies', 'System Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_D_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('e9010298-2812-5527-bdbe-f4ecaebc2639'));
        Observer.Expect('dependencies', 'System Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('86d8281f-d510-5d81-a42b-9375f00cdccc'));
        Observer.Expect('dependencies', 'System Application (Microsoft); Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E4_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('6f32701f-19b6-57e7-8842-3bd22857cee3'));
        Observer.Expect('dependencies', 'System Application (Microsoft); AL Language Implied B (AL Language); Application (Microsoft); AL Language Implied A (AL Language); AL Language Implied D (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_C_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('6c4103c4-4b74-5610-a591-2709e8d7699e'));
        Observer.Expect('dependencies', 'System Application (Microsoft); AL Language Implied B (AL Language); Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E5_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('3f8a914b-bc06-5863-9efb-ddf99e932c5d'));
        Observer.Expect('dependencies', 'System Application (Microsoft); AL Language Implied C (AL Language); Application (Microsoft); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_P_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('7de344e5-227b-53ff-b61a-3d678d446e90'));
        Observer.Expect('dependencies', 'Application (Microsoft); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E5P_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('35c58278-ca60-5eab-9213-07fe14e8ea84'));
        Observer.Expect('dependencies', 'System Application (Microsoft); AL Language Implied P (AL Language); Application (Microsoft); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_H_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('f7af68b9-19c8-5ca0-a8c6-2ce4dcb6f819'));
        Observer.Expect('dependencies', 'Base Application (Microsoft); System Application (Microsoft); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E6_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('19d0a408-9681-5655-91a9-cb7e700fd8a2'));
        Observer.Expect('dependencies', 'System Application (Microsoft); Application (Microsoft); AL Language Implied H (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E8_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('ba1e026c-cc41-51d4-8365-e12d65f13d14'));
        Observer.Expect('dependencies', 'System Application (Microsoft); Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E2a_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('18b42421-a6f1-55dd-9f00-7536f71051c2'));
        Observer.Expect('dependencies', 'System Application (Microsoft); Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_E2b_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('fd3c3078-93a6-5527-aaab-816323098cd7'));
        Observer.Expect('dependencies', 'System Application (Microsoft); Application (Microsoft); AL Language Implied A (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Deps_TestApp_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('5772ed3a-b946-5994-aed8-152c3ead5007'));
        Observer.Expect('dependencies', 'AL Language Implied E2a (AL Language); AL Language Implied E6 (AL Language); AL Language Implied E5P (AL Language); AL Language Implied E5 (AL Language); System Application (Microsoft); AL Language Implied C (AL Language); AL Language Implied E4 (AL Language); AL Language Implied P (AL Language); AL Language Implied E (AL Language); AL Language Implied B (AL Language); AL Language Coverage Tests (AL Language); AL Language Implied E8 (AL Language); Application (Microsoft); AL Language Implied A (AL Language); AL Language Implied D (AL Language); AL Language Implied H (AL Language); AL Language Implied E2b (AL Language); ');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_AcrossApps_Order()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "IA A Pub";
    begin
        Observer.Observe('order', Pub.Ping());
        Observer.Expect('order', 'E2a;B;C;D;E4;E;E8;E2b;');
        Observer.Verify();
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
        Observer.Expect('E', 'Company Information');
        Observer.Expect('E4', 'Company Information');
        Observer.Expect('C', 'Company Information');
        Observer.Expect('E5', 'Company Information');
        Observer.Expect('P', 'Company Information');
        Observer.Expect('E5P', 'Company Information');
        Observer.Expect('E6', 'Company Information');
        Observer.Expect('E8', 'Company Information');
        Observer.Expect('E2a', 'Company Information');
        Observer.Expect('E2b', 'Company Information');
        Observer.Verify();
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
        Observer.Expect('E6 foundation', 'No. Series|No');
        Observer.Expect('E6 system', 'AllObj|YQ==');
        Observer.Expect('E8 foundation', 'No. Series|No');
        Observer.Expect('E8 system', 'AllObj|YQ==');
        Observer.Verify();
    end;

    [Test]
    procedure Use_BaseApplication_InTestApp()
    var
        Observer: Codeunit "Probe Observer";
        CompanyInformation: Record "Company Information";
    begin
        Observer.Observe('caption', CompanyInformation.TableCaption());
        Observer.Expect('caption', 'Company Information');
        Observer.Verify();
    end;

    // al-runner issue 10149: the order of one event's subscribers across Base Application (its own subscriber) and the fixture
    // apps. Form E: E2a, E5, E5P, E6, E; declares Base Application: H, H4; empty-list form: P, P4; no `application`: B.
    // Ids below Base Application's (437dbf0e): E2a, E6, P4, E5P, H4, E5. Above: E, P, B, H.
    [Test]
    procedure Subscribers_BaseAppEvent_Order()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Codeunit WhseEmplLocationBuffer;
        ItemTrackingDocManagement: Codeunit "Item Tracking Doc. Management";
        Saved: Text;
        Log: Text;
        Result: Integer;
    begin
        // Base Application's subscriber (codeunit "Asm. Item Tracking Mgt.") sets Sign to -1 for table Posted Assembly Line; each fixture
        // logs the value it receives, so "=0" marks a subscriber that ran before Base Application's.
        Saved := Buffer.GetWarehouseEmployeeLocationFilter();
        Buffer.SetWarehouseEmployeeLocationFilter('');
        Result := ItemTrackingDocManagement.TableSignFactor(Database::"Posted Assembly Line");
        Log := Buffer.GetWarehouseEmployeeLocationFilter();
        Buffer.SetWarehouseEmployeeLocationFilter(Saved);
        Observer.Observe('result', Format(Result));
        Observer.Observe('order', Log);
        Observer.Expect('result', '-1');
        Observer.Expect('order', 'E2a=-1;H=-1;E6=-1;P4=-1;P=-1;E5P=-1;H4=-1;E5=-1;E=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_BaseAppEvent_NoBaseSubscriber_Order()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Codeunit WhseEmplLocationBuffer;
        ItemTrackingDocManagement: Codeunit "Item Tracking Doc. Management";
        Saved: Text;
        Log: Text;
        Result: Integer;
    begin
        // The same event for a table no Base Application subscriber handles: the order of the fixtures alone.
        Saved := Buffer.GetWarehouseEmployeeLocationFilter();
        Buffer.SetWarehouseEmployeeLocationFilter('');
        Result := ItemTrackingDocManagement.TableSignFactor(Database::"Warehouse Employee");
        Log := Buffer.GetWarehouseEmployeeLocationFilter();
        Buffer.SetWarehouseEmployeeLocationFilter(Saved);
        Observer.Observe('result', Format(Result));
        Observer.Observe('order', Log);
        Observer.Expect('result', '1');
        Observer.Expect('order', 'E2a=0;H=0;E6=0;P4=0;P=0;E5P=0;H4=0;E5=0;E=0;');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_BaseAppTableEvent_Order()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Codeunit WhseEmplLocationBuffer;
        TempWarehouseEmployee: Record "Warehouse Employee" temporary;
        Saved: Text;
        Log: Text;
    begin
        // OnAfterInsertEvent of table Warehouse Employee (temporary record, Insert(false)). Base Application's subscriber
        // (codeunit WhseEmplLocationBuffer) clears the filter text: the log keeps only what ran after it; "M;" stays when none ran before.
        Saved := Buffer.GetWarehouseEmployeeLocationFilter();
        Buffer.SetWarehouseEmployeeLocationFilter('M;');
        TempWarehouseEmployee."User ID" := 'IAPROBE';
        TempWarehouseEmployee.Insert();
        Log := Buffer.GetWarehouseEmployeeLocationFilter();
        Buffer.SetWarehouseEmployeeLocationFilter(Saved);
        Observer.Observe('order', Log);
        Observer.Expect('order', 'E2a;H;E6;P4;P;E5P;H4;E5;E;');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_CorpusAppEvent_Order()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "IA A Pub";
    begin
        // An event of fixture A: subscribers B (no `application`), E2a and E (form E), H4 (declares Base Application).
        Observer.Observe('order', Pub.Pong());
        Observer.Expect('order', 'E2a;H4;B;E;');
        Observer.Verify();
    end;

    // al-runner issue 10062 (readings first taken by SShadowS on BC 28.4): fixture S, application floor, System Application declared. GetModuleInfo from this app,
    // and GetCurrentModuleInfo inside the fixture (the error text of its codeunit 62840).
    [Test]
    procedure Deps_S_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('5486410b-0889-560e-a749-c5f3a7de466c'));
        Observer.Observe('current_module_info', CurrentDepsOf(62840));
        Observer.Expect('dependencies', 'System Application (Microsoft); Application (Microsoft); ');
        Observer.Expect('current_module_info', '2: System Application (Microsoft); Application (Microsoft); ');
        Observer.Verify();
    end;

    // al-runner issue 10062 (readings first taken by SShadowS on BC 28.4): fixture T, application floor, Base Application declared only. GetModuleInfo from this app,
    // and GetCurrentModuleInfo inside the fixture (the error text of its codeunit 62845).
    [Test]
    procedure Deps_T_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('d28dc875-e2fa-5a68-a394-09fd1043c93a'));
        Observer.Observe('current_module_info', CurrentDepsOf(62845));
        Observer.Expect('dependencies', 'Base Application (Microsoft); Application (Microsoft); ');
        Observer.Expect('current_module_info', '2: Base Application (Microsoft); Application (Microsoft); ');
        Observer.Verify();
    end;

    // al-runner issue 10062 (readings first taken by SShadowS on BC 28.4): fixture U, platform floor only, no dependencies. GetModuleInfo from this app,
    // and GetCurrentModuleInfo inside the fixture (the error text of its codeunit 62850).
    [Test]
    procedure Deps_U_ModuleInfoList()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dependencies', DepsOf('95e0e187-5ec7-5305-9e6d-c367d3ce8990'));
        Observer.Observe('current_module_info', CurrentDepsOf(62850));
        Observer.Expect('dependencies', '');
        Observer.Expect('current_module_info', '0: ');
        Observer.Verify();
    end;

    local procedure CurrentDepsOf(CodeunitId: Integer): Text
    begin
        ClearLastError();
        if Codeunit.Run(CodeunitId) then
            exit('no error');
        exit(GetLastErrorText());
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
