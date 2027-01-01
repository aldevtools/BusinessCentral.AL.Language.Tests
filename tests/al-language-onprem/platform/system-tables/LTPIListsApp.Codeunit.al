// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (69160, main app); objects below
// Probe: which platform (system) tables list the objects of an app. The corpus CI publishes a slim variant of the main app
// (same identity, fewer objects) and must keep the full app for a test that reads such a table. Measured on BC 27.5, 28.5 and
// 29.0 with two standalone apps of one identity: A with N objects (twice, to find what changes by itself) and B with N+k
// objects (tables, fields, keys, pages, actions, a report, a query, an xmlport, a permission set, an event subscriber, extensions,
// a profile, a control add-in, an API page, an RDLC layout). A table "lists the app" when its row count, its content or the rows
// of this app's id or package id differ between A and B, and not between the two A runs.
// Lists the app (all three versions unless noted), table id: 2000000004 Permission Set, 005 Permission, 028 Table Information,
// 038 AllObj, 041 Field, 058 AllObjWithCaption, 063 Key, 073 User Personalization (with a profile), 097 API Webhook Entity,
// 136 Table Metadata, 137 CodeUnit Metadata, 138 Page Metadata, 139 Report Metadata, 140 Event Subscription, 141 Table Relations
// Metadata, 142 Query Metadata, 143 Page Action, 167 Aggregate Permission Set, 169 NAV App Tenant Add-In (control add-in),
// 171 Page Table Field, 178 All Profile, 181 Media (profile or add-in), 192 Page Control Field, 193 Api Web Service, 202 All Control
// Fields, 203 Report Data Items, 207 Application Object Metadata, 208 Application Resource, 231 Report Layout Definition, 234
// Report Layout List, 250 Metadata Permission Set, 251 Metadata Permission, 254 Expanded Permission, 280 XmlPort Metadata and
// (BC 28 and later; the table does not exist on 27) 300 Database Index.
// Same rows in A and B: every other table that exists (about 140 per version), among them the tables of the session, the user,
// the company, the license, Date and Integer, the profiles of users, tenant media. Tables that change by themselves between two
// identical publishes (session and server rows, wait statistics, missing indexes, the build's package id in Published Application
// and Installed Application): not an app listing.
// Cannot be read, so unknown: 2000000020 Drive and 022 File (a file system listing), 043 License Permission (Count did not return),
// 040 License Information (Count raises a string length error), 172 Table Field Types (raises), the Agent tables 247 and 260 to
// 282 (raise "Agents are temporarily unavailable"). Obsoleted tables (072 074 075 100 101 102 104 150 151 155 156 160 161 176 186)
// cannot be opened.
// This codeunit pins, for the tables above that an own object can reach, that the table has a row for an object of this app.
// Not pinned here (only measured with the standalone apps, CI cannot show a table that does NOT list): the "same rows" list.
// Object ids 98880-98889. The Expect lines are what BC 27.5, 28.5 and 29.0 did, measured with the observe tool: every row exists.

table 98880 "LT PI Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; CustNo; Code[20]) { TableRelation = Customer."No."; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(NameKey; Name) { }
    }
}

page 98881 "LT PI Card"
{
    PageType = Card;
    SourceTable = "LT PI Src";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PIAction)
            {
                Caption = 'PI action';
                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 98882 "LT PI Api"
{
    PageType = API;
    APIPublisher = 'ltpi';
    APIGroup = 'probe';
    APIVersion = 'v1.0';
    EntityName = 'piEntity';
    EntitySetName = 'piEntities';
    SourceTable = "LT PI Src";
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { }
                field(name; Rec.Name) { }
            }
        }
    }
}

report 98883 "LT PI Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Src; "LT PI Src")
        {
            column(Id; Id) { }
        }
    }
}

query 98884 "LT PI Query"
{
    elements
    {
        dataitem(Src; "LT PI Src")
        {
            column(Id; Id) { }
        }
    }
}

