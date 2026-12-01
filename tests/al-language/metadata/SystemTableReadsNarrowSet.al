// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependency; own objects 75450-75453.
// Probe (al-runner issue 7854): reads of system tables under a narrow permission set. Permissions Mock sets a permission set that
//   names none of these tables (only the own table "LT SR Row", "LT SR Own Only") or one that grants Read on each of them; under it,
//   each table is read with IsEmpty and with FindFirst inside asserterror, and the error text and code are observed: the own error
//   'LT SR ok <result>' when the read went through, BC's permission error when it did not. SR_Rows reads, with the test's own
//   permissions and before any mock, whether each table holds a row (not IsEmpty), the rows question of a denied read.
//   This file holds the tables a Cloud app can name; SystemTableReadsNarrowSetOnPrem.al in the OnPrem app holds the Scope = OnPrem
//   ones. The tables, in the order of the cells (cell name t<last three digits of the id>_<name>):
//      1 2000000004 Permission Set
//      2 2000000005 Permission
//      3 2000000026 Integer
//      4 2000000039 Printer
//      5 2000000049 Code Coverage
//      6 2000000050 Language Selection
//      7 2000000053 Access Control
//      8 2000000058 AllObjWithCaption
//      9 2000000063 Key
//     10 2000000068 Record Link
//     11 2000000073 User Personalization
//     12 2000000078 Chart
//     13 2000000080 Page Data Personalization
//     14 2000000110 Active Session
//     15 2000000120 User
//     16 2000000132 Entity Text
//     17 2000000136 Table Metadata
//     18 2000000137 CodeUnit Metadata
//     19 2000000138 Page Metadata
//     20 2000000139 Report Metadata
//     21 2000000140 Event Subscription
//     22 2000000141 Table Relations Metadata
//     23 2000000142 Query Metadata
//     24 2000000153 NAV App Installed App
//     25 2000000165 Tenant Permission Set
//     26 2000000166 Tenant Permission
//     27 2000000167 Aggregate Permission Set
//     28 2000000168 Tenant Web Service
//     29 2000000175 Scheduled Task
//     30 2000000178 All Profile
//     31 2000000179 OData Edm Type
//     32 2000000182 Media Resources
//     33 2000000184 Tenant Media
//     34 2000000189 Tenant License State
//     35 2000000196 Object Options
//     36 2000000201 NAV App Setting
//     37 2000000203 Report Data Items
//     38 2000000205 Object Access Intent Override
//     39 2000000211 Feature Key
//     40 2000000232 Tenant Report Layout
//     41 2000000233 Tenant Report Layout Selection
//     42 2000000234 Report Layout List
//     43 2000000237 Privacy Notice
//     44 2000000238 Privacy Notice Approval
//     45 2000000250 Metadata Permission Set
//     46 2000000252 Metadata Permission Set Rel.
//     47 2000000253 Tenant Permission Set Rel.
//     48 2000000255 Signup Context
//     49 2000000280 XmlPort Metadata
//     50 2000000288 Code Coverage Test Lookup
//     51 2000000289 Code Coverage Tests Run
// Facts (BC 29.0.54011.57673, BC on Linux; the same denied tables as an earlier BC 28.4 measurement):
//   - Under the narrow set, each table either lets both reads through (IsEmpty and FindFirst end in 'LT SR ok', code Dialog) or
//     denies both with DB:ClientReadDenied 'Sorry, the current permissions prevented the action. (TableData <id> <name> Read:
//     <app name>)'. IsEmpty and FindFirst never differ. Of the 75 tables of the two files, 20 deny: User Personalization, Web
//     Service, Page Data Personalization, Tenant Profile Setting, Active Session, Server Instance, User, User Property, NAV App
//     Installed App, Data Sensitivity, Tenant Web Service, Scheduled Task, OData Edm Type, Media Resources, Tenant Media, Published
//     Application, Installed Application, Tenant Report Layout Selection, MCP Configuration, Agent Creation Control.
//   - With Read granted, every read goes through.
//   - SR_Rows: every denied table held a row; the tables that let a read through hold rows or not. The row reads depend on the
//     database, so a difference there on another leg is a difference of its data, not of the platform.
//   Asserted from those readings for BC 28 and later; BC 27.5 observes them until CI has measured it.
// BC versions: 27, 28, 29

// local object: the own table the narrow sets grant, so a set grants something besides the system tables.
table 75450 "LT SR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the narrow set: the own table only.
permissionset 75451 "LT SR Own Only"
{
    Assignable = true;
    Permissions = tabledata "LT SR Row" = R;
}

// local object: Read on every system table of this file, and the own table.
permissionset 75452 "LT SR Grant Read"
{
    Assignable = true;
    Permissions =
        tabledata "Permission Set" = R,
        tabledata "Permission" = R,
        tabledata "Integer" = R,
        tabledata "Printer" = R,
        tabledata "Code Coverage" = R,
        tabledata "Language Selection" = R,
        tabledata "Access Control" = R,
        tabledata "AllObjWithCaption" = R,
        tabledata "Key" = R,
        tabledata "Record Link" = R,
        tabledata "User Personalization" = R,
        tabledata "Chart" = R,
        tabledata "Page Data Personalization" = R,
        tabledata "Active Session" = R,
        tabledata "User" = R,
        tabledata "Entity Text" = R,
        tabledata "Table Metadata" = R,
        tabledata "CodeUnit Metadata" = R,
        tabledata "Page Metadata" = R,
        tabledata "Report Metadata" = R,
        tabledata "Event Subscription" = R,
        tabledata "Table Relations Metadata" = R,
        tabledata "Query Metadata" = R,
        tabledata "NAV App Installed App" = R,
        tabledata "Tenant Permission Set" = R,
        tabledata "Tenant Permission" = R,
        tabledata "Aggregate Permission Set" = R,
        tabledata "Tenant Web Service" = R,
        tabledata "Scheduled Task" = R,
        tabledata "All Profile" = R,
        tabledata "OData Edm Type" = R,
        tabledata "Media Resources" = R,
        tabledata "Tenant Media" = R,
        tabledata "Tenant License State" = R,
        tabledata "Object Options" = R,
        tabledata "NAV App Setting" = R,
        tabledata "Report Data Items" = R,
        tabledata "Object Access Intent Override" = R,
        tabledata "Feature Key" = R,
        tabledata "Tenant Report Layout" = R,
        tabledata "Tenant Report Layout Selection" = R,
        tabledata "Report Layout List" = R,
        tabledata "Privacy Notice" = R,
        tabledata "Privacy Notice Approval" = R,
        tabledata "Metadata Permission Set" = R,
        tabledata "Metadata Permission Set Rel." = R,
        tabledata "Tenant Permission Set Rel." = R,
        tabledata "Signup Context" = R,
        tabledata "XmlPort Metadata" = R,
        tabledata "Code Coverage Test Lookup" = R,
        tabledata "Code Coverage Tests Run" = R,
        tabledata "LT SR Row" = R;
}

codeunit 75453 "LT SR System Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mock: Codeunit "Permissions Mock";

    // Under the test's own permissions (no mock): whether the table holds a row, as 'LT SR ok Yes' (rows) or 'LT SR ok No'.
    [Test]
    procedure SR_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RowsCase(Observer, 't004_permission_set_rows', 1);
        RowsCase(Observer, 't005_permission_rows', 2);
        RowsCase(Observer, 't026_integer_rows', 3);
        RowsCase(Observer, 't039_printer_rows', 4);
        RowsCase(Observer, 't049_code_coverage_rows', 5);
        RowsCase(Observer, 't050_language_selection_rows', 6);
        RowsCase(Observer, 't053_access_control_rows', 7);
        RowsCase(Observer, 't058_allobjwithcaption_rows', 8);
        RowsCase(Observer, 't063_key_rows', 9);
        RowsCase(Observer, 't068_record_link_rows', 10);
        RowsCase(Observer, 't073_user_personalization_rows', 11);
        RowsCase(Observer, 't078_chart_rows', 12);
        RowsCase(Observer, 't080_page_data_personalization_rows', 13);
        RowsCase(Observer, 't110_active_session_rows', 14);
        RowsCase(Observer, 't120_user_rows', 15);
        RowsCase(Observer, 't132_entity_text_rows', 16);
        RowsCase(Observer, 't136_table_metadata_rows', 17);
        RowsCase(Observer, 't137_codeunit_metadata_rows', 18);
        RowsCase(Observer, 't138_page_metadata_rows', 19);
        RowsCase(Observer, 't139_report_metadata_rows', 20);
        RowsCase(Observer, 't140_event_subscription_rows', 21);
        RowsCase(Observer, 't141_table_relations_metadata_rows', 22);
        RowsCase(Observer, 't142_query_metadata_rows', 23);
        RowsCase(Observer, 't153_nav_app_installed_app_rows', 24);
        RowsCase(Observer, 't165_tenant_permission_set_rows', 25);
        RowsCase(Observer, 't166_tenant_permission_rows', 26);
        RowsCase(Observer, 't167_aggregate_permission_set_rows', 27);
        RowsCase(Observer, 't168_tenant_web_service_rows', 28);
        RowsCase(Observer, 't175_scheduled_task_rows', 29);
        RowsCase(Observer, 't178_all_profile_rows', 30);
        RowsCase(Observer, 't179_odata_edm_type_rows', 31);
        RowsCase(Observer, 't182_media_resources_rows', 32);
        RowsCase(Observer, 't184_tenant_media_rows', 33);
        RowsCase(Observer, 't189_tenant_license_state_rows', 34);
        RowsCase(Observer, 't196_object_options_rows', 35);
        RowsCase(Observer, 't201_nav_app_setting_rows', 36);
        RowsCase(Observer, 't203_report_data_items_rows', 37);
        RowsCase(Observer, 't205_object_access_intent_override_rows', 38);
        RowsCase(Observer, 't211_feature_key_rows', 39);
        RowsCase(Observer, 't232_tenant_report_layout_rows', 40);
        RowsCase(Observer, 't233_tenant_report_layout_selection_rows', 41);
        RowsCase(Observer, 't234_report_layout_list_rows', 42);
        RowsCase(Observer, 't237_privacy_notice_rows', 43);
        RowsCase(Observer, 't238_privacy_notice_approval_rows', 44);
        RowsCase(Observer, 't250_metadata_permission_set_rows', 45);
        RowsCase(Observer, 't252_metadata_permission_set_rel_rows', 46);
        RowsCase(Observer, 't253_tenant_permission_set_rel_rows', 47);
        RowsCase(Observer, 't255_signup_context_rows', 48);
        RowsCase(Observer, 't280_xmlport_metadata_rows', 49);
        RowsCase(Observer, 't288_code_coverage_test_lookup_rows', 50);
        RowsCase(Observer, 't289_code_coverage_tests_run_rows', 51);
