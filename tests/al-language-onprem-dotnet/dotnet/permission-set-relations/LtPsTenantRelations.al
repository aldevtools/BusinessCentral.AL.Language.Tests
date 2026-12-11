// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; LT PS Cell (LtPsCell.al); the permission sets of LtPsSets.al
// Probe: al-runner issue 10439, the tests of tenant permission sets (Tenant Permission Set and Tenant Permission Set Rel. rows written by the test).
//   NavUserAccountHelper.GetPermissionSetRelations is described in LtPsCell.al.
// local object: the test codeunit holds the call shapes under test
// BC versions: 27.5+

codeunit 99244 "LT PS Tenant Relations"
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

    // T1A includes T1C, T1B (inserted in this order) and excludes T1X; T1B includes T1D; T1D includes the system set LTPS ZLEAF.
    local procedure Chain()
    begin
        Cell.NewTenantSet('LTPS T1A');
        Cell.NewTenantSet('LTPS T1B');
        Cell.NewTenantSet('LTPS T1C');
        Cell.NewTenantSet('LTPS T1D');
        Cell.NewTenantSet('LTPS T1X');
        Cell.TenantRel('LTPS T1A', 'LTPS T1C', 0);
        Cell.TenantRel('LTPS T1A', 'LTPS T1B', 0);
        Cell.TenantRel('LTPS T1A', 'LTPS T1X', 1);
        Cell.TenantRel('LTPS T1B', 'LTPS T1D', 0);
        Cell.Rel('LTPS T1D', 'LTPS ZLEAF', Own(), 0, 0);
    end;

    [Test]
    procedure T_Chain_Depths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('depth 0', Cell.Safe('LTPS T1A', Null(), 1, 0, 8, false));
        Observer.Observe('depth 1', Cell.Safe('LTPS T1A', Null(), 1, 1, 8, false));
        Observer.Observe('depth 2', Cell.Safe('LTPS T1A', Null(), 1, 2, 8, false));
        Observer.Observe('depth 9', Cell.Safe('LTPS T1A', Null(), 1, 9, 8, false));
        Observer.Expect('depth 0', 'n=3 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Expect('depth 1', 'n=4 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i1 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Expect('depth 2', 'n=5 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i1 | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i2 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Expect('depth 9', 'n=5 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i1 | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i2 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_Status()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('status', Cell.Safe('LTPS T1A', Null(), 1, 9, 8, true));
        Observer.Expect('status', 'n=5 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 s0 xNo pNo | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i1 s0 xNo pNo | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i2 s0 xNo pNo | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 s0 xNo pNo | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0 s2 xYes pNo');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_ArgumentMismatch_SystemScope()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('system scope', Cell.Safe('LTPS T1A', Null(), 0, 1, 3, false));
        Observer.Expect('system scope', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_ArgumentMismatch_OwnApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('own app', Cell.Safe('LTPS T1A', Own(), 1, 1, 3, false));
        Observer.Expect('own app', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_ArgumentMismatch_BaseApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('base app', Cell.Safe('LTPS T1A', Base(), 1, 1, 3, false));
        Observer.Expect('base app', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_ArgumentMismatch_LowerCase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('lower case', Cell.Safe('ltps t1a', Null(), 1, 0, 3, false));
        Observer.Expect('lower case', 'n=3 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_Root_Inner()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('inner', Cell.Safe('LTPS T1B', Null(), 1, 9, 4, false));
        Observer.Expect('inner', 'n=2 | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i0 | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_Root_Leaf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('leaf', Cell.Safe('LTPS T1C', Null(), 1, 9, 4, false));
        Observer.Expect('leaf', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_Root_Excluded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('excluded', Cell.Safe('LTPS T1X', Null(), 1, 9, 4, false));
        Observer.Expect('excluded', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_Root_Unknown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('unknown', Cell.Safe('LTPS T1NOPE', Null(), 1, 9, 4, false));
        Observer.Expect('unknown', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_NoSetRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.TenantRel('LTPS T2A', 'LTPS T2B', 0);
        Observer.Observe('relation without set rows', Cell.Safe('LTPS T2A', Null(), 1, 3, 4, false));
        Observer.Expect('relation without set rows', 'n=1 | LTPS T2A/NULL/1>LTPS T2B/NULL/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_MissingTarget_And_NoRelations()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T3A');
        Cell.TenantRel('LTPS T3A', 'LTPS T3MISS', 0);
        Cell.NewTenantSet('LTPS T3B');
        Observer.Observe('missing target', Cell.Safe('LTPS T3A', Null(), 1, 3, 4, false));
        Observer.Observe('no relations', Cell.Safe('LTPS T3B', Null(), 1, 3, 4, false));
        Observer.Expect('missing target', 'n=1 | LTPS T3A/NULL/1>LTPS T3MISS/NULL/1 t0 i0');
        Observer.Expect('no relations', 'n=0');
        Observer.Verify();
    end;

    // The order of siblings: tenant sets inserted Z, B; two sets of one Role ID in different scopes; a system set of another app.
    [Test]
    procedure T_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T4A');
        Cell.NewTenantSet('LTPS T4Z');
        Cell.NewTenantSet('LTPS T4B');
        Cell.NewTenantSet('LTPS ZLEAF');
        Cell.TenantRel('LTPS T4A', 'LTPS T4Z', 0);
        Cell.TenantRel('LTPS T4A', 'LTPS T4B', 0);
        Cell.TenantRel('LTPS T4A', 'LTPS ZLEAF', 0);
        Cell.Rel('LTPS T4A', 'LTPS ZLEAF', Own(), 0, 0);
        Cell.Rel('LTPS T4A', 'D365 BASIC', Base(), 0, 0);
        Cell.Rel('LTPS T4A', 'LTPS T4B', Own(), 0, 0);
        Observer.Observe('order', Cell.Safe('LTPS T4A', Null(), 1, 0, 10, false));
        Observer.Expect('order', 'n=6 | LTPS T4A/NULL/1>D365 BASIC/BASE/0 t0 i0 | LTPS T4A/NULL/1>LTPS T4B/NULL/1 t0 i0 | LTPS T4A/NULL/1>LTPS T4B/OWN/0 t0 i0 | LTPS T4A/NULL/1>LTPS T4Z/NULL/1 t0 i0 | LTPS T4A/NULL/1>LTPS ZLEAF/NULL/1 t0 i0 | LTPS T4A/NULL/1>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Cycle_TwoSets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T5A');
        Cell.NewTenantSet('LTPS T5B');
        Cell.TenantRel('LTPS T5A', 'LTPS T5B', 0);
        Cell.TenantRel('LTPS T5B', 'LTPS T5A', 0);
        Observer.Observe('two sets depth 0', Cell.Safe('LTPS T5A', Null(), 1, 0, 6, false));
        Observer.Observe('two sets depth 3', Cell.Safe('LTPS T5A', Null(), 1, 3, 6, false));
        Observer.Expect('two sets depth 0', 'n=1 | LTPS T5A/NULL/1>LTPS T5B/NULL/1 t0 i0');
        Observer.Expect('two sets depth 3', 'n=1 | LTPS T5A/NULL/1>LTPS T5B/NULL/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Cycle_Self()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T5C');
        Cell.TenantRel('LTPS T5C', 'LTPS T5C', 0);
        Observer.Observe('self depth 0', Cell.Safe('LTPS T5C', Null(), 1, 0, 6, false));
        Observer.Observe('self depth 2', Cell.Safe('LTPS T5C', Null(), 1, 2, 6, false));
        Observer.Expect('self depth 0', 'n=0');
        Observer.Expect('self depth 2', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Diamond()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T6A');
        Cell.NewTenantSet('LTPS T6B');
        Cell.NewTenantSet('LTPS T6C');
        Cell.NewTenantSet('LTPS T6D');
        Cell.TenantRel('LTPS T6A', 'LTPS T6B', 0);
        Cell.TenantRel('LTPS T6A', 'LTPS T6C', 0);
        Cell.TenantRel('LTPS T6B', 'LTPS T6D', 0);
        Cell.TenantRel('LTPS T6C', 'LTPS T6D', 0);
        Observer.Observe('diamond', Cell.Safe('LTPS T6A', Null(), 1, 5, 8, false));
        Observer.Expect('diamond', 'n=4 | LTPS T6A/NULL/1>LTPS T6B/NULL/1 t0 i0 | LTPS T6B/NULL/1>LTPS T6D/NULL/1 t0 i1 | LTPS T6A/NULL/1>LTPS T6C/NULL/1 t0 i0 | LTPS T6C/NULL/1>LTPS T6D/NULL/1 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure T_IncludesBase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T7A');
        Cell.Rel('LTPS T7A', 'D365 BASIC', Base(), 0, 0);
        Observer.Observe('depth 0', Cell.Safe('LTPS T7A', Null(), 1, 0, 4, false));
        Observer.Observe('depth 1', Cell.Safe('LTPS T7A', Null(), 1, 1, 4, false));
        Observer.Expect('depth 0', 'n=1 | LTPS T7A/NULL/1>D365 BASIC/BASE/0 t0 i0');
        Observer.Expect('depth 1', 'n=3 | LTPS T7A/NULL/1>D365 BASIC/BASE/0 t0 i0 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i1 | D365 BASIC/BASE/0>D365 BASIC - EDIT/BASE/0 t0 i1');
        Observer.Verify();
    end;

    // A system relation needs a related App ID (the insert is refused otherwise); a tenant relation may carry one.
    [Test]
    procedure T_RelatedTenantSetWithApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T8A');
        Cell.Rel('LTPS T8A', 'LTPS LONE', Own(), 1, 0);
        Observer.Observe('tenant relation with an app id', Cell.Safe('LTPS T8A', Null(), 1, 2, 6, false));
        Observer.Expect('tenant relation with an app id', 'n=1 | LTPS T8A/NULL/1>LTPS LONE/OWN/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_DiamondWithChildren()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.TenantRel('LTPS TDA', 'LTPS TDB', 0);
        Cell.TenantRel('LTPS TDA', 'LTPS TDC', 0);
        Cell.TenantRel('LTPS TDB', 'LTPS TDD', 0);
        Cell.TenantRel('LTPS TDC', 'LTPS TDD', 0);
        Cell.TenantRel('LTPS TDD', 'LTPS TDE', 0);
        Observer.Observe('shared set with a child', Cell.Safe('LTPS TDA', Null(), 1, 9, 10, false));
        Observer.Expect('shared set with a child', 'n=6 | LTPS TDA/NULL/1>LTPS TDB/NULL/1 t0 i0 | LTPS TDB/NULL/1>LTPS TDD/NULL/1 t0 i1 | LTPS TDD/NULL/1>LTPS TDE/NULL/1 t0 i2 | LTPS TDA/NULL/1>LTPS TDC/NULL/1 t0 i0 | LTPS TDC/NULL/1>LTPS TDD/NULL/1 t0 i1 | LTPS TDD/NULL/1>LTPS TDE/NULL/1 t0 i2');
        Observer.Verify();
    end;

    [Test]
    procedure T_Cycle_ThreeSets()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.TenantRel('LTPS TEA', 'LTPS TEB', 0);
        Cell.TenantRel('LTPS TEB', 'LTPS TEC', 0);
        Cell.TenantRel('LTPS TEC', 'LTPS TEA', 0);
        Observer.Observe('three sets', Cell.Safe('LTPS TEA', Null(), 1, 9, 6, false));
        Observer.Expect('three sets', 'n=2 | LTPS TEA/NULL/1>LTPS TEB/NULL/1 t0 i0 | LTPS TEB/NULL/1>LTPS TEC/NULL/1 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure T_Cycle_BelowTheRoot()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.TenantRel('LTPS TFA', 'LTPS TFB', 0);
        Cell.TenantRel('LTPS TFB', 'LTPS TFC', 0);
        Cell.TenantRel('LTPS TFC', 'LTPS TFB', 0);
        Observer.Observe('cycle below the root', Cell.Safe('LTPS TFA', Null(), 1, 9, 6, false));
        Observer.Expect('cycle below the root', 'n=2 | LTPS TFA/NULL/1>LTPS TFB/NULL/1 t0 i0 | LTPS TFB/NULL/1>LTPS TFC/NULL/1 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure T_Cycle_ExcludeThenIncludeBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.TenantRel('LTPS TGA', 'LTPS TGB', 1);
        Cell.TenantRel('LTPS TGB', 'LTPS TGA', 0);
        Observer.Observe('exclude then include back', Cell.Safe('LTPS TGA', Null(), 1, 9, 6, false));
        Observer.Expect('exclude then include back', 'n=1 | LTPS TGA/NULL/1>LTPS TGB/NULL/1 t1 i0');
        Observer.Verify();
    end;

    // The sort order of siblings whose names differ in a space, a hyphen, a dot, an underscore, a digit and a letter.
    [Test]
    procedure T_OrderPunctuation()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.TenantRel('LTPS TPA', 'LTPS TB-1', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TB 2', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TB_3', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TB1', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TB.4', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TBA', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TB(5)', 0);
        Cell.TenantRel('LTPS TPA', 'LTPS TB', 0);
        Observer.Observe('punctuation order', Cell.Safe('LTPS TPA', Null(), 1, 0, 10, false));
        Observer.Expect('punctuation order', 'n=8 | LTPS TPA/NULL/1>LTPS TB/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TB 2/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TB_3/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TB-1/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TB.4/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TB(5)/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TB1/NULL/1 t0 i0 | LTPS TPA/NULL/1>LTPS TBA/NULL/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_ExcludedHasChildren()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS T9A');
        Cell.NewTenantSet('LTPS T9B');
        Cell.NewTenantSet('LTPS T9C');
        Cell.TenantRel('LTPS T9A', 'LTPS T9B', 1);
        Cell.TenantRel('LTPS T9B', 'LTPS T9C', 0);
        Observer.Observe('excluded with children', Cell.Safe('LTPS T9A', Null(), 1, 3, 6, false));
        Observer.Expect('excluded with children', 'n=2 | LTPS T9A/NULL/1>LTPS T9B/NULL/1 t1 i0 | LTPS T9B/NULL/1>LTPS T9C/NULL/1 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure T_IncludesExtendedSystemSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS TAA');
        Cell.Rel('LTPS TAA', 'LTPS EXTBASE', Own(), 0, 0);
        Observer.Observe('system set with an extension', Cell.Safe('LTPS TAA', Null(), 1, 3, 6, false));
        Observer.Expect('system set with an extension', 'n=3 | LTPS TAA/NULL/1>LTPS EXTBASE/OWN/0 t0 i0 | LTPS EXTBASE/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS EXTBASE/OWN/0>LTPS EXTADDED/OWN/0 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_DepthNegative()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('depth -1', Cell.Safe('LTPS T1A', Null(), 1, -1, 5, false));
        Observer.Observe('depth min', Cell.Safe('LTPS T1A', Null(), 1, -2147483647, 5, false));
        Observer.Expect('depth -1', 'n=0');
        Observer.Expect('depth min', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_DepthMax()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('depth max', Cell.Safe('LTPS T1A', Null(), 1, 2147483647, 8, false));
        Observer.Expect('depth max', 'n=5 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i1 | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i2 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_Scope2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('scope 2', Cell.Safe('LTPS T1A', Null(), 2, 0, 3, false));
        Observer.Expect('scope 2', 'ERROR[DotNetInvoke:NotImplemented] A call to Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations failed with this message: Scope');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_ScopeMinus1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Chain();
        Observer.Observe('scope -1', Cell.Safe('LTPS T1A', Null(), -1, 0, 3, false));
        Observer.Expect('scope -1', 'ERROR[DotNetInvoke:NotImplemented] A call to Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations failed with this message: Scope');
        Observer.Verify();
    end;

    // A tenant set cannot include SUPER or SECURITY (the relation is refused when written), so no tenant walk reaches them.
    [Test]
    procedure T_TenantSet_IncludesSecurity()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Cell.NewTenantSet('LTPS TSEC');
        asserterror Cell.Rel('LTPS TSEC', 'SECURITY', Null(), 0, 0);
        Observer.Observe('tenant set includes security', GetLastErrorText());
        Observer.Expect('tenant set includes security', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        asserterror Cell.Rel('LTPS TSEC', 'SUPER', Null(), 0, 0);
        Observer.Observe('tenant set includes super', GetLastErrorText());
        Observer.Expect('tenant set includes super', 'You cannot assign ''SUPER'' or ''SECURITY'' permission set to a permission set relation.');
        Observer.Verify();
    end;
}
