// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A table 54074 and pages 54078, 54100 and 54101; cross-app fixture B (the extension
//   app, which names cross-app fixture C as friend) pages, page extensions, table extensions and own subscribers; cross-app fixture C subscribers
// Probe (al-runner issue 8557): does an event declared in an extension object fire its subscriber, and what is the subscriber's Event Subscription row?
//   Events: local, internal, public and protected, each with IncludeSender false and true. Page types: Card, List, ListPart. Subscriber app: the
//   extension's app (B), its friend (C), a third app (this app). Each cell reads `fired` or `silent` and every column of the row but the package id.
//   Base page of each cell, in B (the extension's app) or in A (another app):
//     Card: own app subscriber on a page of B; friend and third on a page of A.
//     List: own app on A and on B; friend and third on B.
//     ListPart: own app on A and on B; friend on A; third on B.
//   Table: protected events of a table extension in B of a table in A, and the eight events of a table extension in B of Base Application table
//   Item Journal Line (friend and third app subscribers).
//   Second round (own app subscribers on pages of B, events local with IncludeSender and public without): page types RoleCenter,
//   ConfirmationDialog and HeadlinePart with a plain, a SingleInstance and a manual subscriber codeunit (bound and unbound); page
//   types Document and ListPart with the Skip flags (true,false), (false,true), (true,true) and a plain and a SingleInstance
//   subscriber codeunit; a subscriber that writes ObjectType::Codeunit with a Report:: constant.
// Results: observed on BC 28.5 in runs of standalone copies of these objects. The second round's copy held all of them in one app.
// Report extensions, business events, and SingleInstance and manual subscribers on Card, List and table publishers are in
// ExtensionEventRowMatrix.al (codeunit 60355). Not measured: a subscriber with fewer parameters.
// BC versions: 27, 28, 29