#if BC28PLUS
        Observer.Expect('t004_permission_set_rows|text', 'LT SR ok Yes');
        Observer.Expect('t004_permission_set_rows|code', 'Dialog');
        Observer.Expect('t005_permission_rows|text', 'LT SR ok Yes');
        Observer.Expect('t005_permission_rows|code', 'Dialog');
        Observer.Expect('t026_integer_rows|text', 'LT SR ok Yes');
        Observer.Expect('t026_integer_rows|code', 'Dialog');
        Observer.Expect('t039_printer_rows|text', 'LT SR ok No');
        Observer.Expect('t039_printer_rows|code', 'Dialog');
        Observer.Expect('t049_code_coverage_rows|text', 'LT SR ok No');
        Observer.Expect('t049_code_coverage_rows|code', 'Dialog');
        Observer.Expect('t050_language_selection_rows|text', 'LT SR ok Yes');
        Observer.Expect('t050_language_selection_rows|code', 'Dialog');
        Observer.Expect('t053_access_control_rows|text', 'LT SR ok Yes');
        Observer.Expect('t053_access_control_rows|code', 'Dialog');
        Observer.Expect('t058_allobjwithcaption_rows|text', 'LT SR ok Yes');
        Observer.Expect('t058_allobjwithcaption_rows|code', 'Dialog');
        Observer.Expect('t063_key_rows|text', 'LT SR ok Yes');
        Observer.Expect('t063_key_rows|code', 'Dialog');
        Observer.Expect('t068_record_link_rows|text', 'LT SR ok No');
        Observer.Expect('t068_record_link_rows|code', 'Dialog');
        Observer.Expect('t073_user_personalization_rows|text', 'LT SR ok Yes');
        Observer.Expect('t073_user_personalization_rows|code', 'Dialog');
        Observer.Expect('t078_chart_rows|text', 'LT SR ok No');
        Observer.Expect('t078_chart_rows|code', 'Dialog');
        Observer.Expect('t080_page_data_personalization_rows|text', 'LT SR ok Yes');
        Observer.Expect('t080_page_data_personalization_rows|code', 'Dialog');
        Observer.Expect('t110_active_session_rows|text', 'LT SR ok Yes');
        Observer.Expect('t110_active_session_rows|code', 'Dialog');
        Observer.Expect('t120_user_rows|text', 'LT SR ok Yes');
        Observer.Expect('t120_user_rows|code', 'Dialog');
        Observer.Expect('t132_entity_text_rows|text', 'LT SR ok No');
        Observer.Expect('t132_entity_text_rows|code', 'Dialog');
        Observer.Expect('t136_table_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t136_table_metadata_rows|code', 'Dialog');
        Observer.Expect('t137_codeunit_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t137_codeunit_metadata_rows|code', 'Dialog');
        Observer.Expect('t138_page_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t138_page_metadata_rows|code', 'Dialog');
        Observer.Expect('t139_report_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t139_report_metadata_rows|code', 'Dialog');
        Observer.Expect('t140_event_subscription_rows|text', 'LT SR ok Yes');
        Observer.Expect('t140_event_subscription_rows|code', 'Dialog');
        Observer.Expect('t141_table_relations_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t141_table_relations_metadata_rows|code', 'Dialog');
        Observer.Expect('t142_query_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t142_query_metadata_rows|code', 'Dialog');
        Observer.Expect('t153_nav_app_installed_app_rows|text', 'LT SR ok Yes');
        Observer.Expect('t153_nav_app_installed_app_rows|code', 'Dialog');
        Observer.Expect('t165_tenant_permission_set_rows|text', 'LT SR ok No');
        Observer.Expect('t165_tenant_permission_set_rows|code', 'Dialog');
        Observer.Expect('t166_tenant_permission_rows|text', 'LT SR ok No');
        Observer.Expect('t166_tenant_permission_rows|code', 'Dialog');
        Observer.Expect('t167_aggregate_permission_set_rows|text', 'LT SR ok Yes');
        Observer.Expect('t167_aggregate_permission_set_rows|code', 'Dialog');
        Observer.Expect('t168_tenant_web_service_rows|text', 'LT SR ok Yes');
        Observer.Expect('t168_tenant_web_service_rows|code', 'Dialog');
        Observer.Expect('t175_scheduled_task_rows|text', 'LT SR ok Yes');
        Observer.Expect('t175_scheduled_task_rows|code', 'Dialog');
        Observer.Expect('t178_all_profile_rows|text', 'LT SR ok Yes');
        Observer.Expect('t178_all_profile_rows|code', 'Dialog');
        Observer.Expect('t179_odata_edm_type_rows|text', 'LT SR ok Yes');
        Observer.Expect('t179_odata_edm_type_rows|code', 'Dialog');
        Observer.Expect('t182_media_resources_rows|text', 'LT SR ok Yes');
        Observer.Expect('t182_media_resources_rows|code', 'Dialog');
        Observer.Expect('t184_tenant_media_rows|text', 'LT SR ok Yes');
        Observer.Expect('t184_tenant_media_rows|code', 'Dialog');
        Observer.Expect('t189_tenant_license_state_rows|text', 'LT SR ok No');
        Observer.Expect('t189_tenant_license_state_rows|code', 'Dialog');
        Observer.Expect('t196_object_options_rows|text', 'LT SR ok No');
        Observer.Expect('t196_object_options_rows|code', 'Dialog');
        Observer.Expect('t201_nav_app_setting_rows|text', 'LT SR ok No');
        Observer.Expect('t201_nav_app_setting_rows|code', 'Dialog');
        Observer.Expect('t203_report_data_items_rows|text', 'LT SR ok Yes');
        Observer.Expect('t203_report_data_items_rows|code', 'Dialog');
        Observer.Expect('t205_object_access_intent_override_rows|text', 'LT SR ok No');
        Observer.Expect('t205_object_access_intent_override_rows|code', 'Dialog');
        Observer.Expect('t211_feature_key_rows|text', 'LT SR ok Yes');
        Observer.Expect('t211_feature_key_rows|code', 'Dialog');
        Observer.Expect('t232_tenant_report_layout_rows|text', 'LT SR ok No');
        Observer.Expect('t232_tenant_report_layout_rows|code', 'Dialog');
        Observer.Expect('t233_tenant_report_layout_selection_rows|text', 'LT SR ok Yes');
        Observer.Expect('t233_tenant_report_layout_selection_rows|code', 'Dialog');
        Observer.Expect('t234_report_layout_list_rows|text', 'LT SR ok Yes');
        Observer.Expect('t234_report_layout_list_rows|code', 'Dialog');
        Observer.Expect('t237_privacy_notice_rows|text', 'LT SR ok No');
        Observer.Expect('t237_privacy_notice_rows|code', 'Dialog');
        Observer.Expect('t238_privacy_notice_approval_rows|text', 'LT SR ok No');
        Observer.Expect('t238_privacy_notice_approval_rows|code', 'Dialog');
        Observer.Expect('t250_metadata_permission_set_rows|text', 'LT SR ok Yes');
        Observer.Expect('t250_metadata_permission_set_rows|code', 'Dialog');
        Observer.Expect('t252_metadata_permission_set_rel_rows|text', 'LT SR ok Yes');
        Observer.Expect('t252_metadata_permission_set_rel_rows|code', 'Dialog');
        Observer.Expect('t253_tenant_permission_set_rel_rows|text', 'LT SR ok No');
        Observer.Expect('t253_tenant_permission_set_rel_rows|code', 'Dialog');
        Observer.Expect('t255_signup_context_rows|text', 'LT SR ok No');
        Observer.Expect('t255_signup_context_rows|code', 'Dialog');
        Observer.Expect('t280_xmlport_metadata_rows|text', 'LT SR ok Yes');
        Observer.Expect('t280_xmlport_metadata_rows|code', 'Dialog');
        Observer.Expect('t288_code_coverage_test_lookup_rows|text', 'LT SR ok No');
        Observer.Expect('t288_code_coverage_test_lookup_rows|code', 'Dialog');
        Observer.Expect('t289_code_coverage_tests_run_rows|text', 'LT SR ok No');
        Observer.Expect('t289_code_coverage_tests_run_rows|code', 'Dialog');
        Observer.Verify();
#else
        Observer.Finish();
