// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope (OnPrem app: Published Application is Scope = OnPrem)
// Fixtures used: Probe Observer (69160); SFF Mock Switch (76741, tests/al-language/testing/testpermissions/SysFlowFilterMock.al) over Permissions Mock;
//   the permission sets "SFF PA READ" (tabledata "Published Application" = R only) and "SFF NO PA" (nothing on it) declared below.
// Probe: al-runner issue 8038, shape 1 (Guided Experience Impl. GetExtensionLogo): filters on the system table "Published Application"
//   (2000000206) read directly, where "Tenant Visible" is itself a FlowField over the internal table "NAV App Extra". Forms: SetRange(ID)
//   + SetRange("Tenant Visible", true) then FindFirst, FindSet, FindLast, Find('-'), IsEmpty and Count; the ID filter alone; the
//   "Tenant Visible" filter alone; "Tenant Visible" = false; CalcFields("Tenant Visible") after a FindFirst, and the FlowField read
//   without CalcFields. Permission states: a set that grants tabledata "Published Application" = R only, a set that grants nothing on
//   it, no mock (full permissions). The ID is this OnPrem app's or a fixed GUID no app has. Every case ends in the own error
//   'SFF ok [...]', so the observed text is the value, or the error BC raised before that.
// Facts (BC 27.5, 28.5 and 29.0 behave the same):
//   With tabledata "Published Application" = R only, and with no mock (full permissions), every form behaves alike. For this app's ID:
//   SetRange(ID) + SetRange("Tenant Visible", true) then FindFirst, FindSet, FindLast and Find('-') find the row (Name = this app's
//   name), IsEmpty is No, Count is 1; the ID filter alone finds it too; "Tenant Visible" = true alone is not empty. CalcFields("Tenant
//   Visible") after a FindFirst gives Yes (with either filter); the FlowField read without CalcFields is No. "Tenant Visible" = false
//   with this app's ID finds nothing: DB:NothingInsideFilter 'There is no Published Application within the filter.' plus the filters.
//   For an ID no app has: FindFirst, FindSet, FindLast, Find('-') and the CalcFields forms raise DB:NothingInsideFilter, IsEmpty is Yes,
//   Count is 0. Without any grant on the table, every form raises DB:ClientReadDenied 'Sorry, the current permissions prevented the
//   action. (TableData 2000000206 Published Application Read: <app name>)', also for an ID no app has, except IsEmpty with both filters (ID and "Tenant Visible" = true)
//   for an unknown ID, which returns Yes with no error.
// BC versions: 27, 28, 29

permissionset 98745 "SFF PA READ"
{
    Assignable = true;
    Permissions = tabledata "Published Application" = R;
}

permissionset 98746 "SFF NO PA"
{
    Assignable = true;
    Permissions = codeunit "Probe Observer" = X;
}