xmlport 98885 "LT PI Xmlport"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Src; "LT PI Src")
            {
                fieldelement(Id; Src.Id) { }
            }
        }
    }
}

permissionset 98886 "LT PI PERM"
{
    Assignable = true;
    Permissions = tabledata "LT PI Src" = RIMD;
}

codeunit 98887 "LT PI Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnPI()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT PI Pub", 'OnPI', '', false, false)]
    local procedure HandlePI()
    begin
    end;
}

codeunit 98888 "LT PI Rows"
{
    procedure ByInt(TableId: Integer; FieldName: Text; Value: Integer): Boolean
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(TableId);
        FR := FieldByName(RR, FieldName);
        FR.SetRange(Value);
        exit(not RR.IsEmpty());
    end;

    procedure ByText(TableId: Integer; FieldName: Text; Value: Text): Boolean
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(TableId);
        FR := FieldByName(RR, FieldName);
        FR.SetRange(Value);
        exit(not RR.IsEmpty());
    end;

    procedure ByGuid(TableId: Integer; FieldName: Text; Value: Guid): Boolean
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(TableId);
        FR := FieldByName(RR, FieldName);
        FR.SetRange(Value);
        exit(not RR.IsEmpty());
    end;

    procedure TableExists(TableId: Integer): Boolean
    var
        Probe: Codeunit "LT PI Rows";
    begin
        exit(Probe.TryOpen(TableId));
    end;

    [TryFunction]
    procedure TryOpen(TableId: Integer)
    var
        RR: RecordRef;
    begin
        RR.Open(TableId);
    end;

    procedure OwnAppId(): Guid
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        exit(Info.Id());
    end;

    local procedure FieldByName(var RR: RecordRef; FieldName: Text): FieldRef
    var
        i: Integer;
    begin
        for i := 1 to RR.FieldCount() do
            if RR.FieldIndex(i).Name() = FieldName then
                exit(RR.FieldIndex(i));
        Error('Field %1 not found', FieldName);
    end;
}

