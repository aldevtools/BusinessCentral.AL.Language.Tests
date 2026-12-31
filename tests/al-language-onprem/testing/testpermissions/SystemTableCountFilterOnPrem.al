// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope (Target = OnPrem app: Scope = OnPrem platform tables)
// Fixtures used: Probe Observer (69160); own objects 98711 and 98712
// local object: ids 98711 and 98712 and the prefix "PB System Read" are free in the whole tree (check-object-ids).
// Probe (al-runner PR 10804, follow-up of SystemTableReadsNarrowSetOnPrem.al SR_Rows): the tables SR_Rows shows to hold a row (Web
//   Service, Tenant Profile Setting, Server Instance, User Property, Data Sensitivity, Published Application, Installed Application,
//   MCP Configuration and, from BC 28, Agent Creation Control), read through a RecordRef with the test's own permissions: IsEmpty, whether
//   Count is above 0, and per field (Data Sensitivity: the first five fields, the others: the first two) the first row's value as a filter
//   (IsEmpty is No, Count is above 0) and, for Code, Text and number fields, a value no row has (IsEmpty is Yes, Count is 0); and that
//   Count after Reset equals the first Count. No number of rows is asserted (it depends on the database).
//   Facts: each of these tables holds rows (IsEmpty No, Count above 0), a filter on the first row's value finds rows, and a filter value
//   that no row has gives IsEmpty Yes and Count 0. Same on BC 27.5, 28.5 and 29.0 (Agent Creation Control exists from 28).
//   Measured with a standalone app on local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session) on 2026-12-14.
// BC versions: 27, 28, 29 by CI
codeunit 98711 "PB System Read Probe"
{
    local procedure NoMatch(var FR: FieldRef): Boolean
    begin
        case FR.Type of
            FieldType::Code, FieldType::Text:
                begin
                    FR.SetRange('~none~');
                    exit(true);
                end;
            FieldType::Integer, FieldType::BigInteger, FieldType::Decimal:
                begin
                    FR.SetRange(987654321);
                    exit(true);
                end;
        end;
        exit(false);
    end;

    // Observes, for the table: whether it is empty, whether Count is above 0, and per field up to MaxFields: the first row's value as a filter
    // (IsEmpty, Count above 0) and a filter no row matches (IsEmpty, Count 0).
    procedure Cells(var Observer: Codeunit "Probe Observer"; Name: Text; TableNo: Integer; MaxFields: Integer)
    var
        RR: RecordRef;
        FR: FieldRef;
        All: Integer;
        I: Integer;
        N: Integer;
    begin
        RR.Open(TableNo);
        Observer.Observe(Name + '.isempty', Format(RR.IsEmpty()));
        All := RR.Count();
        Observer.Observe(Name + '.count_above_0', Format(All > 0));
        RR.FindFirst();
        for I := 1 to RR.FieldCount() do
            if I <= MaxFields then begin
                RR.Reset();
                FR := RR.FieldIndex(I);
                if FR.Class = FieldClass::Normal then begin
                    RR.FindFirst();
                    FR.SetRange(FR.Value);
                    N := RR.Count();
                    Observer.Observe(Name + '.f' + Format(I) + '.isempty', Format(RR.IsEmpty()));
                    Observer.Observe(Name + '.f' + Format(I) + '.count_above_0', Format(N > 0));
                    RR.Reset();
                    FR := RR.FieldIndex(I);
                    if NoMatch(FR) then begin
                        Observer.Observe(Name + '.f' + Format(I) + '.nomatch_isempty', Format(RR.IsEmpty()));
                        Observer.Observe(Name + '.f' + Format(I) + '.nomatch_count', Format(RR.Count()));
                    end;
                end;
            end;
        RR.Reset();
        Observer.Observe(Name + '.count_after_reset_is_all', Format(RR.Count() = All));
    end;
}

