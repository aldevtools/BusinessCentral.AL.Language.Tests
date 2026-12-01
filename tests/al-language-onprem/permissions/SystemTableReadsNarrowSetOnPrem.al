// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope (OnPrem app: these tables are Scope = OnPrem)
// Fixtures used: Probe Observer (69160); SFP Mock Switch (76740, tests/al-language/permissions/SysFlowPermMock.al) over Permissions
//   Mock; "LT SR Row" (75450) and "LT SR Own Only" (75451) of tests/al-language/metadata/SystemTableReadsNarrowSet.al; own objects
//   98002-98003.
// Probe (al-runner issue 7854): reads of system tables under a narrow permission set. Permissions Mock sets a permission set that
//   names none of these tables (only the own table "LT SR Row", "LT SR Own Only") or one that grants Read on each of them; under it,
//   each table is read with IsEmpty and with FindFirst inside asserterror, and the error text and code are observed: the own error
//   'LT SR ok <result>' when the read went through, BC's permission error when it did not. SR_Rows reads, with the test's own
//   permissions and before any mock, whether each table that denies holds a row (not IsEmpty).
//   This file holds the Scope = OnPrem tables of the measured list; SystemTableReadsNarrowSet.al in the main app holds the others.
//   The tables, in the order of the cells (cell name t<last three digits of the id>_<name>):
//      1 2000000076 Web Service
//      2 2000000083 Tenant Profile Setting
//      3 2000000095 API Webhook Subscription
//      4 2000000096 API Webhook Notification
//      5 2000000098 API Webhook Notification Aggr
//      6 2000000112 Server Instance
//      7 2000000114 Document Service
//      8 2000000115 Document Service Scenario
//      9 2000000121 User Property
//     10 2000000130 Device
//     11 2000000135 Table Synch. Setup
//     12 2000000146 Intelligent Cloud
//     13 2000000157 NAV App Extra
//     14 2000000159 Data Sensitivity
//     15 2000000170 Configuration Package File
//     16 2000000187 Tenant Profile Page Metadata
//     17 2000000194 Webhook Notification
//     18 2000000199 Webhook Subscription
//     19 2000000206 Published Application
//     20 2000000212 Installed Application
//     21 2000000228 Report Settings Override
//     22 2000000292 MCP Configuration
//     23 2000000293 MCP Configuration Tool
//     24 2000000297 Agent Creation Control (BC 28 and later: BC 27 has no such table, so its cells are under #if BC28PLUS)
// Facts (BC 29.0.54011.57673, BC on Linux; the same denied tables as an earlier BC 28.4 measurement):
//   - Under the narrow set, each table either lets both reads through (IsEmpty and FindFirst end in 'LT SR ok', code Dialog) or
//     denies both with DB:ClientReadDenied 'Sorry, the current permissions prevented the action. (TableData <id> <name> Read:
//     <app name>)'. IsEmpty and FindFirst never differ. Of the 75 tables of the two files, 20 deny: User Personalization, Web
//     Service, Page Data Personalization, Tenant Profile Setting, Active Session, Server Instance, User, User Property, NAV App
//     Installed App, Data Sensitivity, Tenant Web Service, Scheduled Task, OData Edm Type, Media Resources, Tenant Media, Published
//     Application, Installed Application, Tenant Report Layout Selection, MCP Configuration, Agent Creation Control.
//   - With Read granted, every read goes through.
//   - SR_Rows reads only the tables that deny: each holds a row, so the denied reads above are measured with rows present. The
//     tables that let a read through are not read for rows; whether they hold any depends on the database.
//   CI on 27.5 gave the same answers for the tables its failure texts carried (the texts are cut after about 1,800 characters), so
//   the cells are asserted on every version.
// BC versions: 27, 28, 29

// local object: Read on every system table of this file, and the own table.
permissionset 98002 "LT SR Grant OnPrem"
{
    Assignable = true;
    Permissions =
        tabledata "Web Service" = R,
        tabledata "Tenant Profile Setting" = R,
        tabledata "API Webhook Subscription" = R,
        tabledata "API Webhook Notification" = R,
        tabledata "API Webhook Notification Aggr" = R,
        tabledata "Server Instance" = R,
        tabledata "Document Service" = R,
        tabledata "Document Service Scenario" = R,
        tabledata "User Property" = R,
        tabledata "Device" = R,
        tabledata "Table Synch. Setup" = R,
        tabledata "Intelligent Cloud" = R,
        tabledata "NAV App Extra" = R,
        tabledata "Data Sensitivity" = R,
        tabledata "Configuration Package File" = R,
        tabledata "Tenant Profile Page Metadata" = R,
        tabledata "Webhook Notification" = R,
        tabledata "Webhook Subscription" = R,
        tabledata "Published Application" = R,
        tabledata "Installed Application" = R,
        tabledata "Report Settings Override" = R,
        tabledata "MCP Configuration" = R,
        tabledata "MCP Configuration Tool" = R,
#if BC28PLUS
        tabledata "Agent Creation Control" = R,
#endif
        tabledata "LT SR Row" = R;
}

