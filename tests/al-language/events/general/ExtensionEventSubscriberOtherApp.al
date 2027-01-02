// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A table 85161, page 85162 and extensions 85163, 85164; cross-app fixture B extensions
//   85177, 85178; Base Application table Item Journal Line and page Error Messages; subscribers 80092, 80093 here
// Probe (al-runner issues 8557 and 11631): the Event Subscription row of a subscriber that is in ANOTHER app than the extension that declares the
//   event. The cells of codeunit 61509 "LT EER Rows" all have the extension and the subscriber in one app. Every column but the package id is read.
//   Test name: EventRow_<where the event is>_<event and subscriber>_<outcome>.
//   XaTable: a table and its table extension in cross-app fixture A.
//   XaPage: a page and its page extension in cross-app fixture A.
//   XbTable: a table extension in cross-app fixture B of a table in fixture A.
//   XbPage: a page extension in cross-app fixture B of a page in fixture A.
//   BaseTable: Base Application table Item Journal Line and its table extension in the same app.
//   BasePage: Base Application page Error Messages and its page extension in the same app.
// Results: predicted from the rows of codeunit 61509, not confirmed by BC yet.
// Not measured: a report extension, a SingleInstance subscriber, a bound manual subscriber, and a read of the whole table.
// BC versions: 27, 28, 29

codeunit 80092 "EVT ESX Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxLocal', '', false, false)]
    local procedure XaTableLocalAllParams(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxLocal', '', false, false)]
    local procedure XaTableLocalFewerParams(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxLocal', '', false, false)]
    local procedure XaTableLocalNoParams()
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxInternal', '', false, false)]
    local procedure XaTableInternal(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxPublic', '', false, false)]
    local procedure XaTablePublic(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxSender', '', false, false)]
    local procedure XaTableSender(var Sender: Record "XA ESX Rec"; Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxBusiness', '', false, false)]
    local procedure XaTableBusiness(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxLocal', '', true, true)]
    local procedure XaTableSkipFlags(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA ESX Card", 'OnEsxCardLocal', '', false, false)]
    local procedure XaPageLocal(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA ESX Card", 'OnEsxCardInternal', '', false, false)]
    local procedure XaPageInternal(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA ESX Card", 'OnEsxCardPublic', '', false, false)]
    local procedure XaPagePublic(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxOtherExtLocal', '', false, false)]
    local procedure XbTableLocal(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA ESX Card", 'OnEsxCardOtherExtLocal', '', false, false)]
    local procedure XbPageLocal(Id: Integer; Txt: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnValidateCapUnitofMeasureCodeOnBeforeRoutingCostPerUnit', '', false, false)]
    local procedure BaseTableLocalAllParams(var ItemJournalLine: Record "Item Journal Line"; var ProdOrderRoutingLine: Record "Prod. Order Routing Line"; var IsHandled: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnValidateCapUnitofMeasureCodeOnBeforeRoutingCostPerUnit', '', false, false)]
    local procedure BaseTableLocalFewerParams(var ItemJournalLine: Record "Item Journal Line"; var ProdOrderRoutingLine: Record "Prod. Order Routing Line")
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"Error Messages", 'OnOpenRelatedRecord', '', false, false)]
    local procedure BasePageLocalAllParams(ErrorMessage: Record "Error Message"; var IsHandled: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"Error Messages", 'OnOpenRelatedRecord', '', false, false)]
    local procedure BasePageLocalFewerParams(ErrorMessage: Record "Error Message")
    begin
    end;
}

codeunit 80093 "EVT ESX Manual Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"XA ESX Rec", 'OnEsxLocal', '', false, false)]
    local procedure XaTableManual(Id: Integer; Txt: Text)
    begin
    end;
}

codeunit 80094 "EVT ESX Row Tests"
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
    procedure EventRow_XaTable_Local_AllParams_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a local event, subscriber with all parameters, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableLocalAllParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Local_FewerParams_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a local event, subscriber without the last parameter, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableLocalFewerParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Local_NoParams_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a local event, subscriber without parameters, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableLocalNoParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Internal_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, an internal event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableInternal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxInternal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Public_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a public event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTablePublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Sender_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a local event with IncludeSender, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableSender'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxSender;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Business_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a business event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableBusiness'));
        Observer.Expect('row', 'Event Type=Business;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxBusiness;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_SkipFlags_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a local event, subscriber with both Skip arguments true, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaTableSkipFlags'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaTable_Manual_Active()
    // CLAIM: a table and its table extension in cross-app fixture A, a local event, manual subscriber that is not bound, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Manual Subscriber", 'XaTableManual'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxLocal;Active=Yes;Error Information=;Subscriber Instance=Manual;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaPage_Local_Active()
    // CLAIM: a page and its page extension in cross-app fixture A, a local event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=85162;Published Function=OnEsxCardLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaPage_Internal_Active()
    // CLAIM: a page and its page extension in cross-app fixture A, an internal event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaPageInternal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=85162;Published Function=OnEsxCardInternal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XaPage_Public_Active()
    // CLAIM: a page and its page extension in cross-app fixture A, a public event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XaPagePublic'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=85162;Published Function=OnEsxCardPublic;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XbTable_Local_Active()
    // CLAIM: a table extension in cross-app fixture B of a table in fixture A, a local event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XbTableLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=85161;Published Function=OnEsxOtherExtLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_XbPage_Local_Active()
    // CLAIM: a page extension in cross-app fixture B of a page in fixture A, a local event, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'XbPageLocal'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=85162;Published Function=OnEsxCardOtherExtLocal;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_BaseTable_Local_AllParams_Active()
    // CLAIM: Base Application table Item Journal Line and its table extension in the same app, a local event, subscriber with all parameters, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'BaseTableLocalAllParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=83;Published Function=OnValidateCapUnitofMeasureCodeOnBeforeRoutingCostPerUnit;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_BaseTable_Local_FewerParams_Active()
    // CLAIM: Base Application table Item Journal Line and its table extension in the same app, a local event, subscriber without the last parameter, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'BaseTableLocalFewerParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Table;Publisher Object ID=83;Published Function=OnValidateCapUnitofMeasureCodeOnBeforeRoutingCostPerUnit;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_BasePage_Local_AllParams_Active()
    // CLAIM: Base Application page Error Messages and its page extension in the same app, a local event, subscriber with all parameters, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'BasePageLocalAllParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=700;Published Function=OnOpenRelatedRecord;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_BasePage_Local_FewerParams_Active()
    // CLAIM: Base Application page Error Messages and its page extension in the same app, a local event, subscriber without the last parameter, subscriber in another app: the row names the base object and is active, without error information.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('row', RowOf(Codeunit::"EVT ESX Subscribers", 'BasePageLocalFewerParams'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Page;Publisher Object ID=700;Published Function=OnOpenRelatedRecord;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic;Active Manual Instances=0;Originating App Name=AL Language Coverage Tests');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_AllSubscribers_OneRowEach()
    // CLAIM: the table holds one row for each subscriber procedure whose event an extension in another app declares.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('automatic', Format(CountOf(Codeunit::"EVT ESX Subscribers")));
        Observer.Observe('manual', Format(CountOf(Codeunit::"EVT ESX Manual Subscriber")));
        Observer.Expect('automatic', '17');
        Observer.Expect('manual', '1');
        Observer.Verify();
    end;
}
