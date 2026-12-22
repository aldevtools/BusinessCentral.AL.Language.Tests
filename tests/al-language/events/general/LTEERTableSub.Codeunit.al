// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained table 61500, page 61501, report 61502, extensions 61500-61503,
//   subscribers 61503-61508, test codeunit 61509; tableextension 67870 and subscriber codeunit 67871 (al-runner 8557, below);
//   pageextensions 67872-67873 and subscriber codeunits 67874-67875 (al-runner 8557, page extensions of pages of other apps, below)
// Probe (outside issue al-runner 8060): the Event Subscription row of a subscriber to an event that a table, page or report
// extension declares, bound to the base object (ObjectType::Table / Page / Report). Every column is read: Event Type, Publisher
// Object Type and ID, Published Function, Active, Error Information, Subscriber Instance; and how many rows a filter on the
// subscriber codeunit alone counts. Cells: integration event of a table extension (same app), of a page extension (same app),
// of a report extension (same app); a business event and an IncludeSender integration event of a table extension; a manual
// subscriber; SkipOnMissingLicense/SkipOnMissingPermission true; a table extension of a System Application table (another app).
// Values: what BC 27.5, 28.5 and 29.0 produced (identical on all three).
// Added (al-runner 8557): EER_CustomerExt_* - the five access shapes of an event that a table extension of a Base Application table (Customer)
//   declares: local, internal, public, internal with IncludeSender, local with IncludeSender; the row of a Static-Automatic subscriber in the
//   same app. Values of these tests: BC 28.5 (28.5.54976.59776); 27.5 and 29.0 by CI. Not pinned here: a subscriber in another app than the
//   extension, Manual or SingleInstance subscribers of these events, BusinessEvent on Customer, the whole-table read.
// Added (al-runner 8557): EER_CardExt_* and EER_LinesExt_* - an integration event (local, internal, public) that a page extension of a page of
//   ANOTHER app declares: the Base Application page Customer Card and the System Application page Retention Policy Setup Lines; the row of a
//   Static-Automatic subscriber in the same app as the extension. Values of these tests: BC 28.5 (28.5.54976.59776); 27.5 and 29.0 by CI.
//   Not pinned here: IncludeSender or BusinessEvent on these page extensions, Manual or SingleInstance subscribers, a subscriber in a third app.
// BC versions: 27, 28, 29

table 61500 "LT EER Rec"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 61501 "LT EER Card"
{
    PageType = Card;
    SourceTable = "LT EER Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}

report 61502 "LT EER Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(I; Integer) { }
    }
}

tableextension 61500 "LT EER Rec Ext" extends "LT EER Rec"
{
    [IntegrationEvent(false, false)]
    local procedure OnTableExtIntegration(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnTableExtSender(Id: Integer)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnTableExtBusiness(Id: Integer)
    begin
    end;
}

pageextension 61501 "LT EER Card Ext" extends "LT EER Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnPageExtIntegration(Id: Integer)
    begin
    end;
}

reportextension 61502 "LT EER Report Ext" extends "LT EER Report"
{
    [IntegrationEvent(false, false)]
    local procedure OnReportExtIntegration(Id: Integer)
    begin
    end;
}

// A table extension of a System Application table: the base table is in another app (the reporter's shape).
tableextension 61503 "LT EER Ret Pol Ext" extends "Retention Policy Setup"
{
    [IntegrationEvent(false, false)]
    local procedure OnOtherAppTableExtIntegration(Id: Integer)
    begin
    end;
}

codeunit 61503 "LT EER Table Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT EER Rec", 'OnTableExtIntegration', '', false, false)]
    local procedure OnTableExtIntegrationSub(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT EER Rec", 'OnTableExtSender', '', false, false)]
    local procedure OnTableExtSenderSub(var Sender: Record "LT EER Rec"; Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT EER Rec", 'OnTableExtBusiness', '', false, false)]
    local procedure OnTableExtBusinessSub(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT EER Rec", 'OnTableExtIntegration', '', true, true)]
    local procedure OnTableExtSkipFlagsSub(Id: Integer)
    begin
    end;
}

codeunit 61504 "LT EER Page Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"LT EER Card", 'OnPageExtIntegration', '', false, false)]
    local procedure OnPageExtIntegrationSub(Id: Integer)
    begin
    end;
}

codeunit 61505 "LT EER Report Sub"
{
    [EventSubscriber(ObjectType::Report, Report::"LT EER Report", 'OnReportExtIntegration', '', false, false)]
    local procedure OnReportExtIntegrationSub(Id: Integer)
    begin
    end;
}

codeunit 61506 "LT EER Manual Sub"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT EER Rec", 'OnTableExtIntegration', '', false, false)]
    local procedure OnTableExtIntegrationManual(Id: Integer)
    begin
    end;
}

