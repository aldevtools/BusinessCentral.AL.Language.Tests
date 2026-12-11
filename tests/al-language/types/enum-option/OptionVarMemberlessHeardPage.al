// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 79040..79049 and 79065..79069 (OVHP Row, OVHP Card, OVHP Subscribers,
//   OVHP Page Publisher Tests, OVHP Manual Subscribers, OVHP Load, OVHP Amount Type, OVHP Load Subscribers,
//   OVHP Manual Card, OVHP Manual Card Subscribers, OVHP Page Route Tests, OVHP Action Card, OVHP Action Card Subscribers,
//   OVHP More Card, OVHP More Card Subscribers)
// local object: an event publisher of a page, with a var Option parameter, that the page raises itself and a subscriber
//   hears, is what is under test.
// Probe (al-runner issue 9838, follow-up of OptionVarMemberlessHeard.al, which measured a codeunit publisher raised from a
//   codeunit's procedure): the publisher and the caller are a page. Base Application's shape: page 99000887 "Work Center
//   Load" declares the memberless local PeriodTypeInt in its OnOpenPage trigger, hands it to its own local
//   IntegrationEvent OnBeforeOpenPage(var PeriodType: Option Day,Week,Month,Quarter,Year,Period; var AmountType: Enum
//   "Analysis Amount Type") and reads it back on the next statement; page 99000889 "Machine Center Load" does the same.
//   Publishers: three IntegrationEvent(false, false) local procedures of page OVHP Card with a var parameter P,Q,R. One
//   subscriber of each, in a codeunit: one takes only the other var parameter (the Option not at all), one reads the
//   Option, one reads it and stores R.
//   Raised from: the page's OnOpenPage trigger, its OnAfterGetRecord trigger, an action's OnAction trigger, a local
//   procedure the OnOpenPage trigger calls, and a global procedure of the page that a codeunit calls on a page variable
//   that is not open.
//   Callers in each: a memberless local holding 1, a local First,Second,Third holding Second; in OnOpenPage also a
//   memberless local holding 7 (past the publisher's members), a memberless page global holding 1 and a page global
//   First,Second,Third holding Second. In OnOpenPage too: two more publishers whose only subscribers are in a codeunit with
//   EventSubscriberInstance = Manual (one takes only the other var parameter, one reads the Option and stores R), raised
//   with the subscriber bound by BindSubscription and with it not bound.
//   Routes and page types (OVHP Page Route Tests, review of the pull request): the Card opened by OpenEdit, by Page.Run
//   behind TestPage.Trap, by Page.Run under a PageHandler and by Page.RunModal under a ModalPageHandler (its OnOpenPage,
//   OnAfterGetRecord, local procedure, action, page globals and manual cells); page OVHP Manual Card, whose publishers
//   only manual subscribers hear (one ignoring, one reading, one storing R), raised from OnOpenPage, OnAfterGetRecord and
//   an action with both callers, by each of those routes and OpenView, bound and not bound; and page OVHP Load, a
//   ListPlus page with the shape of Work Center Load (a memberless local holding 3, a second var parameter of an Enum, a
//   manual subscriber that takes only the Enum), by each route, bound and not bound. And al-runner issue 9838's repro
//   shape: page OVHP Action Card, whose action calls a local procedure that raises, heard by static subscribers.
//   Follow-up (al-runner pull request 9867's review): the same Page.Run and Page.RunModal routes with a record of the
//   page's table (Page.Run(Page::X, Row), as the partner runs Work Center Load), the record-less tests kept as they were;
//   OnAfterGetRecord after TestPage.Next on the Card and the Manual Card, which keep Rec.Id in GetRecordId; page OVHP
//   More Card, one test per claim: a caller A,B,C,D,E holding D, memberless callers holding 0 and 100, a subscriber that
//   stores the Integer 0, and two subscribers on one event.
// Facts: values are Format|ordinal, 'seen>after' is what the subscriber saw, then the caller's variable after the call.
//   Expected literals are what BC returned (see BC versions). A bound manual subscriber answers as a static one; while it
//   is not bound nothing runs and the caller keeps its value. Every route and both page types give the same answers.
// Skipped cells: a page publisher raised from a codeunit (a page's event publisher is called only through a page
//   variable, which is the global-procedure cell), a page subscriber, OpenNew, the page's procedures called from other
//   triggers than OnOpenPage, other page types than Card and ListPlus, and the other event contracts (BusinessEvent,
//   IncludeSender, GlobalVarAccess, Isolated), which OptionVarMemberlessHeard.al keeps for a codeunit.
// BC versions: measured on 29.0 (local Windows BC tier, OnPrem w1). The corpus CI run of the pull request measures 27.5, 28.5 and 29.0.
table 79040 "OVHP Row"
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