codeunit 98889 "LT PI Lists App"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Rows: Codeunit "LT PI Rows";

    [Test]
    procedure ObjectListings_RowOfOwnObject()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('alltype_allobj', Format(Rows.ByInt(2000000038, 'Object ID', Database::"LT PI Src")));
        Observer.Observe('alltype_allobjwithcaption', Format(Rows.ByInt(2000000058, 'Object ID', Database::"LT PI Src")));
        Observer.Observe('table_metadata', Format(Rows.ByInt(2000000136, 'ID', Database::"LT PI Src")));
        Observer.Observe('codeunit_metadata', Format(Rows.ByInt(2000000137, 'ID', Codeunit::"LT PI Pub")));
        Observer.Observe('page_metadata', Format(Rows.ByInt(2000000138, 'ID', Page::"LT PI Card")));
        Observer.Observe('report_metadata', Format(Rows.ByInt(2000000139, 'ID', Report::"LT PI Report")));
        Observer.Observe('query_metadata', Format(Rows.ByInt(2000000142, 'ID', Query::"LT PI Query")));
        Observer.Observe('xmlport_metadata', Format(Rows.ByInt(2000000280, 'ID', Xmlport::"LT PI Xmlport")));
        Observer.Observe('application_object_metadata', Format(Rows.ByInt(2000000207, 'Object ID', Database::"LT PI Src")));
        Observer.Observe('table_information', Format(Rows.ByInt(2000000028, 'Table No.', Database::"LT PI Src")));
        Observer.Expect('alltype_allobj', 'Yes');
        Observer.Expect('alltype_allobjwithcaption', 'Yes');
        Observer.Expect('table_metadata', 'Yes');
        Observer.Expect('codeunit_metadata', 'Yes');
        Observer.Expect('page_metadata', 'Yes');
        Observer.Expect('report_metadata', 'Yes');
        Observer.Expect('query_metadata', 'Yes');
        Observer.Expect('xmlport_metadata', 'Yes');
        Observer.Expect('application_object_metadata', 'Yes');
        Observer.Expect('table_information', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FieldAndKeyListings_RowOfOwnTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('field', Format(Rows.ByInt(2000000041, 'TableNo', Database::"LT PI Src")));
        Observer.Observe('key', Format(Rows.ByInt(2000000063, 'TableNo', Database::"LT PI Src")));
        Observer.Observe('table_relations_metadata', Format(Rows.ByInt(2000000141, 'Table ID', Database::"LT PI Src")));
        Observer.Expect('field', 'Yes');
        Observer.Expect('key', 'Yes');
        Observer.Expect('table_relations_metadata', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PageListings_RowOfOwnPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('page_action', Format(Rows.ByInt(2000000143, 'Page ID', Page::"LT PI Card")));
        Observer.Observe('page_table_field', Format(Rows.ByInt(2000000171, 'Page ID', Page::"LT PI Card")));
        Observer.Observe('page_control_field', Format(Rows.ByInt(2000000192, 'PageNo', Page::"LT PI Card")));
        Observer.Observe('all_control_fields', Format(Rows.ByInt(2000000202, 'Object ID', Page::"LT PI Card")));
        Observer.Observe('api_webhook_entity', Format(Rows.ByInt(2000000097, 'Object ID', Page::"LT PI Api")));
        Observer.Observe('api_web_service', Format(Rows.ByInt(2000000193, 'Object ID', Page::"LT PI Api")));
        Observer.Expect('page_action', 'Yes');
        Observer.Expect('page_table_field', 'Yes');
        Observer.Expect('page_control_field', 'Yes');
        Observer.Expect('all_control_fields', 'Yes');
        Observer.Expect('api_webhook_entity', 'Yes');
        Observer.Expect('api_web_service', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ReportAndEventListings_RowOfOwnObject()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('report_data_items', Format(Rows.ByInt(2000000203, 'Report ID', Report::"LT PI Report")));
        Observer.Observe('event_subscription', Format(Rows.ByInt(2000000140, 'Subscriber Codeunit ID', Codeunit::"LT PI Pub")));
        Observer.Expect('report_data_items', 'Yes');
        Observer.Expect('event_subscription', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PermissionListings_RowOfOwnPermissionSet()
    var
        Observer: Codeunit "Probe Observer";
        AppId: Guid;
    begin
        AppId := Rows.OwnAppId();
        Observer.Observe('permission_set', Format(Rows.ByText(2000000004, 'Role ID', 'LT PI PERM')));
        Observer.Observe('permission', Format(Rows.ByText(2000000005, 'Role ID', 'LT PI PERM')));
        Observer.Observe('aggregate_permission_set', Format(Rows.ByGuid(2000000167, 'App ID', AppId)));
        Observer.Observe('metadata_permission_set', Format(Rows.ByGuid(2000000250, 'App ID', AppId)));
        Observer.Observe('metadata_permission', Format(Rows.ByGuid(2000000251, 'App ID', AppId)));
        Observer.Observe('expanded_permission', Format(Rows.ByGuid(2000000254, 'App ID', AppId)));
        Observer.Expect('permission_set', 'Yes');
        Observer.Expect('permission', 'Yes');
        Observer.Expect('aggregate_permission_set', 'Yes');
        Observer.Expect('metadata_permission_set', 'Yes');
        Observer.Expect('metadata_permission', 'Yes');
        Observer.Expect('expanded_permission', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure IndexListing_RowOfOwnApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('table_exists', Format(Rows.TableExists(2000000300)));
#if BC28PLUS
        Observer.Observe('database_index', Format(Rows.ByGuid(2000000300, 'Source App ID', Rows.OwnAppId())));
#endif
#if BC28PLUS
        Observer.Expect('table_exists', 'Yes');
        Observer.Expect('database_index', 'Yes');
#else
        Observer.Expect('table_exists', 'No');
#endif
        Observer.Verify();
    end;
}
