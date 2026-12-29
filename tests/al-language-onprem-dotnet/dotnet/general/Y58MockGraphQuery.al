// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunits 61455, 61456
// Probe: the server test class Microsoft.Dynamics.Nav.AzureADGraphClient.MockGraphQuery (the in-memory Graph that Microsoft's
//   "MockGraphQuery Test Library" fills), read directly, through Microsoft.Dynamics.Nav.AzureADGraphClient.GraphQuery wrapped
//   around it, and through the System Application codeunit "Azure AD Graph" with "Azure AD Graph Test Library" bound.
//   Users (all fields, by object id, principal name, authentication email, a missing user), the current user, assigned plans,
//   roles, groups, subscribed SKUs, M365 collaboration flag, environment security group, tenant detail.
// Facts: lookups by object id and by principal name ignore case; the mock keeps the UserInfo instance it was given (a later change
//   shows on the next read); a missing user raises "Sequence contains no matching element" (DotNetInvoke:InvalidOperation) from
//   GetUserByObjectId and GetUser, while TryGetUserByObjectId returns false, and GetUserByAuthorizationEmail and GetCurrentUser return
//   null; a second AddUser with the same object id is accepted and the lookup by object id returns the first; the current user is
//   kept apart from the user list. Same on all three versions.
// Expected values: corpus CI (Linux containers) BC 27.5, 28.5 and 29.0, batch runs 41332956805, 41336116625, 41336138376.
// SkuInfo: SkuId is a Guid, a new object has empty texts, 0 consumed units, an empty ServicePlans list and no PrepaidUnits
//   (LicenseUnitsInfo); the subscribed SKU enumerator walks in add order and can be reset; a second SKU with a SkuId the mock holds raises.
// Expected values of the SkuInfo facts (the MockGraph_SkuInfo_*, MockGraph_SubscribedSkus_Enumerator_* and
//   MockGraph_AddDirectorySubscribedSku_* tests): Windows containers BC 27.5 and 29.2, not the CI runs listed above.
// Groups and Roles: a new UserInfo holds null in both (not empty collections) until AddUserGroup / AddUserRole or an assignment;
//   the texts of a new GroupInfo and RoleInfo are null.
//   AddUserGroup with a GroupInfo never passed to AddGroup puts it into the user's Groups, not into the groups of the mock.
// Expected values of the Groups, Roles, GroupInfo and RoleInfo facts (the tests from MockGraph_UserInfo_New_GroupsAndRolesAreNull on):
//   Windows containers BC 27.5 and 29.2, not the CI runs listed above.
// BC versions: 27, 28, 29
dotnet
{
    assembly("Microsoft.Dynamics.Nav.AzureADGraphClient")
    {
        type("Microsoft.Dynamics.Nav.AzureADGraphClient.MockGraphQuery"; LtY58MockGraphQuery) { }
        type("Microsoft.Dynamics.Nav.AzureADGraphClient.GraphQuery"; LtY58GraphQuery) { }
        type("Microsoft.Dynamics.Nav.AzureADGraphClient.GroupInfoPage"; LtY58GroupInfoPage) { }
    }
    assembly("Microsoft.Dynamics.Nav.LicensingService.Model")
    {
        type("Microsoft.Dynamics.Nav.LicensingService.Model.UserInfo"; LtY58UserInfo) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.GroupInfo"; LtY58GroupInfo) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.RoleInfo"; LtY58RoleInfo) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.ServicePlanInfo"; LtY58ServicePlanInfo) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.SkuInfo"; LtY58SkuInfo) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.TenantInfo"; LtY58TenantInfo) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.LicenseUnitsInfo"; LtY58LicenseUnits) { }
    }
    assembly("mscorlib")
    {
        type("System.Collections.Generic.IEnumerable`1"; LtY58Enumerable) { }
        type("System.Collections.Generic.List`1"; LtY58List) { }
        type("System.Object"; LtY58Object) { }
    }
}