// Raises its own publishers from its triggers and procedures, and shows what each caller saw.
page 79041 "OVHP Card"
{
    PageType = Card;
    SourceTable = "OVHP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(OpenLog; OpenLog) { ApplicationArea = All; Editable = false; }
            field(GetRecordLog; GetRecordLog) { ApplicationArea = All; Editable = false; }
            field(GetRecordId; GetRecordId) { ApplicationArea = All; Editable = false; }
            field(ActionLog; ActionLog) { ApplicationArea = All; Editable = false; }
            field(LocalProcLog; LocalProcLog) { ApplicationArea = All; Editable = false; }
            field(GlobalsLog; GlobalsLog) { ApplicationArea = All; Editable = false; }
            field(ManualLog; ManualLog) { ApplicationArea = All; Editable = false; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Raise)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    M1: Option;
                    M2: Option;
                    M3: Option;
                    W1: Option First,Second,Third;
                    W2: Option First,Second,Third;
                    W3: Option First,Second,Third;
                    Ran: Boolean;
                    Seen: Text;
                begin
                    ActionLog := '';
                    M1 := 1;
                    OnHeardIgnored(M1, Ran);
                    ActionLog += 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
                    M2 := 1;
                    OnHeardRead(M2, Seen);
                    ActionLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
                    M3 := 1;
                    OnHeardWritten(M3, Seen);
                    ActionLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
                    W1 := W1::Second;
                    OnHeardIgnored(W1, Ran);
                    ActionLog += 'W ignored:' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
                    W2 := W2::Second;
                    OnHeardRead(W2, Seen);
                    ActionLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
                    W3 := W3::Second;
                    OnHeardWritten(W3, Seen);
                    ActionLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        M1: Option;
        M2: Option;
        M3: Option;
        M7: Option;
        W1: Option First,Second,Third;
        W2: Option First,Second,Third;
        W3: Option First,Second,Third;
        Ran: Boolean;
        Seen: Text;
    begin
        M1 := 1;
        OnHeardIgnored(M1, Ran);
        OpenLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        M2 := 1;
        OnHeardRead(M2, Seen);
        OpenLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
        M3 := 1;
        OnHeardWritten(M3, Seen);
        OpenLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        M7 := 7;
        OnHeardRead(M7, Seen);
        OpenLog += 'M7 read:' + Seen + '>' + Format(M7) + '|' + Format(M7, 0, 2) + ';';
        W1 := W1::Second;
        OnHeardIgnored(W1, Ran);
        OpenLog += 'W ignored:' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
        W2 := W2::Second;
        OnHeardRead(W2, Seen);
        OpenLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
        W3 := W3::Second;
        OnHeardWritten(W3, Seen);
        OpenLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);

        GlobalM := 1;
        OnHeardWritten(GlobalM, Seen);
        GlobalsLog := 'GM written:' + Seen + '>' + Format(GlobalM) + '|' + Format(GlobalM, 0, 2) + ';';
        GlobalW := GlobalW::Second;
        OnHeardWritten(GlobalW, Seen);
        GlobalsLog += 'GW written:' + Seen + '>' + Format(GlobalW) + '|' + Format(GlobalW, 0, 2);

        RaiseFromLocalProcedure();

        // Heard only by a manual subscriber, bound or not.
        Ran := false;
        M1 := 1;
        OnManualIgnored(M1, Ran);
        ManualLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        Seen := '';
        M3 := 1;
        OnManualWritten(M3, Seen);
        ManualLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        Seen := '';
        W3 := W3::Second;
        OnManualWritten(W3, Seen);
        ManualLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
    end;

    trigger OnAfterGetRecord()
    var
        M1: Option;
        M2: Option;
        M3: Option;
        W1: Option First,Second,Third;
        W2: Option First,Second,Third;
        W3: Option First,Second,Third;
        Ran: Boolean;
        Seen: Text;
    begin
        M1 := 1;
        OnHeardIgnored(M1, Ran);
        GetRecordLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        M2 := 1;
        OnHeardRead(M2, Seen);
        GetRecordLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
        M3 := 1;
        OnHeardWritten(M3, Seen);
        GetRecordLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        W1 := W1::Second;
        OnHeardIgnored(W1, Ran);
        GetRecordLog += 'W ignored:' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
        W2 := W2::Second;
        OnHeardRead(W2, Seen);
        GetRecordLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
        W3 := W3::Second;
        OnHeardWritten(W3, Seen);
        GetRecordLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
        GetRecordId := Rec.Id;
    end;

    var
        OpenLog: Text;
        GetRecordLog: Text;
        GetRecordId: Integer;
        ActionLog: Text;
        LocalProcLog: Text;
        GlobalsLog: Text;
        ManualLog: Text;
        GlobalM: Option;
        GlobalW: Option First,Second,Third;

    local procedure RaiseFromLocalProcedure()
    begin
        LocalProcLog := RaiseAll();
    end;

    // Called on a page variable that is not open, and by RaiseFromLocalProcedure.
    procedure RaiseAll() Log: Text
    var
        M1: Option;
        M2: Option;
        M3: Option;
        W1: Option First,Second,Third;
        W2: Option First,Second,Third;
        W3: Option First,Second,Third;
        Ran: Boolean;
        Seen: Text;
    begin
        M1 := 1;
        OnHeardIgnored(M1, Ran);
        Log := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        M2 := 1;
        OnHeardRead(M2, Seen);
        Log += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
        M3 := 1;
        OnHeardWritten(M3, Seen);
        Log += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        W1 := W1::Second;
        OnHeardIgnored(W1, Ran);
        Log += 'W ignored:' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
        W2 := W2::Second;
        OnHeardRead(W2, Seen);
        Log += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
        W3 := W3::Second;
        OnHeardWritten(W3, Seen);
        Log += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnManualIgnored(var Value: Option P,Q,R; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnManualWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnHeardIgnored(var Value: Option P,Q,R; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnHeardRead(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnHeardWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;
}

codeunit 79042 "OVHP Subscribers"
{
    // Takes only the Boolean, as a subscriber of Work Center Load's OnBeforeOpenPage may take only AmountType.
    [EventSubscriber(ObjectType::Page, Page::"OVHP Card", 'OnHeardIgnored', '', false, false)]
    local procedure HandleIgnored(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Card", 'OnHeardRead', '', false, false)]
    local procedure HandleRead(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Card", 'OnHeardWritten', '', false, false)]
    local procedure HandleWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
        Value := Value::R;
        Seen += '~' + Format(Value) + '|' + Format(Value, 0, 2);
    end;
}

// The manual subscribers: the test binds them with BindSubscription (the shape of a partner app whose manual subscriber
// of Work Center Load's OnBeforeOpenPage takes only AmountType).
codeunit 79044 "OVHP Manual Subscribers"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Card", 'OnManualIgnored', '', false, false)]
    local procedure HandleIgnored(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Card", 'OnManualWritten', '', false, false)]
    local procedure HandleWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
        Value := Value::R;
        Seen += '~' + Format(Value) + '|' + Format(Value, 0, 2);
    end;
}

codeunit 79043 "OVHP Page Publisher Tests"
{
    Subtype = Test;

    local procedure Initialize()
    var
        Row: Record "OVHP Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
    end;

    [Test]
    procedure PagePublisher_FromOnOpenPage_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        Card.OpenView();
        Observer.Observe('OnOpenPage', Card.OpenLog.Value());
        Observer.Observe('OnOpenPage globals', Card.GlobalsLog.Value());
        Card.Close();
        Observer.Expect('OnOpenPage', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('OnOpenPage globals', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_FromOnAfterGetRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        Card.OpenView();
        Observer.Observe('OnAfterGetRecord', Card.GetRecordLog.Value());
        Card.Close();
        Observer.Expect('OnAfterGetRecord', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_FromOnAction_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        Card.OpenView();
        Card.Raise.Invoke();
        Observer.Observe('OnAction', Card.ActionLog.Value());
        Card.Close();
        Observer.Expect('OnAction', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_FromLocalProcedureOfOnOpenPage_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        Card.OpenView();
        Observer.Observe('local procedure', Card.LocalProcLog.Value());
        Card.Close();
        Observer.Expect('local procedure', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_FromGlobalProcedureOnPageVariable_Heard()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: Page "OVHP Card";
    begin
        Initialize();
        Observer.Observe('global procedure', CardPage.RaiseAll());
        Observer.Expect('global procedure', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_FromOnOpenPage_HeardByBoundManualSubscriber()
    var
        Observer: Codeunit "Probe Observer";
        Manual: Codeunit "OVHP Manual Subscribers";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        BindSubscription(Manual);
        Card.OpenView();
        Observer.Observe('bound', Card.ManualLog.Value());
        Card.Close();
        UnbindSubscription(Manual);
        Observer.Expect('bound', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_FromOnOpenPage_ManualSubscriberNotBound()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        Card.OpenView();
        Observer.Observe('not bound', Card.ManualLog.Value());
        Card.Close();
        Observer.Expect('not bound', 'M ignored No:1|1;M written:>1|1;W written:>Second|1');
        Observer.Verify();
    end;
}

// A Card whose publishers only manual subscribers hear (OVHP Manual Card Subscribers): an ignoring, a reading and a storing
// one, raised from OnOpenPage, OnAfterGetRecord and an action, each with a memberless caller holding 1 and a caller
// First,Second,Third holding Second.
page 79048 "OVHP Manual Card"
{
    PageType = Card;
    SourceTable = "OVHP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(OpenLog; OpenLog) { ApplicationArea = All; Editable = false; }
            field(GetRecordLog; GetRecordLog) { ApplicationArea = All; Editable = false; }
            field(GetRecordId; GetRecordId) { ApplicationArea = All; Editable = false; }
            field(ActionLog; ActionLog) { ApplicationArea = All; Editable = false; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Raise)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
            M1: Option;
            M2: Option;
            M3: Option;
            W1: Option First,Second,Third;
            W2: Option First,Second,Third;
            W3: Option First,Second,Third;
            Ran: Boolean;
            Seen: Text;
                begin
            M1 := 1;
            Ran := false;
            OnMIgnored(M1, Ran);
            ActionLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
            M2 := 1;
            Seen := '';
            OnMRead(M2, Seen);
            ActionLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
            M3 := 1;
            Seen := '';
            OnMWritten(M3, Seen);
            ActionLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
            W1 := W1::Second;
            Ran := false;
            OnMIgnored(W1, Ran);
            ActionLog += 'W ignored ' + Format(Ran) + ':' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
            W2 := W2::Second;
            Seen := '';
            OnMRead(W2, Seen);
            ActionLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
            W3 := W3::Second;
            Seen := '';
            OnMWritten(W3, Seen);
            ActionLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        M1: Option;
        M2: Option;
        M3: Option;
        W1: Option First,Second,Third;
        W2: Option First,Second,Third;
        W3: Option First,Second,Third;
        Ran: Boolean;
        Seen: Text;
    begin
        M1 := 1;
        Ran := false;
        OnMIgnored(M1, Ran);
        OpenLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        M2 := 1;
        Seen := '';
        OnMRead(M2, Seen);
        OpenLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
        M3 := 1;
        Seen := '';
        OnMWritten(M3, Seen);
        OpenLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        W1 := W1::Second;
        Ran := false;
        OnMIgnored(W1, Ran);
        OpenLog += 'W ignored ' + Format(Ran) + ':' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
        W2 := W2::Second;
        Seen := '';
        OnMRead(W2, Seen);
        OpenLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
        W3 := W3::Second;
        Seen := '';
        OnMWritten(W3, Seen);
        OpenLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
    end;

    trigger OnAfterGetRecord()
    var
        M1: Option;
        M2: Option;
        M3: Option;
        W1: Option First,Second,Third;
        W2: Option First,Second,Third;
        W3: Option First,Second,Third;
        Ran: Boolean;
        Seen: Text;
    begin
        M1 := 1;
        Ran := false;
        OnMIgnored(M1, Ran);
        GetRecordLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        M2 := 1;
        Seen := '';
        OnMRead(M2, Seen);
        GetRecordLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
        M3 := 1;
        Seen := '';
        OnMWritten(M3, Seen);
        GetRecordLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        W1 := W1::Second;
        Ran := false;
        OnMIgnored(W1, Ran);
        GetRecordLog += 'W ignored ' + Format(Ran) + ':' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
        W2 := W2::Second;
        Seen := '';
        OnMRead(W2, Seen);
        GetRecordLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
        W3 := W3::Second;
        Seen := '';
        OnMWritten(W3, Seen);
        GetRecordLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
        GetRecordId := Rec.Id;
    end;

    var
        OpenLog: Text;
        GetRecordLog: Text;
        GetRecordId: Integer;
        ActionLog: Text;

    [IntegrationEvent(false, false)]
    local procedure OnMIgnored(var Value: Option P,Q,R; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMRead(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;
}

codeunit 79049 "OVHP Manual Card Subscribers"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Manual Card", 'OnMIgnored', '', false, false)]
    local procedure HandleIgnored(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Manual Card", 'OnMRead', '', false, false)]
    local procedure HandleRead(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Manual Card", 'OnMWritten', '', false, false)]
    local procedure HandleWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
        Value := Value::R;
        Seen += '~' + Format(Value) + '|' + Format(Value, 0, 2);
    end;
}

// Base Application's shape of page 99000887 "Work Center Load": a ListPlus page whose OnOpenPage hands a memberless local
// holding 3 to its own publisher, whose second parameter is a var Enum, and a manual subscriber that takes only that Enum.
enum 79046 "OVHP Amount Type"
{
    Extensible = false;

    value(0; "Net Change") { }
    value(1; "Balance at Date") { }
}

page 79045 "OVHP Load"
{
    PageType = ListPlus;
    SourceTable = "OVHP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(LoadLog; LoadLog) { ApplicationArea = All; Editable = false; }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        PeriodTypeInt: Option;
    begin
        PeriodTypeInt := 3;
        OnBeforeOpenPage(PeriodTypeInt, AmountType);
        LoadLog := Format(PeriodTypeInt) + '|' + Format(PeriodTypeInt, 0, 2) + ' amount=' + Format(AmountType);
    end;

    var
        AmountType: Enum "OVHP Amount Type";
        LoadLog: Text;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeOpenPage(var PeriodType: Option Day,Week,Month,Quarter,Year,Period; var AmountType: Enum "OVHP Amount Type")
    begin
    end;
}

codeunit 79047 "OVHP Load Subscribers"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Load", 'OnBeforeOpenPage', '', false, false)]
    local procedure HandleOnBeforeOpenPage(var AmountType: Enum "OVHP Amount Type")
    begin
        AmountType := AmountType::"Balance at Date";
    end;
}

// The routes and page types of a page that raises its own publisher: Page.RunModal (a ModalPageHandler reads the page),
// Page.Run (a PageHandler, and TestPage.Trap), OpenEdit and OpenView.
codeunit 79065 "OVHP Page Route Tests"
{
    Subtype = Test;

    var
        Got: Dictionary of [Text, Text];
        RunRow: Record "OVHP Row";

    local procedure Initialize()
    var
        Row: Record "OVHP Row";
    begin
        Clear(Got);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        RunRow.Get(1);
        RunRow.SetRecFilter();
    end;

    [Test]
    procedure Card_OpenEdit_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Card.OpenEdit();
        Card.Raise.Invoke();
        Observer.Observe('OpenLog', Card.OpenLog.Value());
        Observer.Observe('GetRecordLog', Card.GetRecordLog.Value());
        Observer.Observe('LocalProcLog', Card.LocalProcLog.Value());
        Observer.Observe('GlobalsLog', Card.GlobalsLog.Value());
        Observer.Observe('ManualLog', Card.ManualLog.Value());
        Observer.Observe('ActionLog', Card.ActionLog.Value());
        Card.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_RunTrap_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Card.Trap();
        Page.Run(Page::"OVHP Card");
        Card.Raise.Invoke();
        Observer.Observe('OpenLog', Card.OpenLog.Value());
        Observer.Observe('GetRecordLog', Card.GetRecordLog.Value());
        Observer.Observe('LocalProcLog', Card.LocalProcLog.Value());
        Observer.Observe('GlobalsLog', Card.GlobalsLog.Value());
        Observer.Observe('ManualLog', Card.ManualLog.Value());
        Observer.Observe('ActionLog', Card.ActionLog.Value());
        Card.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure Card_RunModal_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.RunModal(Page::"OVHP Card");
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('LocalProcLog', Got.Get('LocalProcLog'));
        Observer.Observe('GlobalsLog', Got.Get('GlobalsLog'));
        Observer.Observe('ManualLog', Got.Get('ManualLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunCard')]
    procedure Card_RunPageHandler_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.Run(Page::"OVHP Card");
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('LocalProcLog', Got.Get('LocalProcLog'));
        Observer.Observe('GlobalsLog', Got.Get('GlobalsLog'));
        Observer.Observe('ManualLog', Got.Get('ManualLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalCard(var Card: TestPage "OVHP Card")
    begin
        Card.Raise.Invoke();
        Got.Set('OpenLog', Card.OpenLog.Value());
        Got.Set('GetRecordLog', Card.GetRecordLog.Value());
        Got.Set('LocalProcLog', Card.LocalProcLog.Value());
        Got.Set('GlobalsLog', Card.GlobalsLog.Value());
        Got.Set('ManualLog', Card.ManualLog.Value());
        Got.Set('ActionLog', Card.ActionLog.Value());
    end;

    [PageHandler]
    procedure RunCard(var Card: TestPage "OVHP Card")
    begin
        Card.Raise.Invoke();
        Got.Set('OpenLog', Card.OpenLog.Value());
        Got.Set('GetRecordLog', Card.GetRecordLog.Value());
        Got.Set('LocalProcLog', Card.LocalProcLog.Value());
        Got.Set('GlobalsLog', Card.GlobalsLog.Value());
        Got.Set('ManualLog', Card.ManualLog.Value());
        Got.Set('ActionLog', Card.ActionLog.Value());
    end;

    [Test]
    procedure ManualCard_OpenEdit_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
        MCard: TestPage "OVHP Manual Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        MCard.OpenEdit();
        MCard.Raise.Invoke();
        Observer.Observe('OpenLog', MCard.OpenLog.Value());
        Observer.Observe('GetRecordLog', MCard.GetRecordLog.Value());
        Observer.Observe('ActionLog', MCard.ActionLog.Value());
        MCard.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualCard_RunTrap_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
        MCard: TestPage "OVHP Manual Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        MCard.Trap();
        Page.Run(Page::"OVHP Manual Card");
        MCard.Raise.Invoke();
        Observer.Observe('OpenLog', MCard.OpenLog.Value());
        Observer.Observe('GetRecordLog', MCard.GetRecordLog.Value());
        Observer.Observe('ActionLog', MCard.ActionLog.Value());
        MCard.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalManualCard')]
    procedure ManualCard_RunModal_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.RunModal(Page::"OVHP Manual Card");
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunManualCard')]
    procedure ManualCard_RunPageHandler_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.Run(Page::"OVHP Manual Card");
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualCard_OpenView_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
        MCard: TestPage "OVHP Manual Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        MCard.OpenView();
        MCard.Raise.Invoke();
        Observer.Observe('OpenLog', MCard.OpenLog.Value());
        Observer.Observe('GetRecordLog', MCard.GetRecordLog.Value());
        Observer.Observe('ActionLog', MCard.ActionLog.Value());
        MCard.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalManualCard(var MCard: TestPage "OVHP Manual Card")
    begin
        MCard.Raise.Invoke();
        Got.Set('OpenLog', MCard.OpenLog.Value());
        Got.Set('GetRecordLog', MCard.GetRecordLog.Value());
        Got.Set('ActionLog', MCard.ActionLog.Value());
    end;

    [PageHandler]
    procedure RunManualCard(var MCard: TestPage "OVHP Manual Card")
    begin
        MCard.Raise.Invoke();
        Got.Set('OpenLog', MCard.OpenLog.Value());
        Got.Set('GetRecordLog', MCard.GetRecordLog.Value());
        Got.Set('ActionLog', MCard.ActionLog.Value());
    end;

    [Test]
    procedure Load_OpenEdit_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
        Load: TestPage "OVHP Load";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Load.OpenEdit();
        Observer.Observe('LoadLog', Load.LoadLog.Value());
        Load.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [Test]
    procedure Load_RunTrap_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
        Load: TestPage "OVHP Load";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Load.Trap();
        Page.Run(Page::"OVHP Load");
        Observer.Observe('LoadLog', Load.LoadLog.Value());
        Load.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLoad')]
    procedure Load_RunModal_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.RunModal(Page::"OVHP Load");
        Observer.Observe('LoadLog', Got.Get('LoadLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunLoad')]
    procedure Load_RunPageHandler_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.Run(Page::"OVHP Load");
        Observer.Observe('LoadLog', Got.Get('LoadLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [Test]
    procedure Load_OpenView_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
        Load: TestPage "OVHP Load";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Load.OpenView();
        Observer.Observe('LoadLog', Load.LoadLog.Value());
        Load.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalLoad(var Load: TestPage "OVHP Load")
    begin
        Got.Set('LoadLog', Load.LoadLog.Value());
    end;

    [PageHandler]
    procedure RunLoad(var Load: TestPage "OVHP Load")
    begin
        Got.Set('LoadLog', Load.LoadLog.Value());
    end;

    [Test]
    procedure ManualCard_OpenView_NotBound()
    var
        Observer: Codeunit "Probe Observer";
        MCard: TestPage "OVHP Manual Card";
    begin
        Initialize();
        MCard.OpenView();
        MCard.Raise.Invoke();
        Observer.Observe('OpenLog', MCard.OpenLog.Value());
        Observer.Observe('GetRecordLog', MCard.GetRecordLog.Value());
        Observer.Observe('ActionLog', MCard.ActionLog.Value());
        MCard.Close();
        Observer.Expect('OpenLog', 'M ignored No:1|1;M read:>1|1;M written:>1|1;W ignored No:Second|1;W read:>Second|1;W written:>Second|1');
        Observer.Expect('GetRecordLog', 'M ignored No:1|1;M read:>1|1;M written:>1|1;W ignored No:Second|1;W read:>Second|1;W written:>Second|1');
        Observer.Expect('ActionLog', 'M ignored No:1|1;M read:>1|1;M written:>1|1;W ignored No:Second|1;W read:>Second|1;W written:>Second|1');
        Observer.Verify();
    end;

    [Test]
    procedure Load_OpenView_NotBound()
    var
        Observer: Codeunit "Probe Observer";
        Load: TestPage "OVHP Load";
    begin
        Initialize();
        Load.OpenView();
        Observer.Observe('LoadLog', Load.LoadLog.Value());
        Load.Close();
        Observer.Expect('LoadLog', '3|3 amount=Net Change');
        Observer.Verify();
    end;

    [Test]
    procedure ActionCard_LocalProcedureFromAction_Heard()
    var
        Observer: Codeunit "Probe Observer";
        ACard: TestPage "OVHP Action Card";
    begin
        Initialize();
        ACard.OpenView();
        ACard.Raise.Invoke();
        Observer.Observe('ProcLog', ACard.ProcLog.Value());
        ACard.Close();
        Observer.Expect('ProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;
    [Test]
    procedure Card_RunTrapWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Card.Trap();
        Page.Run(Page::"OVHP Card", RunRow);
        Card.Raise.Invoke();
        Observer.Observe('OpenLog', Card.OpenLog.Value());
        Observer.Observe('GetRecordLog', Card.GetRecordLog.Value());
        Observer.Observe('LocalProcLog', Card.LocalProcLog.Value());
        Observer.Observe('GlobalsLog', Card.GlobalsLog.Value());
        Observer.Observe('ManualLog', Card.ManualLog.Value());
        Observer.Observe('ActionLog', Card.ActionLog.Value());
        Card.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure Card_RunModalWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.RunModal(Page::"OVHP Card", RunRow);
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('LocalProcLog', Got.Get('LocalProcLog'));
        Observer.Observe('GlobalsLog', Got.Get('GlobalsLog'));
        Observer.Observe('ManualLog', Got.Get('ManualLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunCard')]
    procedure Card_RunPageHandlerWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.Run(Page::"OVHP Card", RunRow);
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('LocalProcLog', Got.Get('LocalProcLog'));
        Observer.Observe('GlobalsLog', Got.Get('GlobalsLog'));
        Observer.Observe('ManualLog', Got.Get('ManualLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;M7 read:7|7>7|7;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('LocalProcLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GlobalsLog', 'GM written:Q|1~R|2>2|2;GW written:Q|1~R|2>Third|2');
        Observer.Expect('ManualLog', 'M ignored Yes:1|1;M written:Q|1~R|2>2|2;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualCard_RunTrapWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
        MCard: TestPage "OVHP Manual Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        MCard.Trap();
        Page.Run(Page::"OVHP Manual Card", RunRow);
        MCard.Raise.Invoke();
        Observer.Observe('OpenLog', MCard.OpenLog.Value());
        Observer.Observe('GetRecordLog', MCard.GetRecordLog.Value());
        Observer.Observe('ActionLog', MCard.ActionLog.Value());
        MCard.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalManualCard')]
    procedure ManualCard_RunModalWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.RunModal(Page::"OVHP Manual Card", RunRow);
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunManualCard')]
    procedure ManualCard_RunPageHandlerWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.Run(Page::"OVHP Manual Card", RunRow);
        Observer.Observe('OpenLog', Got.Get('OpenLog'));
        Observer.Observe('GetRecordLog', Got.Get('GetRecordLog'));
        Observer.Observe('ActionLog', Got.Get('ActionLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('OpenLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Expect('ActionLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure Load_RunTrapWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
        Load: TestPage "OVHP Load";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Load.Trap();
        Page.Run(Page::"OVHP Load", RunRow);
        Observer.Observe('LoadLog', Load.LoadLog.Value());
        Load.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalLoad')]
    procedure Load_RunModalWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.RunModal(Page::"OVHP Load", RunRow);
        Observer.Observe('LoadLog', Got.Get('LoadLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunLoad')]
    procedure Load_RunPageHandlerWithRecord_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Load Subscribers";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Page.Run(Page::"OVHP Load", RunRow);
        Observer.Observe('LoadLog', Got.Get('LoadLog'));
        UnbindSubscription(Subscribers);
        Observer.Expect('LoadLog', '3|3 amount=Balance at Date');
        Observer.Verify();
    end;
    [Test]
    procedure Card_OpenView_Next_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVHP Row";
        Card: TestPage "OVHP Card";
    begin
        Initialize();
        Row.Id := 2;
        Row.Insert();
        Card.OpenView();
        Card.First();
        Card.Next();
        Observer.Observe('Id', Card.Id.Value());
        Observer.Observe('GetRecordId', Card.GetRecordId.Value());
        Observer.Observe('GetRecordLog', Card.GetRecordLog.Value());
        Card.Close();
        Observer.Expect('Id', '2');
        Observer.Expect('GetRecordId', '2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualCard_OpenView_Next_Heard()
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "OVHP Manual Card Subscribers";
        Row: Record "OVHP Row";
        MCard: TestPage "OVHP Manual Card";
    begin
        Initialize();
        Row.Id := 2;
        Row.Insert();
        BindSubscription(Subscribers);
        MCard.OpenView();
        MCard.First();
        MCard.Next();
        Observer.Observe('Id', MCard.Id.Value());
        Observer.Observe('GetRecordId', MCard.GetRecordId.Value());
        Observer.Observe('GetRecordLog', MCard.GetRecordLog.Value());
        MCard.Close();
        UnbindSubscription(Subscribers);
        Observer.Expect('Id', '2');
        Observer.Expect('GetRecordId', '2');
        Observer.Expect('GetRecordLog', 'M ignored Yes:1|1;M read:Q|1>1|1;M written:Q|1~R|2>2|2;W ignored Yes:Second|1;W read:Q|1>Second|1;W written:Q|1~R|2>Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure MoreCard_CallerWithFiveMembers_Heard()
    var
        Observer: Codeunit "Probe Observer";
        More: TestPage "OVHP More Card";
    begin
        Initialize();
        More.OpenView();
        Observer.Observe('FiveMembersLog', More.FiveMembersLog.Value());
        More.Close();
        Observer.Expect('FiveMembersLog', 'V5 read:3|3>D|3');
        Observer.Verify();
    end;

    [Test]
    procedure MoreCard_MemberlessCallersHolding0And100_Heard()
    var
        Observer: Codeunit "Probe Observer";
        More: TestPage "OVHP More Card";
    begin
        Initialize();
        More.OpenView();
        Observer.Observe('MemberlessLog', More.MemberlessLog.Value());
        More.Close();
        Observer.Expect('MemberlessLog', 'M0 read:P|0>0|0;M100 read:100|100>100|100');
        Observer.Verify();
    end;

    [Test]
    procedure MoreCard_SubscriberStoresTheInteger0_Heard()
    var
        Observer: Codeunit "Probe Observer";
        More: TestPage "OVHP More Card";
    begin
        Initialize();
        More.OpenView();
        Observer.Observe('ZeroLog', More.ZeroLog.Value());
        More.Close();
        Observer.Expect('ZeroLog', 'M zero:P|0>0|0;W zero:P|0>First|0');
        Observer.Verify();
    end;

    [Test]
    procedure MoreCard_TwoSubscribersOnOneEvent_Heard()
    var
        Observer: Codeunit "Probe Observer";
        More: TestPage "OVHP More Card";
    begin
        Initialize();
        More.OpenView();
        Observer.Observe('TwiceLog', More.TwiceLog.Value());
        More.Close();
        Observer.Expect('TwiceLog', 'M twice:R|2>2|2;W twice:R|2>Third|2');
        Observer.Verify();
    end;
}

// The repro's shape of al-runner issue 9838: an action calls a local procedure of the Card without parameters, which
// raises the Card's publishers, heard by static subscribers.
page 79066 "OVHP Action Card"
{
    PageType = Card;
    SourceTable = "OVHP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(ProcLog; ProcLog) { ApplicationArea = All; Editable = false; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Raise)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    RaiseFromAction();
                end;
            }
        }
    }

    var
        ProcLog: Text;

    local procedure RaiseFromAction()
    var
        M1: Option;
        M2: Option;
        M3: Option;
        W1: Option First,Second,Third;
        W2: Option First,Second,Third;
        W3: Option First,Second,Third;
        Ran: Boolean;
        Seen: Text;
    begin
        M1 := 1;
        OnAIgnored(M1, Ran);
        ProcLog := 'M ignored ' + Format(Ran) + ':' + Format(M1) + '|' + Format(M1, 0, 2) + ';';
        M2 := 1;
        OnARead(M2, Seen);
        ProcLog += 'M read:' + Seen + '>' + Format(M2) + '|' + Format(M2, 0, 2) + ';';
        M3 := 1;
        OnAWritten(M3, Seen);
        ProcLog += 'M written:' + Seen + '>' + Format(M3) + '|' + Format(M3, 0, 2) + ';';
        W1 := W1::Second;
        OnAIgnored(W1, Ran);
        ProcLog += 'W ignored:' + Format(W1) + '|' + Format(W1, 0, 2) + ';';
        W2 := W2::Second;
        OnARead(W2, Seen);
        ProcLog += 'W read:' + Seen + '>' + Format(W2) + '|' + Format(W2, 0, 2) + ';';
        W3 := W3::Second;
        OnAWritten(W3, Seen);
        ProcLog += 'W written:' + Seen + '>' + Format(W3) + '|' + Format(W3, 0, 2);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAIgnored(var Value: Option P,Q,R; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnARead(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;
}

codeunit 79067 "OVHP Action Card Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"OVHP Action Card", 'OnAIgnored', '', false, false)]
    local procedure HandleIgnored(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Action Card", 'OnARead', '', false, false)]
    local procedure HandleRead(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP Action Card", 'OnAWritten', '', false, false)]
    local procedure HandleWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
        Value := Value::R;
        Seen += '~' + Format(Value) + '|' + Format(Value, 0, 2);
    end;
}


// More callers and subscribers on a Card (review of #1798): a caller A,B,C,D,E holding D, memberless callers holding 0 and
// 100, a subscriber that stores the Integer 0, and two subscribers on one event (one ignores the Option, one stores R),
// raised from OnOpenPage and heard by static subscribers; one field, and one test, per claim.
page 79068 "OVHP More Card"
{
    PageType = Card;
    SourceTable = "OVHP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(FiveMembersLog; FiveMembersLog) { ApplicationArea = All; Editable = false; }
            field(MemberlessLog; MemberlessLog) { ApplicationArea = All; Editable = false; }
            field(ZeroLog; ZeroLog) { ApplicationArea = All; Editable = false; }
            field(TwiceLog; TwiceLog) { ApplicationArea = All; Editable = false; }
        }
    }

    trigger OnOpenPage()
    var
        V5: Option A,B,C,D,E;
        M0: Option;
        M100: Option;
        MZero: Option;
        WZero: Option First,Second,Third;
        MTwice: Option;
        WTwice: Option First,Second,Third;
        Seen: Text;
    begin
        V5 := V5::D;
        Seen := '';
        OnMoreRead(V5, Seen);
        FiveMembersLog := 'V5 read:' + Seen + '>' + Format(V5) + '|' + Format(V5, 0, 2);
        M0 := 0;
        Seen := '';
        OnMoreRead(M0, Seen);
        MemberlessLog := 'M0 read:' + Seen + '>' + Format(M0) + '|' + Format(M0, 0, 2) + ';';
        M100 := 100;
        Seen := '';
        OnMoreRead(M100, Seen);
        MemberlessLog += 'M100 read:' + Seen + '>' + Format(M100) + '|' + Format(M100, 0, 2);
        MZero := 1;
        Seen := '';
        OnMoreZero(MZero, Seen);
        ZeroLog := 'M zero:' + Seen + '>' + Format(MZero) + '|' + Format(MZero, 0, 2) + ';';
        WZero := WZero::Second;
        Seen := '';
        OnMoreZero(WZero, Seen);
        ZeroLog += 'W zero:' + Seen + '>' + Format(WZero) + '|' + Format(WZero, 0, 2);
        MTwice := 1;
        Seen := '';
        OnMoreTwice(MTwice, Seen);
        TwiceLog := 'M twice:' + Seen + '>' + Format(MTwice) + '|' + Format(MTwice, 0, 2) + ';';
        WTwice := WTwice::Second;
        Seen := '';
        OnMoreTwice(WTwice, Seen);
        TwiceLog += 'W twice:' + Seen + '>' + Format(WTwice) + '|' + Format(WTwice, 0, 2);
    end;

    var
        FiveMembersLog: Text;
        MemberlessLog: Text;
        ZeroLog: Text;
        TwiceLog: Text;

    [IntegrationEvent(false, false)]
    local procedure OnMoreRead(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMoreZero(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMoreTwice(var Value: Option P,Q,R; var Seen: Text)
    begin
    end;
}

codeunit 79069 "OVHP More Card Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"OVHP More Card", 'OnMoreRead', '', false, false)]
    local procedure HandleRead(var Value: Option P,Q,R; var Seen: Text)
    begin
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP More Card", 'OnMoreZero', '', false, false)]
    local procedure HandleZero(var Value: Option P,Q,R; var Seen: Text)
    begin
        Value := 0;
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP More Card", 'OnMoreTwice', '', false, false)]
    local procedure HandleTwiceIgnored()
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVHP More Card", 'OnMoreTwice', '', false, false)]
    local procedure HandleTwiceWritten(var Value: Option P,Q,R; var Seen: Text)
    begin
        Value := Value::R;
        Seen := Format(Value) + '|' + Format(Value, 0, 2);
    end;
}
