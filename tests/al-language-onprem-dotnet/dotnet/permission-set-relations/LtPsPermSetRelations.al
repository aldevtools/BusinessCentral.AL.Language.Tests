// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; LT PS Cell (LtPsCell.al); the permission sets of LtPsSets.al
// Probe: al-runner issue 10439, the tests of system (metadata) permission sets. NavUserAccountHelper.GetPermissionSetRelations is described in LtPsCell.al.
// local object: the test codeunit holds the call shapes under test
// BC versions: 27.5+

codeunit 99243 "LT PS Perm Set Relations"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT PS Cell";

    local procedure Own(): Guid
    begin
        exit(Cell.OwnAppId());
    end;

    local procedure Base(): Guid
    begin
        exit(Cell.BaseAppId());
    end;

    local procedure Null(): Guid
    var
        Id: Guid;
    begin
        exit(Id);
    end;

    [Test]
    procedure M_Depth0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth 0', Cell.Safe('LTPS ROOT', Own(), 0, 0, 12, false));
        Observer.Expect('depth 0', 'n=4 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth 1', Cell.Safe('LTPS ROOT', Own(), 0, 1, 12, false));
        Observer.Expect('depth 1', 'n=7 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth 2', Cell.Safe('LTPS ROOT', Own(), 0, 2, 12, false));
        Observer.Expect('depth 2', 'n=8 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS DEEP/OWN/0>D365 BASIC/BASE/0 t0 i2 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth 3', Cell.Safe('LTPS ROOT', Own(), 0, 3, 8, false));
        Observer.Expect('depth 3', 'n=10 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS DEEP/OWN/0>D365 BASIC/BASE/0 t0 i2 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i3');
        Observer.Verify();
    end;

    // The tree of D365 BASIC below LTPS DEEP is Microsoft's: only the first items, never its count.
    [Test]
    procedure M_Depth4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth 4', Cell.Head('LTPS ROOT', Own(), 0, 4, 4));
        Observer.Expect('depth 4', 'first 4 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_DepthMax_FirstItems()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth max', Cell.Head('LTPS ROOT', Own(), 0, 2147483647, 2));
        Observer.Expect('depth max', 'first 2 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_DepthMax_OwnSets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth max', Cell.Safe('LTPS EXTBASE', Own(), 0, 2147483647, 6, false));
        Observer.Expect('depth max', 'n=2 | LTPS EXTBASE/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS EXTBASE/OWN/0>LTPS EXTADDED/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_DepthNegative_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth -1', Cell.Safe('LTPS ROOT', Own(), 0, -1, 5, false));
        Observer.Expect('depth -1', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_DepthNegative_Min()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('depth min', Cell.Safe('LTPS ROOT', Own(), 0, -2147483647, 5, false));
        Observer.Expect('depth min', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Role_NoRelations()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('lone', Cell.Safe('LTPS LONE', Own(), 0, 3, 5, false));
        Observer.Expect('lone', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Role_Unknown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('unknown', Cell.Safe('LTPS NOPE', Own(), 0, 3, 5, false));
        Observer.Expect('unknown', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Role_LowerCase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('lower case', Cell.Safe('ltps root', Own(), 0, 0, 5, false));
        Observer.Expect('lower case', 'n=4 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Role_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('empty', Cell.Safe('', Own(), 0, 3, 5, false));
        Observer.Expect('empty', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Scope_TenantOnSystemSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('tenant scope', Cell.Safe('LTPS ROOT', Own(), 1, 0, 3, false));
        Observer.Expect('tenant scope', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Scope_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('scope 2', Cell.Safe('LTPS ROOT', Own(), 2, 0, 3, false));
        Observer.Expect('scope 2', 'ERROR[DotNetInvoke:NotImplemented] A call to Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations failed with this message: Scope');
        Observer.Verify();
    end;

    [Test]
    procedure M_Scope_Minus1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('scope -1', Cell.Safe('LTPS ROOT', Own(), -1, 0, 3, false));
        Observer.Expect('scope -1', 'ERROR[DotNetInvoke:NotImplemented] A call to Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations failed with this message: Scope');
        Observer.Verify();
    end;

    [Test]
    procedure M_App_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('root own app', Cell.Safe('LTPS ROOT', Own(), 0, 0, 3, false));
        Observer.Expect('root own app', 'n=4 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_App_Base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('basic base app', Cell.Safe('D365 BASIC', Base(), 0, 0, 3, false));
        Observer.Expect('basic base app', 'n=2 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/BASE/0>D365 BASIC - EDIT/BASE/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_App_Null()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('super null app', Cell.Safe('SUPER', Null(), 0, 0, 3, false));
        Observer.Expect('super null app', 'n=3 | SUPER/NULL/0>APPLICATION OBJECTS - EXEC/SYSAPP/0 t0 i0 | SUPER/NULL/0>SUPER (DATA)/SYSAPP/0 t0 i0 | SUPER/NULL/0>SYSTEM OBJECTS - EXEC/SYSAPP/0 t0 i0');
        Observer.Verify();
    end;

    // An App ID argument that is not the own app of the set: see the guards of each test.
    [Test]
    procedure M_AppMismatch_RootNullApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('root null app', Cell.Safe('LTPS ROOT', Null(), 0, 0, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('root null app', 'n=0');
#else
        Observer.Expect('root null app', 'n=4 | LTPS ROOT/NULL/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/NULL/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/NULL/0>LTPS MID/OWN/0 t0 i0 | LTPS ROOT/NULL/0>LTPS ZLEAF/OWN/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure M_AppMismatch_RootBaseApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('root base app', Cell.Safe('LTPS ROOT', Base(), 0, 0, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('root base app', 'n=0');
#else
        Observer.Expect('root base app', 'n=4 | LTPS ROOT/BASE/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/BASE/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/BASE/0>LTPS MID/OWN/0 t0 i0 | LTPS ROOT/BASE/0>LTPS ZLEAF/OWN/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure M_AppMismatch_BasicOwnApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('basic own app', Cell.Safe('D365 BASIC', Own(), 0, 0, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('basic own app', 'n=0');
#else
        Observer.Expect('basic own app', 'n=2 | D365 BASIC/OWN/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/OWN/0>D365 BASIC - EDIT/BASE/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure M_AppMismatch_BasicNullApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('basic null app', Cell.Safe('D365 BASIC', Null(), 0, 0, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('basic null app', 'n=0');
#else
        Observer.Expect('basic null app', 'n=2 | D365 BASIC/NULL/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/NULL/0>D365 BASIC - EDIT/BASE/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure M_AppMismatch_Depth1_NullApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('root null app depth 1', Cell.Safe('LTPS ROOT', Null(), 0, 1, 12, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('root null app depth 1', 'n=0');
#else
        Observer.Expect('root null app depth 1', 'n=7 | LTPS ROOT/NULL/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/NULL/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/NULL/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS ROOT/NULL/0>LTPS ZLEAF/OWN/0 t0 i0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure M_AppMismatch_Depth1_BaseApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('basic own app depth 1', Cell.Safe('D365 BASIC', Own(), 0, 1, 6, false));
// The App ID argument: 27.5 and 28.5 find the set by its Role ID, whatever the App ID, and echo the argument in the items they list; 29.0 finds no set when the App ID is not the set's own app (n=0).
#if BC29PLUS
        Observer.Expect('basic own app depth 1', 'n=0');
#else
        Observer.Expect('basic own app depth 1', 'n=3 | D365 BASIC/OWN/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/OWN/0>D365 BASIC - EDIT/BASE/0 t0 i0 | D365 BASIC - EDIT/BASE/0>D365 BASIC - READ/BASE/0 t0 i1');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure M_Basic_Depth0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('basic 0', Cell.Safe('D365 BASIC', Base(), 0, 0, 12, false));
        Observer.Expect('basic 0', 'n=2 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/BASE/0>D365 BASIC - EDIT/BASE/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Basic_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('basic 1', Cell.Safe('D365 BASIC', Base(), 0, 1, 4, false));
        Observer.Expect('basic 1', 'n=3 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/BASE/0>D365 BASIC - EDIT/BASE/0 t0 i0 | D365 BASIC - EDIT/BASE/0>D365 BASIC - READ/BASE/0 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure M_Super()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('super', Cell.Safe('SUPER', Null(), 0, 3, 6, false));
        Observer.Expect('super', 'n=3 | SUPER/NULL/0>APPLICATION OBJECTS - EXEC/SYSAPP/0 t0 i0 | SUPER/NULL/0>SUPER (DATA)/SYSAPP/0 t0 i0 | SUPER/NULL/0>SYSTEM OBJECTS - EXEC/SYSAPP/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Extension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('extended', Cell.Safe('LTPS EXTBASE', Own(), 0, 1, 6, false));
        Observer.Expect('extended', 'n=2 | LTPS EXTBASE/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS EXTBASE/OWN/0>LTPS EXTADDED/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Status()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('status', Cell.Safe('LTPS ROOT', Own(), 0, 1, 6, true));
        Observer.Expect('status', 'n=7 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 s2 xYes pNo | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 s2 xYes pNo | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 s2 xYes pNo | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 s1 xNo pYes | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 s2 xYes pNo | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 s1 xNo pYes');
        Observer.Verify();
    end;

    [Test]
    procedure M_ScopeArgument_Option()
    var
        Observer: Codeunit "Probe Observer";
        Helper: DotNet LtPsHelper;
        Arr: DotNet LtPsRelations;
        Scope: Option System,Tenant;
    begin
        Cell.Initialize();
        Scope := Scope::System;
        Arr := Helper.GetPermissionSetRelations('LTPS ROOT', Own(), Scope, 0);
        Observer.Observe('option variable', Format(Arr.Length));
        Observer.Expect('option variable', '4');
        Observer.Verify();
    end;

    [Test]
    procedure M_RoleAndScopeArgument_CodeAndFieldOption()
    var
        Observer: Codeunit "Probe Observer";
        Helper: DotNet LtPsHelper;
        Arr: DotNet LtPsRelations;
        AccessControl: Record "Access Control";
        Role: Code[30];
    begin
        Cell.Initialize();
        Role := 'ltps root';
        Arr := Helper.GetPermissionSetRelations(Role, Own(), AccessControl.Scope::System, 0);
        Observer.Observe('code variable and field option', Format(Arr.Length));
        Observer.Expect('code variable and field option', '4');
        Observer.Verify();
    end;
}
