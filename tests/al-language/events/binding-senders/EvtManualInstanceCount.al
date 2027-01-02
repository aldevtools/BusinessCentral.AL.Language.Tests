// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// "Active Manual Instances" of table "Event Subscription" counts the bound instances of the subscriber codeunit: every row of
// that codeunit carries the same number, for an event of a codeunit, for an event a table extension declares and for a table
// trigger event. Binding one instance twice does not count twice, and an instance that goes out of scope is no longer counted.
// BC versions: 27.5+

// local object: the table extension and the subscribers need a table whose rows and events no other test touches.
table 68441 "EVT AMI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: declares the extension event whose subscriber row the test reads.
tableextension 68441 "EVT AMI Row Ext" extends "EVT AMI Row"
{
    [IntegrationEvent(false, false)]
    local procedure OnAmiExtensionEvent()
    begin
    end;
}

// local object: the publisher of the codeunit event; the rows of its subscribers are counted by the test.
codeunit 68442 "EVT AMI Publisher"
{
    [IntegrationEvent(false, false)]
    local procedure OnAmiCodeunitEvent()
    begin
    end;
}

// local object: the test asserts the rows of this manual subscriber, so no other test may bind it.
codeunit 68443 "EVT AMI Manual Sub"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"EVT AMI Row", 'OnAmiExtensionEvent', '', false, false)]
    local procedure OnExtension()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT AMI Publisher", 'OnAmiCodeunitEvent', '', false, false)]
    local procedure OnCodeunit()
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"EVT AMI Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnTrigger(var Rec: Record "EVT AMI Row")
    begin
    end;
}

// local object: a second manual subscriber codeunit of the same event, to show the count is per subscriber codeunit.
codeunit 68444 "EVT AMI Other Sub"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"EVT AMI Row", 'OnAmiExtensionEvent', '', false, false)]
    local procedure OnOtherExtension()
    begin
    end;
}

// local object: a manual SingleInstance subscriber, whose variables all reach one instance.
codeunit 68445 "EVT AMI Single Sub"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"EVT AMI Row", 'OnAmiExtensionEvent', '', false, false)]
    local procedure OnSingleExtension()
    begin
    end;
}