codeunit 98003 "LT SR System Reads OnPrem"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Switch: Codeunit "SFP Mock Switch";

    // Under the test's own permissions (no mock): whether each table that denies under the narrow set holds a row, as 'LT SR ok Yes'
    // (rows) or 'LT SR ok No'; the denied reads are measured with rows present. The other tables are not read here: their rows
    // depend on the database.
    [Test]
    procedure SR_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RowsCase(Observer, 't076_web_service_rows', 1);
        RowsCase(Observer, 't083_tenant_profile_setting_rows', 2);
        RowsCase(Observer, 't112_server_instance_rows', 6);
        RowsCase(Observer, 't121_user_property_rows', 9);
        RowsCase(Observer, 't159_data_sensitivity_rows', 14);
        RowsCase(Observer, 't206_published_application_rows', 19);
        RowsCase(Observer, 't212_installed_application_rows', 20);
        RowsCase(Observer, 't292_mcp_configuration_rows', 22);
#if BC28PLUS
        RowsCase(Observer, 't297_agent_creation_control_rows', 24);
#endif
        Observer.Expect('t076_web_service_rows|text', 'LT SR ok Yes');
        Observer.Expect('t076_web_service_rows|code', 'Dialog');
        Observer.Expect('t083_tenant_profile_setting_rows|text', 'LT SR ok Yes');
        Observer.Expect('t083_tenant_profile_setting_rows|code', 'Dialog');
        Observer.Expect('t112_server_instance_rows|text', 'LT SR ok Yes');
        Observer.Expect('t112_server_instance_rows|code', 'Dialog');
        Observer.Expect('t121_user_property_rows|text', 'LT SR ok Yes');
        Observer.Expect('t121_user_property_rows|code', 'Dialog');
        Observer.Expect('t159_data_sensitivity_rows|text', 'LT SR ok Yes');
        Observer.Expect('t159_data_sensitivity_rows|code', 'Dialog');
        Observer.Expect('t206_published_application_rows|text', 'LT SR ok Yes');
        Observer.Expect('t206_published_application_rows|code', 'Dialog');
        Observer.Expect('t212_installed_application_rows|text', 'LT SR ok Yes');
        Observer.Expect('t212_installed_application_rows|code', 'Dialog');
        Observer.Expect('t292_mcp_configuration_rows|text', 'LT SR ok Yes');
        Observer.Expect('t292_mcp_configuration_rows|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('t297_agent_creation_control_rows|text', 'LT SR ok Yes');
        Observer.Expect('t297_agent_creation_control_rows|code', 'Dialog');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure SR_Denied_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCase(Observer, 't076_web_service_denied_isempty', 1, 0, 'LT SR Own Only');
        RunCase(Observer, 't083_tenant_profile_setting_denied_isempty', 2, 0, 'LT SR Own Only');
        RunCase(Observer, 't095_api_webhook_subscription_denied_isempty', 3, 0, 'LT SR Own Only');
        RunCase(Observer, 't096_api_webhook_notification_denied_isempty', 4, 0, 'LT SR Own Only');
        RunCase(Observer, 't098_api_webhook_notification_aggr_denied_isempty', 5, 0, 'LT SR Own Only');
        RunCase(Observer, 't112_server_instance_denied_isempty', 6, 0, 'LT SR Own Only');
        RunCase(Observer, 't114_document_service_denied_isempty', 7, 0, 'LT SR Own Only');
        RunCase(Observer, 't115_document_service_scenario_denied_isempty', 8, 0, 'LT SR Own Only');
        RunCase(Observer, 't121_user_property_denied_isempty', 9, 0, 'LT SR Own Only');
        RunCase(Observer, 't130_device_denied_isempty', 10, 0, 'LT SR Own Only');
        RunCase(Observer, 't135_table_synch_setup_denied_isempty', 11, 0, 'LT SR Own Only');
        RunCase(Observer, 't146_intelligent_cloud_denied_isempty', 12, 0, 'LT SR Own Only');
        RunCase(Observer, 't157_nav_app_extra_denied_isempty', 13, 0, 'LT SR Own Only');
        RunCase(Observer, 't159_data_sensitivity_denied_isempty', 14, 0, 'LT SR Own Only');
        RunCase(Observer, 't170_configuration_package_file_denied_isempty', 15, 0, 'LT SR Own Only');
        RunCase(Observer, 't187_tenant_profile_page_metadata_denied_isempty', 16, 0, 'LT SR Own Only');
        RunCase(Observer, 't194_webhook_notification_denied_isempty', 17, 0, 'LT SR Own Only');
        RunCase(Observer, 't199_webhook_subscription_denied_isempty', 18, 0, 'LT SR Own Only');
        RunCase(Observer, 't206_published_application_denied_isempty', 19, 0, 'LT SR Own Only');
        RunCase(Observer, 't212_installed_application_denied_isempty', 20, 0, 'LT SR Own Only');
        RunCase(Observer, 't228_report_settings_override_denied_isempty', 21, 0, 'LT SR Own Only');
        RunCase(Observer, 't292_mcp_configuration_denied_isempty', 22, 0, 'LT SR Own Only');
        RunCase(Observer, 't293_mcp_configuration_tool_denied_isempty', 23, 0, 'LT SR Own Only');
#if BC28PLUS
        RunCase(Observer, 't297_agent_creation_control_denied_isempty', 24, 0, 'LT SR Own Only');
#endif
        Switch.Restore();
        Observer.Expect('t076_web_service_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000076 Web Service Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t076_web_service_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t083_tenant_profile_setting_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000083 Tenant Profile Setting Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t083_tenant_profile_setting_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t095_api_webhook_subscription_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t095_api_webhook_subscription_denied_isempty|code', 'Dialog');
        Observer.Expect('t096_api_webhook_notification_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t096_api_webhook_notification_denied_isempty|code', 'Dialog');
        Observer.Expect('t098_api_webhook_notification_aggr_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t098_api_webhook_notification_aggr_denied_isempty|code', 'Dialog');
        Observer.Expect('t112_server_instance_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000112 Server Instance Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t112_server_instance_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t114_document_service_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t114_document_service_denied_isempty|code', 'Dialog');
        Observer.Expect('t115_document_service_scenario_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t115_document_service_scenario_denied_isempty|code', 'Dialog');
        Observer.Expect('t121_user_property_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000121 User Property Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t121_user_property_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t130_device_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t130_device_denied_isempty|code', 'Dialog');
        Observer.Expect('t135_table_synch_setup_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t135_table_synch_setup_denied_isempty|code', 'Dialog');
        Observer.Expect('t146_intelligent_cloud_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t146_intelligent_cloud_denied_isempty|code', 'Dialog');
        Observer.Expect('t157_nav_app_extra_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t157_nav_app_extra_denied_isempty|code', 'Dialog');
        Observer.Expect('t159_data_sensitivity_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000159 Data Sensitivity Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t159_data_sensitivity_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t170_configuration_package_file_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t170_configuration_package_file_denied_isempty|code', 'Dialog');
        Observer.Expect('t187_tenant_profile_page_metadata_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t187_tenant_profile_page_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t194_webhook_notification_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t194_webhook_notification_denied_isempty|code', 'Dialog');
        Observer.Expect('t199_webhook_subscription_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t199_webhook_subscription_denied_isempty|code', 'Dialog');
        Observer.Expect('t206_published_application_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t206_published_application_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t212_installed_application_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000212 Installed Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t212_installed_application_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t228_report_settings_override_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t228_report_settings_override_denied_isempty|code', 'Dialog');
        Observer.Expect('t292_mcp_configuration_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000292 MCP Configuration Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t292_mcp_configuration_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t293_mcp_configuration_tool_denied_isempty|text', 'LT SR ok');
        Observer.Expect('t293_mcp_configuration_tool_denied_isempty|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('t297_agent_creation_control_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000297 Agent Creation Control Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t297_agent_creation_control_denied_isempty|code', 'DB:ClientReadDenied');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure SR_Denied_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCase(Observer, 't076_web_service_denied_findfirst', 1, 1, 'LT SR Own Only');
        RunCase(Observer, 't083_tenant_profile_setting_denied_findfirst', 2, 1, 'LT SR Own Only');
        RunCase(Observer, 't095_api_webhook_subscription_denied_findfirst', 3, 1, 'LT SR Own Only');
        RunCase(Observer, 't096_api_webhook_notification_denied_findfirst', 4, 1, 'LT SR Own Only');
        RunCase(Observer, 't098_api_webhook_notification_aggr_denied_findfirst', 5, 1, 'LT SR Own Only');
        RunCase(Observer, 't112_server_instance_denied_findfirst', 6, 1, 'LT SR Own Only');
        RunCase(Observer, 't114_document_service_denied_findfirst', 7, 1, 'LT SR Own Only');
        RunCase(Observer, 't115_document_service_scenario_denied_findfirst', 8, 1, 'LT SR Own Only');
        RunCase(Observer, 't121_user_property_denied_findfirst', 9, 1, 'LT SR Own Only');
        RunCase(Observer, 't130_device_denied_findfirst', 10, 1, 'LT SR Own Only');
        RunCase(Observer, 't135_table_synch_setup_denied_findfirst', 11, 1, 'LT SR Own Only');
        RunCase(Observer, 't146_intelligent_cloud_denied_findfirst', 12, 1, 'LT SR Own Only');
        RunCase(Observer, 't157_nav_app_extra_denied_findfirst', 13, 1, 'LT SR Own Only');
        RunCase(Observer, 't159_data_sensitivity_denied_findfirst', 14, 1, 'LT SR Own Only');
        RunCase(Observer, 't170_configuration_package_file_denied_findfirst', 15, 1, 'LT SR Own Only');
        RunCase(Observer, 't187_tenant_profile_page_metadata_denied_findfirst', 16, 1, 'LT SR Own Only');
        RunCase(Observer, 't194_webhook_notification_denied_findfirst', 17, 1, 'LT SR Own Only');
        RunCase(Observer, 't199_webhook_subscription_denied_findfirst', 18, 1, 'LT SR Own Only');
        RunCase(Observer, 't206_published_application_denied_findfirst', 19, 1, 'LT SR Own Only');
        RunCase(Observer, 't212_installed_application_denied_findfirst', 20, 1, 'LT SR Own Only');
        RunCase(Observer, 't228_report_settings_override_denied_findfirst', 21, 1, 'LT SR Own Only');
        RunCase(Observer, 't292_mcp_configuration_denied_findfirst', 22, 1, 'LT SR Own Only');
        RunCase(Observer, 't293_mcp_configuration_tool_denied_findfirst', 23, 1, 'LT SR Own Only');
#if BC28PLUS
        RunCase(Observer, 't297_agent_creation_control_denied_findfirst', 24, 1, 'LT SR Own Only');
#endif
        Switch.Restore();
        Observer.Expect('t076_web_service_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000076 Web Service Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t076_web_service_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t083_tenant_profile_setting_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000083 Tenant Profile Setting Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t083_tenant_profile_setting_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t095_api_webhook_subscription_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t095_api_webhook_subscription_denied_findfirst|code', 'Dialog');
        Observer.Expect('t096_api_webhook_notification_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t096_api_webhook_notification_denied_findfirst|code', 'Dialog');
        Observer.Expect('t098_api_webhook_notification_aggr_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t098_api_webhook_notification_aggr_denied_findfirst|code', 'Dialog');
        Observer.Expect('t112_server_instance_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000112 Server Instance Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t112_server_instance_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t114_document_service_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t114_document_service_denied_findfirst|code', 'Dialog');
        Observer.Expect('t115_document_service_scenario_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t115_document_service_scenario_denied_findfirst|code', 'Dialog');
        Observer.Expect('t121_user_property_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000121 User Property Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t121_user_property_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t130_device_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t130_device_denied_findfirst|code', 'Dialog');
        Observer.Expect('t135_table_synch_setup_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t135_table_synch_setup_denied_findfirst|code', 'Dialog');
        Observer.Expect('t146_intelligent_cloud_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t146_intelligent_cloud_denied_findfirst|code', 'Dialog');
        Observer.Expect('t157_nav_app_extra_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t157_nav_app_extra_denied_findfirst|code', 'Dialog');
        Observer.Expect('t159_data_sensitivity_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000159 Data Sensitivity Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t159_data_sensitivity_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t170_configuration_package_file_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t170_configuration_package_file_denied_findfirst|code', 'Dialog');
        Observer.Expect('t187_tenant_profile_page_metadata_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t187_tenant_profile_page_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t194_webhook_notification_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t194_webhook_notification_denied_findfirst|code', 'Dialog');
        Observer.Expect('t199_webhook_subscription_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t199_webhook_subscription_denied_findfirst|code', 'Dialog');
        Observer.Expect('t206_published_application_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t206_published_application_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t212_installed_application_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000212 Installed Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t212_installed_application_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t228_report_settings_override_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t228_report_settings_override_denied_findfirst|code', 'Dialog');
        Observer.Expect('t292_mcp_configuration_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000292 MCP Configuration Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t292_mcp_configuration_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t293_mcp_configuration_tool_denied_findfirst|text', 'LT SR ok');
        Observer.Expect('t293_mcp_configuration_tool_denied_findfirst|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('t297_agent_creation_control_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000297 Agent Creation Control Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('t297_agent_creation_control_denied_findfirst|code', 'DB:ClientReadDenied');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure SR_Granted_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCase(Observer, 't076_web_service_granted_isempty', 1, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't083_tenant_profile_setting_granted_isempty', 2, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't095_api_webhook_subscription_granted_isempty', 3, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't096_api_webhook_notification_granted_isempty', 4, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't098_api_webhook_notification_aggr_granted_isempty', 5, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't112_server_instance_granted_isempty', 6, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't114_document_service_granted_isempty', 7, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't115_document_service_scenario_granted_isempty', 8, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't121_user_property_granted_isempty', 9, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't130_device_granted_isempty', 10, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't135_table_synch_setup_granted_isempty', 11, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't146_intelligent_cloud_granted_isempty', 12, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't157_nav_app_extra_granted_isempty', 13, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't159_data_sensitivity_granted_isempty', 14, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't170_configuration_package_file_granted_isempty', 15, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't187_tenant_profile_page_metadata_granted_isempty', 16, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't194_webhook_notification_granted_isempty', 17, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't199_webhook_subscription_granted_isempty', 18, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't206_published_application_granted_isempty', 19, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't212_installed_application_granted_isempty', 20, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't228_report_settings_override_granted_isempty', 21, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't292_mcp_configuration_granted_isempty', 22, 0, 'LT SR Grant OnPrem');
        RunCase(Observer, 't293_mcp_configuration_tool_granted_isempty', 23, 0, 'LT SR Grant OnPrem');
#if BC28PLUS
        RunCase(Observer, 't297_agent_creation_control_granted_isempty', 24, 0, 'LT SR Grant OnPrem');
#endif
        Switch.Restore();
        Observer.Expect('t076_web_service_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t076_web_service_granted_isempty|code', 'Dialog');
        Observer.Expect('t083_tenant_profile_setting_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t083_tenant_profile_setting_granted_isempty|code', 'Dialog');
        Observer.Expect('t095_api_webhook_subscription_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t095_api_webhook_subscription_granted_isempty|code', 'Dialog');
        Observer.Expect('t096_api_webhook_notification_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t096_api_webhook_notification_granted_isempty|code', 'Dialog');
        Observer.Expect('t098_api_webhook_notification_aggr_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t098_api_webhook_notification_aggr_granted_isempty|code', 'Dialog');
        Observer.Expect('t112_server_instance_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t112_server_instance_granted_isempty|code', 'Dialog');
        Observer.Expect('t114_document_service_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t114_document_service_granted_isempty|code', 'Dialog');
        Observer.Expect('t115_document_service_scenario_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t115_document_service_scenario_granted_isempty|code', 'Dialog');
        Observer.Expect('t121_user_property_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t121_user_property_granted_isempty|code', 'Dialog');
        Observer.Expect('t130_device_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t130_device_granted_isempty|code', 'Dialog');
        Observer.Expect('t135_table_synch_setup_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t135_table_synch_setup_granted_isempty|code', 'Dialog');
        Observer.Expect('t146_intelligent_cloud_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t146_intelligent_cloud_granted_isempty|code', 'Dialog');
        Observer.Expect('t157_nav_app_extra_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t157_nav_app_extra_granted_isempty|code', 'Dialog');
        Observer.Expect('t159_data_sensitivity_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t159_data_sensitivity_granted_isempty|code', 'Dialog');
        Observer.Expect('t170_configuration_package_file_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t170_configuration_package_file_granted_isempty|code', 'Dialog');
        Observer.Expect('t187_tenant_profile_page_metadata_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t187_tenant_profile_page_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t194_webhook_notification_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t194_webhook_notification_granted_isempty|code', 'Dialog');
        Observer.Expect('t199_webhook_subscription_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t199_webhook_subscription_granted_isempty|code', 'Dialog');
        Observer.Expect('t206_published_application_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t206_published_application_granted_isempty|code', 'Dialog');
        Observer.Expect('t212_installed_application_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t212_installed_application_granted_isempty|code', 'Dialog');
        Observer.Expect('t228_report_settings_override_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t228_report_settings_override_granted_isempty|code', 'Dialog');
        Observer.Expect('t292_mcp_configuration_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t292_mcp_configuration_granted_isempty|code', 'Dialog');
        Observer.Expect('t293_mcp_configuration_tool_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t293_mcp_configuration_tool_granted_isempty|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('t297_agent_creation_control_granted_isempty|text', 'LT SR ok');
        Observer.Expect('t297_agent_creation_control_granted_isempty|code', 'Dialog');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure SR_Granted_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCase(Observer, 't076_web_service_granted_findfirst', 1, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't083_tenant_profile_setting_granted_findfirst', 2, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't095_api_webhook_subscription_granted_findfirst', 3, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't096_api_webhook_notification_granted_findfirst', 4, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't098_api_webhook_notification_aggr_granted_findfirst', 5, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't112_server_instance_granted_findfirst', 6, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't114_document_service_granted_findfirst', 7, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't115_document_service_scenario_granted_findfirst', 8, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't121_user_property_granted_findfirst', 9, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't130_device_granted_findfirst', 10, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't135_table_synch_setup_granted_findfirst', 11, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't146_intelligent_cloud_granted_findfirst', 12, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't157_nav_app_extra_granted_findfirst', 13, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't159_data_sensitivity_granted_findfirst', 14, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't170_configuration_package_file_granted_findfirst', 15, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't187_tenant_profile_page_metadata_granted_findfirst', 16, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't194_webhook_notification_granted_findfirst', 17, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't199_webhook_subscription_granted_findfirst', 18, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't206_published_application_granted_findfirst', 19, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't212_installed_application_granted_findfirst', 20, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't228_report_settings_override_granted_findfirst', 21, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't292_mcp_configuration_granted_findfirst', 22, 1, 'LT SR Grant OnPrem');
        RunCase(Observer, 't293_mcp_configuration_tool_granted_findfirst', 23, 1, 'LT SR Grant OnPrem');
#if BC28PLUS
        RunCase(Observer, 't297_agent_creation_control_granted_findfirst', 24, 1, 'LT SR Grant OnPrem');
#endif
        Switch.Restore();
        Observer.Expect('t076_web_service_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t076_web_service_granted_findfirst|code', 'Dialog');
        Observer.Expect('t083_tenant_profile_setting_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t083_tenant_profile_setting_granted_findfirst|code', 'Dialog');
        Observer.Expect('t095_api_webhook_subscription_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t095_api_webhook_subscription_granted_findfirst|code', 'Dialog');
        Observer.Expect('t096_api_webhook_notification_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t096_api_webhook_notification_granted_findfirst|code', 'Dialog');
        Observer.Expect('t098_api_webhook_notification_aggr_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t098_api_webhook_notification_aggr_granted_findfirst|code', 'Dialog');
        Observer.Expect('t112_server_instance_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t112_server_instance_granted_findfirst|code', 'Dialog');
        Observer.Expect('t114_document_service_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t114_document_service_granted_findfirst|code', 'Dialog');
        Observer.Expect('t115_document_service_scenario_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t115_document_service_scenario_granted_findfirst|code', 'Dialog');
        Observer.Expect('t121_user_property_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t121_user_property_granted_findfirst|code', 'Dialog');
        Observer.Expect('t130_device_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t130_device_granted_findfirst|code', 'Dialog');
        Observer.Expect('t135_table_synch_setup_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t135_table_synch_setup_granted_findfirst|code', 'Dialog');
        Observer.Expect('t146_intelligent_cloud_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t146_intelligent_cloud_granted_findfirst|code', 'Dialog');
        Observer.Expect('t157_nav_app_extra_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t157_nav_app_extra_granted_findfirst|code', 'Dialog');
        Observer.Expect('t159_data_sensitivity_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t159_data_sensitivity_granted_findfirst|code', 'Dialog');
        Observer.Expect('t170_configuration_package_file_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t170_configuration_package_file_granted_findfirst|code', 'Dialog');
        Observer.Expect('t187_tenant_profile_page_metadata_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t187_tenant_profile_page_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t194_webhook_notification_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t194_webhook_notification_granted_findfirst|code', 'Dialog');
        Observer.Expect('t199_webhook_subscription_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t199_webhook_subscription_granted_findfirst|code', 'Dialog');
        Observer.Expect('t206_published_application_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t206_published_application_granted_findfirst|code', 'Dialog');
        Observer.Expect('t212_installed_application_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t212_installed_application_granted_findfirst|code', 'Dialog');
        Observer.Expect('t228_report_settings_override_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t228_report_settings_override_granted_findfirst|code', 'Dialog');
        Observer.Expect('t292_mcp_configuration_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t292_mcp_configuration_granted_findfirst|code', 'Dialog');
        Observer.Expect('t293_mcp_configuration_tool_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t293_mcp_configuration_tool_granted_findfirst|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('t297_agent_creation_control_granted_findfirst|text', 'LT SR ok');
        Observer.Expect('t297_agent_creation_control_granted_findfirst|code', 'Dialog');
#endif
        Observer.Verify();
    end;

    local procedure RowsCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer)
    begin
        asserterror Rows(Which);
        Observer.ObserveError(Name);
    end;

    local procedure RunCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer; Verb: Integer; RoleId: Code[20])
    begin
        Switch.SetOnly(RoleId);
        asserterror Op(Which, Verb);
        Observer.ObserveError(Name);
        Switch.Restore();
    end;

    local procedure Rows(Which: Integer)
    var
        R1: Record "Web Service";
        R2: Record "Tenant Profile Setting";
        R3: Record "API Webhook Subscription";
        R4: Record "API Webhook Notification";
        R5: Record "API Webhook Notification Aggr";
        R6: Record "Server Instance";
        R7: Record "Document Service";
        R8: Record "Document Service Scenario";
        R9: Record "User Property";
        R10: Record "Device";
        R11: Record "Table Synch. Setup";
        R12: Record "Intelligent Cloud";
        R13: Record "NAV App Extra";
        R14: Record "Data Sensitivity";
        R15: Record "Configuration Package File";
        R16: Record "Tenant Profile Page Metadata";
        R17: Record "Webhook Notification";
        R18: Record "Webhook Subscription";
        R19: Record "Published Application";
        R20: Record "Installed Application";
        R21: Record "Report Settings Override";
        R22: Record "MCP Configuration";
        R23: Record "MCP Configuration Tool";
#if BC28PLUS
        R24: Record "Agent Creation Control";
#endif
        Result: Text;
    begin
        case Which of
            1:
                Result := Format(not R1.IsEmpty());
            2:
                Result := Format(not R2.IsEmpty());
            3:
                Result := Format(not R3.IsEmpty());
            4:
                Result := Format(not R4.IsEmpty());
            5:
                Result := Format(not R5.IsEmpty());
            6:
                Result := Format(not R6.IsEmpty());
            7:
                Result := Format(not R7.IsEmpty());
            8:
                Result := Format(not R8.IsEmpty());
            9:
                Result := Format(not R9.IsEmpty());
            10:
                Result := Format(not R10.IsEmpty());
            11:
                Result := Format(not R11.IsEmpty());
            12:
                Result := Format(not R12.IsEmpty());
            13:
                Result := Format(not R13.IsEmpty());
            14:
                Result := Format(not R14.IsEmpty());
            15:
                Result := Format(not R15.IsEmpty());
            16:
                Result := Format(not R16.IsEmpty());
            17:
                Result := Format(not R17.IsEmpty());
            18:
                Result := Format(not R18.IsEmpty());
            19:
                Result := Format(not R19.IsEmpty());
            20:
                Result := Format(not R20.IsEmpty());
            21:
                Result := Format(not R21.IsEmpty());
            22:
                Result := Format(not R22.IsEmpty());
            23:
                Result := Format(not R23.IsEmpty());
#if BC28PLUS
            24:
                Result := Format(not R24.IsEmpty());
#endif
        end;
        Error('LT SR ok %1', Result);
    end;

    // Verb 0: IsEmpty; 1: FindFirst. Ends in the own error 'LT SR ok', so nothing stays. The read's result is not reported: it
    // depends on the table's rows, and the cell measures only whether the read goes through or is denied.
    local procedure Op(Which: Integer; Verb: Integer)
    var
        R1: Record "Web Service";
        R2: Record "Tenant Profile Setting";
        R3: Record "API Webhook Subscription";
        R4: Record "API Webhook Notification";
        R5: Record "API Webhook Notification Aggr";
        R6: Record "Server Instance";
        R7: Record "Document Service";
        R8: Record "Document Service Scenario";
        R9: Record "User Property";
        R10: Record "Device";
        R11: Record "Table Synch. Setup";
        R12: Record "Intelligent Cloud";
        R13: Record "NAV App Extra";
        R14: Record "Data Sensitivity";
        R15: Record "Configuration Package File";
        R16: Record "Tenant Profile Page Metadata";
        R17: Record "Webhook Notification";
        R18: Record "Webhook Subscription";
        R19: Record "Published Application";
        R20: Record "Installed Application";
        R21: Record "Report Settings Override";
        R22: Record "MCP Configuration";
        R23: Record "MCP Configuration Tool";
#if BC28PLUS
        R24: Record "Agent Creation Control";
#endif
        Result: Text;
    begin
        case Which of
            1:
                if Verb = 0 then
                    Result := Format(R1.IsEmpty())
                else
                    Result := Format(R1.FindFirst());
            2:
                if Verb = 0 then
                    Result := Format(R2.IsEmpty())
                else
                    Result := Format(R2.FindFirst());
            3:
                if Verb = 0 then
                    Result := Format(R3.IsEmpty())
                else
                    Result := Format(R3.FindFirst());
            4:
                if Verb = 0 then
                    Result := Format(R4.IsEmpty())
                else
                    Result := Format(R4.FindFirst());
            5:
                if Verb = 0 then
                    Result := Format(R5.IsEmpty())
                else
                    Result := Format(R5.FindFirst());
            6:
                if Verb = 0 then
                    Result := Format(R6.IsEmpty())
                else
                    Result := Format(R6.FindFirst());
            7:
                if Verb = 0 then
                    Result := Format(R7.IsEmpty())
                else
                    Result := Format(R7.FindFirst());
            8:
                if Verb = 0 then
                    Result := Format(R8.IsEmpty())
                else
                    Result := Format(R8.FindFirst());
            9:
                if Verb = 0 then
                    Result := Format(R9.IsEmpty())
                else
                    Result := Format(R9.FindFirst());
            10:
                if Verb = 0 then
                    Result := Format(R10.IsEmpty())
                else
                    Result := Format(R10.FindFirst());
            11:
                if Verb = 0 then
                    Result := Format(R11.IsEmpty())
                else
                    Result := Format(R11.FindFirst());
            12:
                if Verb = 0 then
                    Result := Format(R12.IsEmpty())
                else
                    Result := Format(R12.FindFirst());
            13:
                if Verb = 0 then
                    Result := Format(R13.IsEmpty())
                else
                    Result := Format(R13.FindFirst());
            14:
                if Verb = 0 then
                    Result := Format(R14.IsEmpty())
                else
                    Result := Format(R14.FindFirst());
            15:
                if Verb = 0 then
                    Result := Format(R15.IsEmpty())
                else
                    Result := Format(R15.FindFirst());
            16:
                if Verb = 0 then
                    Result := Format(R16.IsEmpty())
                else
                    Result := Format(R16.FindFirst());
            17:
                if Verb = 0 then
                    Result := Format(R17.IsEmpty())
                else
                    Result := Format(R17.FindFirst());
            18:
                if Verb = 0 then
                    Result := Format(R18.IsEmpty())
                else
                    Result := Format(R18.FindFirst());
            19:
                if Verb = 0 then
                    Result := Format(R19.IsEmpty())
                else
                    Result := Format(R19.FindFirst());
            20:
                if Verb = 0 then
                    Result := Format(R20.IsEmpty())
                else
                    Result := Format(R20.FindFirst());
            21:
                if Verb = 0 then
                    Result := Format(R21.IsEmpty())
                else
                    Result := Format(R21.FindFirst());
            22:
                if Verb = 0 then
                    Result := Format(R22.IsEmpty())
                else
                    Result := Format(R22.FindFirst());
            23:
                if Verb = 0 then
                    Result := Format(R23.IsEmpty())
                else
                    Result := Format(R23.FindFirst());
#if BC28PLUS
            24:
                if Verb = 0 then
                    Result := Format(R24.IsEmpty())
                else
                    Result := Format(R24.FindFirst());
#endif
        end;
        Error('LT SR ok');
    end;
}
