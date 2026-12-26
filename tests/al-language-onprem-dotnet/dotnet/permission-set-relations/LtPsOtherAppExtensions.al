// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; LT PS Cell (LtPsCell.al); the permission sets of tests/al-language-xapp-a/LtPsxXaPermSets.al
// Probe: al-runner issue 10439, permission sets of cross-app fixture A that other apps extend (LtPsOtherAppExtensionSets.al, tests/al-language/objects/permissionset/general/LtPsxMainAppExtension.al), asked directly and through a tenant set.
//   NavUserAccountHelper.GetPermissionSetRelations is described in LtPsCell.al.
// local object: the test codeunit holds the call shapes under test
// BC versions: 27.5+

codeunit 99245 "LT PS Other App Extensions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT PS Cell";

    local procedure Own(): Guid
    begin
        exit(Cell.OwnAppId());
    end;

    local procedure Fixture(): Guid
    begin
        exit(Cell.FixtureAppId());
    end;

    local procedure Null(): Guid
    var
        Id: Guid;
    begin
        exit(Id);
    end;

    [Test]
    procedure X_NoExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 0 depth 1', Cell.Safe('LTPSX BASE0', Fixture(), 0, 1, 6, false));
        Observer.Expect('base 0 depth 1', 'n=1 | LTPSX BASE0/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_OneExtension_Depth0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 1 depth 0', Cell.Safe('LTPSX BASE1', Fixture(), 0, 0, 6, false));
        Observer.Expect('base 1 depth 0', 'n=2 | LTPSX BASE1/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE1/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_OneExtension_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 1 depth 1', Cell.Safe('LTPSX BASE1', Fixture(), 0, 1, 6, false));
        Observer.Expect('base 1 depth 1', 'n=2 | LTPSX BASE1/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE1/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_TwoExtensions_Depth0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 2 depth 0', Cell.Safe('LTPSX BASE2', Fixture(), 0, 0, 8, false));
        Observer.Expect('base 2 depth 0', 'n=3 | LTPSX BASE2/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSX BASE2/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE2/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_TwoExtensions_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 2 depth 1', Cell.Safe('LTPSX BASE2', Fixture(), 0, 1, 8, false));
        Observer.Expect('base 2 depth 1', 'n=3 | LTPSX BASE2/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSX BASE2/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE2/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_OneExtension_OwnAppArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 1 own app', Cell.Safe('LTPSX BASE1', Own(), 0, 1, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('base 1 own app', 'n=0');
#else
        Observer.Expect('base 1 own app', 'n=2 | LTPSX BASE1/OWN/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE1/OWN/0>LTPSX LEAF/FIXA/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure X_OneExtension_NullAppArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 1 null app', Cell.Safe('LTPSX BASE1', Null(), 0, 1, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('base 1 null app', 'n=0');
#else
        Observer.Expect('base 1 null app', 'n=2 | LTPSX BASE1/NULL/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE1/NULL/0>LTPSX LEAF/FIXA/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure X_TwoExtensions_NullAppArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('base 2 null app', Cell.Safe('LTPSX BASE2', Null(), 0, 1, 8, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('base 2 null app', 'n=0');
#else
        Observer.Expect('base 2 null app', 'n=3 | LTPSX BASE2/NULL/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSX BASE2/NULL/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSX BASE2/NULL/0>LTPSX LEAF/FIXA/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure X_TenantSet_IncludesExtendedSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS TXA');
        Cell.Rel('LTPS TXA', 'LTPSX BASE2', Cell.FixtureAppId(), 0, 0);
        Observer.Observe('tenant set depth 2', Cell.Safe('LTPS TXA', Null(), 1, 2, 8, false));
        Observer.Expect('tenant set depth 2', 'n=4 | LTPS TXA/NULL/1>LTPSX BASE2/FIXA/0 t0 i0 | LTPSX BASE2/FIXA/0>LTPSX ADD1/FIXA/0 t0 i1 | LTPSX BASE2/FIXA/0>LTPSX ADD2/FIXA/0 t0 i1 | LTPSX BASE2/FIXA/0>LTPSX LEAF/FIXA/0 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure X_Dup_BaseAndExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('dup base ext', Cell.Safe('LTPSX DUPB', Fixture(), 0, 1, 6, false));
        Observer.Expect('dup base ext', 'n=1 | LTPSX DUPB/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Dup_TwoExtensions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('dup two ext', Cell.Safe('LTPSX DUP2', Fixture(), 0, 1, 6, false));
        Observer.Expect('dup two ext', 'n=2 | LTPSX DUP2/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSX DUP2/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Dup_ExtensionIncludesExcluded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('dup excluded', Cell.Safe('LTPSX DUPX', Fixture(), 0, 1, 6, false));
        Observer.Expect('dup excluded', 'n=1 | LTPSX DUPX/FIXA/0>LTPSX ADD1/FIXA/0 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Dup_SameAppExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('dup same app', Cell.Safe('LTPS SAMEBASE', Own(), 0, 1, 6, false));
        Observer.Expect('dup same app', 'n=1 | LTPS SAMEBASE/OWN/0>LTPS ALEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Security_Depth0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('security 0', Cell.SafeMatch('SECURITY', Null(), 0, 0, 'SECURITY', 'SECURITY - BASEAPP'));
        Observer.Expect('security 0', 'matches=1 | SECURITY/NULL/0>SECURITY - BASEAPP/BASE/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Security_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('security 1', Cell.SafeMatch('SECURITY', Null(), 0, 1, 'SECURITY - BASEAPP', ''));
        Observer.Expect('security 1', 'matches=3 | SECURITY - BASEAPP/BASE/0>AGENT - ADMIN/BASE/0 t0 i1 | SECURITY - BASEAPP/BASE/0>AGENT - DIAGNOSTICS/BASE/0 t0 i1 | SECURITY - BASEAPP/BASE/0>BASEAPP OBJECTS - EXEC/BASE/0 t0 i1');
        Observer.Verify();
    end;

    // SUPER and SECURITY have the null App ID: asked with System Application's or Base Application's App ID they answer on all three majors and echo the
    // argument (a set with its own App ID answers none on 29.0, see LtPsPermSetRelations.al M_AppMismatch).
    [Test]
    procedure X_Security_SystemAppArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('security system app', Cell.SafeMatch('SECURITY', Cell.SysAppId(), 0, 0, 'SECURITY', 'SECURITY - BASEAPP'));
        Observer.Expect('security system app', 'matches=1 | SECURITY/SYSAPP/0>SECURITY - BASEAPP/BASE/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Security_BaseAppArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('security base app', Cell.SafeMatch('SECURITY', Cell.BaseAppId(), 0, 0, 'SECURITY', 'SECURITY - BASEAPP'));
        Observer.Expect('security base app', 'matches=1 | SECURITY/BASE/0>SECURITY - BASEAPP/BASE/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Super_Depth0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('super 0', Cell.SafeMatch('SUPER', Null(), 0, 0, 'SUPER', 'LTPS ZLEAF'));
        Observer.Expect('super 0', 'matches=1 | SUPER/NULL/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Super_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('super 1', Cell.SafeMatch('SUPER', Null(), 0, 1, 'LTPS ZLEAF', ''));
        Observer.Expect('super 1', 'matches=0');
        Observer.Verify();
    end;

    [Test]
    procedure X_Super_SystemAppArgument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('super system app', Cell.SafeMatch('SUPER', Cell.SysAppId(), 0, 0, 'SUPER', 'LTPS ZLEAF'));
        Observer.Expect('super system app', 'matches=1 | SUPER/SYSAPP/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;
}