codeunit 68446 "EVT AMI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure BindSubscription_TwoInstances_EveryRowReadsTwo()
    // CLAIM: with two instances of a manual subscriber codeunit bound, its rows for the codeunit event, the extension event and the trigger event each read Active Manual Instances = 2.
    var
        First: Codeunit "EVT AMI Manual Sub";
        Second: Codeunit "EVT AMI Manual Sub";
    begin
        Initialize();
        Assert.IsTrue(BindSubscription(First), 'first bind');
        Assert.IsTrue(BindSubscription(Second), 'second bind');

        Assert.AreEqual('OnCodeunit=2;OnExtension=2;OnTrigger=2;', Counts(), 'rows with two bound instances');
    end;

    [Test]
    procedure UnbindSubscription_OneOfThreeInstances_RowsReadTwo()
    // CLAIM: three bound instances read 3 on each row, and unbinding the middle one leaves 2.
    var
        Instances: array[3] of Codeunit "EVT AMI Manual Sub";
        i: Integer;
    begin
        Initialize();
        for i := 1 to 3 do
            BindSubscription(Instances[i]);
        Assert.AreEqual('OnCodeunit=3;OnExtension=3;OnTrigger=3;', Counts(), 'rows with three bound instances');

        UnbindSubscription(Instances[2]);

        Assert.AreEqual('OnCodeunit=2;OnExtension=2;OnTrigger=2;', Counts(), 'rows after unbinding one');
    end;

    [Test]
    procedure BindSubscription_SameInstanceAgain_CountStaysOne()
    // CLAIM: binding a bound instance again returns false and the rows still read 1.
    var
        Instance: Codeunit "EVT AMI Manual Sub";
        Again: Boolean;
    begin
        Initialize();
        BindSubscription(Instance);

        Again := BindSubscription(Instance);

        Assert.IsFalse(Again, 'second bind of the same instance');
        Assert.AreEqual('OnCodeunit=1;OnExtension=1;OnTrigger=1;', Counts(), 'rows after the refused bind');
    end;

    [Test]
    procedure BindSubscription_AssignedVariable_IsTheSameInstance()
    // CLAIM: a variable assigned from another refers to the same instance: binding it after the first is refused and the rows read 1.
    var
        Instance: Codeunit "EVT AMI Manual Sub";
        Assigned: Codeunit "EVT AMI Manual Sub";
        Again: Boolean;
    begin
        Initialize();
        Assigned := Instance;
        BindSubscription(Instance);

        Again := BindSubscription(Assigned);

        Assert.IsFalse(Again, 'bind through the assigned variable');
        Assert.AreEqual('OnCodeunit=1;OnExtension=1;OnTrigger=1;', Counts(), 'rows after the refused bind');
    end;

    [Test]
    procedure ActiveManualInstances_InstanceOutOfScope_IsNoLongerCounted()
    // CLAIM: a second instance bound by a called procedure is counted inside it and no longer after it returns.
    var
        Instance: Codeunit "EVT AMI Manual Sub";
        Inside: Text;
    begin
        Initialize();
        BindSubscription(Instance);

        BindInCalledProcedure(Inside);

        Assert.AreEqual('OnCodeunit=2;OnExtension=2;OnTrigger=2;', Inside, 'rows inside the called procedure');
        Assert.AreEqual('OnCodeunit=1;OnExtension=1;OnTrigger=1;', Counts(), 'rows after the local instance is gone');
    end;

    [Test]
    procedure ActiveManualInstances_OtherSubscriberCodeunitBound_IsNotCounted()
    // CLAIM: an instance of another codeunit subscribing to the same event does not change the first codeunit's count.
    var
        Instance: Codeunit "EVT AMI Manual Sub";
        Other: Codeunit "EVT AMI Other Sub";
        Second: Codeunit "EVT AMI Manual Sub";
    begin
        Initialize();
        BindSubscription(Instance);
        BindSubscription(Second);

        BindSubscription(Other);

        Assert.AreEqual('OnCodeunit=2;OnExtension=2;OnTrigger=2;', Counts(), 'rows of the first codeunit');
        Assert.AreEqual('1;', CountOf(Codeunit::"EVT AMI Other Sub", 'OnOtherExtension'), 'row of the other codeunit');
    end;

    [Test]
    procedure SetRange_ActiveManualInstances_FindsTheRowsWithThatCount()
    // CLAIM: a filter Active Manual Instances = 2 finds the three rows of a subscriber codeunit with two bound instances.
    var
        First: Codeunit "EVT AMI Manual Sub";
        Second: Codeunit "EVT AMI Manual Sub";
        EventSubscription: Record "Event Subscription";
    begin
        Initialize();
        BindSubscription(First);
        BindSubscription(Second);

        EventSubscription.SetRange("Subscriber Codeunit ID", Codeunit::"EVT AMI Manual Sub");
        EventSubscription.SetRange("Active Manual Instances", 2);

        Assert.AreEqual(3, EventSubscription.Count(), 'rows with two instances');
    end;

    [Test]
    procedure BindSubscription_SingleInstanceSecondVariable_CountStaysOne()
    // CLAIM: for a SingleInstance subscriber, binding a second variable returns false and the row reads 1.
    var
        First: Codeunit "EVT AMI Single Sub";
        Second: Codeunit "EVT AMI Single Sub";
        FirstBound: Boolean;
        SecondBound: Boolean;
        Row: Text;
    begin
        Initialize();
        FirstBound := BindSubscription(First);

        SecondBound := BindSubscription(Second);
        Row := CountOf(Codeunit::"EVT AMI Single Sub", 'OnSingleExtension');
        // A SingleInstance instance outlives the test, so it is unbound before the assertions.
        UnbindSubscription(First);

        Assert.IsTrue(FirstBound, 'first bind');
        Assert.IsFalse(SecondBound, 'second bind');
        Assert.AreEqual('1;', Row, 'row with both variables bound once');
    end;

    local procedure Initialize()
    var
        Row: Record "EVT AMI Row";
    begin
        Row.DeleteAll();
    end;

    local procedure BindInCalledProcedure(var Inside: Text)
    var
        Inner: Codeunit "EVT AMI Manual Sub";
    begin
        BindSubscription(Inner);
        Inside := Counts();
    end;

    local procedure Counts(): Text
    begin
        exit(
            'OnCodeunit=' + CountOf(Codeunit::"EVT AMI Manual Sub", 'OnCodeunit') +
            'OnExtension=' + CountOf(Codeunit::"EVT AMI Manual Sub", 'OnExtension') +
            'OnTrigger=' + CountOf(Codeunit::"EVT AMI Manual Sub", 'OnTrigger'));
    end;

    local procedure CountOf(SubscriberId: Integer; SubscriberFunction: Text): Text
    var
        EventSubscription: Record "Event Subscription";
    begin
        EventSubscription.SetRange("Subscriber Codeunit ID", SubscriberId);
        EventSubscription.SetRange("Subscriber Function", SubscriberFunction);
        if EventSubscription.FindFirst() then
            exit(Format(EventSubscription."Active Manual Instances", 0, 9) + ';')
        else
            exit('<no row>;');
    end;
}