codeunit 61507 "LT EER Other App Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"Retention Policy Setup", 'OnOtherAppTableExtIntegration', '', false, false)]
    local procedure OnOtherAppTableExtIntegrationSub(Id: Integer)
    begin
    end;
}

// local object: tableextension of Customer; the events it declares are the definition under test (standing rule 2). Nothing raises these events.
// al-runner 8557: a table extension of a Base Application table with one event per access shape.
tableextension 67870 "LT EER Customer Ext" extends Customer
{
    [IntegrationEvent(false, false)]
    local procedure OnCustExtLocal()
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnCustExtInternal()
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCustExtPublic()
    begin
    end;

    [IntegrationEvent(true, false)]
    internal procedure OnCustExtInternalSender()
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnCustExtLocalSender()
    begin
    end;
}

// local object: the subscribers whose Event Subscription rows are read (standing rule 2).
codeunit 67871 "LT EER Customer Sub"
{
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnCustExtLocal', '', false, false)]
    local procedure OnCustExtLocalSub()
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnCustExtInternal', '', false, false)]
    local procedure OnCustExtInternalSub()
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnCustExtPublic', '', false, false)]
    local procedure OnCustExtPublicSub()
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnCustExtInternalSender', '', false, false)]
    local procedure OnCustExtInternalSenderSub(var Sender: Record Customer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnCustExtLocalSender', '', false, false)]
    local procedure OnCustExtLocalSenderSub(var Sender: Record Customer)
    begin
    end;
}

// local object: pageextension of the Base Application page Customer Card; the events it declares are the definition under test (standing rule 2). Nothing raises these events.
// al-runner 8557: a page extension of a page of another app, one event per access shape.
pageextension 67872 "LT EER Cust Card Ext" extends "Customer Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnCardExtLocal()
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnCardExtInternal()
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCardExtPublic()
    begin
    end;
}

// local object: pageextension of the System Application page Retention Policy Setup Lines (the reporter's shape); same events as above.
pageextension 67873 "LT EER Ret Lines Ext" extends "Retention Policy Setup Lines"
{
    [IntegrationEvent(false, false)]
    local procedure OnLinesExtLocal()
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnLinesExtInternal()
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnLinesExtPublic()
    begin
    end;
}

// local object: the subscribers whose Event Subscription rows are read (standing rule 2).
codeunit 67874 "LT EER Card Ext Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"Customer Card", 'OnCardExtLocal', '', false, false)]
    local procedure OnCardExtLocalSub()
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Card", 'OnCardExtInternal', '', false, false)]
    local procedure OnCardExtInternalSub()
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Card", 'OnCardExtPublic', '', false, false)]
    local procedure OnCardExtPublicSub()
    begin
    end;
}

// local object: the subscribers whose Event Subscription rows are read (standing rule 2).
codeunit 67875 "LT EER Lines Ext Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"Retention Policy Setup Lines", 'OnLinesExtLocal', '', false, false)]
    local procedure OnLinesExtLocalSub()
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"Retention Policy Setup Lines", 'OnLinesExtInternal', '', false, false)]
    local procedure OnLinesExtInternalSub()
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"Retention Policy Setup Lines", 'OnLinesExtPublic', '', false, false)]
    local procedure OnLinesExtPublicSub()
    begin
    end;
}