codeunit 61455 "LT Y58 MockGraphQuery"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mock: DotNet LtY58MockGraphQuery;
        Graph: DotNet LtY58GraphQuery;

    local procedure NewMock()
    begin
        Mock := Mock.MockGraphQuery();
        Graph := Graph.GraphQuery(Mock);
    end;

    local procedure NewUser(var UserInfo: DotNet LtY58UserInfo; ObjectId: Text; GivenName: Text; Surname: Text; Mail: Text)
    begin
        UserInfo := UserInfo.UserInfo();
        UserInfo.ObjectId := ObjectId;
        UserInfo.UserPrincipalName := Mail;
        UserInfo.Mail := Mail;
        UserInfo.GivenName := GivenName;
        UserInfo.Surname := Surname;
        UserInfo.AccountEnabled := true;
        UserInfo.DisplayName := GivenName + ' ' + Surname;
    end;

    local procedure Describe(UserInfo: DotNet LtY58UserInfo): Text
    begin
        if IsNull(UserInfo) then
            exit('null');
        exit(Format(UserInfo.ObjectId) + '|' + Format(UserInfo.DisplayName) + '|' + Format(UserInfo.GivenName) + '|' + Format(UserInfo.Surname) + '|' +
            Format(UserInfo.Mail) + '|' + Format(UserInfo.UserPrincipalName) + '|' + Format(UserInfo.PreferredLanguage) + '|' + Format(UserInfo.AccountEnabled));
    end;

    [TryFunction]
    local procedure TryMockByObjectId(ObjectId: Text; var Result: Text)
    var
        UserInfo: DotNet LtY58UserInfo;
    begin
        UserInfo := Mock.GetUserByObjectId(ObjectId);
        Result := Describe(UserInfo);
    end;

    [TryFunction]
    local procedure TryGraphByObjectId(ObjectId: Text; var Result: Text)
    var
        UserInfo: DotNet LtY58UserInfo;
    begin
        UserInfo := Graph.GetUserByObjectId(ObjectId);
        Result := Describe(UserInfo);
    end;

    [TryFunction]
    local procedure TryGraphTryByObjectId(ObjectId: Text; var Result: Text)
    var
        UserInfo: DotNet LtY58UserInfo;
        Found: Boolean;
    begin
        Found := Graph.TryGetUserByObjectId(ObjectId, UserInfo);
        Result := Format(Found) + '/' + Describe(UserInfo);
    end;

    [TryFunction]
    local procedure TryGraphByPrincipal(Upn: Text; var Result: Text)
    var
        UserInfo: DotNet LtY58UserInfo;
    begin
        UserInfo := Graph.GetUser(Upn);
        Result := Describe(UserInfo);
    end;

    [TryFunction]
    local procedure TryGraphByAuthEmail(Email: Text; var Result: Text)
    var
        UserInfo: DotNet LtY58UserInfo;
    begin
        UserInfo := Graph.GetUserByAuthorizationEmail(Email);
        Result := Describe(UserInfo);
    end;

    [TryFunction]
    local procedure TryGraphCurrent(var Result: Text)
    var
        UserInfo: DotNet LtY58UserInfo;
    begin
        UserInfo := Graph.GetCurrentUser();
        Result := Describe(UserInfo);
    end;

    local procedure ObserveTry(Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean; Result: Text)
    begin
        if Ok then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure MockGraph_AddUser_ReadBack()
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Fresh: DotNet LtY58UserInfo;
        Result: Text;
    begin
        NewMock();
        Fresh := Fresh.UserInfo();
        Observer.Observe('fresh userinfo', Describe(Fresh));
        NewUser(UserInfo, 'obj-1', 'Ann', 'Lee', 'ann@contoso.com');
        UserInfo.PreferredLanguage := 'da-DK';
        Mock.AddUser(UserInfo);
        ObserveTry(Observer, 'mock by object id', TryMockByObjectId('obj-1', Result), Result);
        ObserveTry(Observer, 'graph by object id', TryGraphByObjectId('obj-1', Result), Result);
        ObserveTry(Observer, 'graph by object id other case', TryGraphByObjectId('OBJ-1', Result), Result);
        ObserveTry(Observer, 'graph try by object id', TryGraphTryByObjectId('obj-1', Result), Result);
        ObserveTry(Observer, 'graph by principal', TryGraphByPrincipal('ann@contoso.com', Result), Result);
        ObserveTry(Observer, 'graph by principal other case', TryGraphByPrincipal('ANN@contoso.com', Result), Result);
        ObserveTry(Observer, 'graph by auth email', TryGraphByAuthEmail('ann@contoso.com', Result), Result);
        // the stored object is the same instance: a later change shows on the read
        UserInfo.DisplayName := 'Changed';
        ObserveTry(Observer, 'graph by object id after change', TryGraphByObjectId('obj-1', Result), Result);
        Observer.Expect('fresh userinfo', '|||||||No');
        Observer.Expect('mock by object id', 'obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph by object id', 'obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph by object id other case', 'obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph try by object id', 'Yes/obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph by principal', 'obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph by principal other case', 'obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph by auth email', 'obj-1|Ann Lee|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Expect('graph by object id after change', 'obj-1|Changed|Ann|Lee|ann@contoso.com|ann@contoso.com|da-DK|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_MissingUser()
    var
        Observer: Codeunit "Probe Observer";
        Result: Text;
    begin
        NewMock();
        ObserveTry(Observer, 'empty mock by object id', TryMockByObjectId('nobody', Result), Result);
        ObserveTry(Observer, 'empty graph by object id', TryGraphByObjectId('nobody', Result), Result);
        ObserveTry(Observer, 'empty graph try by object id', TryGraphTryByObjectId('nobody', Result), Result);
        ObserveTry(Observer, 'empty graph by principal', TryGraphByPrincipal('nobody@contoso.com', Result), Result);
        ObserveTry(Observer, 'empty graph by auth email', TryGraphByAuthEmail('nobody@contoso.com', Result), Result);
        ObserveTry(Observer, 'empty graph current user', TryGraphCurrent(Result), Result);
        Observer.Expect('empty mock by object id|text', 'A call to Microsoft.Dynamics.Nav.AzureADGraphClient.MockGraphQuery.GetUserByObjectId failed with this message: Sequence contains no matching element');
        Observer.Expect('empty mock by object id|code', 'DotNetInvoke:InvalidOperation');
        Observer.Expect('empty graph by object id|text', 'A call to Microsoft.Dynamics.Nav.AzureADGraphClient.GraphQuery.GetUserByObjectId failed with this message: Sequence contains no matching element');
        Observer.Expect('empty graph by object id|code', 'DotNetInvoke:InvalidOperation');
        Observer.Expect('empty graph try by object id', 'No/null');
        Observer.Expect('empty graph by principal|text', 'A call to Microsoft.Dynamics.Nav.AzureADGraphClient.GraphQuery.GetUser failed with this message: Sequence contains no matching element');
        Observer.Expect('empty graph by principal|code', 'DotNetInvoke:InvalidOperation');
        Observer.Expect('empty graph by auth email', 'null');
        Observer.Expect('empty graph current user', 'null');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_DuplicateObjectId()
    var
        Observer: Codeunit "Probe Observer";
        First: DotNet LtY58UserInfo;
        Second: DotNet LtY58UserInfo;
        Result: Text;
    begin
        NewMock();
        NewUser(First, 'dup', 'First', 'User', 'first@contoso.com');
        NewUser(Second, 'dup', 'Second', 'User', 'second@contoso.com');
        Mock.AddUser(First);
        if TryAddUser(Second) then
            Observer.Observe('second add', 'ok')
        else
            Observer.ObserveError('second add');
        ObserveTry(Observer, 'graph by object id', TryGraphByObjectId('dup', Result), Result);
        ObserveTry(Observer, 'graph by first principal', TryGraphByPrincipal('first@contoso.com', Result), Result);
        ObserveTry(Observer, 'graph by second principal', TryGraphByPrincipal('second@contoso.com', Result), Result);
        Observer.Expect('second add', 'ok');
        Observer.Expect('graph by object id', 'dup|First User|First|User|first@contoso.com|first@contoso.com||Yes');
        Observer.Expect('graph by first principal', 'dup|First User|First|User|first@contoso.com|first@contoso.com||Yes');
        Observer.Expect('graph by second principal', 'dup|Second User|Second|User|second@contoso.com|second@contoso.com||Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryAddUser(UserInfo: DotNet LtY58UserInfo)
    begin
        Mock.AddUser(UserInfo);
    end;

    [Test]
    procedure MockGraph_CurrentUser()
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Other: DotNet LtY58UserInfo;
        Result: Text;
    begin
        NewMock();
        NewUser(UserInfo, 'me', 'Cur', 'Rent', 'me@contoso.com');
        Mock.CurrentUserUserObject := UserInfo;
        ObserveTry(Observer, 'current user', TryGraphCurrent(Result), Result);
        ObserveTry(Observer, 'current user by object id (not added)', TryGraphByObjectId('me', Result), Result);
        NewUser(Other, 'other', 'Oth', 'Er', 'other@contoso.com');
        Mock.AddUser(Other);
        ObserveTry(Observer, 'current user after AddUser of another', TryGraphCurrent(Result), Result);
        Observer.Expect('current user', 'me|Cur Rent|Cur|Rent|me@contoso.com|me@contoso.com||Yes');
        Observer.Expect('current user by object id (not added)|text', 'A call to Microsoft.Dynamics.Nav.AzureADGraphClient.GraphQuery.GetUserByObjectId failed with this message: Sequence contains no matching element');
        Observer.Expect('current user by object id (not added)|code', 'DotNetInvoke:InvalidOperation');
        Observer.Expect('current user after AddUser of another', 'me|Cur Rent|Cur|Rent|me@contoso.com|me@contoso.com||Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AssignedPlans()
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Plan: DotNet LtY58ServicePlanInfo;
        Plan2: DotNet LtY58ServicePlanInfo;
        Item: DotNet LtY58ServicePlanInfo;
        PlanId: Guid;
        N: Integer;
        Line: Text;
    begin
        NewMock();
        NewUser(UserInfo, 'p1', 'Plan', 'User', 'plan@contoso.com');
        Mock.AddUser(UserInfo);
        N := 0;
        foreach Item in UserInfo.AssignedPlans do
            N += 1;
        Observer.Observe('plans before', Format(N));
        Plan := Plan.ServicePlanInfo();
        Evaluate(PlanId, '{11111111-0000-0000-0000-000000000001}');
        Plan.ServicePlanId := PlanId;
        Plan.ServicePlanName := 'Plan One';
        Plan.CapabilityStatus := 'Enabled';
        Mock.AddAssignedPlanToUser(UserInfo, Plan);
        Plan2 := Plan2.ServicePlanInfo();
        Evaluate(PlanId, '{11111111-0000-0000-0000-000000000002}');
        Plan2.ServicePlanId := PlanId;
        Plan2.ServicePlanName := 'Plan Two';
        Plan2.CapabilityStatus := 'Suspended';
        Mock.AddAssignedPlanToUser(UserInfo, Plan2);
        N := 0;
        foreach Item in UserInfo.AssignedPlans do
            N += 1;
        Observer.Observe('plans on userinfo', Format(N));
        foreach Item in Graph.GetUserAssignedPlans(UserInfo) do
            Line += Format(Item.ServicePlanId) + '/' + Format(Item.ServicePlanName) + '/' + Format(Item.CapabilityStatus) + ';';
        Observer.Observe('graph plans', Line);
        Observer.Expect('plans before', '0');
        Observer.Expect('plans on userinfo', '2');
        Observer.Expect('graph plans', '{11111111-0000-0000-0000-000000000001}/Plan One/Enabled;{11111111-0000-0000-0000-000000000002}/Plan Two/Suspended;');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_Roles()
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Role: DotNet LtY58RoleInfo;
        Item: DotNet LtY58RoleInfo;
        BoolVar: Variant;
        Line: Text;
    begin
        NewMock();
        NewUser(UserInfo, 'r1', 'Role', 'User', 'role@contoso.com');
        Mock.AddUser(UserInfo);
        Role := Role.RoleInfo();
        Role.RoleTemplateId := 'tmpl-1';
        Role.DisplayName := 'Role One';
        Role.Description := 'First role';
        BoolVar := true;
        Role.IsSystem := BoolVar;
        Mock.AddUserRole(UserInfo, Role);
        foreach Item in UserInfo.Roles do
            Line += Format(Item.RoleTemplateId) + '/' + Format(Item.DisplayName) + '/' + Format(Item.Description) + '/' + Format(Item.IsSystem) + ';';
        Observer.Observe('user roles on userinfo', Line);
        Line := '';
        foreach Item in Graph.GetDirectoryRoles() do
            Line += Format(Item.RoleTemplateId) + ';';
        Observer.Observe('directory roles after AddUserRole', Line);
        Mock.AddDirectoryRole(Role);
        Line := '';
        foreach Item in Graph.GetDirectoryRoles() do
            Line += Format(Item.RoleTemplateId) + '/' + Format(Item.DisplayName) + ';';
        Observer.Observe('directory roles after AddDirectoryRole', Line);
        Observer.Expect('user roles on userinfo', 'tmpl-1/Role One/First role/Yes;');
        Observer.Expect('directory roles after AddUserRole', '');
        Observer.Expect('directory roles after AddDirectoryRole', 'tmpl-1/Role One;');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_Groups()
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Outsider: DotNet LtY58UserInfo;
        Group: DotNet LtY58GroupInfo;
        Group2: DotNet LtY58GroupInfo;
        Member: DotNet LtY58UserInfo;
        Line: Text;
    begin
        NewMock();
        NewUser(UserInfo, 'g1', 'Group', 'User', 'group@contoso.com');
        NewUser(Outsider, 'g2', 'Out', 'Sider', 'out@contoso.com');
        Mock.AddUser(UserInfo);
        Mock.AddUser(Outsider);
        Group := Group.GroupInfo();
        Group.DisplayName := 'Team A';
        Group.ObjectId := 'grp-a';
        Mock.AddGroup(Group);
        Mock.AddUserGroup(UserInfo, Group);
        Observer.Observe('member is in group', Format(Graph.IsGroupMember('g1', 'grp-a')));
        Observer.Observe('outsider is in group', Format(Graph.IsGroupMember('g2', 'grp-a')));
        Observer.Observe('member in unknown group', Format(Graph.IsGroupMember('g1', 'grp-zzz')));
        foreach Group2 in UserInfo.Groups do
            Line += Format(Group2.ObjectId) + '/' + Format(Group2.DisplayName) + ';';
        Observer.Observe('groups on userinfo', Line);
        Line := '';
        foreach Member in Graph.GetGroupMembers('Team A') do
            Line += Format(Member.ObjectId) + ';';
        Observer.Observe('group members by display name', Line);
        Observer.Observe('group info display name', Format(Graph.GetGroupInfo('grp-a').DisplayName));
        Observer.Observe('find first group by display name', Format(Graph.FindFirstGroupInfoForDisplayName('Team A').ObjectId));
        Observer.Expect('member is in group', 'Yes');
        Observer.Expect('outsider is in group', 'No');
        Observer.Expect('member in unknown group', 'No');
        Observer.Expect('groups on userinfo', 'grp-a/Team A;');
        Observer.Expect('group members by display name', 'g1;');
        Observer.Expect('group info display name', 'Team A');
        Observer.Expect('find first group by display name', 'grp-a');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SubscribedSkus()
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58SkuInfo;
        Item: DotNet LtY58SkuInfo;
        PlanInfo: DotNet LtY58ServicePlanInfo;
        PlanItem: DotNet LtY58ServicePlanInfo;
        Line: Text;
    begin
        NewMock();
        foreach Item in Mock.GetDirectorySubscribedSkus() do
            Line += 'sku;';
        Observer.Observe('skus empty mock', Line);
        Line := '';
        PlanInfo := PlanInfo.ServicePlanInfo();
        PlanInfo.ServicePlanName := 'Sku Plan';
        Sku := Sku.SkuInfo();
        Sku.ServicePlans().Add(PlanInfo);
        Mock.AddDirectorySubscribedSku(Sku);
        foreach Item in Graph.GetDirectorySubscribedSkus() do begin
            Line += 'sku:';
            foreach PlanItem in Item.ServicePlans() do
                Line += Format(PlanItem.ServicePlanName) + ',';
            Line += ';';
        end;
        Observer.Observe('skus through graph', Line);
        Line := '';
        foreach Item in Mock.GetDirectorySubscribedSkus() do
            Line += 'sku;';
        Observer.Observe('skus through mock', Line);
        Observer.Expect('skus empty mock', '');
        Observer.Expect('skus through graph', 'sku:Sku Plan,;');
        Observer.Expect('skus through mock', 'sku;');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_TenantFlags()
    var
        Observer: Codeunit "Probe Observer";
        Group: DotNet LtY58GroupInfo;
        Tenant: DotNet LtY58TenantInfo;
    begin
        NewMock();
        Observer.Observe('m365 default', Format(Mock.IsM365CollaborationEnabled()));
        Observer.Observe('m365 default through graph', Format(Graph.IsM365CollaborationEnabled()));
        Mock.M365CollaborationEnabled := true;
        Observer.Observe('m365 after set', Format(Graph.IsM365CollaborationEnabled()));
        Observer.Observe('environment group default', Format(Mock.GetEnvironmentDirectoryGroup()));
        Group := Group.GroupInfo();
        Group.DisplayName := 'Env Group';
        Group.ObjectId := 'Env Group Object ID';
        Mock.AddGroup(Group);
        Mock.CurrentEnvironmentSecurityGroup := Group;
        Observer.Observe('environment group after set', Format(Mock.GetEnvironmentDirectoryGroup()));
        Observer.Observe('environment group through graph', Format(Graph.GetEnvironmentDirectoryGroup()));
        Tenant := Graph.GetTenantDetail();
        Observer.Observe('tenant detail is null', Format(IsNull(Tenant)));
        Observer.Expect('m365 default', 'No');
        Observer.Expect('m365 default through graph', 'No');
        Observer.Expect('m365 after set', 'Yes');
        Observer.Expect('environment group default', '');
        Observer.Expect('environment group after set', 'Env Group Object ID');
        Observer.Expect('environment group through graph', 'Env Group Object ID');
        Observer.Expect('tenant detail is null', 'No');
        Observer.Verify();
    end;

    local procedure NewSkuPlan(var PlanInfo: DotNet LtY58ServicePlanInfo; Name: Text)
    begin
        PlanInfo := PlanInfo.ServicePlanInfo();
        PlanInfo.ServicePlanName := Name;
    end;

    [TryFunction]
    local procedure TryReadEnabledUnits(Sku: DotNet LtY58SkuInfo; var Result: Integer)
    begin
        Result := Sku.PrepaidUnits().Enabled();
    end;

    local procedure DescribeSku(Sku: DotNet LtY58SkuInfo) Line: Text
    var
        PlanItem: DotNet LtY58ServicePlanInfo;
        PlanWalk: DotNet LtQxEnumerator;
        SkuId: Text;
    begin
        SkuId := Sku.SkuId();
        Line := SkuId + '/' + Format(Sku.SkuPartNumber()) + '/' + Format(Sku.CapabilityStatus()) + '/' + Format(Sku.ObjectId()) + '/' + Format(Sku.ConsumedUnits());
        if not IsNull(Sku.PrepaidUnits()) then
            Line += '/' + Format(Sku.PrepaidUnits().Enabled()) + '/' + Format(Sku.PrepaidUnits().Suspended()) + '/' + Format(Sku.PrepaidUnits().Warning());
        PlanWalk := Sku.ServicePlans().GetEnumerator();
        while PlanWalk.MoveNext() do begin
            PlanItem := PlanWalk.Current();
            Line += '/plan:' + Format(PlanItem.ServicePlanName());
        end;
    end;

    [Test]
    procedure MockGraph_SkuInfo_New_HasEmptyValuesAndNoPrepaidUnits()
    // CLAIM: a new SkuInfo holds an empty Guid in SkuId, empty texts, 0 consumed units, an empty ServicePlans list and no PrepaidUnits object (defaults of a new object; as control, ConsumedUnits assigned later in this test reads back).
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58SkuInfo;
        PlanWalk: DotNet LtQxEnumerator;
        IdValue: Variant;
        IdText: Text;
        Units: Integer;
    begin
        Sku := Sku.SkuInfo();
        IdValue := Sku.SkuId;
        IdText := Sku.SkuId;
        Observer.Observe('sku id is guid', Format(IdValue.IsGuid()));
        Observer.Observe('sku id as text', IdText);
        Observer.Observe('texts', '<' + Format(Sku.SkuPartNumber) + '|' + Format(Sku.CapabilityStatus) + '|' + Format(Sku.ObjectId) + '>');
        Observer.Observe('consumed units', Format(Sku.ConsumedUnits));
        Observer.Observe('prepaid units is null', Format(IsNull(Sku.PrepaidUnits())));
        if TryReadEnabledUnits(Sku, Units) then
            Observer.Observe('read of prepaid units', Format(Units))
        else
            Observer.Observe('read of prepaid units', GetLastErrorCode());
        Observer.Observe('service plans is null', Format(IsNull(Sku.ServicePlans())));
        PlanWalk := Sku.ServicePlans().GetEnumerator();
        Observer.Observe('service plans has a first item', Format(PlanWalk.MoveNext()));
        // control: the same object answers a value once one is assigned
        Sku.ConsumedUnits := 6;
        Observer.Observe('consumed units after assignment', Format(Sku.ConsumedUnits));
        Observer.Expect('sku id is guid', 'Yes');
        Observer.Expect('sku id as text', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('texts', '<||>');
        Observer.Expect('consumed units', '0');
        Observer.Expect('prepaid units is null', 'Yes');
        Observer.Expect('read of prepaid units', 'DotNetVariableNotCreated');
        Observer.Expect('service plans is null', 'No');
        Observer.Expect('service plans has a first item', 'No');
        Observer.Expect('consumed units after assignment', '6');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuInfo_SkuId_AssignedGuid_ReadsBackAsGuid()
    // CLAIM: SkuInfo.SkuId takes a Guid, directly or through a Variant, and reads back as a Guid (braced, upper case as text).
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58SkuInfo;
        IdVariant: Variant;
        Expected: Guid;
        Actual: Guid;
        IdText: Text;
    begin
        Sku := Sku.SkuInfo();
        Evaluate(Expected, '{22222222-0000-0000-0000-00000000000a}');
        IdVariant := Expected;
        Sku.SkuId := IdVariant;
        IdText := Sku.SkuId;
        Actual := Sku.SkuId();
        Observer.Observe('from variant as text', IdText);
        Observer.Observe('from variant as guid', Format(Actual = Expected));
        IdVariant := Sku.SkuId;
        Observer.Observe('read into variant is guid', Format(IdVariant.IsGuid()));
        Evaluate(Expected, '{33333333-0000-0000-0000-00000000000b}');
        Sku.SkuId := Expected;
        Observer.Observe('direct assignment', Format(Sku.SkuId));
        Observer.Expect('from variant as text', '{22222222-0000-0000-0000-00000000000A}');
        Observer.Expect('from variant as guid', 'Yes');
        Observer.Expect('read into variant is guid', 'Yes');
        Observer.Expect('direct assignment', '{33333333-0000-0000-0000-00000000000B}');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuInfo_ScalarProperties_ReadBackLastAssignment()
    // CLAIM: SkuPartNumber, CapabilityStatus, ObjectId and ConsumedUnits of a SkuInfo read back the value assigned last.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58SkuInfo;
        Value: Variant;
    begin
        Sku := Sku.SkuInfo();
        Sku.SkuPartNumber := 'SKU-PART';
        Sku.CapabilityStatus := 'Enabled';
        Sku.ObjectId := 'sku-object-1';
        Sku.ConsumedUnits := 7;
        Observer.Observe('first', Format(Sku.SkuPartNumber()) + '/' + Format(Sku.CapabilityStatus()) + '/' + Format(Sku.ObjectId()) + '/' + Format(Sku.ConsumedUnits()));
        Value := 'SKU-VARIANT';
        Sku.SkuPartNumber := Value;
        Value := 9;
        Sku.ConsumedUnits := Value;
        Sku.CapabilityStatus := 'Suspended';
        Sku.ObjectId := '';
        Observer.Observe('second', Format(Sku.SkuPartNumber) + '/' + Format(Sku.CapabilityStatus) + '/' + Format(Sku.ObjectId) + '/' + Format(Sku.ConsumedUnits));
        Observer.Expect('first', 'SKU-PART/Enabled/sku-object-1/7');
        Observer.Expect('second', 'SKU-VARIANT/Suspended//9');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuInfo_PrepaidUnits_HoldsTheAssignedInstance()
    // CLAIM: SkuInfo.PrepaidUnits holds the LicenseUnitsInfo instance it was given: Enabled, Suspended and Warning read through it, and a change on either side shows on the other.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58SkuInfo;
        Units: DotNet LtY58LicenseUnits;
        ReadUnits: DotNet LtY58LicenseUnits;
    begin
        Sku := Sku.SkuInfo();
        Units := Units.LicenseUnitsInfo();
        Observer.Observe('new units', Format(Units.Enabled) + '/' + Format(Units.Suspended) + '/' + Format(Units.Warning));
        Units.Enabled := 25;
        Units.Suspended := 3;
        Units.Warning := 2;
        Sku.PrepaidUnits := Units;
        Observer.Observe('is null', Format(IsNull(Sku.PrepaidUnits())));
        Observer.Observe('through sku', Format(Sku.PrepaidUnits().Enabled()) + '/' + Format(Sku.PrepaidUnits().Suspended()) + '/' + Format(Sku.PrepaidUnits().Warning()));
        Units.Enabled := 30;
        Observer.Observe('after change of the assigned object', Format(Sku.PrepaidUnits.Enabled));
        ReadUnits := Sku.PrepaidUnits();
        ReadUnits.Warning := 11;
        Observer.Observe('after change of the read object', Format(Units.Warning) + '/' + Format(Sku.PrepaidUnits().Warning()));
        Observer.Expect('new units', '0/0/0');
        Observer.Expect('is null', 'No');
        Observer.Expect('through sku', '25/3/2');
        Observer.Expect('after change of the assigned object', '30');
        Observer.Expect('after change of the read object', '11/11');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SubscribedSkus_Enumerator_WalksInAddOrderAndResets()
    // CLAIM: the enumerator of GraphQuery.GetDirectorySubscribedSkus returns the SkuInfo instances in the order they were added, and walks the same items again after Reset. MockGraph_SubscribedSkus already pins that an empty mock yields no SKU and reads one added SKU with foreach; new here are two SKUs read through IEnumerable.GetEnumerator, MoveNext, Current and Reset.
    var
        Observer: Codeunit "Probe Observer";
        First: DotNet LtY58SkuInfo;
        Second: DotNet LtY58SkuInfo;
        Item: DotNet LtY58SkuInfo;
        Units: DotNet LtY58LicenseUnits;
        PlanInfo: DotNet LtY58ServicePlanInfo;
        Skus: DotNet LtY58Enumerable;
        Walk: DotNet LtQxEnumerator;
        SkuId: Guid;
        Line: Text;
        Pass: Integer;
    begin
        NewMock();
        Skus := Graph.GetDirectorySubscribedSkus();
        Walk := Skus.GetEnumerator();
        Observer.Observe('empty mock has a first item', Format(Walk.MoveNext()));

        First := First.SkuInfo();
        Evaluate(SkuId, '{22222222-0000-0000-0000-00000000000a}');
        First.SkuId := SkuId;
        First.SkuPartNumber := 'PART-1';
        First.CapabilityStatus := 'Enabled';
        First.ObjectId := 'obj-1';
        First.ConsumedUnits := 4;
        Units := Units.LicenseUnitsInfo();
        Units.Enabled := 10;
        Units.Suspended := 1;
        Units.Warning := 2;
        First.PrepaidUnits := Units;
        NewSkuPlan(PlanInfo, 'Sku Plan');
        First.ServicePlans().Add(PlanInfo);
        Mock.AddDirectorySubscribedSku(First);
        Second := Second.SkuInfo();
        Second.SkuPartNumber := 'PART-2';
        Mock.AddDirectorySubscribedSku(Second);

        Skus := Graph.GetDirectorySubscribedSkus();
        Walk := Skus.GetEnumerator();
        // the stored object is the same instance: a later change shows on the read
        First.ConsumedUnits := 5;
        for Pass := 1 to 2 do begin
            Line := '';
            while Walk.MoveNext() do begin
                Item := Walk.Current();
                Line += '[' + DescribeSku(Item) + ']';
            end;
            Observer.Observe('walk ' + Format(Pass), Line);
            Walk.Reset();
        end;
        Observer.Expect('empty mock has a first item', 'No');
        Observer.Expect('walk 1', '[{22222222-0000-0000-0000-00000000000A}/PART-1/Enabled/obj-1/5/10/1/2/plan:Sku Plan][{00000000-0000-0000-0000-000000000000}/PART-2///0]');
        Observer.Expect('walk 2', '[{22222222-0000-0000-0000-00000000000A}/PART-1/Enabled/obj-1/5/10/1/2/plan:Sku Plan][{00000000-0000-0000-0000-000000000000}/PART-2///0]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryAddSku(Sku: DotNet LtY58SkuInfo)
    begin
        Mock.AddDirectorySubscribedSku(Sku);
    end;

    local procedure ObserveAddSku(var Observer: Codeunit "Probe Observer"; Name: Text; Sku: DotNet LtY58SkuInfo)
    begin
        if TryAddSku(Sku) then
            Observer.Observe(Name, 'added')
        else
            Observer.Observe(Name, GetLastErrorCode() + '/' + Format(GetLastErrorText().EndsWith('SubscribedSku already exists.')));
    end;

    [Test]
    procedure MockGraph_AddDirectorySubscribedSku_SameSkuId_SecondAddRaises()
    // CLAIM: AddDirectorySubscribedSku raises "SubscribedSku already exists." for a second SkuInfo with a SkuId the mock holds (the empty Guid too) and does not add it.
    var
        Observer: Codeunit "Probe Observer";
        First: DotNet LtY58SkuInfo;
        SameId: DotNet LtY58SkuInfo;
        OtherId: DotNet LtY58SkuInfo;
        EmptyId: DotNet LtY58SkuInfo;
        SecondEmptyId: DotNet LtY58SkuInfo;
        Item: DotNet LtY58SkuInfo;
        SkuId: Guid;
        Line: Text;
    begin
        NewMock();
        Evaluate(SkuId, '{22222222-0000-0000-0000-00000000000a}');
        First := First.SkuInfo();
        First.SkuId := SkuId;
        First.SkuPartNumber := 'FIRST';
        ObserveAddSku(Observer, 'first', First);
        ObserveAddSku(Observer, 'same instance again', First);
        SameId := SameId.SkuInfo();
        SameId.SkuId := SkuId;
        SameId.SkuPartNumber := 'SAME-ID';
        ObserveAddSku(Observer, 'other instance with the same id', SameId);
        EmptyId := EmptyId.SkuInfo();
        EmptyId.SkuPartNumber := 'EMPTY-ID';
        ObserveAddSku(Observer, 'empty id', EmptyId);
        SecondEmptyId := SecondEmptyId.SkuInfo();
        SecondEmptyId.SkuPartNumber := 'SECOND-EMPTY-ID';
        ObserveAddSku(Observer, 'second empty id', SecondEmptyId);
        OtherId := OtherId.SkuInfo();
        Evaluate(SkuId, '{33333333-0000-0000-0000-00000000000b}');
        OtherId.SkuId := SkuId;
        OtherId.SkuPartNumber := 'OTHER-ID';
        ObserveAddSku(Observer, 'other id', OtherId);
        foreach Item in Mock.GetDirectorySubscribedSkus() do
            Line += Format(Item.SkuPartNumber()) + ';';
        Observer.Observe('held', Line);
        Observer.Expect('first', 'added');
        Observer.Expect('same instance again', 'DotNetInvoke:Argument/Yes');
        Observer.Expect('other instance with the same id', 'DotNetInvoke:Argument/Yes');
        Observer.Expect('empty id', 'added');
        Observer.Expect('second empty id', 'DotNetInvoke:Argument/Yes');
        Observer.Expect('other id', 'added');
        Observer.Expect('held', 'FIRST;EMPTY-ID;OTHER-ID;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEnumerateGroups(UserInfo: DotNet LtY58UserInfo; var Result: Text)
    var
        Item: DotNet LtY58GroupInfo;
    begin
        Result := '';
        foreach Item in UserInfo.Groups() do
            Result += Format(Item.ObjectId()) + '/' + Format(Item.DisplayName()) + ';';
    end;

    [TryFunction]
    local procedure TryEnumerateRoles(UserInfo: DotNet LtY58UserInfo; var Result: Text)
    var
        Item: DotNet LtY58RoleInfo;
    begin
        Result := '';
        foreach Item in UserInfo.Roles() do
            Result += Format(Item.RoleTemplateId()) + '/' + Format(Item.DisplayName()) + ';';
    end;

    local procedure ObserveGroups(var Observer: Codeunit "Probe Observer"; Name: Text; UserInfo: DotNet LtY58UserInfo)
    var
        Result: Text;
    begin
        if TryEnumerateGroups(UserInfo, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.Observe(Name, GetLastErrorCode());
    end;

    local procedure ObserveRoles(var Observer: Codeunit "Probe Observer"; Name: Text; UserInfo: DotNet LtY58UserInfo)
    var
        Result: Text;
    begin
        if TryEnumerateRoles(UserInfo, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.Observe(Name, GetLastErrorCode());
    end;

    local procedure NewGroup(var Group: DotNet LtY58GroupInfo; ObjectId: Text; DisplayName: Text)
    begin
        Group := Group.GroupInfo();
        Group.ObjectId := ObjectId;
        Group.DisplayName := DisplayName;
    end;

    local procedure NewRole(var Role: DotNet LtY58RoleInfo; TemplateId: Text; DisplayName: Text)
    begin
        Role := Role.RoleInfo();
        Role.RoleTemplateId := TemplateId;
        Role.DisplayName := DisplayName;
    end;

    [Test]
    procedure MockGraph_UserInfo_New_GroupsAndRolesAreNull()
    // CLAIM: Groups and Roles of a new UserInfo are null, not empty collections, and a foreach over either raises DotNetVariableNotCreated; AssignedPlans of the same object is not null (control).
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Item: DotNet LtY58ServicePlanInfo;
        N: Integer;
    begin
        UserInfo := UserInfo.UserInfo();
        Observer.Observe('groups is null', Format(IsNull(UserInfo.Groups())));
        Observer.Observe('roles is null', Format(IsNull(UserInfo.Roles())));
        ObserveGroups(Observer, 'foreach groups', UserInfo);
        ObserveRoles(Observer, 'foreach roles', UserInfo);
        // control: another collection of the same object exists and is empty
        Observer.Observe('assigned plans is null', Format(IsNull(UserInfo.AssignedPlans())));
        foreach Item in UserInfo.AssignedPlans() do
            N += 1;
        Observer.Observe('assigned plans', Format(N));
        Observer.Expect('groups is null', 'Yes');
        Observer.Expect('roles is null', 'Yes');
        Observer.Expect('foreach groups', 'DotNetVariableNotCreated');
        Observer.Expect('foreach roles', 'DotNetVariableNotCreated');
        Observer.Expect('assigned plans is null', 'No');
        Observer.Expect('assigned plans', '0');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_UserInfo_ReadFromMock_GroupsAndRolesStayNull()
    // CLAIM: AddUser and CurrentUserUserObject leave Groups and Roles null: a UserInfo read back by object id, by principal name or as current user has both null (MockGraph_AddUser_ReadBack reads no collection).
    var
        Observer: Codeunit "Probe Observer";
        Added: DotNet LtY58UserInfo;
        Current: DotNet LtY58UserInfo;
        Read: DotNet LtY58UserInfo;
    begin
        NewMock();
        NewUser(Added, 'n1', 'Null', 'User', 'null@contoso.com');
        Mock.AddUser(Added);
        Read := Graph.GetUserByObjectId('n1');
        Observer.Observe('by object id', Format(Read.ObjectId) + '/' + Format(IsNull(Read.Groups())) + '/' + Format(IsNull(Read.Roles())));
        Read := Graph.GetUser('null@contoso.com');
        Observer.Observe('by principal', Format(Read.ObjectId) + '/' + Format(IsNull(Read.Groups())) + '/' + Format(IsNull(Read.Roles())));
        NewUser(Current, 'n2', 'Cur', 'Rent', 'current@contoso.com');
        Mock.CurrentUserUserObject := Current;
        Read := Graph.GetCurrentUser();
        Observer.Observe('current user', Format(Read.ObjectId) + '/' + Format(IsNull(Read.Groups())) + '/' + Format(IsNull(Read.Roles())));
        Observer.Expect('by object id', 'n1/Yes/Yes');
        Observer.Expect('by principal', 'n1/Yes/Yes');
        Observer.Expect('current user', 'n2/Yes/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddUserGroup_NullGroups_CreatesListAndLeavesRolesNull()
    // CLAIM: the first AddUserGroup turns the null Groups of a UserInfo into a List<GroupInfo>, later calls append in order, and Roles stays null; the GroupInfo does not need an AddGroup before (MockGraph_Groups calls AddGroup first and reads one group with foreach only).
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Group: DotNet LtY58GroupInfo;
        List: DotNet LtY58List;
        Obj: DotNet LtY58Object;
    begin
        NewMock();
        NewUser(UserInfo, 'g1', 'Group', 'User', 'group@contoso.com');
        Mock.AddUser(UserInfo);
        Observer.Observe('before', Format(IsNull(UserInfo.Groups())));
        NewGroup(Group, 'grp-a', 'Team A');
        Mock.AddUserGroup(UserInfo, Group);
        Observer.Observe('after first', Format(IsNull(UserInfo.Groups())));
        Obj := UserInfo.Groups();
        Observer.Observe('type', Format(Obj.GetType().ToString()));
        NewGroup(Group, 'grp-b', 'Team B');
        Mock.AddUserGroup(UserInfo, Group);
        List := UserInfo.Groups();
        Observer.Observe('count', Format(List.Count()));
        ObserveGroups(Observer, 'groups', UserInfo);
        Observer.Observe('roles is null', Format(IsNull(UserInfo.Roles())));
        Observer.Expect('before', 'Yes');
        Observer.Expect('after first', 'No');
        Observer.Expect('type', 'System.Collections.Generic.List`1[Microsoft.Dynamics.Nav.LicensingService.Model.GroupInfo]');
        Observer.Expect('count', '2');
        Observer.Expect('groups', 'grp-a/Team A;grp-b/Team B;');
        Observer.Expect('roles is null', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddUserRole_NullRoles_CreatesListAndLeavesGroupsNull()
    // CLAIM: the first AddUserRole turns the null Roles of a UserInfo into a List<RoleInfo>, later calls append in order, and Groups stays null (MockGraph_Roles reads one role with foreach only).
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Role: DotNet LtY58RoleInfo;
        List: DotNet LtY58List;
        Obj: DotNet LtY58Object;
    begin
        NewMock();
        NewUser(UserInfo, 'r1', 'Role', 'User', 'role@contoso.com');
        Mock.AddUser(UserInfo);
        Observer.Observe('before', Format(IsNull(UserInfo.Roles())));
        NewRole(Role, 'tmpl-1', 'Role One');
        Mock.AddUserRole(UserInfo, Role);
        Observer.Observe('after first', Format(IsNull(UserInfo.Roles())));
        Obj := UserInfo.Roles();
        Observer.Observe('type', Format(Obj.GetType().ToString()));
        NewRole(Role, 'tmpl-2', 'Role Two');
        Mock.AddUserRole(UserInfo, Role);
        List := UserInfo.Roles();
        Observer.Observe('count', Format(List.Count()));
        ObserveRoles(Observer, 'roles', UserInfo);
        Observer.Observe('groups is null', Format(IsNull(UserInfo.Groups())));
        Observer.Expect('before', 'Yes');
        Observer.Expect('after first', 'No');
        Observer.Expect('type', 'System.Collections.Generic.List`1[Microsoft.Dynamics.Nav.LicensingService.Model.RoleInfo]');
        Observer.Expect('count', '2');
        Observer.Expect('roles', 'tmpl-1/Role One;tmpl-2/Role Two;');
        Observer.Expect('groups is null', 'Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryAddUserGroup(UserInfo: DotNet LtY58UserInfo; Group: DotNet LtY58GroupInfo)
    begin
        Mock.AddUserGroup(UserInfo, Group);
    end;

    [TryFunction]
    local procedure TryAddUserRole(UserInfo: DotNet LtY58UserInfo; Role: DotNet LtY58RoleInfo)
    begin
        Mock.AddUserRole(UserInfo, Role);
    end;

    [Test]
    procedure MockGraph_AddUserGroup_UserNotInMock_RaisesAndGroupsStayNull()
    // CLAIM: AddUserGroup raises "User does not exist." for a UserInfo the mock does not hold and leaves its Groups null; the same call succeeds after AddUser (control).
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Group: DotNet LtY58GroupInfo;
    begin
        NewMock();
        NewUser(UserInfo, 'x1', 'Not', 'Added', 'x1@contoso.com');
        NewGroup(Group, 'grp-a', 'Team A');
        if TryAddUserGroup(UserInfo, Group) then
            Observer.Observe('add', 'added')
        else
            Observer.Observe('add', GetLastErrorCode() + '/' + Format(GetLastErrorText().EndsWith('User does not exist.')));
        Observer.Observe('groups is null', Format(IsNull(UserInfo.Groups())));
        Mock.AddUser(UserInfo);
        Observer.Observe('add after AddUser', Format(TryAddUserGroup(UserInfo, Group)));
        Observer.Expect('add', 'DotNetInvoke:Argument/Yes');
        Observer.Expect('groups is null', 'Yes');
        Observer.Expect('add after AddUser', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddUserRole_UserNotInMock_RaisesAndRolesStayNull()
    // CLAIM: AddUserRole raises "User does not exist." for a UserInfo the mock does not hold and leaves its Roles null; the same call succeeds after AddUser (control).
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Role: DotNet LtY58RoleInfo;
    begin
        NewMock();
        NewUser(UserInfo, 'x2', 'Not', 'Added', 'x2@contoso.com');
        NewRole(Role, 'tmpl-1', 'Role One');
        if TryAddUserRole(UserInfo, Role) then
            Observer.Observe('add', 'added')
        else
            Observer.Observe('add', GetLastErrorCode() + '/' + Format(GetLastErrorText().EndsWith('User does not exist.')));
        Observer.Observe('roles is null', Format(IsNull(UserInfo.Roles())));
        Mock.AddUser(UserInfo);
        Observer.Observe('add after AddUser', Format(TryAddUserRole(UserInfo, Role)));
        Observer.Expect('add', 'DotNetInvoke:Argument/Yes');
        Observer.Expect('roles is null', 'Yes');
        Observer.Expect('add after AddUser', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_UserInfo_GroupsAndRoles_AssignedFromOtherUser_ShareTheList()
    // CLAIM: Groups and Roles of another UserInfo can be assigned to a new UserInfo; an item then added through a List variable read from the source shows on the target.
    var
        Observer: Codeunit "Probe Observer";
        Source: DotNet LtY58UserInfo;
        Target: DotNet LtY58UserInfo;
        Group: DotNet LtY58GroupInfo;
        Role: DotNet LtY58RoleInfo;
        List: DotNet LtY58List;
    begin
        NewMock();
        NewUser(Source, 's1', 'Source', 'User', 'source@contoso.com');
        Mock.AddUser(Source);
        NewGroup(Group, 'grp-a', 'Team A');
        Mock.AddUserGroup(Source, Group);
        NewRole(Role, 'tmpl-1', 'Role One');
        Mock.AddUserRole(Source, Role);
        NewUser(Target, 't1', 'Target', 'User', 'target@contoso.com');
        Target.Groups := Source.Groups();
        Target.Roles := Source.Roles();
        ObserveGroups(Observer, 'target groups', Target);
        ObserveRoles(Observer, 'target roles', Target);
        List := Source.Groups();
        NewGroup(Group, 'grp-b', 'Team B');
        List.Add(Group);
        List := Source.Roles();
        NewRole(Role, 'tmpl-2', 'Role Two');
        List.Add(Role);
        ObserveGroups(Observer, 'target groups after add', Target);
        ObserveRoles(Observer, 'target roles after add', Target);
        ObserveGroups(Observer, 'source groups after add', Source);
        Observer.Expect('target groups', 'grp-a/Team A;');
        Observer.Expect('target roles', 'tmpl-1/Role One;');
        Observer.Expect('target groups after add', 'grp-a/Team A;grp-b/Team B;');
        Observer.Expect('target roles after add', 'tmpl-1/Role One;tmpl-2/Role Two;');
        Observer.Expect('source groups after add', 'grp-a/Team A;grp-b/Team B;');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_GroupInfo_New_TextsAreNull()
    // CLAIM: DisplayName and ObjectId of a new GroupInfo are null, not empty texts; a DisplayName assigned as empty text is not null (control).
    var
        Observer: Codeunit "Probe Observer";
        Group: DotNet LtY58GroupInfo;
    begin
        Group := Group.GroupInfo();
        Observer.Observe('display name is null', Format(IsNull(Group.DisplayName())));
        Observer.Observe('object id is null', Format(IsNull(Group.ObjectId())));
        Group.DisplayName := '';
        Observer.Observe('empty display name is null', Format(IsNull(Group.DisplayName())));
        Group.DisplayName := 'Team A';
        Observer.Observe('display name upper', Format(Group.DisplayName().ToUpper()));
        Observer.Expect('display name is null', 'Yes');
        Observer.Expect('object id is null', 'Yes');
        Observer.Expect('empty display name is null', 'No');
        Observer.Expect('display name upper', 'TEAM A');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_RoleInfo_New_TextsAreNullAndNotSystem()
    // CLAIM: RoleTemplateId, DisplayName, Description and ObjectId of a new RoleInfo are null and IsSystem is false; after assignment RoleTemplateId holds the text and IsSystem is true (control).
    var
        Observer: Codeunit "Probe Observer";
        Role: DotNet LtY58RoleInfo;
        BoolVar: Variant;
    begin
        Role := Role.RoleInfo();
        Observer.Observe('null texts', Format(IsNull(Role.RoleTemplateId())) + '/' + Format(IsNull(Role.DisplayName())) + '/' + Format(IsNull(Role.Description())) + '/' + Format(IsNull(Role.ObjectId())));
        Observer.Observe('is system', Format(Role.IsSystem()));
        Role.RoleTemplateId := 'tmpl-1';
        BoolVar := true;
        Role.IsSystem := BoolVar;
        Observer.Observe('template id after assignment', Format(IsNull(Role.RoleTemplateId())) + '/' + Format(Role.RoleTemplateId()));
        Observer.Observe('is system after assignment', Format(Role.IsSystem()));
        Observer.Expect('null texts', 'Yes/Yes/Yes/Yes');
        Observer.Expect('is system', 'No');
        Observer.Expect('template id after assignment', 'No/tmpl-1');
        Observer.Expect('is system after assignment', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddUserGroup_GroupNotAdded_OnUserButNotInGroupList()
    // CLAIM: AddUserGroup with a GroupInfo never passed to AddGroup puts that instance into the user's Groups but not into the mock's groups: GetGroupPage lists only the group added with AddGroup (control), GetGroupInfo and FindFirstGroupInfoForDisplayName answer null for the other, while IsGroupMember and GetGroupMembers find the user (MockGraph_Groups adds the group with AddGroup first; MockGraph_AddUserGroup_NullGroups_CreatesListAndLeavesRolesNull reads the user's Groups only).
    var
        Observer: Codeunit "Probe Observer";
        UserInfo: DotNet LtY58UserInfo;
        Added: DotNet LtY58GroupInfo;
        NotAdded: DotNet LtY58GroupInfo;
        Item: DotNet LtY58GroupInfo;
        Member: DotNet LtY58UserInfo;
        GroupPage: DotNet LtY58GroupInfoPage;
        List: DotNet LtY58List;
        Line: Text;
    begin
        NewMock();
        NewUser(UserInfo, 'u1', 'Group', 'User', 'group@contoso.com');
        Mock.AddUser(UserInfo);
        NewGroup(Added, 'grp-h', 'Team H');
        Mock.AddGroup(Added);
        NewGroup(NotAdded, 'grp-x', 'Team X');
        Mock.AddUserGroup(UserInfo, NotAdded);
        List := UserInfo.Groups();
        Observer.Observe('user group count', Format(List.Count()));
        // the groups of the mock
        GroupPage := Graph.GetGroupPage(500);
        repeat
            foreach Item in GroupPage.CurrentPage() do
                Line += Format(Item.ObjectId()) + '/' + Format(Item.DisplayName()) + ';';
        until not GroupPage.GetNextPage();
        Observer.Observe('mock group list', Line);
        Observer.Observe('by id, added', Format(Graph.GetGroupInfo('grp-h').DisplayName()));
        Observer.Observe('by id, not added', Format(IsNull(Graph.GetGroupInfo('grp-x'))));
        Observer.Observe('by display name, added', Format(Graph.FindFirstGroupInfoForDisplayName('Team H').ObjectId()));
        Observer.Observe('by display name, not added', Format(IsNull(Graph.FindFirstGroupInfoForDisplayName('Team X'))));
        Observer.Observe('is member', Format(Graph.IsGroupMember('u1', 'grp-x')));
        Line := '';
        foreach Member in Graph.GetGroupMembers('Team X') do
            Line += Format(Member.ObjectId()) + ';';
        Observer.Observe('members by display name', Line);
        // the user holds the instance itself: a later change shows through Groups
        NotAdded.DisplayName := 'Team X renamed';
        ObserveGroups(Observer, 'user groups after rename', UserInfo);
        Observer.Expect('user group count', '1');
        Observer.Expect('mock group list', 'grp-h/Team H;');
        Observer.Expect('by id, added', 'Team H');
        Observer.Expect('by id, not added', 'Yes');
        Observer.Expect('by display name, added', 'grp-h');
        Observer.Expect('by display name, not added', 'Yes');
        Observer.Expect('is member', 'Yes');
        Observer.Expect('members by display name', 'u1;');
        Observer.Expect('user groups after rename', 'grp-x/Team X renamed;');
        Observer.Verify();
    end;
}

codeunit 61456 "LT Y58 AAD Graph With Mock"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Describe(UserInfo: DotNet LtY58UserInfo): Text
    begin
        if IsNull(UserInfo) then
            exit('null');
        exit(Format(UserInfo.ObjectId) + '|' + Format(UserInfo.DisplayName) + '|' + Format(UserInfo.Mail));
    end;

    // Held (not a test): without SaaS testability "Azure AD Graph" still read the mock on every Linux CI container (27.5, 28.5,
    // 29.0). The System Application only queries Graph when IsSaaS() or the server setting EnableEntraGroupsOnPrem is on, so the
    // value may depend on the container's server settings. Values below are those of the Linux CI containers; to be checked on the
    // Windows containers before it is a test.
    procedure Suspect_AadGraph_Mock_NotSaaS()
    var
        Observer: Codeunit "Probe Observer";
        AzureADGraph: Codeunit "Azure AD Graph";
        GraphTestLibrary: Codeunit "Azure AD Graph Test Library";
        MockLibrary: Codeunit "MockGraphQuery Test Library";
        UserInfo: DotNet LtY58UserInfo;
    begin
        MockLibrary.SetupMockGraphQuery();
        MockLibrary.AddGraphUser('aad-1', 'Aad', 'User', 'aad@contoso.com');
        GraphTestLibrary.SetMockGraphQuery(MockLibrary);
        BindSubscription(GraphTestLibrary);
        AzureADGraph.GetUserByObjectId('aad-1', UserInfo);
        Observer.Observe('not saas: by object id', Describe(UserInfo));
        Observer.Observe('not saas: try by object id', Format(AzureADGraph.TryGetUserByObjectId('aad-1', UserInfo)));
        UnbindSubscription(GraphTestLibrary);
        Observer.Expect('not saas: by object id', 'aad-1|Aad User|aad@contoso.com');
        Observer.Expect('not saas: try by object id', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure AadGraph_Mock_SaaS_ReadsMock()
    var
        Observer: Codeunit "Probe Observer";
        AzureADGraph: Codeunit "Azure AD Graph";
        GraphTestLibrary: Codeunit "Azure AD Graph Test Library";
        MockLibrary: Codeunit "MockGraphQuery Test Library";
        EnvironmentInfoTestLibrary: Codeunit "Environment Info Test Library";
        UserInfo: DotNet LtY58UserInfo;
        Missing: DotNet LtY58UserInfo;
    begin
        EnvironmentInfoTestLibrary.SetTestabilitySoftwareAsAService(true);
        MockLibrary.SetupMockGraphQuery();
        MockLibrary.AddGraphUser('aad-2', 'Saas', 'User', 'saas@contoso.com');
        MockLibrary.SetCurrentUser('Current', 'current@contoso.com');
        GraphTestLibrary.SetMockGraphQuery(MockLibrary);
        BindSubscription(GraphTestLibrary);
        AzureADGraph.GetUserByObjectId('aad-2', UserInfo);
        Observer.Observe('saas: by object id', Describe(UserInfo));
        AzureADGraph.GetUser('saas@contoso.com', UserInfo);
        Observer.Observe('saas: by principal', Describe(UserInfo));
        Observer.Observe('saas: try missing', Format(AzureADGraph.TryGetUserByObjectId('aad-missing', Missing)));
        Observer.Observe('saas: try missing user', Describe(Missing));
        AzureADGraph.GetCurrentUser(UserInfo);
        Observer.Observe('saas: current user display name', Format(UserInfo.DisplayName));
        Observer.Observe('saas: current user mail', Format(UserInfo.Mail));
        Observer.Observe('saas: current user object id is session user security id', Format(LowerCase(DelChr(Format(UserInfo.ObjectId), '=', '{}')) = LowerCase(DelChr(Format(UserSecurityId()), '=', '{}'))));
        UnbindSubscription(GraphTestLibrary);
        EnvironmentInfoTestLibrary.SetTestabilitySoftwareAsAService(false);
        Observer.Expect('saas: by object id', 'aad-2|Saas User|saas@contoso.com');
        Observer.Expect('saas: by principal', 'aad-2|Saas User|saas@contoso.com');
        Observer.Expect('saas: try missing', 'No');
        Observer.Expect('saas: try missing user', 'null');
        Observer.Expect('saas: current user display name', 'Current ');
        Observer.Expect('saas: current user mail', 'current@contoso.com');
        Observer.Expect('saas: current user object id is session user security id', 'Yes');
        Observer.Verify();
    end;
}