codeunit 98712 "PB System Read Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Sys_WebService()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't076_web_service', 2000000076, 2);
        Observer.Expect('t076_web_service.isempty', 'No');
        Observer.Expect('t076_web_service.count_above_0', 'Yes');
        Observer.Expect('t076_web_service.f1.isempty', 'No');
        Observer.Expect('t076_web_service.f1.count_above_0', 'Yes');
        Observer.Expect('t076_web_service.f2.isempty', 'No');
        Observer.Expect('t076_web_service.f2.count_above_0', 'Yes');
        Observer.Expect('t076_web_service.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t076_web_service.f2.nomatch_count', '0');
        Observer.Expect('t076_web_service.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_TenantProfileSetting()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't083_tenant_profile_setting', 2000000083, 2);
        Observer.Expect('t083_tenant_profile_setting.isempty', 'No');
        Observer.Expect('t083_tenant_profile_setting.count_above_0', 'Yes');
        Observer.Expect('t083_tenant_profile_setting.f1.isempty', 'No');
        Observer.Expect('t083_tenant_profile_setting.f1.count_above_0', 'Yes');
        Observer.Expect('t083_tenant_profile_setting.f2.isempty', 'No');
        Observer.Expect('t083_tenant_profile_setting.f2.count_above_0', 'Yes');
        Observer.Expect('t083_tenant_profile_setting.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t083_tenant_profile_setting.f2.nomatch_count', '0');
        Observer.Expect('t083_tenant_profile_setting.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_ServerInstance()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't112_server_instance', 2000000112, 2);
        Observer.Expect('t112_server_instance.isempty', 'No');
        Observer.Expect('t112_server_instance.count_above_0', 'Yes');
        Observer.Expect('t112_server_instance.f1.isempty', 'No');
        Observer.Expect('t112_server_instance.f1.count_above_0', 'Yes');
        Observer.Expect('t112_server_instance.f1.nomatch_isempty', 'Yes');
        Observer.Expect('t112_server_instance.f1.nomatch_count', '0');
        Observer.Expect('t112_server_instance.f2.isempty', 'No');
        Observer.Expect('t112_server_instance.f2.count_above_0', 'Yes');
        Observer.Expect('t112_server_instance.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t112_server_instance.f2.nomatch_count', '0');
        Observer.Expect('t112_server_instance.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_UserProperty()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't121_user_property', 2000000121, 2);
        Observer.Expect('t121_user_property.isempty', 'No');
        Observer.Expect('t121_user_property.count_above_0', 'Yes');
        Observer.Expect('t121_user_property.f1.isempty', 'No');
        Observer.Expect('t121_user_property.f1.count_above_0', 'Yes');
        Observer.Expect('t121_user_property.f2.isempty', 'No');
        Observer.Expect('t121_user_property.f2.count_above_0', 'Yes');
        Observer.Expect('t121_user_property.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t121_user_property.f2.nomatch_count', '0');
        Observer.Expect('t121_user_property.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_DataSensitivity()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't159_data_sensitivity', 2000000159, 5);
        Observer.Expect('t159_data_sensitivity.isempty', 'No');
        Observer.Expect('t159_data_sensitivity.count_above_0', 'Yes');
        Observer.Expect('t159_data_sensitivity.f1.isempty', 'No');
        Observer.Expect('t159_data_sensitivity.f1.count_above_0', 'Yes');
        Observer.Expect('t159_data_sensitivity.f1.nomatch_isempty', 'Yes');
        Observer.Expect('t159_data_sensitivity.f1.nomatch_count', '0');
        Observer.Expect('t159_data_sensitivity.f2.isempty', 'No');
        Observer.Expect('t159_data_sensitivity.f2.count_above_0', 'Yes');
        Observer.Expect('t159_data_sensitivity.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t159_data_sensitivity.f2.nomatch_count', '0');
        Observer.Expect('t159_data_sensitivity.f3.isempty', 'No');
        Observer.Expect('t159_data_sensitivity.f3.count_above_0', 'Yes');
        Observer.Expect('t159_data_sensitivity.f3.nomatch_isempty', 'Yes');
        Observer.Expect('t159_data_sensitivity.f3.nomatch_count', '0');
        Observer.Expect('t159_data_sensitivity.f4.isempty', 'No');
        Observer.Expect('t159_data_sensitivity.f4.count_above_0', 'Yes');
        Observer.Expect('t159_data_sensitivity.f5.isempty', 'No');
        Observer.Expect('t159_data_sensitivity.f5.count_above_0', 'Yes');
        Observer.Expect('t159_data_sensitivity.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_PublishedApplication()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't206_published_application', 2000000206, 2);
        Observer.Expect('t206_published_application.isempty', 'No');
        Observer.Expect('t206_published_application.count_above_0', 'Yes');
        Observer.Expect('t206_published_application.f1.isempty', 'No');
        Observer.Expect('t206_published_application.f1.count_above_0', 'Yes');
        Observer.Expect('t206_published_application.f2.isempty', 'No');
        Observer.Expect('t206_published_application.f2.count_above_0', 'Yes');
        Observer.Expect('t206_published_application.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_InstalledApplication()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't212_installed_application', 2000000212, 2);
        Observer.Expect('t212_installed_application.isempty', 'No');
        Observer.Expect('t212_installed_application.count_above_0', 'Yes');
        Observer.Expect('t212_installed_application.f1.isempty', 'No');
        Observer.Expect('t212_installed_application.f1.count_above_0', 'Yes');
        Observer.Expect('t212_installed_application.f2.isempty', 'No');
        Observer.Expect('t212_installed_application.f2.count_above_0', 'Yes');
        Observer.Expect('t212_installed_application.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t212_installed_application.f2.nomatch_count', '0');
        Observer.Expect('t212_installed_application.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Sys_McpConfiguration()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't292_mcp_configuration', 2000000292, 2);
        Observer.Expect('t292_mcp_configuration.isempty', 'No');
        Observer.Expect('t292_mcp_configuration.count_above_0', 'Yes');
        Observer.Expect('t292_mcp_configuration.f1.isempty', 'No');
        Observer.Expect('t292_mcp_configuration.f1.count_above_0', 'Yes');
        Observer.Expect('t292_mcp_configuration.f1.nomatch_isempty', 'Yes');
        Observer.Expect('t292_mcp_configuration.f1.nomatch_count', '0');
        Observer.Expect('t292_mcp_configuration.f2.isempty', 'No');
        Observer.Expect('t292_mcp_configuration.f2.count_above_0', 'Yes');
        Observer.Expect('t292_mcp_configuration.f2.nomatch_isempty', 'Yes');
        Observer.Expect('t292_mcp_configuration.f2.nomatch_count', '0');
        Observer.Expect('t292_mcp_configuration.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure Sys_AgentCreationControl()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "PB System Read Probe";
    begin
        Probe.Cells(Observer, 't297_agent_creation_control', 2000000297, 2);
        Observer.Expect('t297_agent_creation_control.isempty', 'No');
        Observer.Expect('t297_agent_creation_control.count_above_0', 'Yes');
        Observer.Expect('t297_agent_creation_control.f1.isempty', 'No');
        Observer.Expect('t297_agent_creation_control.f1.count_above_0', 'Yes');
        Observer.Expect('t297_agent_creation_control.f1.nomatch_isempty', 'Yes');
        Observer.Expect('t297_agent_creation_control.f1.nomatch_count', '0');
        Observer.Expect('t297_agent_creation_control.f2.isempty', 'No');
        Observer.Expect('t297_agent_creation_control.f2.count_above_0', 'Yes');
        Observer.Expect('t297_agent_creation_control.count_after_reset_is_all', 'Yes');
        Observer.Verify();
    end;
#endif

}