codeunit 61509 "LT EER Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every column but the package id, or `none` when no row has the key.
    local procedure Dump(SubscriberId: Integer; Fn: Text): Text
    var
        E: Record "Event Subscription";
    begin
        if not E.Get(SubscriberId, Fn) then
            exit('none');
        exit(StrSubstNo('Event Type=%1;Publisher Object Type=%2;Publisher Object ID=%3;Published Function=%4;Active=%5;Error Information=%6;Subscriber Instance=%7;Active Manual Instances=%8;Originating App Name=%9',
            E."Event Type", E."Publisher Object Type", E."Publisher Object ID", E."Published Function", E.Active, E."Error Information",
            E."Subscriber Instance", E."Active Manual Instances", E."Originating App Name"));
    end;

    local procedure CountOf(SubscriberId: Integer): Integer
    var
        E: Record "Event Subscription";
    begin
        E.SetRange("Subscriber Codeunit ID", SubscriberId);
        exit(E.Count());
    end;

    [Test]
    procedure EER_TableExtIntegration_SameApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Table Sub", 'OnTableExtIntegrationSub'));
        Observer.Observe('count', Format(CountOf(Codeunit::"LT EER Table Sub")));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=61500;Published Function=OnTableExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('count', '4');
        Observer.Verify();
    end;

    [Test]
    procedure EER_TableExtSender_SameApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Table Sub", 'OnTableExtSenderSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=61500;Published Function=OnTableExtSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EER_TableExtBusiness_SameApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Table Sub", 'OnTableExtBusinessSub'));
        Observer.Expect('row', 'Event Type=Business;Publisher Object Type=Table;Publisher Object ID=61500;Published Function=OnTableExtBusiness;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EER_TableExtSkipFlags_SameApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Table Sub", 'OnTableExtSkipFlagsSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=61500;Published Function=OnTableExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EER_PageExtIntegration_SameApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Page Sub", 'OnPageExtIntegrationSub'));
        Observer.Observe('count', Format(CountOf(Codeunit::"LT EER Page Sub")));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=61501;Published Function=OnPageExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure EER_ReportExtIntegration_SameApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Report Sub", 'OnReportExtIntegrationSub'));
        Observer.Observe('count', Format(CountOf(Codeunit::"LT EER Report Sub")));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=61502;Published Function=OnReportExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure EER_TableExtIntegration_ManualSubscriber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Manual Sub", 'OnTableExtIntegrationManual'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=61500;Published Function=OnTableExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EER_TableExtIntegration_BaseTableInOtherApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', Dump(Codeunit::"LT EER Other App Sub", 'OnOtherAppTableExtIntegrationSub'));
        Observer.Observe('count', Format(CountOf(Codeunit::"LT EER Other App Sub")));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=3901;Published Function=OnOtherAppTableExtIntegration;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure EER_InactiveAndErrorFilters()
    var
        E: Record "Event Subscription";
        Observer: Codeunit "Probe Observer";
    begin
        E.SetRange("Subscriber Codeunit ID", Codeunit::"LT EER Table Sub", Codeunit::"LT EER Other App Sub");
        E.SetRange(Active, false);
        Observer.Observe('inactive', Format(E.Count()));
        E.SetRange(Active);
        E.SetFilter("Error Information", '<>%1', '');
        Observer.Observe('withError', Format(E.Count()));
        Observer.Expect('inactive', '0');
        Observer.Expect('withError', '0');
        Observer.Verify();
    end;

    // The columns BC 28.5.54976.59776 gave for the rows of the Static-Automatic subscribers of the events of "LT EER Customer Ext"
    // (every column but the package id and the app name), or `none` when no row has the key.
    local procedure DumpCustomerRow(SubscriberId: Integer; Fn: Text): Text
    var
        E: Record "Event Subscription";
    begin
        if not E.Get(SubscriberId, Fn) then
            exit('none');
        exit(StrSubstNo('Event Type=%1;Publisher Object Type=%2;Publisher Object ID=%3;Published Function=%4;Active=%5;Number of Calls=%6;Subscriber Instance=%7;Active Manual Instances=%8;Error Information=%9',
            E."Event Type", E."Publisher Object Type", E."Publisher Object ID", E."Published Function", E.Active, E."Number of Calls",
            E."Subscriber Instance", E."Active Manual Instances", E."Error Information"));
    end;

    [Test]
    procedure EER_CustomerExt_LocalEvent_SameApp()
    // CLAIM: a local integration event of a table extension of Customer gives one active Static-Automatic row whose publisher is table 18.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Customer Sub", 'OnCustExtLocalSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=18;Published Function=OnCustExtLocal;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CustomerExt_InternalEvent_SameApp()
    // CLAIM: an internal integration event of a table extension of Customer gives the same row as a local one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Customer Sub", 'OnCustExtInternalSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=18;Published Function=OnCustExtInternal;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CustomerExt_PublicEvent_SameApp()
    // CLAIM: a public integration event of a table extension of Customer gives the same row as a local one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Customer Sub", 'OnCustExtPublicSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=18;Published Function=OnCustExtPublic;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CustomerExt_InternalSenderEvent_SameApp()
    // CLAIM: an internal integration event with IncludeSender gives the same row as one without it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Customer Sub", 'OnCustExtInternalSenderSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=18;Published Function=OnCustExtInternalSender;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CustomerExt_LocalSenderEvent_SameApp()
    // CLAIM: a local integration event with IncludeSender gives the same row as one without it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Customer Sub", 'OnCustExtLocalSenderSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=18;Published Function=OnCustExtLocalSender;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CustomerExt_FiveEvents_OneRowEach()
    // CLAIM: the five events of the extension give exactly five rows for the subscriber codeunit, none of them inactive.
    var
        E: Record "Event Subscription";
        Observer: Codeunit "Probe Observer";
    begin
        E.SetRange("Subscriber Codeunit ID", Codeunit::"LT EER Customer Sub");
        Observer.Observe('count', Format(E.Count()));
        E.SetRange(Active, false);
        Observer.Observe('inactive', Format(E.Count()));
        Observer.Expect('count', '5');
        Observer.Expect('inactive', '0');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CardExt_LocalEvent_BaseAppPage()
    // CLAIM: a local integration event of a page extension of a Base Application page gives the row of a Static-Automatic subscriber in the same app, with the base page as publisher.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Card Ext Sub", 'OnCardExtLocalSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=21;Published Function=OnCardExtLocal;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CardExt_InternalEvent_BaseAppPage()
    // CLAIM: an internal integration event of such a page extension gives the same row as a local one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Card Ext Sub", 'OnCardExtInternalSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=21;Published Function=OnCardExtInternal;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_CardExt_PublicEvent_BaseAppPage()
    // CLAIM: a public integration event of such a page extension gives the same row as a local one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Card Ext Sub", 'OnCardExtPublicSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=21;Published Function=OnCardExtPublic;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_LinesExt_LocalEvent_SystemAppPage()
    // CLAIM: a local integration event of a page extension of a System Application page gives the same kind of row, with that base page as publisher.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Lines Ext Sub", 'OnLinesExtLocalSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=3902;Published Function=OnLinesExtLocal;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_LinesExt_InternalEvent_SystemAppPage()
    // CLAIM: an internal integration event of a page extension of a System Application page gives the same row as a local one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Lines Ext Sub", 'OnLinesExtInternalSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=3902;Published Function=OnLinesExtInternal;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_LinesExt_PublicEvent_SystemAppPage()
    // CLAIM: a public integration event of a page extension of a System Application page gives the same row as a local one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', DumpCustomerRow(Codeunit::"LT EER Lines Ext Sub", 'OnLinesExtPublicSub'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=3902;Published Function=OnLinesExtPublic;Active=Yes;Number of Calls=0;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Error Information=');
        Observer.Verify();
    end;

    [Test]
    procedure EER_PageExt_OtherAppPages_OneRowPerEvent()
    // CLAIM: each of the two page extensions gives exactly three rows for its subscriber codeunit, none of them inactive.
    var
        E: Record "Event Subscription";
        Observer: Codeunit "Probe Observer";
    begin
        E.SetRange("Subscriber Codeunit ID", Codeunit::"LT EER Card Ext Sub");
        Observer.Observe('card count', Format(E.Count()));
        E.SetRange(Active, false);
        Observer.Observe('card inactive', Format(E.Count()));
        E.SetRange(Active);
        E.SetRange("Subscriber Codeunit ID", Codeunit::"LT EER Lines Ext Sub");
        Observer.Observe('lines count', Format(E.Count()));
        E.SetRange(Active, false);
        Observer.Observe('lines inactive', Format(E.Count()));
        Observer.Expect('card count', '3');
        Observer.Expect('card inactive', '0');
        Observer.Expect('lines count', '3');
        Observer.Expect('lines inactive', '0');
        Observer.Verify();
    end;
}
