// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; the permission sets of LtPsSets.al
// Probe: al-runner issue 10439. Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations(roleId, appId, scope, maxLevel) answers a
//   NavPermissionSetRelation[] (Length, GetValue) of the relations of a permission set; each item has RoleId, AppId, Scope, RelatedRoleId, RelatedAppId,
//   RelatedScope, RelationType, Indent and Status. It walks the includes and excludes of the set depth first (Indent = level, 0 for the set's own relations),
//   to maxLevel, and lists the children of each node in the order of Role ID, App ID and Scope. The metadata relations are
//   the Metadata Permission Set Rel. rows (2000000252), the tenant relations the Tenant Permission Set Rel. rows (2000000253).
//   Scope 0 is System, 1 is Tenant. RelationType 0 is Include, 1 is Exclude.
// BC versions: 27, 28, 29

dotnet
{
    assembly("Microsoft.Dynamics.Nav.NavUserAccount")
    {
        type("Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper"; LtPsHelper) { }
        type("Microsoft.Dynamics.Nav.NavUserAccount.NavPermissionSetRelation"; LtPsRelation) { }
        type("Microsoft.Dynamics.Nav.NavUserAccount.NavPermissionSetRelation[]"; LtPsRelations) { }
    }
}

codeunit 99242 "LT PS Cell"
{
    var
        Helper: DotNet LtPsHelper;

    procedure OwnAppId(): Guid
    var
        ModuleInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(ModuleInfo);
        exit(ModuleInfo.Id());
    end;

    local procedure G(Id: Guid): Text
    var
        Null: Guid;
    begin
        if Id = Null then
            exit('NULL');
        if Id = OwnAppId() then
            exit('OWN');
        if Id = '437dbf0e-84ff-417a-965d-ed2bb9650972' then
            exit('BASE');
        if Id = '63ca2fa4-4f03-4f2b-a480-172fef340d3f' then
            exit('SYSAPP');
        exit(Format(Id));
    end;

    // The count and the first Max items with every property; the three status properties only with WithStatus.
    procedure Call(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Max: Integer; WithStatus: Boolean): Text
    var
        Arr: DotNet LtPsRelations;
        Rel: DotNet LtPsRelation;
        Result: Text;
        I: Integer;
        N: Integer;
    begin
        Arr := Helper.GetPermissionSetRelations(RoleId, AppId, Scope, Depth);
        N := Arr.Length;
        Result := 'n=' + Format(N);
        for I := 0 to N - 1 do begin
            if I >= Max then
                break;
            Rel := Arr.GetValue(I);
            Result += ' | ' + Rel.RoleId + '/' + G(Rel.AppId) + '/' + Format(Rel.Scope) + '>' + Rel.RelatedRoleId + '/' + G(Rel.RelatedAppId) + '/' + Format(Rel.RelatedScope) + ' t' + Format(Rel.RelationType) + ' i' + Format(Rel.Indent);
            if WithStatus then
                Result += ' s' + Format(Rel.Status) + ' x' + Format(Rel.ExcludedByParent) + ' p' + Format(Rel.PartiallyIncluded);
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryCall(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Max: Integer; WithStatus: Boolean; var Result: Text)
    begin
        Result := Call(RoleId, AppId, Scope, Depth, Max, WithStatus);
    end;

    procedure Safe(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Max: Integer; WithStatus: Boolean): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryCall(RoleId, AppId, Scope, Depth, Max, WithStatus, Result) then
            exit(Result);
        exit('ERROR[' + GetLastErrorCode() + '] ' + GetLastErrorText());
    end;

    procedure Count(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer): Integer
    var
        Arr: DotNet LtPsRelations;
    begin
        Arr := Helper.GetPermissionSetRelations(RoleId, AppId, Scope, Depth);
        exit(Arr.Length);
    end;

    procedure Major(): Integer
    var
        Constants: Codeunit "Application System Constants";
        Version: Text;
        Result: Integer;
    begin
        Version := Constants.ApplicationVersion();
        Evaluate(Result, CopyStr(Version, 1, StrPos(Version, '.') - 1));
        exit(Result);
    end;

    procedure NewTenantSet(RoleId: Code[20])
    var
        TenantSet: Record "Tenant Permission Set";
        Null: Guid;
    begin
        TenantSet."App ID" := Null;
        TenantSet."Role ID" := RoleId;
        TenantSet.Name := RoleId;
        TenantSet.Insert();
    end;

    // RelatedScope 0 = System, 1 = Tenant; RelType 0 = Include, 1 = Exclude.
    procedure Rel(RoleId: Code[20]; RelatedRole: Code[20]; RelatedApp: Guid; RelatedScope: Integer; RelType: Integer)
    var
        TenantRel: Record "Tenant Permission Set Rel.";
        Null: Guid;
    begin
        TenantRel."App ID" := Null;
        TenantRel."Role ID" := RoleId;
        TenantRel."Related App ID" := RelatedApp;
        TenantRel."Related Role ID" := RelatedRole;
        TenantRel."Related Scope" := RelatedScope;
        TenantRel.Type := RelType;
        TenantRel.Insert();
    end;

    procedure TenantRel(RoleId: Code[20]; RelatedRole: Code[20]; RelType: Integer)
    var
        Null: Guid;
    begin
        Rel(RoleId, RelatedRole, Null, 1, RelType);
    end;
}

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
    var
        Id: Guid;
    begin
        Evaluate(Id, '437dbf0e-84ff-417a-965d-ed2bb9650972');
        exit(Id);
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
        Observer.Observe('depth 0', Cell.Safe('LTPS ROOT', Own(), 0, 0, 12, false));
        Observer.Expect('depth 0', 'n=4 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('depth 1', Cell.Safe('LTPS ROOT', Own(), 0, 1, 12, false));
        Observer.Expect('depth 1', 'n=7 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('depth 2', Cell.Safe('LTPS ROOT', Own(), 0, 2, 12, false));
        Observer.Expect('depth 2', 'n=8 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS DEEP/OWN/0>D365 BASIC/BASE/0 t0 i2 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('depth 3', Cell.Safe('LTPS ROOT', Own(), 0, 3, 8, false));
        Observer.Expect('depth 3', 'n=10 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 | LTPS DEEP/OWN/0>D365 BASIC/BASE/0 t0 i2 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i3');
        Observer.Verify();
    end;

    [Test]
    procedure M_Depth4_And_Max()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('depth 4', Cell.Safe('LTPS ROOT', Own(), 0, 4, 4, false));
        Observer.Observe('depth max', Cell.Safe('LTPS ROOT', Own(), 0, 2147483647, 2, false));
        Observer.Expect('depth 4', 'n=11 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0');
        Observer.Expect('depth max', 'n=469 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_DepthNegative()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('depth -1', Cell.Safe('LTPS ROOT', Own(), 0, -1, 5, false));
        Observer.Observe('depth min', Cell.Safe('LTPS ROOT', Own(), 0, -2147483647, 5, false));
        Observer.Expect('depth -1', 'n=0');
        Observer.Expect('depth min', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Roles()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('lone', Cell.Safe('LTPS LONE', Own(), 0, 3, 5, false));
        Observer.Observe('unknown', Cell.Safe('LTPS NOPE', Own(), 0, 3, 5, false));
        Observer.Observe('lower case', Cell.Safe('ltps root', Own(), 0, 0, 5, false));
        Observer.Observe('empty', Cell.Safe('', Own(), 0, 3, 5, false));
        Observer.Expect('lone', 'n=0');
        Observer.Expect('unknown', 'n=0');
        Observer.Expect('lower case', 'n=4 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 | LTPS ROOT/OWN/0>LTPS ZLEAF/OWN/0 t0 i0');
        Observer.Expect('empty', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Scopes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('tenant scope', Cell.Safe('LTPS ROOT', Own(), 1, 0, 3, false));
        Observer.Observe('scope 2', Cell.Safe('LTPS ROOT', Own(), 2, 0, 3, false));
        Observer.Observe('scope -1', Cell.Safe('LTPS ROOT', Own(), -1, 0, 3, false));
        Observer.Expect('tenant scope', 'n=0');
        Observer.Expect('scope 2', 'ERROR[DotNetInvoke:NotImplemented] A call to Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations failed with this message: Scope');
        Observer.Expect('scope -1', 'ERROR[DotNetInvoke:NotImplemented] A call to Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations failed with this message: Scope');
        Observer.Verify();
    end;

    [Test]
    procedure M_Apps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('root own app', Cell.Safe('LTPS ROOT', Own(), 0, 0, 3, false));
        Observer.Observe('basic base app', Cell.Safe('D365 BASIC', Base(), 0, 0, 3, false));
        Observer.Observe('super null app', Cell.Safe('SUPER', Null(), 0, 0, 3, false));
        Observer.Finish();
    end;

    // An App ID argument that is not the set's own app: 27.5 and 28.5 ignore it (the root items echo it), 29.0 answers n=0.
    [Test]
    procedure M_AppMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rows: Text;
        Rows2: Text;
    begin
        if Cell.Major() >= 29 then begin
            Rows := '0';
            Rows2 := '0';
        end else begin
            Rows := '4';
            Rows2 := '2';
        end;
        Observer.Expect('root null app n', Rows);
        Observer.Expect('root base app n', Rows);
        Observer.Expect('basic own app n', Rows2);
        Observer.Expect('basic null app n', Rows2);
        Observer.Observe('root null app n', Format(Cell.Count('LTPS ROOT', Null(), 0, 0)));
        Observer.Observe('root base app n', Format(Cell.Count('LTPS ROOT', Base(), 0, 0)));
        Observer.Observe('basic own app n', Format(Cell.Count('D365 BASIC', Own(), 0, 0)));
        Observer.Observe('basic null app n', Format(Cell.Count('D365 BASIC', Null(), 0, 0)));
        Observer.Verify();
    end;

    [Test]
    procedure M_Basic()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('basic 0', Cell.Safe('D365 BASIC', Base(), 0, 0, 12, false));
        Observer.Observe('basic 1', Cell.Safe('D365 BASIC', Base(), 0, 1, 4, false));
        Observer.Expect('basic 0', 'n=2 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/BASE/0>D365 BASIC - EDIT/BASE/0 t0 i0');
        Observer.Expect('basic 1', 'n=3 | D365 BASIC/BASE/0>D365 AGENT/BASE/0 t0 i0 | D365 BASIC/BASE/0>D365 BASIC - EDIT/BASE/0 t0 i0 | D365 BASIC - EDIT/BASE/0>D365 BASIC - READ/BASE/0 t0 i1');
        Observer.Verify();
    end;

    [Test]
    procedure M_Super()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('super', Cell.Safe('SUPER', Null(), 0, 3, 6, false));
        Observer.Expect('super', 'n=3 | SUPER/NULL/0>APPLICATION OBJECTS - EXEC/SYSAPP/0 t0 i0 | SUPER/NULL/0>SUPER (DATA)/SYSAPP/0 t0 i0 | SUPER/NULL/0>SYSTEM OBJECTS - EXEC/SYSAPP/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Extension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('extended', Cell.Safe('LTPS EXTBASE', Own(), 0, 1, 6, false));
        Observer.Expect('extended', 'n=2 | LTPS EXTBASE/OWN/0>LTPS ALEAF/OWN/0 t0 i0 | LTPS EXTBASE/OWN/0>LTPS EXTADDED/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure M_Status()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('status', Cell.Safe('LTPS ROOT', Own(), 0, 1, 6, true));
        Observer.Expect('status', 'n=7 | LTPS ROOT/OWN/0>LTPS ALEAF/OWN/0 t0 i0 s2 xYes pNo | LTPS ROOT/OWN/0>LTPS EXCL/OWN/0 t1 i0 s2 xYes pNo | LTPS EXCL/OWN/0>LTPS EXCLCHILD/OWN/0 t0 i1 s2 xYes pNo | LTPS ROOT/OWN/0>LTPS MID/OWN/0 t0 i0 s1 xNo pYes | LTPS MID/OWN/0>LTPS ALEAF/OWN/0 t0 i1 s2 xYes pNo | LTPS MID/OWN/0>LTPS DEEP/OWN/0 t0 i1 s1 xNo pYes');
        Observer.Verify();
    end;

    [Test]
    procedure M_OptionAndCodeArguments()
    var
        Observer: Codeunit "Probe Observer";
        Helper: DotNet LtPsHelper;
        Arr: DotNet LtPsRelations;
        AccessControl: Record "Access Control";
        Scope: Option System,Tenant;
        Role: Code[30];
    begin
        Scope := Scope::System;
        Arr := Helper.GetPermissionSetRelations('LTPS ROOT', Own(), Scope, 0);
        Observer.Observe('option variable', Format(Arr.Length));
        Role := 'ltps root';
        Arr := Helper.GetPermissionSetRelations(Role, Own(), AccessControl.Scope::System, 0);
        Observer.Observe('code variable and field option', Format(Arr.Length));
        Observer.Expect('option variable', '4');
        Observer.Expect('code variable and field option', '4');
        Observer.Verify();
    end;
}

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
    var
        Id: Guid;
    begin
        Evaluate(Id, '437dbf0e-84ff-417a-965d-ed2bb9650972');
        exit(Id);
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
        Chain();
        Observer.Observe('status', Cell.Safe('LTPS T1A', Null(), 1, 9, 8, true));
        Observer.Expect('status', 'n=5 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 s0 xNo pNo | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i1 s0 xNo pNo | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i2 s0 xNo pNo | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 s0 xNo pNo | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0 s2 xYes pNo');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_ArgumentMismatch()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Chain();
        Observer.Observe('system scope', Cell.Safe('LTPS T1A', Null(), 0, 1, 3, false));
        Observer.Observe('own app', Cell.Safe('LTPS T1A', Own(), 1, 1, 3, false));
        Observer.Observe('base app', Cell.Safe('LTPS T1A', Base(), 1, 1, 3, false));
        Observer.Observe('lower case', Cell.Safe('ltps t1a', Null(), 1, 0, 3, false));
        Observer.Expect('system scope', 'n=0');
        Observer.Expect('own app', 'n=0');
        Observer.Expect('base app', 'n=0');
        Observer.Expect('lower case', 'n=3 | LTPS T1A/NULL/1>LTPS T1B/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1C/NULL/1 t0 i0 | LTPS T1A/NULL/1>LTPS T1X/NULL/1 t1 i0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Chain_InnerRoots()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Chain();
        Observer.Observe('inner', Cell.Safe('LTPS T1B', Null(), 1, 9, 4, false));
        Observer.Observe('leaf', Cell.Safe('LTPS T1C', Null(), 1, 9, 4, false));
        Observer.Observe('excluded', Cell.Safe('LTPS T1X', Null(), 1, 9, 4, false));
        Observer.Observe('unknown', Cell.Safe('LTPS T1NOPE', Null(), 1, 9, 4, false));
        Observer.Expect('inner', 'n=2 | LTPS T1B/NULL/1>LTPS T1D/NULL/1 t0 i0 | LTPS T1D/NULL/1>LTPS ZLEAF/OWN/0 t0 i1');
        Observer.Expect('leaf', 'n=0');
        Observer.Expect('excluded', 'n=0');
        Observer.Expect('unknown', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_NoSetRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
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
    procedure T_Cycles()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.NewTenantSet('LTPS T5A');
        Cell.NewTenantSet('LTPS T5B');
        Cell.TenantRel('LTPS T5A', 'LTPS T5B', 0);
        Cell.TenantRel('LTPS T5B', 'LTPS T5A', 0);
        Cell.NewTenantSet('LTPS T5C');
        Cell.TenantRel('LTPS T5C', 'LTPS T5C', 0);
        Observer.Observe('two sets depth 0', Cell.Safe('LTPS T5A', Null(), 1, 0, 6, false));
        Observer.Observe('two sets depth 3', Cell.Safe('LTPS T5A', Null(), 1, 3, 6, false));
        Observer.Observe('self depth 0', Cell.Safe('LTPS T5C', Null(), 1, 0, 6, false));
        Observer.Observe('self depth 2', Cell.Safe('LTPS T5C', Null(), 1, 2, 6, false));
        Observer.Expect('two sets depth 0', 'n=1 | LTPS T5A/NULL/1>LTPS T5B/NULL/1 t0 i0');
        Observer.Expect('two sets depth 3', 'n=1 | LTPS T5A/NULL/1>LTPS T5B/NULL/1 t0 i0');
        Observer.Expect('self depth 0', 'n=0');
        Observer.Expect('self depth 2', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure T_Diamond()
    var
        Observer: Codeunit "Probe Observer";
    begin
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
    procedure T_CyclesBeyondTwo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.TenantRel('LTPS TEA', 'LTPS TEB', 0);
        Cell.TenantRel('LTPS TEB', 'LTPS TEC', 0);
        Cell.TenantRel('LTPS TEC', 'LTPS TEA', 0);
        Cell.TenantRel('LTPS TFA', 'LTPS TFB', 0);
        Cell.TenantRel('LTPS TFB', 'LTPS TFC', 0);
        Cell.TenantRel('LTPS TFC', 'LTPS TFB', 0);
        Cell.TenantRel('LTPS TGA', 'LTPS TGB', 1);
        Cell.TenantRel('LTPS TGB', 'LTPS TGA', 0);
        Observer.Observe('three sets', Cell.Safe('LTPS TEA', Null(), 1, 9, 6, false));
        Observer.Observe('cycle below the root', Cell.Safe('LTPS TFA', Null(), 1, 9, 6, false));
        Observer.Observe('exclude then include back', Cell.Safe('LTPS TGA', Null(), 1, 9, 6, false));
        Observer.Expect('three sets', 'n=2 | LTPS TEA/NULL/1>LTPS TEB/NULL/1 t0 i0 | LTPS TEB/NULL/1>LTPS TEC/NULL/1 t0 i1');
        Observer.Expect('cycle below the root', 'n=2 | LTPS TFA/NULL/1>LTPS TFB/NULL/1 t0 i0 | LTPS TFB/NULL/1>LTPS TFC/NULL/1 t0 i1');
        Observer.Expect('exclude then include back', 'n=1 | LTPS TGA/NULL/1>LTPS TGB/NULL/1 t1 i0');
        Observer.Verify();
    end;

    // The sort order of siblings whose names differ in a space, a hyphen, a dot, an underscore, a digit and a letter.
    [Test]
    procedure T_OrderPunctuation()
    var
        Observer: Codeunit "Probe Observer";
    begin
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
        Cell.NewTenantSet('LTPS TAA');
        Cell.Rel('LTPS TAA', 'LTPS EXTBASE', Own(), 0, 0);
        Observer.Observe('system set with an extension', Cell.Safe('LTPS TAA', Null(), 1, 3, 6, false));
        Observer.Expect('system set with an extension', 'n=3 | LTPS TAA/NULL/1>LTPS EXTBASE/OWN/0 t0 i0 | LTPS EXTBASE/OWN/0>LTPS ALEAF/OWN/0 t0 i1 | LTPS EXTBASE/OWN/0>LTPS EXTADDED/OWN/0 t0 i1');
        Observer.Verify();
    end;
}
