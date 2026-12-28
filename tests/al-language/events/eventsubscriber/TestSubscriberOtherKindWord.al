// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); OtherKindWordObjects.al (ids 86420, 86421, 86422, 86424, 86425); Base Application codeunit 7323
//   "Whse.-Act.-Post (Yes/No)" and report 7323 "Create Invt Put-away/Pick/Mvmt".
// Probe (family of al-runner issue 8557): an EventSubscriber whose first argument names one object kind and whose second argument uses the word of
//   another kind, for example [EventSubscriber(ObjectType::Codeunit, Report::"EVT KWD Rep", 'OnKwd', '', false, false)]. The compiler accepts this and
//   looks for the event on the object of the ObjectType that has the id of the named object. Is the subscriber called, and what does its row in
//   the table "Event Subscription" say?
// Results: measured on BC 27.5, 28.5 and 29.0, all alike: the constant is only an id, and the subscriber belongs to the object of the ObjectType
//   that has this id.
// Not measured: ObjectType::Query and ObjectType::XmlPort, the words Query:: and XmlPort::, and a subscriber in another app than the named object
//   other than the Base Application one.
// BC versions: 27, 28, 29

codeunit 86423 "EVT KWD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Rec: Record "EVT KWD Rec";
    begin
        Rec.DeleteAll();
    end;

    // Seven columns, or `none` when no row has the key.
    local procedure RowOf(SubscriberId: Integer; SubscriberFunction: Text): Text
    var
        EventSubscription: Record "Event Subscription";
    begin
        if not EventSubscription.Get(SubscriberId, SubscriberFunction) then
            exit('none');
        exit(StrSubstNo('Event Type=%1;Publisher Object Type=%2;Publisher Object ID=%3;Published Function=%4;Active=%5;Error Information=%6;Subscriber Instance=%7',
            EventSubscription."Event Type", EventSubscription."Publisher Object Type", EventSubscription."Publisher Object ID", EventSubscription."Published Function",
            EventSubscription.Active, EventSubscription."Error Information", EventSubscription."Subscriber Instance"));
    end;

    local procedure CountOf(PublisherType: Integer; PublisherId: Integer): Integer
    var
        EventSubscription: Record "Event Subscription";
    begin
        EventSubscription.SetRange("Subscriber Codeunit ID", Codeunit::"EVT KWD Subscribers");
        EventSubscription.SetRange("Publisher Object Type", PublisherType);
        EventSubscription.SetRange("Publisher Object ID", PublisherId);
        exit(EventSubscription.Count());
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_CodeunitEvent_AllSubscribersCalled()
    // CLAIM: subscribers with ObjectType::Codeunit are called for the codeunit that has the id, whether the word is Codeunit, Database, Page or Report. They are called in the alphabetical order of the subscriber procedures.
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "EVT KWD Pub";
    begin
        Initialize();

        Observer.Observe('log', Pub.Raise());
        Observer.Expect('log', 'CodeunitTypeDatabaseWord;CodeunitTypeOwnWord;CodeunitTypePageWord;CodeunitTypeReportWord;');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_BusinessEvent_SubscriberCalled()
    // CLAIM: a subscriber with ObjectType::Codeunit and Report::<name> is called for a business event.
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "EVT KWD Pub";
    begin
        Initialize();

        Observer.Observe('log', Pub.RaiseBusiness());
        Observer.Expect('log', 'CodeunitTypeReportWordBusiness;');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_ReportEvent_AllSubscribersCalled()
    // CLAIM: subscribers with ObjectType::Report are called for the report that has the id, with the word Codeunit or Page, in the alphabetical order of the subscriber procedures.
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "EVT KWD Rep";
    begin
        Initialize();

        Observer.Observe('log', Rep.Raise());
        Observer.Expect('log', 'ReportTypeCodeunitWord;ReportTypePageWord;');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_TwinName_CodeunitWithTheReportIdIsThePublisher()
    // CLAIM: the subscriber is called for the codeunit that has the id of the report, not for the codeunit that has its name.
    var
        Observer: Codeunit "Probe Observer";
        Other: Codeunit "EVT KWD Other";
        Twin: Codeunit "EVT KWD Twin";
    begin
        Initialize();

        Observer.Observe('same id', Other.Raise());
        Observer.Observe('same name', Twin.Raise());
        Observer.Expect('same id', 'CodeunitTypeTwinReportWord;');
        Observer.Expect('same name', '');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_TableInsertEvent_SubscriberCalled()
    // CLAIM: a subscriber with ObjectType::Table and Codeunit::<name> is called for the insert of the table that has the id.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "EVT KWD Rec";
    begin
        Initialize();

        Rec.Id := 1;
        Rec.Insert();
        Observer.Observe('log', Rec.Log);
        Observer.Expect('log', 'TableTypeCodeunitWordInsert;');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_TableValidateEvent_SubscriberCalled()
    // CLAIM: a subscriber with ObjectType::Table and Report::<name> is called for the validate of a field of the table that has the id.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "EVT KWD Rec";
    begin
        Initialize();

        Rec.Validate(Txt, 'A');
        Observer.Observe('log', Rec.Log);
        Observer.Expect('log', 'TableTypeReportWordValidate;');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_PageOpenEvent_SubscriberCalled()
    // CLAIM: a subscriber with ObjectType::Page and Codeunit::<name> is called when the page that has the id opens.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "EVT KWD Rec";
        Card: TestPage "EVT KWD Card";
    begin
        Initialize();

        Observer.Observe('before', Format(Rec.Get(77), 0, 9));
        Card.OpenView();
        Card.Close();
        Observer.Observe('after', Format(Rec.Get(77), 0, 9));
        Observer.Expect('before', 'false');
        Observer.Expect('after', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_BaseAppCodeunitEvent_SubscriberCalled()
    // CLAIM: a subscriber with ObjectType::Codeunit and Report::"Create Invt Put-away/Pick/Mvmt" is called for codeunit 7323 "Whse.-Act.-Post (Yes/No)".
    var
        Observer: Codeunit "Probe Observer";
        TempWhseActivLine: Record "Warehouse Activity Line" temporary;
    begin
        Initialize();

        TempWhseActivLine."No." := 'KWD';
        Codeunit.Run(Codeunit::"Whse.-Act.-Post (Yes/No)", TempWhseActivLine);
        Observer.Observe('source no', TempWhseActivLine."Source No.");
        Observer.Expect('source no', 'CALLED');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_ManualSubscriber_CalledOnlyWhileBound()
    // CLAIM: a manual subscriber with ObjectType::Codeunit and Report::<name> is called only while it is bound.
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "EVT KWD Pub";
        ManualSubscriber: Codeunit "EVT KWD Manual Subscriber";
    begin
        Initialize();

        Observer.Observe('not bound', Pub.RaiseManual());
        BindSubscription(ManualSubscriber);
        Observer.Observe('bound', Pub.RaiseManual());
        UnbindSubscription(ManualSubscriber);
        Observer.Observe('unbound', Pub.RaiseManual());
        Observer.Expect('not bound', '');
        Observer.Expect('bound', 'ManualReportWord;');
        Observer.Expect('unbound', '');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_CodeunitTypeReportWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Report::<name>: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'CodeunitTypeReportWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=86420;Published Function=OnKwd;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_CodeunitTypePageWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Page::<name>: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'CodeunitTypePageWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=86420;Published Function=OnKwd;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_CodeunitTypeDatabaseWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Database::<name>: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'CodeunitTypeDatabaseWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=86420;Published Function=OnKwd;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_CodeunitTypeOwnWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Codeunit::<name> (control): the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'CodeunitTypeOwnWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=86420;Published Function=OnKwd;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_CodeunitTypeReportWordBusiness_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Report::<name> on a business event: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'CodeunitTypeReportWordBusiness'));
        Observer.Expect('row', 'Event Type=Business;Publisher Object Type=Codeunit;Publisher Object ID=86420;Published Function=OnKwdBusiness;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_CodeunitTypeTwinReportWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Report::<name>, where a codeunit has the name and another codeunit has the id of the report: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'CodeunitTypeTwinReportWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=86424;Published Function=OnKwdTwin;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_ReportTypeCodeunitWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Report with Codeunit::<name>: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'ReportTypeCodeunitWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=86420;Published Function=OnKwdRep;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_ReportTypePageWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Report with Page::<name>: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'ReportTypePageWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Report;Publisher Object ID=86420;Published Function=OnKwdRep;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_TableTypeCodeunitWordInsert_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Table with Codeunit::<name> on OnBeforeInsertEvent: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'TableTypeCodeunitWordInsert'));
        Observer.Expect('row', 'Event Type=Trigger;Publisher Object Type=Table;Publisher Object ID=86420;Published Function=OnBeforeInsertEvent;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_TableTypeReportWordValidate_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Table with Report::<name> on OnAfterValidateEvent of a field: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'TableTypeReportWordValidate'));
        Observer.Expect('row', 'Event Type=Trigger;Publisher Object Type=Table;Publisher Object ID=86420;Published Function=OnAfterValidateEvent - Txt;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_PageTypeCodeunitWordOpen_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Page with Codeunit::<name> on OnOpenPageEvent: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'PageTypeCodeunitWordOpen'));
        Observer.Expect('row', 'Event Type=Trigger;Publisher Object Type=Page;Publisher Object ID=86420;Published Function=OnOpenPageEvent;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_BaseCodeunitTypeReportWord_NamesTheObjectOfTheObjectType()
    // CLAIM: ObjectType::Codeunit with Report::<name> on a codeunit of the Base Application, where the report and the codeunit have one id: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Subscribers", 'BaseCodeunitTypeReportWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=7323;Published Function=OnBeforeConfirmPost;Active=Yes;Error Information=;Subscriber Instance=Static-Automatic');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_Row_ManualReportWord_NamesTheObjectOfTheObjectType()
    // CLAIM: a manual subscriber with ObjectType::Codeunit and Report::<name>: the row names the object of the ObjectType that has the id, and is active.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('row', RowOf(Codeunit::"EVT KWD Manual Subscriber", 'ManualReportWord'));
        Observer.Expect('row', 'Event Type=Integration;Publisher Object Type=Codeunit;Publisher Object ID=86420;Published Function=OnKwdManual;Active=Yes;Error Information=;Subscriber Instance=Manual');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_OtherKindWord_RowsByPublisher_CountedUnderTheObjectType()
    // CLAIM: a filter on the publisher type and id finds the rows under the ObjectType of the attribute, not under the kind of the word.
    var
        Observer: Codeunit "Probe Observer";
        EventSubscription: Record "Event Subscription";
    begin
        Initialize();

        Observer.Observe('codeunit 86420', Format(CountOf(EventSubscription."Publisher Object Type"::Codeunit, 86420)));
        Observer.Observe('report 86420', Format(CountOf(EventSubscription."Publisher Object Type"::Report, 86420)));
        Observer.Observe('table 86420', Format(CountOf(EventSubscription."Publisher Object Type"::Table, 86420)));
        Observer.Observe('page 86420', Format(CountOf(EventSubscription."Publisher Object Type"::Page, 86420)));
        Observer.Observe('codeunit 86424', Format(CountOf(EventSubscription."Publisher Object Type"::Codeunit, 86424)));
        Observer.Observe('codeunit 86425', Format(CountOf(EventSubscription."Publisher Object Type"::Codeunit, 86425)));
        Observer.Observe('report 86424', Format(CountOf(EventSubscription."Publisher Object Type"::Report, 86424)));
        Observer.Observe('codeunit 7323', Format(CountOf(EventSubscription."Publisher Object Type"::Codeunit, 7323)));
        Observer.Observe('report 7323', Format(CountOf(EventSubscription."Publisher Object Type"::Report, 7323)));
        Observer.Expect('codeunit 86420', '5');
        Observer.Expect('report 86420', '2');
        Observer.Expect('table 86420', '2');
        Observer.Expect('page 86420', '1');
        Observer.Expect('codeunit 86424', '1');
        Observer.Expect('codeunit 86425', '0');
        Observer.Expect('report 86424', '0');
        Observer.Expect('codeunit 7323', '1');
        Observer.Expect('report 7323', '0');
        Observer.Verify();
    end;
}
