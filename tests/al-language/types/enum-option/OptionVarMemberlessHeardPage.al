// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 79040..79044 (OVHP Row, OVHP Card, OVHP Subscribers,
//   OVHP Page Publisher Tests, OVHP Manual Subscribers)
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
// Facts: values are Format|ordinal, 'seen>after' is what the subscriber saw, then the caller's variable after the call.
//   Expected literals are what BC returned (see BC versions). A bound manual subscriber answers as a static one; while it
//   is not bound nothing runs and the caller keeps its value.
// Skipped cells: a page publisher raised from a codeunit (a page's event publisher is called only through a page
//   variable, which is the global-procedure cell), a page subscriber, and the other event contracts (BusinessEvent,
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
    end;

    var
        OpenLog: Text;
        GetRecordLog: Text;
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