codeunit 60354 "EVT EVR Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    // `fired` or `silent`, then every column of the row but the package id, or `none` when no row has the key.
    local procedure CellOf(SubscriberId: Integer; SubscriberFunction: Text; Tag: Text; Log: Text): Text
    var
        EventSubscription: Record "Event Subscription";
        Fired: Text;
    begin
        Fired := 'silent';
        if ('|' + Log).Contains('|' + Tag + '|') then
            Fired := 'fired';
        if not EventSubscription.Get(SubscriberId, SubscriberFunction) then
            exit(StrSubstNo('%1,none;', Fired));
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6,%7,%8,%9,%10;', Fired,
            EventSubscription."Event Type", EventSubscription."Publisher Object Type", EventSubscription."Publisher Object ID", EventSubscription."Published Function",
            EventSubscription.Active, EventSubscription."Error Information", EventSubscription."Subscriber Instance", EventSubscription."Active Manual Instances",
            EventSubscription."Originating App Name"));
    end;

    local procedure PageCells(SubscriberId: Integer; Kind: Text; App: Text; Log: Text): Text
    var
        Events: List of [Text];
        Name: Text;
        Result: Text;
    begin
        Events.AddRange('OnLocal', 'OnLocalSender', 'OnInternal', 'OnInternalSender', 'OnPublic', 'OnPublicSender', 'OnProtected', 'OnProtectedSender');
        foreach Name in Events do
            Result += CellOf(SubscriberId, Kind + '_' + Name, App + Kind + '_' + Name, Log);
        exit(Result);
    end;

    local procedure TableCells(SubscriberId: Integer; App: Text; Log: Text): Text
    begin
        exit(CellOf(SubscriberId, 'Rec_OnProtected', App + 'Rec_OnProtected', Log) + CellOf(SubscriberId, 'Rec_OnProtectedSender', App + 'Rec_OnProtectedSender', Log));
    end;

    local procedure JnlCells(SubscriberId: Integer; App: Text; Log: Text): Text
    var
        Events: List of [Text];
        Name: Text;
        Result: Text;
    begin
        Events.AddRange('OnXbEvrLocal', 'OnXbEvrLocalSender', 'OnXbEvrInternal', 'OnXbEvrInternalSender', 'OnXbEvrPublic', 'OnXbEvrPublicSender', 'OnXbEvrProtected', 'OnXbEvrProtectedSender');
        foreach Name in Events do
            Result += CellOf(SubscriberId, 'Jnl_' + Name, App + 'Jnl_' + Name, Log);
        exit(Result);
    end;

    local procedure CountOf(SubscriberId: Integer): Integer
    var
        EventSubscription: Record "Event Subscription";
    begin
        EventSubscription.SetRange("Subscriber Codeunit ID", SubscriberId);
        exit(EventSubscription.Count());
    end;

    [Test]
    procedure EventRow_Card_OwnApp_EightEventsActive()
    // CLAIM: every event of a page extension on a card page fires the subscriber in the extension's own app and lists it as an active row of the base page; the base page is in the same app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR Card";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XB EVR Own Subscribers", 'Card', '', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54082,OnLocal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnInternal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnProtected,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54082,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Card_ThirdApp_EightEventsActive()
    // CLAIM: every event of a page extension on a card page fires a third app's subscriber and lists it as an active row of the base page; the base page is in another app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XA EVR Card";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"EVT EVR Third Subscribers", 'Card', 'third.', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54078,OnLocal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnLocalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnInternal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnInternalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnPublic,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnPublicSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnProtected,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54078,OnProtectedSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Card_FriendApp_EightEventsActive()
    // CLAIM: every event of a page extension on a card page fires the friend app's subscriber and lists it as an active row of the base page; the base page is in another app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XA EVR Card";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XC EVR Friend Subscribers", 'Card', 'friend.', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54078,OnLocal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnInternal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnPublic,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnProtected,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54078,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp C;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_List_OwnApp_EightEventsActive()
    // CLAIM: every event of a page extension on a list page fires the subscriber in the extension's own app and lists it as an active row of the base page; the base page is in another app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XA EVR List";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XB EVR Own Subscribers", 'List', '', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54100,OnLocal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnInternal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnProtected,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54100,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_List_OwnAppOwnBase_EightEventsActive()
    // CLAIM: every event of a page extension on a list page fires the subscriber in the extension's own app and lists it as an active row of the base page; the base page is in the same app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR List";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XB EVR Own Base Subscribers", 'OwnList', '', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54083,OnLocal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnInternal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnProtected,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54083,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_List_ThirdApp_EightEventsActive()
    // CLAIM: every event of a page extension on a list page fires a third app's subscriber and lists it as an active row of the base page; the base page is in the extension's app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR List";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"EVT EVR Third Subscribers", 'List', 'third.', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54083,OnLocal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnLocalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnInternal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnInternalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnPublic,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnPublicSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnProtected,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54083,OnProtectedSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_List_FriendApp_EightEventsActive()
    // CLAIM: every event of a page extension on a list page fires the friend app's subscriber and lists it as an active row of the base page; the base page is in the extension's app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR List";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XC EVR Friend Subscribers", 'List', 'friend.', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54083,OnLocal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnInternal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnPublic,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnProtected,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54083,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp C;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPart_OwnApp_EightEventsActive()
    // CLAIM: every event of a page extension on a list part fires the subscriber in the extension's own app and lists it as an active row of the base page; the base page is in another app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XA EVR Part";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XB EVR Own Subscribers", 'Part', '', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54101,OnLocal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnInternal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnProtected,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54101,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPart_OwnAppOwnBase_EightEventsActive()
    // CLAIM: every event of a page extension on a list part fires the subscriber in the extension's own app and lists it as an active row of the base page; the base page is in the same app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR Part";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XB EVR Own Base Subscribers", 'OwnPart', '', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54084,OnLocal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnInternal,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnProtected,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54084,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPart_ThirdApp_EightEventsActive()
    // CLAIM: every event of a page extension on a list part fires a third app's subscriber and lists it as an active row of the base page; the base page is in the extension's app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR Part";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"EVT EVR Third Subscribers", 'Part', 'third.', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54084,OnLocal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnLocalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnInternal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnInternalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnPublic,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnPublicSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnProtected,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Page,54084,OnProtectedSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPart_FriendApp_EightEventsActive()
    // CLAIM: every event of a page extension on a list part fires the friend app's subscriber and lists it as an active row of the base page; the base page is in another app.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XA EVR Part";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('rows', PageCells(Codeunit::"XC EVR Friend Subscribers", 'Part', 'friend.', Log));
        Observer.Expect('rows',
            'fired,Integration,Page,54101,OnLocal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnInternal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnInternalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnPublic,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnPublicSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnProtected,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Page,54101,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp C;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_TableProtected_OwnApp_Active()
    // CLAIM: the protected events of a table extension of a table in another app fire the subscriber in the extension's own app and list it as active rows of the base table.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "XA EVR Rec";
        Log: Text;
    begin
        Initialize();
        Rec.EvrRaise(Log);
        Observer.Observe('rows', TableCells(Codeunit::"XB EVR Own Subscribers", '', Log));
        Observer.Expect('rows',
            'fired,Integration,Table,54074,OnProtected,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Table,54074,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_TableProtected_ThirdApp_Active()
    // CLAIM: the protected events of a table extension of a table in another app fire a third app's subscriber and list it as active rows of the base table.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "XA EVR Rec";
        Log: Text;
    begin
        Initialize();
        Rec.EvrRaise(Log);
        Observer.Observe('rows', TableCells(Codeunit::"EVT EVR Third Subscribers", 'third.', Log));
        Observer.Expect('rows',
            'fired,Integration,Table,54074,OnProtected,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,54074,OnProtectedSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_TableProtected_FriendApp_Active()
    // CLAIM: the protected events of a table extension of a table in another app fire the friend app's subscriber and list it as active rows of the base table.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "XA EVR Rec";
        Log: Text;
    begin
        Initialize();
        Rec.EvrRaise(Log);
        Observer.Observe('rows', TableCells(Codeunit::"XC EVR Friend Subscribers", 'friend.', Log));
        Observer.Expect('rows',
            'fired,Integration,Table,54074,OnProtected,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,54074,OnProtectedSender,Yes,,Static-Automatic,0,AL Language XApp C;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_BaseTable_ThirdApp_EightEventsActive()
    // CLAIM: every event of a table extension of Base Application table Item Journal Line fires a third app's subscriber and lists it as an active row of table 83.
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "Item Journal Line";
        Log: Text;
    begin
        Initialize();
        Line.XbEvrRaise(Log);
        Observer.Observe('rows', JnlCells(Codeunit::"EVT EVR Third Subscribers", 'third.', Log));
        Observer.Expect('rows',
            'fired,Integration,Table,83,OnXbEvrLocal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrLocalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrInternal,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrInternalSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrPublic,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrPublicSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrProtected,Yes,,Static-Automatic,0,AL Language Coverage Tests;' +
            'fired,Integration,Table,83,OnXbEvrProtectedSender,Yes,,Static-Automatic,0,AL Language Coverage Tests;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_BaseTable_FriendApp_EightEventsActive()
    // CLAIM: every event of a table extension of Base Application table Item Journal Line fires the friend app's subscriber and lists it as an active row of table 83.
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "Item Journal Line";
        Log: Text;
    begin
        Initialize();
        Line.XbEvrRaise(Log);
        Observer.Observe('rows', JnlCells(Codeunit::"XC EVR Friend Subscribers", 'friend.', Log));
        Observer.Expect('rows',
            'fired,Integration,Table,83,OnXbEvrLocal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrLocalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrInternal,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrInternalSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrPublic,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrPublicSender,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrProtected,Yes,,Static-Automatic,0,AL Language XApp C;' +
            'fired,Integration,Table,83,OnXbEvrProtectedSender,Yes,,Static-Automatic,0,AL Language XApp C;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_AllSubscribers_OneRowEach()
    // CLAIM: the table holds exactly one row for each of these subscriber procedures.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('own', Format(CountOf(Codeunit::"XB EVR Own Subscribers")));
        Observer.Observe('friend', Format(CountOf(Codeunit::"XC EVR Friend Subscribers")));
        Observer.Observe('third', Format(CountOf(Codeunit::"EVT EVR Third Subscribers")));
        Observer.Observe('ownbase', Format(CountOf(Codeunit::"XB EVR Own Base Subscribers")));
        Observer.Expect('own', '26');
        Observer.Expect('friend', '34');
        Observer.Expect('third', '34');
        Observer.Expect('ownbase', '16');
        Observer.Verify();
    end;

    // The two cells of one subscriber codeunit and name prefix: the local event with IncludeSender, then the public one without.
    local procedure TwoCells(SubscriberId: Integer; Kind: Text; App: Text; Log: Text): Text
    begin
        exit(CellOf(SubscriberId, Kind + '_OnLocalSender', App + Kind + '_OnLocalSender', Log) + CellOf(SubscriberId, Kind + '_OnPublic', App + Kind + '_OnPublic', Log));
    end;

    [Test]
    procedure EventRow_RoleCenter_PlainSingleManualSubscriber()
    // CLAIM: events of a page extension on a RoleCenter page fire plain, SingleInstance and bound manual subscribers, each listed as an active row; an unbound manual subscriber keeps its row and is silent.
    var
        Observer: Codeunit "Probe Observer";
        Manual: Codeunit "XB EVR2 Manual Subs";
        P: Page "XB EVR2 RC";
        Log: Text;
    begin
        Initialize();
        BindSubscription(Manual);
        P.RaiseAll(Log);
        Observer.Observe('plain', TwoCells(Codeunit::"XB EVR2 Plain Subs", 'RC', 'plain.', Log));
        Observer.Observe('single', TwoCells(Codeunit::"XB EVR2 Single Subs", 'RC', 'single.', Log));
        Observer.Observe('manual', TwoCells(Codeunit::"XB EVR2 Manual Subs", 'RC', 'manual.', Log));
        UnbindSubscription(Manual);
        Log := '';
        P.RaiseAll(Log);
        Observer.Observe('unbound', TwoCells(Codeunit::"XB EVR2 Manual Subs", 'RC', 'manual.', Log));
        Observer.Expect('plain',
            'fired,Integration,Page,54080,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54080,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('single',
            'fired,Integration,Page,54080,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54080,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('manual',
            'fired,Integration,Page,54080,OnLocalSender,Yes,,Manual,1,AL Language XApp B;' +
            'fired,Integration,Page,54080,OnPublic,Yes,,Manual,1,AL Language XApp B;');
        Observer.Expect('unbound',
            'silent,Integration,Page,54080,OnLocalSender,Yes,,Manual,0,AL Language XApp B;' +
            'silent,Integration,Page,54080,OnPublic,Yes,,Manual,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ConfirmationDialog_PlainSingleManualSubscriber()
    // CLAIM: events of a page extension on a ConfirmationDialog page fire plain, SingleInstance and bound manual subscribers, each listed as an active row; an unbound manual subscriber keeps its row and is silent.
    var
        Observer: Codeunit "Probe Observer";
        Manual: Codeunit "XB EVR2 Manual Subs";
        P: Page "XB EVR2 CD";
        Log: Text;
    begin
        Initialize();
        BindSubscription(Manual);
        P.RaiseAll(Log);
        Observer.Observe('plain', TwoCells(Codeunit::"XB EVR2 Plain Subs", 'CD', 'plain.', Log));
        Observer.Observe('single', TwoCells(Codeunit::"XB EVR2 Single Subs", 'CD', 'single.', Log));
        Observer.Observe('manual', TwoCells(Codeunit::"XB EVR2 Manual Subs", 'CD', 'manual.', Log));
        UnbindSubscription(Manual);
        Log := '';
        P.RaiseAll(Log);
        Observer.Observe('unbound', TwoCells(Codeunit::"XB EVR2 Manual Subs", 'CD', 'manual.', Log));
        Observer.Expect('plain',
            'fired,Integration,Page,54081,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54081,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('single',
            'fired,Integration,Page,54081,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54081,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('manual',
            'fired,Integration,Page,54081,OnLocalSender,Yes,,Manual,1,AL Language XApp B;' +
            'fired,Integration,Page,54081,OnPublic,Yes,,Manual,1,AL Language XApp B;');
        Observer.Expect('unbound',
            'silent,Integration,Page,54081,OnLocalSender,Yes,,Manual,0,AL Language XApp B;' +
            'silent,Integration,Page,54081,OnPublic,Yes,,Manual,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_HeadlinePart_PlainSingleManualSubscriber()
    // CLAIM: events of a page extension on a HeadlinePart page fire plain, SingleInstance and bound manual subscribers, each listed as an active row; an unbound manual subscriber keeps its row and is silent.
    var
        Observer: Codeunit "Probe Observer";
        Manual: Codeunit "XB EVR2 Manual Subs";
        P: Page "XB EVR2 HP";
        Log: Text;
    begin
        Initialize();
        BindSubscription(Manual);
        P.RaiseAll(Log);
        Observer.Observe('plain', TwoCells(Codeunit::"XB EVR2 Plain Subs", 'HP', 'plain.', Log));
        Observer.Observe('single', TwoCells(Codeunit::"XB EVR2 Single Subs", 'HP', 'single.', Log));
        Observer.Observe('manual', TwoCells(Codeunit::"XB EVR2 Manual Subs", 'HP', 'manual.', Log));
        UnbindSubscription(Manual);
        Log := '';
        P.RaiseAll(Log);
        Observer.Observe('unbound', TwoCells(Codeunit::"XB EVR2 Manual Subs", 'HP', 'manual.', Log));
        Observer.Expect('plain',
            'fired,Integration,Page,54085,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54085,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('single',
            'fired,Integration,Page,54085,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54085,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('manual',
            'fired,Integration,Page,54085,OnLocalSender,Yes,,Manual,1,AL Language XApp B;' +
            'fired,Integration,Page,54085,OnPublic,Yes,,Manual,1,AL Language XApp B;');
        Observer.Expect('unbound',
            'silent,Integration,Page,54085,OnLocalSender,Yes,,Manual,0,AL Language XApp B;' +
            'silent,Integration,Page,54085,OnPublic,Yes,,Manual,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Document_SkipFlags_PlainSubscriber()
    // CLAIM: any pair of Skip flags leaves the subscriber of a Document page extension event firing and listed as an active row; plain subscriber codeunit.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR2 Doc";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('tf', TwoCells(Codeunit::"XB EVR2 Skip Plain Subs", 'Doc_TF', 'plain.', Log));
        Observer.Observe('ft', TwoCells(Codeunit::"XB EVR2 Skip Plain Subs", 'Doc_FT', 'plain.', Log));
        Observer.Observe('tt', TwoCells(Codeunit::"XB EVR2 Skip Plain Subs", 'Doc_TT', 'plain.', Log));
        Observer.Expect('tf',
            'fired,Integration,Page,54086,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54086,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('ft',
            'fired,Integration,Page,54086,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54086,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('tt',
            'fired,Integration,Page,54086,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54086,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_Document_SkipFlags_SingleInstanceSubscriber()
    // CLAIM: any pair of Skip flags leaves the subscriber of a Document page extension event firing and listed as an active row; SingleInstance subscriber codeunit.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR2 Doc";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('tf', TwoCells(Codeunit::"XB EVR2 Skip Single Subs", 'Doc_TF', 'single.', Log));
        Observer.Observe('ft', TwoCells(Codeunit::"XB EVR2 Skip Single Subs", 'Doc_FT', 'single.', Log));
        Observer.Observe('tt', TwoCells(Codeunit::"XB EVR2 Skip Single Subs", 'Doc_TT', 'single.', Log));
        Observer.Expect('tf',
            'fired,Integration,Page,54086,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54086,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('ft',
            'fired,Integration,Page,54086,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54086,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('tt',
            'fired,Integration,Page,54086,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54086,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPart_SkipFlags_PlainSubscriber()
    // CLAIM: any pair of Skip flags leaves the subscriber of a ListPart page extension event firing and listed as an active row; plain subscriber codeunit.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR2 Part";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('tf', TwoCells(Codeunit::"XB EVR2 Skip Plain Subs", 'Part_TF', 'plain.', Log));
        Observer.Observe('ft', TwoCells(Codeunit::"XB EVR2 Skip Plain Subs", 'Part_FT', 'plain.', Log));
        Observer.Observe('tt', TwoCells(Codeunit::"XB EVR2 Skip Plain Subs", 'Part_TT', 'plain.', Log));
        Observer.Expect('tf',
            'fired,Integration,Page,54087,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54087,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('ft',
            'fired,Integration,Page,54087,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54087,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('tt',
            'fired,Integration,Page,54087,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54087,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventRow_ListPart_SkipFlags_SingleInstanceSubscriber()
    // CLAIM: any pair of Skip flags leaves the subscriber of a ListPart page extension event firing and listed as an active row; SingleInstance subscriber codeunit.
    var
        Observer: Codeunit "Probe Observer";
        P: Page "XB EVR2 Part";
        Log: Text;
    begin
        Initialize();
        P.RaiseAll(Log);
        Observer.Observe('tf', TwoCells(Codeunit::"XB EVR2 Skip Single Subs", 'Part_TF', 'single.', Log));
        Observer.Observe('ft', TwoCells(Codeunit::"XB EVR2 Skip Single Subs", 'Part_FT', 'single.', Log));
        Observer.Observe('tt', TwoCells(Codeunit::"XB EVR2 Skip Single Subs", 'Part_TT', 'single.', Log));
        Observer.Expect('tf',
            'fired,Integration,Page,54087,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54087,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('ft',
            'fired,Integration,Page,54087,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54087,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Expect('tt',
            'fired,Integration,Page,54087,OnLocalSender,Yes,,Static-Automatic,0,AL Language XApp B;' +
            'fired,Integration,Page,54087,OnPublic,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_ReportConstantAsCodeunit_BindsDependencyCodeunitOfThatId()
    // CLAIM: ObjectType::Codeunit with Report::"G/L Register" subscribes to the codeunit with the report's id (Base Application codeunit 3), not to this app's codeunit "G/L Register".
    var
        Observer: Codeunit "Probe Observer";
        DepLog: Codeunit "XB EVR2 Dep Log";
        Named: Codeunit "G/L Register";
        Before: Integer;
    begin
        Initialize();
        Before := DepLog.Count();
        Named.RaiseAll();
        Observer.Observe('calls', Format(DepLog.Count() - Before));
        Observer.Observe('rows', Format(CountOf(Codeunit::"XB EVR2 Dep Sub")));
        Observer.Observe('row', CellOf(Codeunit::"XB EVR2 Dep Sub", 'OnAfterIndent', 'none', ''));
        Observer.Expect('calls', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('row', 'silent,Integration,Codeunit,3,OnAfterIndent,Yes,,Static-Automatic,0,AL Language XApp B;');
        Observer.Verify();
    end;
}
