// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); extensions and subscribers in ExtensionEventRowBaseKindsObjects.al; base objects in cross-app
//   fixture A (EpkXaObjects.al); extensions in cross-app fixture B (EpkXbObjects.al).
// Probe (al-runner issue 8557): the Event Subscription row of a subscriber to an event that an extension declares, over the kind of the base
//   object (nine page types, a table, a ProcessingOnly report) and the kind of the subscriber codeunit. The cells on master have a Card, List or
//   ListPart page and no SingleInstance subscriber. Every column but the package id is read.
//   Test name: EventRow_<base object>_<event>_<subscriber codeunit>_Active. ThreeApps: base object, extension and subscriber are in three apps;
//   without it the extension is in the app of the subscriber and only the base object is in another app.
// Results: predicted (each row names the base object and is active), not confirmed by BC yet.
// Not measured: a bound manual subscriber, both Skip flags true, a report with a layout, and the page types RoleCenter, ConfirmationDialog,
//   HeadlinePart, UserControlHost and API.
// BC versions: 27, 28, 29

codeunit 87335 "EVT EPK Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every column but the package id, or `none` when no row has the key.
    local procedure RowOf(SubscriberId: Integer; SubscriberFunction: Text): Text
    var
        EventSubscription: Record "Event Subscription";
    begin
        if not EventSubscription.Get(SubscriberId, SubscriberFunction) then
            exit('none');
        exit(StrSubstNo('Event Type=%1;Publisher Object Type=%2;Publisher Object ID=%3;Published Function=%4;Active=%5;Error Information=%6;Subscriber Instance=%7;Active Manual Instances=%8;Originating App Name=%9',
            EventSubscription."Event Type", EventSubscription."Publisher Object Type", EventSubscription."Publisher Object ID", EventSubscription."Published Function",
            EventSubscription.Active, EventSubscription."Error Information", EventSubscription."Subscriber Instance", EventSubscription."Active Manual Instances",
            EventSubscription."Originating App Name"));
    end;

    local procedure CountOf(SubscriberId: Integer): Integer
    var
        EventSubscription: Record "Event Subscription";
    begin
        EventSubscription.SetRange("Subscriber Codeunit ID", SubscriberId);
        exit(EventSubscription.Count());
    end;

    [Test]
    procedure EventRow_CardPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Card in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'CardPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79958;Published Function=OnEpkCardLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Card in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'CardPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79958;Published Function=OnEpkCardLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Card in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'CardPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79958;Published Function=OnEpkCardLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Card in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'CardPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79958;Published Function=OnEpkCardSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Card in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'CardPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79958;Published Function=OnEpkCardSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Card in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'CardPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79958;Published Function=OnEpkCardSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Document in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'DocumentPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkDocumentLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Document in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'DocumentPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkDocumentLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Document in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'DocumentPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkDocumentLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Document in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'DocumentPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkDocumentSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Document in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'DocumentPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkDocumentSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Document in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'DocumentPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkDocumentSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Worksheet in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'WorksheetPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkWorksheetLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Worksheet in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'WorksheetPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkWorksheetLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = Worksheet in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'WorksheetPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkWorksheetLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Worksheet in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'WorksheetPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkWorksheetSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Worksheet in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'WorksheetPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkWorksheetSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = Worksheet in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'WorksheetPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkWorksheetSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = List in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ListPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79961;Published Function=OnEpkListLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = List in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ListPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79961;Published Function=OnEpkListLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = List in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ListPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79961;Published Function=OnEpkListLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = List in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ListPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79961;Published Function=OnEpkListSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = List in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ListPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79961;Published Function=OnEpkListSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = List in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ListPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79961;Published Function=OnEpkListSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPartPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = ListPart in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ListPartPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79962;Published Function=OnEpkListPartLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPartPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = ListPart in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ListPartPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79962;Published Function=OnEpkListPartLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPartPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = ListPart in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ListPartPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79962;Published Function=OnEpkListPartLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPartPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = ListPart in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ListPartPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79962;Published Function=OnEpkListPartSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPartPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = ListPart in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ListPartPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79962;Published Function=OnEpkListPartSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPartPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = ListPart in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ListPartPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79962;Published Function=OnEpkListPartSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPlusPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = ListPlus in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ListPlusPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79963;Published Function=OnEpkListPlusLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPlusPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = ListPlus in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ListPlusPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79963;Published Function=OnEpkListPlusLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPlusPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = ListPlus in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ListPlusPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79963;Published Function=OnEpkListPlusLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPlusPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = ListPlus in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ListPlusPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79963;Published Function=OnEpkListPlusSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPlusPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = ListPlus in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ListPlusPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79963;Published Function=OnEpkListPlusSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPlusPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = ListPlus in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ListPlusPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79963;Published Function=OnEpkListPlusSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPartPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = CardPart in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'CardPartPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79964;Published Function=OnEpkCardPartLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPartPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = CardPart in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'CardPartPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79964;Published Function=OnEpkCardPartLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPartPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = CardPart in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'CardPartPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79964;Published Function=OnEpkCardPartLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPartPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = CardPart in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'CardPartPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79964;Published Function=OnEpkCardPartSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPartPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = CardPart in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'CardPartPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79964;Published Function=OnEpkCardPartSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_CardPartPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = CardPart in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'CardPartPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79964;Published Function=OnEpkCardPartSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_StandardDialogPage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = StandardDialog in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'StandardDialogPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79965;Published Function=OnEpkStandardDialogLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_StandardDialogPage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = StandardDialog in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'StandardDialogPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79965;Published Function=OnEpkStandardDialogLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_StandardDialogPage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = StandardDialog in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'StandardDialogPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79965;Published Function=OnEpkStandardDialogLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_StandardDialogPage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = StandardDialog in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'StandardDialogPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79965;Published Function=OnEpkStandardDialogSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_StandardDialogPage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = StandardDialog in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'StandardDialogPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79965;Published Function=OnEpkStandardDialogSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_StandardDialogPage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = StandardDialog in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'StandardDialogPageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79965;Published Function=OnEpkStandardDialogSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_NavigatePagePage_Local_Plain_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = NavigatePage in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'NavigatePagePageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79966;Published Function=OnEpkNavigatePageLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_NavigatePagePage_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = NavigatePage in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'NavigatePagePageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79966;Published Function=OnEpkNavigatePageLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_NavigatePagePage_Local_Manual_Active()
    // CLAIM: a local event of a page extension in the app of the subscriber, base page with PageType = NavigatePage in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'NavigatePagePageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79966;Published Function=OnEpkNavigatePageLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_NavigatePagePage_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = NavigatePage in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'NavigatePagePageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79966;Published Function=OnEpkNavigatePageSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_NavigatePagePage_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = NavigatePage in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'NavigatePagePageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79966;Published Function=OnEpkNavigatePageSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_NavigatePagePage_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension in the app of the subscriber, base page with PageType = NavigatePage in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'NavigatePagePageSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79966;Published Function=OnEpkNavigatePageSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Table_Local_Plain_Active()
    // CLAIM: a local event of a table extension in the app of the subscriber, base table in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'TableLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=79960;Published Function=OnEpkTableLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Table_Local_SingleInstance_Active()
    // CLAIM: a local event of a table extension in the app of the subscriber, base table in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'TableLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=79960;Published Function=OnEpkTableLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Table_Local_Manual_Active()
    // CLAIM: a local event of a table extension in the app of the subscriber, base table in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'TableLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=79960;Published Function=OnEpkTableLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Table_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a table extension in the app of the subscriber, base table in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'TableSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=79960;Published Function=OnEpkTableSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Table_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a table extension in the app of the subscriber, base table in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'TableSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=79960;Published Function=OnEpkTableSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Table_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a table extension in the app of the subscriber, base table in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'TableSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=79960;Published Function=OnEpkTableSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Report_Local_Plain_Active()
    // CLAIM: a local event of a report extension in the app of the subscriber, base report in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ReportLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkReportLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Report_Local_SingleInstance_Active()
    // CLAIM: a local event of a report extension in the app of the subscriber, base report in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ReportLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkReportLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Report_Local_Manual_Active()
    // CLAIM: a local event of a report extension in the app of the subscriber, base report in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ReportLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkReportLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Report_Public_Plain_Active()
    // CLAIM: a public event of a report extension in the app of the subscriber, base report in another app, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ReportPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkReportPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Report_Public_SingleInstance_Active()
    // CLAIM: a public event of a report extension in the app of the subscriber, base report in another app, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ReportPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkReportPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Report_Public_Manual_Active()
    // CLAIM: a public event of a report extension in the app of the subscriber, base report in another app, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ReportPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkReportPublic;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Local_Plain_Active()
    // CLAIM: a local event of a page extension, base page with PageType = Document, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'DocumentPageThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension, base page with PageType = Document, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'DocumentPageThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Local_Manual_Active()
    // CLAIM: a local event of a page extension, base page with PageType = Document, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'DocumentPageThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Public_Plain_Active()
    // CLAIM: a public event of a page extension, base page with PageType = Document, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'DocumentPageThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Public_SingleInstance_Active()
    // CLAIM: a public event of a page extension, base page with PageType = Document, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'DocumentPageThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Public_Manual_Active()
    // CLAIM: a public event of a page extension, base page with PageType = Document, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'DocumentPageThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentPublic;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension, base page with PageType = Document, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'DocumentPageThreeAppsSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension, base page with PageType = Document, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'DocumentPageThreeAppsSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_DocumentPageThreeApps_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension, base page with PageType = Document, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'DocumentPageThreeAppsSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79959;Published Function=OnEpkBDocumentSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Local_Plain_Active()
    // CLAIM: a local event of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'WorksheetPageThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Local_SingleInstance_Active()
    // CLAIM: a local event of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'WorksheetPageThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Local_Manual_Active()
    // CLAIM: a local event of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'WorksheetPageThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Public_Plain_Active()
    // CLAIM: a public event of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'WorksheetPageThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Public_SingleInstance_Active()
    // CLAIM: a public event of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'WorksheetPageThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Public_Manual_Active()
    // CLAIM: a public event of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'WorksheetPageThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetPublic;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Sender_Plain_Active()
    // CLAIM: a local event with IncludeSender of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'WorksheetPageThreeAppsSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Sender_SingleInstance_Active()
    // CLAIM: a local event with IncludeSender of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'WorksheetPageThreeAppsSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_WorksheetPageThreeApps_Sender_Manual_Active()
    // CLAIM: a local event with IncludeSender of a page extension, base page with PageType = Worksheet, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'WorksheetPageThreeAppsSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=79960;Published Function=OnEpkBWorksheetSender;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ReportThreeApps_Local_Plain_Active()
    // CLAIM: a local event of a report extension, base report, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ReportThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkBReportLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ReportThreeApps_Local_SingleInstance_Active()
    // CLAIM: a local event of a report extension, base report, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ReportThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkBReportLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ReportThreeApps_Local_Manual_Active()
    // CLAIM: a local event of a report extension, base report, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ReportThreeAppsLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkBReportLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ReportThreeApps_Public_Plain_Active()
    // CLAIM: a public event of a report extension, base report, extension and subscriber in three apps, a subscriber codeunit without properties: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Plain Subs", 'ReportThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkBReportPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ReportThreeApps_Public_SingleInstance_Active()
    // CLAIM: a public event of a report extension, base report, extension and subscriber in three apps, a subscriber codeunit with SingleInstance = true: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Single Subs", 'ReportThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkBReportPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ReportThreeApps_Public_Manual_Active()
    // CLAIM: a public event of a report extension, base report, extension and subscriber in three apps, a manual subscriber codeunit that is not bound: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT EPK Manual Subs", 'ReportThreeAppsPublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=79961;Published Function=OnEpkBReportPublic;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_AllSubscribers_OneRowEach()
    // CLAIM: the table holds one row for each subscriber procedure of the three subscriber codeunits.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Plain', Format(CountOf(Codeunit::"EVT EPK Plain Subs")));
        Observer.Observe('SingleInstance', Format(CountOf(Codeunit::"EVT EPK Single Subs")));
        Observer.Observe('Manual', Format(CountOf(Codeunit::"EVT EPK Manual Subs")));
        Observer.Expect('Plain', '30');
        Observer.Expect('SingleInstance', '30');
        Observer.Expect('Manual', '30');
        Observer.Verify();
    end;
}
