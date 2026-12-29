// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: the permission sets of LtPsSets.al; the tests are in LtPsPermSetRelations.al (system sets) and LtPsTenantRelations.al (tenant sets)
// Probe: al-runner issue 10439. Microsoft.Dynamics.Nav.NavUserAccount.NavUserAccountHelper.GetPermissionSetRelations(roleId, appId, scope, maxLevel) answers a
//   NavPermissionSetRelation[] (Length, GetValue) of the relations of a permission set; each item has RoleId, AppId, Scope, RelatedRoleId, RelatedAppId,
//   RelatedScope, RelationType, Indent and Status. It walks the includes and excludes of the set depth first (Indent = level, 0 for the set's own relations),
//   to maxLevel, and lists the children of each node in the order of Role ID, App ID and Scope. The metadata relations are
//   the Metadata Permission Set Rel. rows (2000000252), the tenant relations the Tenant Permission Set Rel. rows (2000000253).
//   Scope 0 is System, 1 is Tenant. RelationType 0 is Include, 1 is Exclude.
//   This file holds the helper codeunit that formats an answer for the tests.
// local object: the helper codeunit is the shape under test (it prints every property of every item of the answer)
// BC versions: 27.5+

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

    procedure BaseAppId(): Guid
    var
        Id: Guid;
    begin
        Evaluate(Id, '437dbf0e-84ff-417a-965d-ed2bb9650972');
        exit(Id);
    end;

    procedure SysAppId(): Guid
    var
        Id: Guid;
    begin
        Evaluate(Id, '63ca2fa4-4f03-4f2b-a480-172fef340d3f');
        exit(Id);
    end;

    procedure FixtureAppId(): Guid
    var
        Id: Guid;
    begin
        Evaluate(Id, 'cd6a4292-f27b-4af9-89bc-15a5956f5c71');
        exit(Id);
    end;

    // Removes the rows of an earlier test: the tenant sets and relations of this probe (Role ID LTPS..., empty App ID), nothing else.
    procedure Initialize()
    var
        TenantSet: Record "Tenant Permission Set";
        TenantRel: Record "Tenant Permission Set Rel.";
        Null: Guid;
    begin
        TenantSet.SetFilter("Role ID", 'LTPS*');
        TenantSet.SetRange("App ID", Null);
        TenantSet.DeleteAll();
        TenantRel.SetFilter("Role ID", 'LTPS*');
        TenantRel.SetRange("App ID", Null);
        TenantRel.DeleteAll();
    end;

    local procedure G(Id: Guid): Text
    var
        Null: Guid;
    begin
        if Id = Null then
            exit('NULL');
        if Id = OwnAppId() then
            exit('OWN');
        if Id = BaseAppId() then
            exit('BASE');
        if Id = FixtureAppId() then
            exit('FIXA');
        if Id = SysAppId() then
            exit('SYSAPP');
        exit(Format(Id));
    end;

    local procedure Item(Rel: DotNet LtPsRelation; WithStatus: Boolean): Text
    var
        Result: Text;
    begin
        Result := ' | ' + Rel.RoleId + '/' + G(Rel.AppId) + '/' + Format(Rel.Scope) + '>' + Rel.RelatedRoleId + '/' + G(Rel.RelatedAppId) + '/' + Format(Rel.RelatedScope) + ' t' + Format(Rel.RelationType) + ' i' + Format(Rel.Indent);
        if WithStatus then
            Result += ' s' + Format(Rel.Status) + ' x' + Format(Rel.ExcludedByParent) + ' p' + Format(Rel.PartiallyIncluded);
        exit(Result);
    end;

    // The count and the first Max items with every property; the three status properties only with WithStatus.
    procedure Call(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Max: Integer; WithStatus: Boolean): Text
    var
        Arr: DotNet LtPsRelations;
        Result: Text;
        I: Integer;
    begin
        Arr := Helper.GetPermissionSetRelations(RoleId, AppId, Scope, Depth);
        Result := 'n=' + Format(Arr.Length);
        for I := 0 to Arr.Length - 1 do begin
            if I >= Max then
                break;
            Result += Item(Arr.GetValue(I), WithStatus);
        end;
        exit(Result);
    end;

    // The first Max items without the count (the count of a tree that holds Microsoft sets changes with the BC version).
    procedure Head(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Max: Integer): Text
    var
        Arr: DotNet LtPsRelations;
        Result: Text;
        I: Integer;
    begin
        Arr := Helper.GetPermissionSetRelations(RoleId, AppId, Scope, Depth);
        for I := 0 to Arr.Length - 1 do begin
            if I >= Max then
                break;
            Result += Item(Arr.GetValue(I), false);
        end;
        exit('first ' + Format(Max) + Result);
    end;

    // The items of the answer whose RoleId is Parent and whose RelatedRoleId is Child (an empty text matches any), counted and listed with every
    // property but the status ones. The answer of a Microsoft set also lists what other Microsoft sets add, which changes with the BC version.
    procedure Match(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Parent: Text; Child: Text): Text
    var
        Arr: DotNet LtPsRelations;
        Rel: DotNet LtPsRelation;
        Result: Text;
        Matches: Integer;
        I: Integer;
    begin
        Arr := Helper.GetPermissionSetRelations(RoleId, AppId, Scope, Depth);
        for I := 0 to Arr.Length - 1 do begin
            Rel := Arr.GetValue(I);
            if ((Parent = '') or (Rel.RoleId = Parent)) and ((Child = '') or (Rel.RelatedRoleId = Child)) then begin
                Matches += 1;
                Result += Item(Rel, false);
            end;
        end;
        exit('matches=' + Format(Matches) + Result);
    end;

    [TryFunction]
    local procedure TryMatch(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Parent: Text; Child: Text; var Result: Text)
    begin
        Result := Match(RoleId, AppId, Scope, Depth, Parent, Child);
    end;

    procedure SafeMatch(RoleId: Text; AppId: Guid; Scope: Integer; Depth: Integer; Parent: Text; Child: Text): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryMatch(RoleId, AppId, Scope, Depth, Parent, Child, Result) then
            exit(Result);
        exit('ERROR[' + GetLastErrorCode() + '] ' + GetLastErrorText());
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