#endif
    end;

    [Test]
    procedure SR_Denied_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        WasStarted: Boolean;
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        RunCase(Observer, 't004_permission_set_denied_isempty', 1, 0, 'LT SR Own Only');
        RunCase(Observer, 't005_permission_denied_isempty', 2, 0, 'LT SR Own Only');
        RunCase(Observer, 't026_integer_denied_isempty', 3, 0, 'LT SR Own Only');
        RunCase(Observer, 't039_printer_denied_isempty', 4, 0, 'LT SR Own Only');
        RunCase(Observer, 't049_code_coverage_denied_isempty', 5, 0, 'LT SR Own Only');
        RunCase(Observer, 't050_language_selection_denied_isempty', 6, 0, 'LT SR Own Only');
        RunCase(Observer, 't053_access_control_denied_isempty', 7, 0, 'LT SR Own Only');
        RunCase(Observer, 't058_allobjwithcaption_denied_isempty', 8, 0, 'LT SR Own Only');
        RunCase(Observer, 't063_key_denied_isempty', 9, 0, 'LT SR Own Only');
        RunCase(Observer, 't068_record_link_denied_isempty', 10, 0, 'LT SR Own Only');
        RunCase(Observer, 't073_user_personalization_denied_isempty', 11, 0, 'LT SR Own Only');
        RunCase(Observer, 't078_chart_denied_isempty', 12, 0, 'LT SR Own Only');
        RunCase(Observer, 't080_page_data_personalization_denied_isempty', 13, 0, 'LT SR Own Only');
        RunCase(Observer, 't110_active_session_denied_isempty', 14, 0, 'LT SR Own Only');
        RunCase(Observer, 't120_user_denied_isempty', 15, 0, 'LT SR Own Only');
        RunCase(Observer, 't132_entity_text_denied_isempty', 16, 0, 'LT SR Own Only');
        RunCase(Observer, 't136_table_metadata_denied_isempty', 17, 0, 'LT SR Own Only');
        RunCase(Observer, 't137_codeunit_metadata_denied_isempty', 18, 0, 'LT SR Own Only');
        RunCase(Observer, 't138_page_metadata_denied_isempty', 19, 0, 'LT SR Own Only');
        RunCase(Observer, 't139_report_metadata_denied_isempty', 20, 0, 'LT SR Own Only');
        RunCase(Observer, 't140_event_subscription_denied_isempty', 21, 0, 'LT SR Own Only');
        RunCase(Observer, 't141_table_relations_metadata_denied_isempty', 22, 0, 'LT SR Own Only');
        RunCase(Observer, 't142_query_metadata_denied_isempty', 23, 0, 'LT SR Own Only');
        RunCase(Observer, 't153_nav_app_installed_app_denied_isempty', 24, 0, 'LT SR Own Only');
        RunCase(Observer, 't165_tenant_permission_set_denied_isempty', 25, 0, 'LT SR Own Only');
        RunCase(Observer, 't166_tenant_permission_denied_isempty', 26, 0, 'LT SR Own Only');
        RunCase(Observer, 't167_aggregate_permission_set_denied_isempty', 27, 0, 'LT SR Own Only');
        RunCase(Observer, 't168_tenant_web_service_denied_isempty', 28, 0, 'LT SR Own Only');
        RunCase(Observer, 't175_scheduled_task_denied_isempty', 29, 0, 'LT SR Own Only');
        RunCase(Observer, 't178_all_profile_denied_isempty', 30, 0, 'LT SR Own Only');
        RunCase(Observer, 't179_odata_edm_type_denied_isempty', 31, 0, 'LT SR Own Only');
        RunCase(Observer, 't182_media_resources_denied_isempty', 32, 0, 'LT SR Own Only');
        RunCase(Observer, 't184_tenant_media_denied_isempty', 33, 0, 'LT SR Own Only');
        RunCase(Observer, 't189_tenant_license_state_denied_isempty', 34, 0, 'LT SR Own Only');
        RunCase(Observer, 't196_object_options_denied_isempty', 35, 0, 'LT SR Own Only');
        RunCase(Observer, 't201_nav_app_setting_denied_isempty', 36, 0, 'LT SR Own Only');
        RunCase(Observer, 't203_report_data_items_denied_isempty', 37, 0, 'LT SR Own Only');
        RunCase(Observer, 't205_object_access_intent_override_denied_isempty', 38, 0, 'LT SR Own Only');
        RunCase(Observer, 't211_feature_key_denied_isempty', 39, 0, 'LT SR Own Only');
        RunCase(Observer, 't232_tenant_report_layout_denied_isempty', 40, 0, 'LT SR Own Only');
        RunCase(Observer, 't233_tenant_report_layout_selection_denied_isempty', 41, 0, 'LT SR Own Only');
        RunCase(Observer, 't234_report_layout_list_denied_isempty', 42, 0, 'LT SR Own Only');
        RunCase(Observer, 't237_privacy_notice_denied_isempty', 43, 0, 'LT SR Own Only');
        RunCase(Observer, 't238_privacy_notice_approval_denied_isempty', 44, 0, 'LT SR Own Only');
        RunCase(Observer, 't250_metadata_permission_set_denied_isempty', 45, 0, 'LT SR Own Only');
        RunCase(Observer, 't252_metadata_permission_set_rel_denied_isempty', 46, 0, 'LT SR Own Only');
        RunCase(Observer, 't253_tenant_permission_set_rel_denied_isempty', 47, 0, 'LT SR Own Only');
        RunCase(Observer, 't255_signup_context_denied_isempty', 48, 0, 'LT SR Own Only');
        RunCase(Observer, 't280_xmlport_metadata_denied_isempty', 49, 0, 'LT SR Own Only');
        RunCase(Observer, 't288_code_coverage_test_lookup_denied_isempty', 50, 0, 'LT SR Own Only');
        RunCase(Observer, 't289_code_coverage_tests_run_denied_isempty', 51, 0, 'LT SR Own Only');
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
#if BC28PLUS
        Observer.Expect('t004_permission_set_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t004_permission_set_denied_isempty|code', 'Dialog');
        Observer.Expect('t005_permission_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t005_permission_denied_isempty|code', 'Dialog');
        Observer.Expect('t026_integer_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t026_integer_denied_isempty|code', 'Dialog');
        Observer.Expect('t039_printer_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t039_printer_denied_isempty|code', 'Dialog');
        Observer.Expect('t049_code_coverage_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t049_code_coverage_denied_isempty|code', 'Dialog');
        Observer.Expect('t050_language_selection_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t050_language_selection_denied_isempty|code', 'Dialog');
        Observer.Expect('t053_access_control_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t053_access_control_denied_isempty|code', 'Dialog');
        Observer.Expect('t058_allobjwithcaption_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t058_allobjwithcaption_denied_isempty|code', 'Dialog');
        Observer.Expect('t063_key_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t063_key_denied_isempty|code', 'Dialog');
        Observer.Expect('t068_record_link_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t068_record_link_denied_isempty|code', 'Dialog');
        Observer.Expect('t073_user_personalization_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000073 User Personalization Read: AL Language Coverage Tests)');
        Observer.Expect('t073_user_personalization_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t078_chart_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t078_chart_denied_isempty|code', 'Dialog');
        Observer.Expect('t080_page_data_personalization_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000080 Page Data Personalization Read: AL Language Coverage Tests)');
        Observer.Expect('t080_page_data_personalization_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t110_active_session_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000110 Active Session Read: AL Language Coverage Tests)');
        Observer.Expect('t110_active_session_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t120_user_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: AL Language Coverage Tests)');
        Observer.Expect('t120_user_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t132_entity_text_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t132_entity_text_denied_isempty|code', 'Dialog');
        Observer.Expect('t136_table_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t136_table_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t137_codeunit_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t137_codeunit_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t138_page_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t138_page_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t139_report_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t139_report_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t140_event_subscription_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t140_event_subscription_denied_isempty|code', 'Dialog');
        Observer.Expect('t141_table_relations_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t141_table_relations_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t142_query_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t142_query_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t153_nav_app_installed_app_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000153 NAV App Installed App Read: AL Language Coverage Tests)');
        Observer.Expect('t153_nav_app_installed_app_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t165_tenant_permission_set_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t165_tenant_permission_set_denied_isempty|code', 'Dialog');
        Observer.Expect('t166_tenant_permission_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t166_tenant_permission_denied_isempty|code', 'Dialog');
        Observer.Expect('t167_aggregate_permission_set_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t167_aggregate_permission_set_denied_isempty|code', 'Dialog');
        Observer.Expect('t168_tenant_web_service_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000168 Tenant Web Service Read: AL Language Coverage Tests)');
        Observer.Expect('t168_tenant_web_service_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t175_scheduled_task_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000175 Scheduled Task Read: AL Language Coverage Tests)');
        Observer.Expect('t175_scheduled_task_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t178_all_profile_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t178_all_profile_denied_isempty|code', 'Dialog');
        Observer.Expect('t179_odata_edm_type_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000179 OData Edm Type Read: AL Language Coverage Tests)');
        Observer.Expect('t179_odata_edm_type_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t182_media_resources_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000182 Media Resources Read: AL Language Coverage Tests)');
        Observer.Expect('t182_media_resources_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t184_tenant_media_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000184 Tenant Media Read: AL Language Coverage Tests)');
        Observer.Expect('t184_tenant_media_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t189_tenant_license_state_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t189_tenant_license_state_denied_isempty|code', 'Dialog');
        Observer.Expect('t196_object_options_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t196_object_options_denied_isempty|code', 'Dialog');
        Observer.Expect('t201_nav_app_setting_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t201_nav_app_setting_denied_isempty|code', 'Dialog');
        Observer.Expect('t203_report_data_items_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t203_report_data_items_denied_isempty|code', 'Dialog');
        Observer.Expect('t205_object_access_intent_override_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t205_object_access_intent_override_denied_isempty|code', 'Dialog');
        Observer.Expect('t211_feature_key_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t211_feature_key_denied_isempty|code', 'Dialog');
        Observer.Expect('t232_tenant_report_layout_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t232_tenant_report_layout_denied_isempty|code', 'Dialog');
        Observer.Expect('t233_tenant_report_layout_selection_denied_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000233 Tenant Report Layout Selection Read: AL Language Coverage Tests)');
        Observer.Expect('t233_tenant_report_layout_selection_denied_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('t234_report_layout_list_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t234_report_layout_list_denied_isempty|code', 'Dialog');
        Observer.Expect('t237_privacy_notice_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t237_privacy_notice_denied_isempty|code', 'Dialog');
        Observer.Expect('t238_privacy_notice_approval_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t238_privacy_notice_approval_denied_isempty|code', 'Dialog');
        Observer.Expect('t250_metadata_permission_set_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t250_metadata_permission_set_denied_isempty|code', 'Dialog');
        Observer.Expect('t252_metadata_permission_set_rel_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t252_metadata_permission_set_rel_denied_isempty|code', 'Dialog');
        Observer.Expect('t253_tenant_permission_set_rel_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t253_tenant_permission_set_rel_denied_isempty|code', 'Dialog');
        Observer.Expect('t255_signup_context_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t255_signup_context_denied_isempty|code', 'Dialog');
        Observer.Expect('t280_xmlport_metadata_denied_isempty|text', 'LT SR ok No');
        Observer.Expect('t280_xmlport_metadata_denied_isempty|code', 'Dialog');
        Observer.Expect('t288_code_coverage_test_lookup_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t288_code_coverage_test_lookup_denied_isempty|code', 'Dialog');
        Observer.Expect('t289_code_coverage_tests_run_denied_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t289_code_coverage_tests_run_denied_isempty|code', 'Dialog');
        Observer.Verify();
#else
        Observer.Finish();
#endif
    end;

    [Test]
    procedure SR_Denied_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        WasStarted: Boolean;
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        RunCase(Observer, 't004_permission_set_denied_findfirst', 1, 1, 'LT SR Own Only');
        RunCase(Observer, 't005_permission_denied_findfirst', 2, 1, 'LT SR Own Only');
        RunCase(Observer, 't026_integer_denied_findfirst', 3, 1, 'LT SR Own Only');
        RunCase(Observer, 't039_printer_denied_findfirst', 4, 1, 'LT SR Own Only');
        RunCase(Observer, 't049_code_coverage_denied_findfirst', 5, 1, 'LT SR Own Only');
        RunCase(Observer, 't050_language_selection_denied_findfirst', 6, 1, 'LT SR Own Only');
        RunCase(Observer, 't053_access_control_denied_findfirst', 7, 1, 'LT SR Own Only');
        RunCase(Observer, 't058_allobjwithcaption_denied_findfirst', 8, 1, 'LT SR Own Only');
        RunCase(Observer, 't063_key_denied_findfirst', 9, 1, 'LT SR Own Only');
        RunCase(Observer, 't068_record_link_denied_findfirst', 10, 1, 'LT SR Own Only');
        RunCase(Observer, 't073_user_personalization_denied_findfirst', 11, 1, 'LT SR Own Only');
        RunCase(Observer, 't078_chart_denied_findfirst', 12, 1, 'LT SR Own Only');
        RunCase(Observer, 't080_page_data_personalization_denied_findfirst', 13, 1, 'LT SR Own Only');
        RunCase(Observer, 't110_active_session_denied_findfirst', 14, 1, 'LT SR Own Only');
        RunCase(Observer, 't120_user_denied_findfirst', 15, 1, 'LT SR Own Only');
        RunCase(Observer, 't132_entity_text_denied_findfirst', 16, 1, 'LT SR Own Only');
        RunCase(Observer, 't136_table_metadata_denied_findfirst', 17, 1, 'LT SR Own Only');
        RunCase(Observer, 't137_codeunit_metadata_denied_findfirst', 18, 1, 'LT SR Own Only');
        RunCase(Observer, 't138_page_metadata_denied_findfirst', 19, 1, 'LT SR Own Only');
        RunCase(Observer, 't139_report_metadata_denied_findfirst', 20, 1, 'LT SR Own Only');
        RunCase(Observer, 't140_event_subscription_denied_findfirst', 21, 1, 'LT SR Own Only');
        RunCase(Observer, 't141_table_relations_metadata_denied_findfirst', 22, 1, 'LT SR Own Only');
        RunCase(Observer, 't142_query_metadata_denied_findfirst', 23, 1, 'LT SR Own Only');
        RunCase(Observer, 't153_nav_app_installed_app_denied_findfirst', 24, 1, 'LT SR Own Only');
        RunCase(Observer, 't165_tenant_permission_set_denied_findfirst', 25, 1, 'LT SR Own Only');
        RunCase(Observer, 't166_tenant_permission_denied_findfirst', 26, 1, 'LT SR Own Only');
        RunCase(Observer, 't167_aggregate_permission_set_denied_findfirst', 27, 1, 'LT SR Own Only');
        RunCase(Observer, 't168_tenant_web_service_denied_findfirst', 28, 1, 'LT SR Own Only');
        RunCase(Observer, 't175_scheduled_task_denied_findfirst', 29, 1, 'LT SR Own Only');
        RunCase(Observer, 't178_all_profile_denied_findfirst', 30, 1, 'LT SR Own Only');
        RunCase(Observer, 't179_odata_edm_type_denied_findfirst', 31, 1, 'LT SR Own Only');
        RunCase(Observer, 't182_media_resources_denied_findfirst', 32, 1, 'LT SR Own Only');
        RunCase(Observer, 't184_tenant_media_denied_findfirst', 33, 1, 'LT SR Own Only');
        RunCase(Observer, 't189_tenant_license_state_denied_findfirst', 34, 1, 'LT SR Own Only');
        RunCase(Observer, 't196_object_options_denied_findfirst', 35, 1, 'LT SR Own Only');
        RunCase(Observer, 't201_nav_app_setting_denied_findfirst', 36, 1, 'LT SR Own Only');
        RunCase(Observer, 't203_report_data_items_denied_findfirst', 37, 1, 'LT SR Own Only');
        RunCase(Observer, 't205_object_access_intent_override_denied_findfirst', 38, 1, 'LT SR Own Only');
        RunCase(Observer, 't211_feature_key_denied_findfirst', 39, 1, 'LT SR Own Only');
        RunCase(Observer, 't232_tenant_report_layout_denied_findfirst', 40, 1, 'LT SR Own Only');
        RunCase(Observer, 't233_tenant_report_layout_selection_denied_findfirst', 41, 1, 'LT SR Own Only');
        RunCase(Observer, 't234_report_layout_list_denied_findfirst', 42, 1, 'LT SR Own Only');
        RunCase(Observer, 't237_privacy_notice_denied_findfirst', 43, 1, 'LT SR Own Only');
        RunCase(Observer, 't238_privacy_notice_approval_denied_findfirst', 44, 1, 'LT SR Own Only');
        RunCase(Observer, 't250_metadata_permission_set_denied_findfirst', 45, 1, 'LT SR Own Only');
        RunCase(Observer, 't252_metadata_permission_set_rel_denied_findfirst', 46, 1, 'LT SR Own Only');
        RunCase(Observer, 't253_tenant_permission_set_rel_denied_findfirst', 47, 1, 'LT SR Own Only');
        RunCase(Observer, 't255_signup_context_denied_findfirst', 48, 1, 'LT SR Own Only');
        RunCase(Observer, 't280_xmlport_metadata_denied_findfirst', 49, 1, 'LT SR Own Only');
        RunCase(Observer, 't288_code_coverage_test_lookup_denied_findfirst', 50, 1, 'LT SR Own Only');
        RunCase(Observer, 't289_code_coverage_tests_run_denied_findfirst', 51, 1, 'LT SR Own Only');
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
#if BC28PLUS
        Observer.Expect('t004_permission_set_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t004_permission_set_denied_findfirst|code', 'Dialog');
        Observer.Expect('t005_permission_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t005_permission_denied_findfirst|code', 'Dialog');
        Observer.Expect('t026_integer_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t026_integer_denied_findfirst|code', 'Dialog');
        Observer.Expect('t039_printer_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t039_printer_denied_findfirst|code', 'Dialog');
        Observer.Expect('t049_code_coverage_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t049_code_coverage_denied_findfirst|code', 'Dialog');
        Observer.Expect('t050_language_selection_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t050_language_selection_denied_findfirst|code', 'Dialog');
        Observer.Expect('t053_access_control_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t053_access_control_denied_findfirst|code', 'Dialog');
        Observer.Expect('t058_allobjwithcaption_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t058_allobjwithcaption_denied_findfirst|code', 'Dialog');
        Observer.Expect('t063_key_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t063_key_denied_findfirst|code', 'Dialog');
        Observer.Expect('t068_record_link_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t068_record_link_denied_findfirst|code', 'Dialog');
        Observer.Expect('t073_user_personalization_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000073 User Personalization Read: AL Language Coverage Tests)');
        Observer.Expect('t073_user_personalization_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t078_chart_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t078_chart_denied_findfirst|code', 'Dialog');
        Observer.Expect('t080_page_data_personalization_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000080 Page Data Personalization Read: AL Language Coverage Tests)');
        Observer.Expect('t080_page_data_personalization_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t110_active_session_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000110 Active Session Read: AL Language Coverage Tests)');
        Observer.Expect('t110_active_session_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t120_user_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: AL Language Coverage Tests)');
        Observer.Expect('t120_user_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t132_entity_text_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t132_entity_text_denied_findfirst|code', 'Dialog');
        Observer.Expect('t136_table_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t136_table_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t137_codeunit_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t137_codeunit_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t138_page_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t138_page_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t139_report_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t139_report_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t140_event_subscription_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t140_event_subscription_denied_findfirst|code', 'Dialog');
        Observer.Expect('t141_table_relations_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t141_table_relations_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t142_query_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t142_query_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t153_nav_app_installed_app_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000153 NAV App Installed App Read: AL Language Coverage Tests)');
        Observer.Expect('t153_nav_app_installed_app_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t165_tenant_permission_set_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t165_tenant_permission_set_denied_findfirst|code', 'Dialog');
        Observer.Expect('t166_tenant_permission_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t166_tenant_permission_denied_findfirst|code', 'Dialog');
        Observer.Expect('t167_aggregate_permission_set_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t167_aggregate_permission_set_denied_findfirst|code', 'Dialog');
        Observer.Expect('t168_tenant_web_service_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000168 Tenant Web Service Read: AL Language Coverage Tests)');
        Observer.Expect('t168_tenant_web_service_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t175_scheduled_task_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000175 Scheduled Task Read: AL Language Coverage Tests)');
        Observer.Expect('t175_scheduled_task_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t178_all_profile_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t178_all_profile_denied_findfirst|code', 'Dialog');
        Observer.Expect('t179_odata_edm_type_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000179 OData Edm Type Read: AL Language Coverage Tests)');
        Observer.Expect('t179_odata_edm_type_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t182_media_resources_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000182 Media Resources Read: AL Language Coverage Tests)');
        Observer.Expect('t182_media_resources_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t184_tenant_media_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000184 Tenant Media Read: AL Language Coverage Tests)');
        Observer.Expect('t184_tenant_media_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t189_tenant_license_state_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t189_tenant_license_state_denied_findfirst|code', 'Dialog');
        Observer.Expect('t196_object_options_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t196_object_options_denied_findfirst|code', 'Dialog');
        Observer.Expect('t201_nav_app_setting_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t201_nav_app_setting_denied_findfirst|code', 'Dialog');
        Observer.Expect('t203_report_data_items_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t203_report_data_items_denied_findfirst|code', 'Dialog');
        Observer.Expect('t205_object_access_intent_override_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t205_object_access_intent_override_denied_findfirst|code', 'Dialog');
        Observer.Expect('t211_feature_key_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t211_feature_key_denied_findfirst|code', 'Dialog');
        Observer.Expect('t232_tenant_report_layout_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t232_tenant_report_layout_denied_findfirst|code', 'Dialog');
        Observer.Expect('t233_tenant_report_layout_selection_denied_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000233 Tenant Report Layout Selection Read: AL Language Coverage Tests)');
        Observer.Expect('t233_tenant_report_layout_selection_denied_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('t234_report_layout_list_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t234_report_layout_list_denied_findfirst|code', 'Dialog');
        Observer.Expect('t237_privacy_notice_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t237_privacy_notice_denied_findfirst|code', 'Dialog');
        Observer.Expect('t238_privacy_notice_approval_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t238_privacy_notice_approval_denied_findfirst|code', 'Dialog');
        Observer.Expect('t250_metadata_permission_set_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t250_metadata_permission_set_denied_findfirst|code', 'Dialog');
        Observer.Expect('t252_metadata_permission_set_rel_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t252_metadata_permission_set_rel_denied_findfirst|code', 'Dialog');
        Observer.Expect('t253_tenant_permission_set_rel_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t253_tenant_permission_set_rel_denied_findfirst|code', 'Dialog');
        Observer.Expect('t255_signup_context_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t255_signup_context_denied_findfirst|code', 'Dialog');
        Observer.Expect('t280_xmlport_metadata_denied_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t280_xmlport_metadata_denied_findfirst|code', 'Dialog');
        Observer.Expect('t288_code_coverage_test_lookup_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t288_code_coverage_test_lookup_denied_findfirst|code', 'Dialog');
        Observer.Expect('t289_code_coverage_tests_run_denied_findfirst|text', 'LT SR ok No');
        Observer.Expect('t289_code_coverage_tests_run_denied_findfirst|code', 'Dialog');
        Observer.Verify();
#else
        Observer.Finish();
#endif
    end;

    [Test]
    procedure SR_Granted_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        WasStarted: Boolean;
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        RunCase(Observer, 't004_permission_set_granted_isempty', 1, 0, 'LT SR Grant Read');
        RunCase(Observer, 't005_permission_granted_isempty', 2, 0, 'LT SR Grant Read');
        RunCase(Observer, 't026_integer_granted_isempty', 3, 0, 'LT SR Grant Read');
        RunCase(Observer, 't039_printer_granted_isempty', 4, 0, 'LT SR Grant Read');
        RunCase(Observer, 't049_code_coverage_granted_isempty', 5, 0, 'LT SR Grant Read');
        RunCase(Observer, 't050_language_selection_granted_isempty', 6, 0, 'LT SR Grant Read');
        RunCase(Observer, 't053_access_control_granted_isempty', 7, 0, 'LT SR Grant Read');
        RunCase(Observer, 't058_allobjwithcaption_granted_isempty', 8, 0, 'LT SR Grant Read');
        RunCase(Observer, 't063_key_granted_isempty', 9, 0, 'LT SR Grant Read');
        RunCase(Observer, 't068_record_link_granted_isempty', 10, 0, 'LT SR Grant Read');
        RunCase(Observer, 't073_user_personalization_granted_isempty', 11, 0, 'LT SR Grant Read');
        RunCase(Observer, 't078_chart_granted_isempty', 12, 0, 'LT SR Grant Read');
        RunCase(Observer, 't080_page_data_personalization_granted_isempty', 13, 0, 'LT SR Grant Read');
        RunCase(Observer, 't110_active_session_granted_isempty', 14, 0, 'LT SR Grant Read');
        RunCase(Observer, 't120_user_granted_isempty', 15, 0, 'LT SR Grant Read');
        RunCase(Observer, 't132_entity_text_granted_isempty', 16, 0, 'LT SR Grant Read');
        RunCase(Observer, 't136_table_metadata_granted_isempty', 17, 0, 'LT SR Grant Read');
        RunCase(Observer, 't137_codeunit_metadata_granted_isempty', 18, 0, 'LT SR Grant Read');
        RunCase(Observer, 't138_page_metadata_granted_isempty', 19, 0, 'LT SR Grant Read');
        RunCase(Observer, 't139_report_metadata_granted_isempty', 20, 0, 'LT SR Grant Read');
        RunCase(Observer, 't140_event_subscription_granted_isempty', 21, 0, 'LT SR Grant Read');
        RunCase(Observer, 't141_table_relations_metadata_granted_isempty', 22, 0, 'LT SR Grant Read');
        RunCase(Observer, 't142_query_metadata_granted_isempty', 23, 0, 'LT SR Grant Read');
        RunCase(Observer, 't153_nav_app_installed_app_granted_isempty', 24, 0, 'LT SR Grant Read');
        RunCase(Observer, 't165_tenant_permission_set_granted_isempty', 25, 0, 'LT SR Grant Read');
        RunCase(Observer, 't166_tenant_permission_granted_isempty', 26, 0, 'LT SR Grant Read');
        RunCase(Observer, 't167_aggregate_permission_set_granted_isempty', 27, 0, 'LT SR Grant Read');
        RunCase(Observer, 't168_tenant_web_service_granted_isempty', 28, 0, 'LT SR Grant Read');
        RunCase(Observer, 't175_scheduled_task_granted_isempty', 29, 0, 'LT SR Grant Read');
        RunCase(Observer, 't178_all_profile_granted_isempty', 30, 0, 'LT SR Grant Read');
        RunCase(Observer, 't179_odata_edm_type_granted_isempty', 31, 0, 'LT SR Grant Read');
        RunCase(Observer, 't182_media_resources_granted_isempty', 32, 0, 'LT SR Grant Read');
        RunCase(Observer, 't184_tenant_media_granted_isempty', 33, 0, 'LT SR Grant Read');
        RunCase(Observer, 't189_tenant_license_state_granted_isempty', 34, 0, 'LT SR Grant Read');
        RunCase(Observer, 't196_object_options_granted_isempty', 35, 0, 'LT SR Grant Read');
        RunCase(Observer, 't201_nav_app_setting_granted_isempty', 36, 0, 'LT SR Grant Read');
        RunCase(Observer, 't203_report_data_items_granted_isempty', 37, 0, 'LT SR Grant Read');
        RunCase(Observer, 't205_object_access_intent_override_granted_isempty', 38, 0, 'LT SR Grant Read');
        RunCase(Observer, 't211_feature_key_granted_isempty', 39, 0, 'LT SR Grant Read');
        RunCase(Observer, 't232_tenant_report_layout_granted_isempty', 40, 0, 'LT SR Grant Read');
        RunCase(Observer, 't233_tenant_report_layout_selection_granted_isempty', 41, 0, 'LT SR Grant Read');
        RunCase(Observer, 't234_report_layout_list_granted_isempty', 42, 0, 'LT SR Grant Read');
        RunCase(Observer, 't237_privacy_notice_granted_isempty', 43, 0, 'LT SR Grant Read');
        RunCase(Observer, 't238_privacy_notice_approval_granted_isempty', 44, 0, 'LT SR Grant Read');
        RunCase(Observer, 't250_metadata_permission_set_granted_isempty', 45, 0, 'LT SR Grant Read');
        RunCase(Observer, 't252_metadata_permission_set_rel_granted_isempty', 46, 0, 'LT SR Grant Read');
        RunCase(Observer, 't253_tenant_permission_set_rel_granted_isempty', 47, 0, 'LT SR Grant Read');
        RunCase(Observer, 't255_signup_context_granted_isempty', 48, 0, 'LT SR Grant Read');
        RunCase(Observer, 't280_xmlport_metadata_granted_isempty', 49, 0, 'LT SR Grant Read');
        RunCase(Observer, 't288_code_coverage_test_lookup_granted_isempty', 50, 0, 'LT SR Grant Read');
        RunCase(Observer, 't289_code_coverage_tests_run_granted_isempty', 51, 0, 'LT SR Grant Read');
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
#if BC28PLUS
        Observer.Expect('t004_permission_set_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t004_permission_set_granted_isempty|code', 'Dialog');
        Observer.Expect('t005_permission_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t005_permission_granted_isempty|code', 'Dialog');
        Observer.Expect('t026_integer_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t026_integer_granted_isempty|code', 'Dialog');
        Observer.Expect('t039_printer_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t039_printer_granted_isempty|code', 'Dialog');
        Observer.Expect('t049_code_coverage_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t049_code_coverage_granted_isempty|code', 'Dialog');
        Observer.Expect('t050_language_selection_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t050_language_selection_granted_isempty|code', 'Dialog');
        Observer.Expect('t053_access_control_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t053_access_control_granted_isempty|code', 'Dialog');
        Observer.Expect('t058_allobjwithcaption_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t058_allobjwithcaption_granted_isempty|code', 'Dialog');
        Observer.Expect('t063_key_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t063_key_granted_isempty|code', 'Dialog');
        Observer.Expect('t068_record_link_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t068_record_link_granted_isempty|code', 'Dialog');
        Observer.Expect('t073_user_personalization_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t073_user_personalization_granted_isempty|code', 'Dialog');
        Observer.Expect('t078_chart_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t078_chart_granted_isempty|code', 'Dialog');
        Observer.Expect('t080_page_data_personalization_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t080_page_data_personalization_granted_isempty|code', 'Dialog');
        Observer.Expect('t110_active_session_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t110_active_session_granted_isempty|code', 'Dialog');
        Observer.Expect('t120_user_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t120_user_granted_isempty|code', 'Dialog');
        Observer.Expect('t132_entity_text_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t132_entity_text_granted_isempty|code', 'Dialog');
        Observer.Expect('t136_table_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t136_table_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t137_codeunit_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t137_codeunit_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t138_page_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t138_page_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t139_report_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t139_report_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t140_event_subscription_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t140_event_subscription_granted_isempty|code', 'Dialog');
        Observer.Expect('t141_table_relations_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t141_table_relations_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t142_query_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t142_query_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t153_nav_app_installed_app_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t153_nav_app_installed_app_granted_isempty|code', 'Dialog');
        Observer.Expect('t165_tenant_permission_set_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t165_tenant_permission_set_granted_isempty|code', 'Dialog');
        Observer.Expect('t166_tenant_permission_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t166_tenant_permission_granted_isempty|code', 'Dialog');
        Observer.Expect('t167_aggregate_permission_set_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t167_aggregate_permission_set_granted_isempty|code', 'Dialog');
        Observer.Expect('t168_tenant_web_service_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t168_tenant_web_service_granted_isempty|code', 'Dialog');
        Observer.Expect('t175_scheduled_task_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t175_scheduled_task_granted_isempty|code', 'Dialog');
        Observer.Expect('t178_all_profile_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t178_all_profile_granted_isempty|code', 'Dialog');
        Observer.Expect('t179_odata_edm_type_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t179_odata_edm_type_granted_isempty|code', 'Dialog');
        Observer.Expect('t182_media_resources_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t182_media_resources_granted_isempty|code', 'Dialog');
        Observer.Expect('t184_tenant_media_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t184_tenant_media_granted_isempty|code', 'Dialog');
        Observer.Expect('t189_tenant_license_state_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t189_tenant_license_state_granted_isempty|code', 'Dialog');
        Observer.Expect('t196_object_options_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t196_object_options_granted_isempty|code', 'Dialog');
        Observer.Expect('t201_nav_app_setting_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t201_nav_app_setting_granted_isempty|code', 'Dialog');
        Observer.Expect('t203_report_data_items_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t203_report_data_items_granted_isempty|code', 'Dialog');
        Observer.Expect('t205_object_access_intent_override_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t205_object_access_intent_override_granted_isempty|code', 'Dialog');
        Observer.Expect('t211_feature_key_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t211_feature_key_granted_isempty|code', 'Dialog');
        Observer.Expect('t232_tenant_report_layout_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t232_tenant_report_layout_granted_isempty|code', 'Dialog');
        Observer.Expect('t233_tenant_report_layout_selection_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t233_tenant_report_layout_selection_granted_isempty|code', 'Dialog');
        Observer.Expect('t234_report_layout_list_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t234_report_layout_list_granted_isempty|code', 'Dialog');
        Observer.Expect('t237_privacy_notice_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t237_privacy_notice_granted_isempty|code', 'Dialog');
        Observer.Expect('t238_privacy_notice_approval_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t238_privacy_notice_approval_granted_isempty|code', 'Dialog');
        Observer.Expect('t250_metadata_permission_set_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t250_metadata_permission_set_granted_isempty|code', 'Dialog');
        Observer.Expect('t252_metadata_permission_set_rel_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t252_metadata_permission_set_rel_granted_isempty|code', 'Dialog');
        Observer.Expect('t253_tenant_permission_set_rel_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t253_tenant_permission_set_rel_granted_isempty|code', 'Dialog');
        Observer.Expect('t255_signup_context_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t255_signup_context_granted_isempty|code', 'Dialog');
        Observer.Expect('t280_xmlport_metadata_granted_isempty|text', 'LT SR ok No');
        Observer.Expect('t280_xmlport_metadata_granted_isempty|code', 'Dialog');
        Observer.Expect('t288_code_coverage_test_lookup_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t288_code_coverage_test_lookup_granted_isempty|code', 'Dialog');
        Observer.Expect('t289_code_coverage_tests_run_granted_isempty|text', 'LT SR ok Yes');
        Observer.Expect('t289_code_coverage_tests_run_granted_isempty|code', 'Dialog');
        Observer.Verify();
#else
        Observer.Finish();
#endif
    end;

    [Test]
    procedure SR_Granted_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        WasStarted: Boolean;
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        RunCase(Observer, 't004_permission_set_granted_findfirst', 1, 1, 'LT SR Grant Read');
        RunCase(Observer, 't005_permission_granted_findfirst', 2, 1, 'LT SR Grant Read');
        RunCase(Observer, 't026_integer_granted_findfirst', 3, 1, 'LT SR Grant Read');
        RunCase(Observer, 't039_printer_granted_findfirst', 4, 1, 'LT SR Grant Read');
        RunCase(Observer, 't049_code_coverage_granted_findfirst', 5, 1, 'LT SR Grant Read');
        RunCase(Observer, 't050_language_selection_granted_findfirst', 6, 1, 'LT SR Grant Read');
        RunCase(Observer, 't053_access_control_granted_findfirst', 7, 1, 'LT SR Grant Read');
        RunCase(Observer, 't058_allobjwithcaption_granted_findfirst', 8, 1, 'LT SR Grant Read');
        RunCase(Observer, 't063_key_granted_findfirst', 9, 1, 'LT SR Grant Read');
        RunCase(Observer, 't068_record_link_granted_findfirst', 10, 1, 'LT SR Grant Read');
        RunCase(Observer, 't073_user_personalization_granted_findfirst', 11, 1, 'LT SR Grant Read');
        RunCase(Observer, 't078_chart_granted_findfirst', 12, 1, 'LT SR Grant Read');
        RunCase(Observer, 't080_page_data_personalization_granted_findfirst', 13, 1, 'LT SR Grant Read');
        RunCase(Observer, 't110_active_session_granted_findfirst', 14, 1, 'LT SR Grant Read');
        RunCase(Observer, 't120_user_granted_findfirst', 15, 1, 'LT SR Grant Read');
        RunCase(Observer, 't132_entity_text_granted_findfirst', 16, 1, 'LT SR Grant Read');
        RunCase(Observer, 't136_table_metadata_granted_findfirst', 17, 1, 'LT SR Grant Read');
        RunCase(Observer, 't137_codeunit_metadata_granted_findfirst', 18, 1, 'LT SR Grant Read');
        RunCase(Observer, 't138_page_metadata_granted_findfirst', 19, 1, 'LT SR Grant Read');
        RunCase(Observer, 't139_report_metadata_granted_findfirst', 20, 1, 'LT SR Grant Read');
        RunCase(Observer, 't140_event_subscription_granted_findfirst', 21, 1, 'LT SR Grant Read');
        RunCase(Observer, 't141_table_relations_metadata_granted_findfirst', 22, 1, 'LT SR Grant Read');
        RunCase(Observer, 't142_query_metadata_granted_findfirst', 23, 1, 'LT SR Grant Read');
        RunCase(Observer, 't153_nav_app_installed_app_granted_findfirst', 24, 1, 'LT SR Grant Read');
        RunCase(Observer, 't165_tenant_permission_set_granted_findfirst', 25, 1, 'LT SR Grant Read');
        RunCase(Observer, 't166_tenant_permission_granted_findfirst', 26, 1, 'LT SR Grant Read');
        RunCase(Observer, 't167_aggregate_permission_set_granted_findfirst', 27, 1, 'LT SR Grant Read');
        RunCase(Observer, 't168_tenant_web_service_granted_findfirst', 28, 1, 'LT SR Grant Read');
        RunCase(Observer, 't175_scheduled_task_granted_findfirst', 29, 1, 'LT SR Grant Read');
        RunCase(Observer, 't178_all_profile_granted_findfirst', 30, 1, 'LT SR Grant Read');
        RunCase(Observer, 't179_odata_edm_type_granted_findfirst', 31, 1, 'LT SR Grant Read');
        RunCase(Observer, 't182_media_resources_granted_findfirst', 32, 1, 'LT SR Grant Read');
        RunCase(Observer, 't184_tenant_media_granted_findfirst', 33, 1, 'LT SR Grant Read');
        RunCase(Observer, 't189_tenant_license_state_granted_findfirst', 34, 1, 'LT SR Grant Read');
        RunCase(Observer, 't196_object_options_granted_findfirst', 35, 1, 'LT SR Grant Read');
        RunCase(Observer, 't201_nav_app_setting_granted_findfirst', 36, 1, 'LT SR Grant Read');
        RunCase(Observer, 't203_report_data_items_granted_findfirst', 37, 1, 'LT SR Grant Read');
        RunCase(Observer, 't205_object_access_intent_override_granted_findfirst', 38, 1, 'LT SR Grant Read');
        RunCase(Observer, 't211_feature_key_granted_findfirst', 39, 1, 'LT SR Grant Read');
        RunCase(Observer, 't232_tenant_report_layout_granted_findfirst', 40, 1, 'LT SR Grant Read');
        RunCase(Observer, 't233_tenant_report_layout_selection_granted_findfirst', 41, 1, 'LT SR Grant Read');
        RunCase(Observer, 't234_report_layout_list_granted_findfirst', 42, 1, 'LT SR Grant Read');
        RunCase(Observer, 't237_privacy_notice_granted_findfirst', 43, 1, 'LT SR Grant Read');
        RunCase(Observer, 't238_privacy_notice_approval_granted_findfirst', 44, 1, 'LT SR Grant Read');
        RunCase(Observer, 't250_metadata_permission_set_granted_findfirst', 45, 1, 'LT SR Grant Read');
        RunCase(Observer, 't252_metadata_permission_set_rel_granted_findfirst', 46, 1, 'LT SR Grant Read');
        RunCase(Observer, 't253_tenant_permission_set_rel_granted_findfirst', 47, 1, 'LT SR Grant Read');
        RunCase(Observer, 't255_signup_context_granted_findfirst', 48, 1, 'LT SR Grant Read');
        RunCase(Observer, 't280_xmlport_metadata_granted_findfirst', 49, 1, 'LT SR Grant Read');
        RunCase(Observer, 't288_code_coverage_test_lookup_granted_findfirst', 50, 1, 'LT SR Grant Read');
        RunCase(Observer, 't289_code_coverage_tests_run_granted_findfirst', 51, 1, 'LT SR Grant Read');
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
#if BC28PLUS
        Observer.Expect('t004_permission_set_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t004_permission_set_granted_findfirst|code', 'Dialog');
        Observer.Expect('t005_permission_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t005_permission_granted_findfirst|code', 'Dialog');
        Observer.Expect('t026_integer_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t026_integer_granted_findfirst|code', 'Dialog');
        Observer.Expect('t039_printer_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t039_printer_granted_findfirst|code', 'Dialog');
        Observer.Expect('t049_code_coverage_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t049_code_coverage_granted_findfirst|code', 'Dialog');
        Observer.Expect('t050_language_selection_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t050_language_selection_granted_findfirst|code', 'Dialog');
        Observer.Expect('t053_access_control_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t053_access_control_granted_findfirst|code', 'Dialog');
        Observer.Expect('t058_allobjwithcaption_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t058_allobjwithcaption_granted_findfirst|code', 'Dialog');
        Observer.Expect('t063_key_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t063_key_granted_findfirst|code', 'Dialog');
        Observer.Expect('t068_record_link_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t068_record_link_granted_findfirst|code', 'Dialog');
        Observer.Expect('t073_user_personalization_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t073_user_personalization_granted_findfirst|code', 'Dialog');
        Observer.Expect('t078_chart_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t078_chart_granted_findfirst|code', 'Dialog');
        Observer.Expect('t080_page_data_personalization_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t080_page_data_personalization_granted_findfirst|code', 'Dialog');
        Observer.Expect('t110_active_session_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t110_active_session_granted_findfirst|code', 'Dialog');
        Observer.Expect('t120_user_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t120_user_granted_findfirst|code', 'Dialog');
        Observer.Expect('t132_entity_text_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t132_entity_text_granted_findfirst|code', 'Dialog');
        Observer.Expect('t136_table_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t136_table_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t137_codeunit_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t137_codeunit_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t138_page_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t138_page_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t139_report_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t139_report_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t140_event_subscription_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t140_event_subscription_granted_findfirst|code', 'Dialog');
        Observer.Expect('t141_table_relations_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t141_table_relations_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t142_query_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t142_query_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t153_nav_app_installed_app_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t153_nav_app_installed_app_granted_findfirst|code', 'Dialog');
        Observer.Expect('t165_tenant_permission_set_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t165_tenant_permission_set_granted_findfirst|code', 'Dialog');
        Observer.Expect('t166_tenant_permission_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t166_tenant_permission_granted_findfirst|code', 'Dialog');
        Observer.Expect('t167_aggregate_permission_set_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t167_aggregate_permission_set_granted_findfirst|code', 'Dialog');
        Observer.Expect('t168_tenant_web_service_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t168_tenant_web_service_granted_findfirst|code', 'Dialog');
        Observer.Expect('t175_scheduled_task_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t175_scheduled_task_granted_findfirst|code', 'Dialog');
        Observer.Expect('t178_all_profile_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t178_all_profile_granted_findfirst|code', 'Dialog');
        Observer.Expect('t179_odata_edm_type_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t179_odata_edm_type_granted_findfirst|code', 'Dialog');
        Observer.Expect('t182_media_resources_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t182_media_resources_granted_findfirst|code', 'Dialog');
        Observer.Expect('t184_tenant_media_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t184_tenant_media_granted_findfirst|code', 'Dialog');
        Observer.Expect('t189_tenant_license_state_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t189_tenant_license_state_granted_findfirst|code', 'Dialog');
        Observer.Expect('t196_object_options_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t196_object_options_granted_findfirst|code', 'Dialog');
        Observer.Expect('t201_nav_app_setting_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t201_nav_app_setting_granted_findfirst|code', 'Dialog');
        Observer.Expect('t203_report_data_items_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t203_report_data_items_granted_findfirst|code', 'Dialog');
        Observer.Expect('t205_object_access_intent_override_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t205_object_access_intent_override_granted_findfirst|code', 'Dialog');
        Observer.Expect('t211_feature_key_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t211_feature_key_granted_findfirst|code', 'Dialog');
        Observer.Expect('t232_tenant_report_layout_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t232_tenant_report_layout_granted_findfirst|code', 'Dialog');
        Observer.Expect('t233_tenant_report_layout_selection_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t233_tenant_report_layout_selection_granted_findfirst|code', 'Dialog');
        Observer.Expect('t234_report_layout_list_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t234_report_layout_list_granted_findfirst|code', 'Dialog');
        Observer.Expect('t237_privacy_notice_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t237_privacy_notice_granted_findfirst|code', 'Dialog');
        Observer.Expect('t238_privacy_notice_approval_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t238_privacy_notice_approval_granted_findfirst|code', 'Dialog');
        Observer.Expect('t250_metadata_permission_set_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t250_metadata_permission_set_granted_findfirst|code', 'Dialog');
        Observer.Expect('t252_metadata_permission_set_rel_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t252_metadata_permission_set_rel_granted_findfirst|code', 'Dialog');
        Observer.Expect('t253_tenant_permission_set_rel_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t253_tenant_permission_set_rel_granted_findfirst|code', 'Dialog');
        Observer.Expect('t255_signup_context_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t255_signup_context_granted_findfirst|code', 'Dialog');
        Observer.Expect('t280_xmlport_metadata_granted_findfirst|text', 'LT SR ok Yes');
        Observer.Expect('t280_xmlport_metadata_granted_findfirst|code', 'Dialog');
        Observer.Expect('t288_code_coverage_test_lookup_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t288_code_coverage_test_lookup_granted_findfirst|code', 'Dialog');
        Observer.Expect('t289_code_coverage_tests_run_granted_findfirst|text', 'LT SR ok No');
        Observer.Expect('t289_code_coverage_tests_run_granted_findfirst|code', 'Dialog');
        Observer.Verify();
#else
        Observer.Finish();
#endif
    end;

    local procedure RowsCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer)
    begin
        asserterror Rows(Which);
        Observer.ObserveError(Name);
    end;

    local procedure RunCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer; Verb: Integer; RoleId: Code[20])
    begin
        Mock.ClearAssignments();
        Mock.Set(RoleId);
        asserterror Op(Which, Verb);
        Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    local procedure Rows(Which: Integer)
    var
        R1: Record "Permission Set";
        R2: Record "Permission";
        R3: Record "Integer";
        R4: Record "Printer";
        R5: Record "Code Coverage";
        R6: Record "Language Selection";
        R7: Record "Access Control";
        R8: Record "AllObjWithCaption";
        R9: Record "Key";
        R10: Record "Record Link";
        R11: Record "User Personalization";
        R12: Record "Chart";
        R13: Record "Page Data Personalization";
        R14: Record "Active Session";
        R15: Record "User";
        R16: Record "Entity Text";
        R17: Record "Table Metadata";
        R18: Record "CodeUnit Metadata";
        R19: Record "Page Metadata";
        R20: Record "Report Metadata";
        R21: Record "Event Subscription";
        R22: Record "Table Relations Metadata";
        R23: Record "Query Metadata";
        R24: Record "NAV App Installed App";
        R25: Record "Tenant Permission Set";
        R26: Record "Tenant Permission";
        R27: Record "Aggregate Permission Set";
        R28: Record "Tenant Web Service";
        R29: Record "Scheduled Task";
        R30: Record "All Profile";
        R31: Record "OData Edm Type";
        R32: Record "Media Resources";
        R33: Record "Tenant Media";
        R34: Record "Tenant License State";
        R35: Record "Object Options";
        R36: Record "NAV App Setting";
        R37: Record "Report Data Items";
        R38: Record "Object Access Intent Override";
        R39: Record "Feature Key";
        R40: Record "Tenant Report Layout";
        R41: Record "Tenant Report Layout Selection";
        R42: Record "Report Layout List";
        R43: Record "Privacy Notice";
        R44: Record "Privacy Notice Approval";
        R45: Record "Metadata Permission Set";
        R46: Record "Metadata Permission Set Rel.";
        R47: Record "Tenant Permission Set Rel.";
        R48: Record "Signup Context";
        R49: Record "XmlPort Metadata";
        R50: Record "Code Coverage Test Lookup";
        R51: Record "Code Coverage Tests Run";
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
            24:
                Result := Format(not R24.IsEmpty());
            25:
                Result := Format(not R25.IsEmpty());
            26:
                Result := Format(not R26.IsEmpty());
            27:
                Result := Format(not R27.IsEmpty());
            28:
                Result := Format(not R28.IsEmpty());
            29:
                Result := Format(not R29.IsEmpty());
            30:
                Result := Format(not R30.IsEmpty());
            31:
                Result := Format(not R31.IsEmpty());
            32:
                Result := Format(not R32.IsEmpty());
            33:
                Result := Format(not R33.IsEmpty());
            34:
                Result := Format(not R34.IsEmpty());
            35:
                Result := Format(not R35.IsEmpty());
            36:
                Result := Format(not R36.IsEmpty());
            37:
                Result := Format(not R37.IsEmpty());
            38:
                Result := Format(not R38.IsEmpty());
            39:
                Result := Format(not R39.IsEmpty());
            40:
                Result := Format(not R40.IsEmpty());
            41:
                Result := Format(not R41.IsEmpty());
            42:
                Result := Format(not R42.IsEmpty());
            43:
                Result := Format(not R43.IsEmpty());
            44:
                Result := Format(not R44.IsEmpty());
            45:
                Result := Format(not R45.IsEmpty());
            46:
                Result := Format(not R46.IsEmpty());
            47:
                Result := Format(not R47.IsEmpty());
            48:
                Result := Format(not R48.IsEmpty());
            49:
                Result := Format(not R49.IsEmpty());
            50:
                Result := Format(not R50.IsEmpty());
            51:
                Result := Format(not R51.IsEmpty());
        end;
        Error('LT SR ok %1', Result);
    end;

    // Verb 0: IsEmpty; 1: FindFirst. Ends in the own error 'LT SR ok <result>', so nothing stays.
    local procedure Op(Which: Integer; Verb: Integer)
    var
        R1: Record "Permission Set";
        R2: Record "Permission";
        R3: Record "Integer";
        R4: Record "Printer";
        R5: Record "Code Coverage";
        R6: Record "Language Selection";
        R7: Record "Access Control";
        R8: Record "AllObjWithCaption";
        R9: Record "Key";
        R10: Record "Record Link";
        R11: Record "User Personalization";
        R12: Record "Chart";
        R13: Record "Page Data Personalization";
        R14: Record "Active Session";
        R15: Record "User";
        R16: Record "Entity Text";
        R17: Record "Table Metadata";
        R18: Record "CodeUnit Metadata";
        R19: Record "Page Metadata";
        R20: Record "Report Metadata";
        R21: Record "Event Subscription";
        R22: Record "Table Relations Metadata";
        R23: Record "Query Metadata";
        R24: Record "NAV App Installed App";
        R25: Record "Tenant Permission Set";
        R26: Record "Tenant Permission";
        R27: Record "Aggregate Permission Set";
        R28: Record "Tenant Web Service";
        R29: Record "Scheduled Task";
        R30: Record "All Profile";
        R31: Record "OData Edm Type";
        R32: Record "Media Resources";
        R33: Record "Tenant Media";
        R34: Record "Tenant License State";
        R35: Record "Object Options";
        R36: Record "NAV App Setting";
        R37: Record "Report Data Items";
        R38: Record "Object Access Intent Override";
        R39: Record "Feature Key";
        R40: Record "Tenant Report Layout";
        R41: Record "Tenant Report Layout Selection";
        R42: Record "Report Layout List";
        R43: Record "Privacy Notice";
        R44: Record "Privacy Notice Approval";
        R45: Record "Metadata Permission Set";
        R46: Record "Metadata Permission Set Rel.";
        R47: Record "Tenant Permission Set Rel.";
        R48: Record "Signup Context";
        R49: Record "XmlPort Metadata";
        R50: Record "Code Coverage Test Lookup";
        R51: Record "Code Coverage Tests Run";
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
            24:
                if Verb = 0 then
                    Result := Format(R24.IsEmpty())
                else
                    Result := Format(R24.FindFirst());
            25:
                if Verb = 0 then
                    Result := Format(R25.IsEmpty())
                else
                    Result := Format(R25.FindFirst());
            26:
                if Verb = 0 then
                    Result := Format(R26.IsEmpty())
                else
                    Result := Format(R26.FindFirst());
            27:
                if Verb = 0 then
                    Result := Format(R27.IsEmpty())
                else
                    Result := Format(R27.FindFirst());
            28:
                if Verb = 0 then
                    Result := Format(R28.IsEmpty())
                else
                    Result := Format(R28.FindFirst());
            29:
                if Verb = 0 then
                    Result := Format(R29.IsEmpty())
                else
                    Result := Format(R29.FindFirst());
            30:
                if Verb = 0 then
                    Result := Format(R30.IsEmpty())
                else
                    Result := Format(R30.FindFirst());
            31:
                if Verb = 0 then
                    Result := Format(R31.IsEmpty())
                else
                    Result := Format(R31.FindFirst());
            32:
                if Verb = 0 then
                    Result := Format(R32.IsEmpty())
                else
                    Result := Format(R32.FindFirst());
            33:
                if Verb = 0 then
                    Result := Format(R33.IsEmpty())
                else
                    Result := Format(R33.FindFirst());
            34:
                if Verb = 0 then
                    Result := Format(R34.IsEmpty())
                else
                    Result := Format(R34.FindFirst());
            35:
                if Verb = 0 then
                    Result := Format(R35.IsEmpty())
                else
                    Result := Format(R35.FindFirst());
            36:
                if Verb = 0 then
                    Result := Format(R36.IsEmpty())
                else
                    Result := Format(R36.FindFirst());
            37:
                if Verb = 0 then
                    Result := Format(R37.IsEmpty())
                else
                    Result := Format(R37.FindFirst());
            38:
                if Verb = 0 then
                    Result := Format(R38.IsEmpty())
                else
                    Result := Format(R38.FindFirst());
            39:
                if Verb = 0 then
                    Result := Format(R39.IsEmpty())
                else
                    Result := Format(R39.FindFirst());
            40:
                if Verb = 0 then
                    Result := Format(R40.IsEmpty())
                else
                    Result := Format(R40.FindFirst());
            41:
                if Verb = 0 then
                    Result := Format(R41.IsEmpty())
                else
                    Result := Format(R41.FindFirst());
            42:
                if Verb = 0 then
                    Result := Format(R42.IsEmpty())
                else
                    Result := Format(R42.FindFirst());
            43:
                if Verb = 0 then
                    Result := Format(R43.IsEmpty())
                else
                    Result := Format(R43.FindFirst());
            44:
                if Verb = 0 then
                    Result := Format(R44.IsEmpty())
                else
                    Result := Format(R44.FindFirst());
            45:
                if Verb = 0 then
                    Result := Format(R45.IsEmpty())
                else
                    Result := Format(R45.FindFirst());
            46:
                if Verb = 0 then
                    Result := Format(R46.IsEmpty())
                else
                    Result := Format(R46.FindFirst());
            47:
                if Verb = 0 then
                    Result := Format(R47.IsEmpty())
                else
                    Result := Format(R47.FindFirst());
            48:
                if Verb = 0 then
                    Result := Format(R48.IsEmpty())
                else
                    Result := Format(R48.FindFirst());
            49:
                if Verb = 0 then
                    Result := Format(R49.IsEmpty())
                else
                    Result := Format(R49.FindFirst());
            50:
                if Verb = 0 then
                    Result := Format(R50.IsEmpty())
                else
                    Result := Format(R50.FindFirst());
            51:
                if Verb = 0 then
                    Result := Format(R51.IsEmpty())
                else
                    Result := Format(R51.FindFirst());
        end;
        Error('LT SR ok %1', Result);
    end;
}