codeunit 98747 "SFF Filter Perm"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Switch: Codeunit "SFF Mock Switch";
        NoAppIdTok: Label '{5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}', Locked = true;


    [Test]
    procedure PARead_Found_A()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := ThisAppId();
        RunCase(Observer, 'findfirst_id_tv', 'SFF PA READ', 1, AppId);
        RunCase(Observer, 'findset_id_tv', 'SFF PA READ', 2, AppId);
        RunCase(Observer, 'isempty_id_tv', 'SFF PA READ', 3, AppId);
        RunCase(Observer, 'count_id_tv', 'SFF PA READ', 4, AppId);
        RunCase(Observer, 'findfirst_id', 'SFF PA READ', 5, AppId);
        RunCase(Observer, 'isempty_tv', 'SFF PA READ', 6, AppId);
        Observer.Expect('findfirst_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findfirst_id_tv|code', 'Dialog');
        Observer.Expect('findset_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findset_id_tv|code', 'Dialog');
        Observer.Expect('isempty_id_tv|text', 'SFF ok [No]');
        Observer.Expect('isempty_id_tv|code', 'Dialog');
        Observer.Expect('count_id_tv|text', 'SFF ok [1]');
        Observer.Expect('count_id_tv|code', 'Dialog');
        Observer.Expect('findfirst_id|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findfirst_id|code', 'Dialog');
        Observer.Expect('isempty_tv|text', 'SFF ok [No]');
        Observer.Expect('isempty_tv|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PARead_Found_B()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := ThisAppId();
        RunCase(Observer, 'findfirst_id_tv_calc', 'SFF PA READ', 7, AppId);
        RunCase(Observer, 'findfirst_id_calc', 'SFF PA READ', 8, AppId);
        RunCase(Observer, 'findfirst_id_nocalc', 'SFF PA READ', 9, AppId);
        RunCase(Observer, 'findfirst_id_tvfalse', 'SFF PA READ', 10, AppId);
        RunCase(Observer, 'findlast_id_tv', 'SFF PA READ', 11, AppId);
        RunCase(Observer, 'find_dash_id_tv', 'SFF PA READ', 12, AppId);
        Observer.Expect('findfirst_id_tv_calc|text', 'SFF ok [Yes]');
        Observer.Expect('findfirst_id_tv_calc|code', 'Dialog');
        Observer.Expect('findfirst_id_calc|text', 'SFF ok [Yes]');
        Observer.Expect('findfirst_id_calc|code', 'Dialog');
        Observer.Expect('findfirst_id_nocalc|text', 'SFF ok [No]');
        Observer.Expect('findfirst_id_nocalc|code', 'Dialog');
        Observer.Expect('findfirst_id_tvfalse|text', 'There is no Published Application within the filter.\\Filters: ID: {3F8C1A52-9D4E-4B17-8C26-5EA70B93D418}, Tenant Visible: No');
        Observer.Expect('findfirst_id_tvfalse|code', 'DB:NothingInsideFilter');
        Observer.Expect('findlast_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findlast_id_tv|code', 'Dialog');
        Observer.Expect('find_dash_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('find_dash_id_tv|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PARead_NotFound_A()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := NoAppId();
        RunCase(Observer, 'findfirst_id_tv', 'SFF PA READ', 1, AppId);
        RunCase(Observer, 'findset_id_tv', 'SFF PA READ', 2, AppId);
        RunCase(Observer, 'isempty_id_tv', 'SFF PA READ', 3, AppId);
        RunCase(Observer, 'count_id_tv', 'SFF PA READ', 4, AppId);
        RunCase(Observer, 'findfirst_id', 'SFF PA READ', 5, AppId);
        RunCase(Observer, 'isempty_tv', 'SFF PA READ', 6, AppId);
        Observer.Expect('findfirst_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findfirst_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Expect('findset_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findset_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Expect('isempty_id_tv|text', 'SFF ok [Yes]');
        Observer.Expect('isempty_id_tv|code', 'Dialog');
        Observer.Expect('count_id_tv|text', 'SFF ok [0]');
        Observer.Expect('count_id_tv|code', 'Dialog');
        Observer.Expect('findfirst_id|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}');
        Observer.Expect('findfirst_id|code', 'DB:NothingInsideFilter');
        Observer.Expect('isempty_tv|text', 'SFF ok [No]');
        Observer.Expect('isempty_tv|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PARead_NotFound_B()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := NoAppId();
        RunCase(Observer, 'findfirst_id_tv_calc', 'SFF PA READ', 7, AppId);
        RunCase(Observer, 'findfirst_id_calc', 'SFF PA READ', 8, AppId);
        RunCase(Observer, 'findfirst_id_nocalc', 'SFF PA READ', 9, AppId);
        RunCase(Observer, 'findfirst_id_tvfalse', 'SFF PA READ', 10, AppId);
        RunCase(Observer, 'findlast_id_tv', 'SFF PA READ', 11, AppId);
        RunCase(Observer, 'find_dash_id_tv', 'SFF PA READ', 12, AppId);
        Observer.Expect('findfirst_id_tv_calc|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findfirst_id_tv_calc|code', 'DB:NothingInsideFilter');
        Observer.Expect('findfirst_id_calc|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}');
        Observer.Expect('findfirst_id_calc|code', 'DB:NothingInsideFilter');
        Observer.Expect('findfirst_id_nocalc|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}');
        Observer.Expect('findfirst_id_nocalc|code', 'DB:NothingInsideFilter');
        Observer.Expect('findfirst_id_tvfalse|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: No');
        Observer.Expect('findfirst_id_tvfalse|code', 'DB:NothingInsideFilter');
        Observer.Expect('findlast_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findlast_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Expect('find_dash_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('find_dash_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Verify();
    end;

    [Test]
    procedure NoPA_Found_A()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := ThisAppId();
        RunCase(Observer, 'findfirst_id_tv', 'SFF NO PA', 1, AppId);
        RunCase(Observer, 'findset_id_tv', 'SFF NO PA', 2, AppId);
        RunCase(Observer, 'isempty_id_tv', 'SFF NO PA', 3, AppId);
        RunCase(Observer, 'count_id_tv', 'SFF NO PA', 4, AppId);
        RunCase(Observer, 'findfirst_id', 'SFF NO PA', 5, AppId);
        RunCase(Observer, 'isempty_tv', 'SFF NO PA', 6, AppId);
        Observer.Expect('findfirst_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('findset_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findset_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('isempty_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('isempty_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('count_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('count_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id|code', 'DB:ClientReadDenied');
        Observer.Expect('isempty_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('isempty_tv|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NoPA_Found_B()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := ThisAppId();
        RunCase(Observer, 'findfirst_id_tv_calc', 'SFF NO PA', 7, AppId);
        RunCase(Observer, 'findfirst_id_calc', 'SFF NO PA', 8, AppId);
        RunCase(Observer, 'findfirst_id_nocalc', 'SFF NO PA', 9, AppId);
        RunCase(Observer, 'findfirst_id_tvfalse', 'SFF NO PA', 10, AppId);
        RunCase(Observer, 'findlast_id_tv', 'SFF NO PA', 11, AppId);
        RunCase(Observer, 'find_dash_id_tv', 'SFF NO PA', 12, AppId);
        Observer.Expect('findfirst_id_tv_calc|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_tv_calc|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id_calc|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_calc|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id_nocalc|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_nocalc|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id_tvfalse|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_tvfalse|code', 'DB:ClientReadDenied');
        Observer.Expect('findlast_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findlast_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('find_dash_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('find_dash_id_tv|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NoPA_NotFound_A()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := NoAppId();
        RunCase(Observer, 'findfirst_id_tv', 'SFF NO PA', 1, AppId);
        RunCase(Observer, 'findset_id_tv', 'SFF NO PA', 2, AppId);
        RunCase(Observer, 'isempty_id_tv', 'SFF NO PA', 3, AppId);
        RunCase(Observer, 'count_id_tv', 'SFF NO PA', 4, AppId);
        RunCase(Observer, 'findfirst_id', 'SFF NO PA', 5, AppId);
        RunCase(Observer, 'isempty_tv', 'SFF NO PA', 6, AppId);
        Observer.Expect('findfirst_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('findset_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findset_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('isempty_id_tv|text', 'SFF ok [Yes]');
        Observer.Expect('isempty_id_tv|code', 'Dialog');
        Observer.Expect('count_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('count_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id|code', 'DB:ClientReadDenied');
        Observer.Expect('isempty_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('isempty_tv|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure NoPA_NotFound_B()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := NoAppId();
        RunCase(Observer, 'findfirst_id_tv_calc', 'SFF NO PA', 7, AppId);
        RunCase(Observer, 'findfirst_id_calc', 'SFF NO PA', 8, AppId);
        RunCase(Observer, 'findfirst_id_nocalc', 'SFF NO PA', 9, AppId);
        RunCase(Observer, 'findfirst_id_tvfalse', 'SFF NO PA', 10, AppId);
        RunCase(Observer, 'findlast_id_tv', 'SFF NO PA', 11, AppId);
        RunCase(Observer, 'find_dash_id_tv', 'SFF NO PA', 12, AppId);
        Observer.Expect('findfirst_id_tv_calc|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_tv_calc|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id_calc|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_calc|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id_nocalc|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_nocalc|code', 'DB:ClientReadDenied');
        Observer.Expect('findfirst_id_tvfalse|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findfirst_id_tvfalse|code', 'DB:ClientReadDenied');
        Observer.Expect('findlast_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('findlast_id_tv|code', 'DB:ClientReadDenied');
        Observer.Expect('find_dash_id_tv|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('find_dash_id_tv|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Full_Found_A()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := ThisAppId();
        RunCase(Observer, 'findfirst_id_tv', '', 1, AppId);
        RunCase(Observer, 'findset_id_tv', '', 2, AppId);
        RunCase(Observer, 'isempty_id_tv', '', 3, AppId);
        RunCase(Observer, 'count_id_tv', '', 4, AppId);
        RunCase(Observer, 'findfirst_id', '', 5, AppId);
        RunCase(Observer, 'isempty_tv', '', 6, AppId);
        Observer.Expect('findfirst_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findfirst_id_tv|code', 'Dialog');
        Observer.Expect('findset_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findset_id_tv|code', 'Dialog');
        Observer.Expect('isempty_id_tv|text', 'SFF ok [No]');
        Observer.Expect('isempty_id_tv|code', 'Dialog');
        Observer.Expect('count_id_tv|text', 'SFF ok [1]');
        Observer.Expect('count_id_tv|code', 'Dialog');
        Observer.Expect('findfirst_id|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findfirst_id|code', 'Dialog');
        Observer.Expect('isempty_tv|text', 'SFF ok [No]');
        Observer.Expect('isempty_tv|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Full_Found_B()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := ThisAppId();
        RunCase(Observer, 'findfirst_id_tv_calc', '', 7, AppId);
        RunCase(Observer, 'findfirst_id_calc', '', 8, AppId);
        RunCase(Observer, 'findfirst_id_nocalc', '', 9, AppId);
        RunCase(Observer, 'findfirst_id_tvfalse', '', 10, AppId);
        RunCase(Observer, 'findlast_id_tv', '', 11, AppId);
        RunCase(Observer, 'find_dash_id_tv', '', 12, AppId);
        Observer.Expect('findfirst_id_tv_calc|text', 'SFF ok [Yes]');
        Observer.Expect('findfirst_id_tv_calc|code', 'Dialog');
        Observer.Expect('findfirst_id_calc|text', 'SFF ok [Yes]');
        Observer.Expect('findfirst_id_calc|code', 'Dialog');
        Observer.Expect('findfirst_id_nocalc|text', 'SFF ok [No]');
        Observer.Expect('findfirst_id_nocalc|code', 'Dialog');
        Observer.Expect('findfirst_id_tvfalse|text', 'There is no Published Application within the filter.\\Filters: ID: {3F8C1A52-9D4E-4B17-8C26-5EA70B93D418}, Tenant Visible: No');
        Observer.Expect('findfirst_id_tvfalse|code', 'DB:NothingInsideFilter');
        Observer.Expect('findlast_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('findlast_id_tv|code', 'Dialog');
        Observer.Expect('find_dash_id_tv|text', 'SFF ok [AL Language Coverage Tests (OnPrem)]');
        Observer.Expect('find_dash_id_tv|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Full_NotFound_A()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := NoAppId();
        RunCase(Observer, 'findfirst_id_tv', '', 1, AppId);
        RunCase(Observer, 'findset_id_tv', '', 2, AppId);
        RunCase(Observer, 'isempty_id_tv', '', 3, AppId);
        RunCase(Observer, 'count_id_tv', '', 4, AppId);
        RunCase(Observer, 'findfirst_id', '', 5, AppId);
        RunCase(Observer, 'isempty_tv', '', 6, AppId);
        Observer.Expect('findfirst_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findfirst_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Expect('findset_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findset_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Expect('isempty_id_tv|text', 'SFF ok [Yes]');
        Observer.Expect('isempty_id_tv|code', 'Dialog');
        Observer.Expect('count_id_tv|text', 'SFF ok [0]');
        Observer.Expect('count_id_tv|code', 'Dialog');
        Observer.Expect('findfirst_id|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}');
        Observer.Expect('findfirst_id|code', 'DB:NothingInsideFilter');
        Observer.Expect('isempty_tv|text', 'SFF ok [No]');
        Observer.Expect('isempty_tv|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Full_NotFound_B()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := NoAppId();
        RunCase(Observer, 'findfirst_id_tv_calc', '', 7, AppId);
        RunCase(Observer, 'findfirst_id_calc', '', 8, AppId);
        RunCase(Observer, 'findfirst_id_nocalc', '', 9, AppId);
        RunCase(Observer, 'findfirst_id_tvfalse', '', 10, AppId);
        RunCase(Observer, 'findlast_id_tv', '', 11, AppId);
        RunCase(Observer, 'find_dash_id_tv', '', 12, AppId);
        Observer.Expect('findfirst_id_tv_calc|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findfirst_id_tv_calc|code', 'DB:NothingInsideFilter');
        Observer.Expect('findfirst_id_calc|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}');
        Observer.Expect('findfirst_id_calc|code', 'DB:NothingInsideFilter');
        Observer.Expect('findfirst_id_nocalc|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}');
        Observer.Expect('findfirst_id_nocalc|code', 'DB:NothingInsideFilter');
        Observer.Expect('findfirst_id_tvfalse|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: No');
        Observer.Expect('findfirst_id_tvfalse|code', 'DB:NothingInsideFilter');
        Observer.Expect('findlast_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('findlast_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Expect('find_dash_id_tv|text', 'There is no Published Application within the filter.\\Filters: ID: {5F1D0C2E-7B44-4E1A-9A3C-2D6E8B9F0A11}, Tenant Visible: Yes');
        Observer.Expect('find_dash_id_tv|code', 'DB:NothingInsideFilter');
        Observer.Verify();
    end;

    local procedure ThisAppId(): Guid
    var
        Me: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Me);
        exit(Me.Id);
    end;

    local procedure NoAppId() Id: Guid
    begin
        Evaluate(Id, NoAppIdTok);
    end;

    // RoleId '' runs the case without the mock (full permissions).
    local procedure RunCase(var Observer: Codeunit "Probe Observer"; Name: Text; RoleId: Code[20]; Which: Integer; AppId: Guid)
    begin
        if RoleId <> '' then
            Switch.SetOnly(RoleId);
        asserterror Op(Which, AppId);
        Switch.Restore();
        Observer.ObserveError(Name);
    end;

    local procedure Op(Which: Integer; AppId: Guid)
    var
        Rec: Record "Published Application";
        Result: Text;
    begin
        case Which of
            1:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Rec.FindFirst();
                    Result := Rec.Name;
                end;
            2:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Rec.FindSet();
                    Result := Rec.Name;
                end;
            3:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Result := Format(Rec.IsEmpty());
                end;
            4:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Result := Format(Rec.Count());
                end;
            5:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.FindFirst();
                    Result := Rec.Name;
                end;
            6:
                begin
                    Rec.SetRange("Tenant Visible", true);
                    Result := Format(Rec.IsEmpty());
                end;
            7:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Rec.FindFirst();
                    Rec.CalcFields("Tenant Visible");
                    Result := Format(Rec."Tenant Visible");
                end;
            8:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.FindFirst();
                    Rec.CalcFields("Tenant Visible");
                    Result := Format(Rec."Tenant Visible");
                end;
            9:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.FindFirst();
                    Result := Format(Rec."Tenant Visible");
                end;
            10:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", false);
                    Rec.FindFirst();
                    Result := Rec.Name;
                end;
            11:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Rec.FindLast();
                    Result := Rec.Name;
                end;
            12:
                begin
                    Rec.SetRange(ID, AppId);
                    Rec.SetRange("Tenant Visible", true);
                    Rec.Find('-');
                    Result := Rec.Name;
                end;
        end;
        Error('SFF ok [%1]', Result);
    end;
}
