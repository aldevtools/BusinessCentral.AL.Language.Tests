// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; XApp A tests/al-language-xapp-a/SubscriberByIdXaPublisher.al (publisher 98918); XApp B
//   tests/al-language-xapp-b/SubscriberByIdXbSubscribers.al (98501, manual 98503); XApp C tests/al-language-xapp-c/SubscriberByIdXcSubscribers.al (98154).
// Object ids: codeunits 51202 (static subscribers of this app), 51203 (manual), 51204 (tests).
// local object: a subscriber codeunit per app and per binding is what the tests measure.
// Probe (al-runner issue 8470): three apps. An app declares an event in a codeunit, ANOTHER dependency app subscribes to it and names that
//   codeunit by its object id ([EventSubscriber(ObjectType::Codeunit, 98918, ...)]), and the app under test raises it. Codeunit 79990
//   (SbiCodeunitTests.al) measures a dependency app's subscribers to its OWN codeunit and to Microsoft's codeunits; codeunit 79990 reads the login
//   events in its first and last test, so these tests have a codeunit of their own.
// Tags: B* = XApp B, C* = XApp C, A* = this app; I = by id, N = by name; M before it = manual; FT / TF = SkipOnMissingLicense and
//   SkipOnMissingPermission false, true / true, false. Alpha, Bravo, Mike, Zulu (XApp B) are named after their procedures.
// Not measured: a raise when the license or the permission is missing, an isolated event, GlobalVarAccess, and a publisher app on which the
//   app under test does not depend.
// BC versions: 27, 28, 29 by CI

codeunit 51202 "EVT SubById Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnPlain', '', false, false)]
    local procedure ByIdPlain(var Log: Text)
    begin
        Log += 'AI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnPlain', '', false, false)]
    local procedure ByNamePlain(var Log: Text)
    begin
        Log += 'AN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnSkip', '', false, true)]
    local procedure ByIdFalseTrue(var Log: Text)
    begin
        Log += 'AIFT;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnSkip', '', true, false)]
    local procedure ByIdTrueFalse(var Log: Text)
    begin
        Log += 'AITF;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnSkip', '', false, true)]
    local procedure ByNameFalseTrue(var Log: Text)
    begin
        Log += 'ANFT;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnSkip', '', true, false)]
    local procedure ByNameTrueFalse(var Log: Text)
    begin
        Log += 'ANTF;';
    end;
}

codeunit 51203 "EVT SubById Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnPlain', '', false, false)]
    local procedure ByIdPlain(var Log: Text)
    begin
        Log += 'AMI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnPlain', '', false, false)]
    local procedure ByNamePlain(var Log: Text)
    begin
        Log += 'AMN;';
    end;
}

codeunit 51204 "EVT SubById Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Publisher: Codeunit "EVT SubById XA Publisher";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure IntegrationEvent_ByIdFromOtherDependency_RunsLikeByName()
    // CLAIM: a dependency app's subscriber that names a codeunit of another dependency app by id runs as the one that names it by name, app by app in dependency order.
    begin
        Initialize();

        Observer.Observe('raise', Publisher.RaisePlain());
        Observer.Observe('raise again', Publisher.RaisePlain());
        Observer.Expect('raise', 'BI;BN;CI;CN;AI;AN;');
        Observer.Expect('raise again', 'BI;BN;CI;CN;AI;AN;');
        Observer.Verify();
    end;

    [Test]
    procedure BusinessEvent_ByIdFromOtherDependency_RunsLikeByName()
    // CLAIM: the same holds for a business event.
    begin
        Initialize();

        Observer.Observe('raise', Publisher.RaiseBusiness());
        Observer.Expect('raise', 'BI;BN;');
        Observer.Verify();
    end;

    [Test]
    procedure IncludeSender_ByIdFromOtherDependency_GetsThePublisher()
    // CLAIM: the same holds for an event with IncludeSender, and the sender is the publisher.
    begin
        Initialize();

        Observer.Observe('raise', Publisher.RaiseSender());
        Observer.Expect('raise', 'BI(pub);BN(pub);');
        Observer.Verify();
    end;

    [Test]
    procedure MixedForms_InOneCodeunit_RunInNameOrder()
    // CLAIM: subscribers of one codeunit run in the order of their procedure names, whichever form each uses and wherever it is declared.
    begin
        Initialize();

        Observer.Observe('raise', Publisher.RaiseMixed());
        Observer.Expect('raise', 'Alpha;Bravo;Mike;Zulu;');
        Observer.Verify();
    end;

    [Test]
    procedure UnequalSkipFlags_ByIdAndByName_Run()
    // CLAIM: a subscriber with only one of SkipOnMissingLicense and SkipOnMissingPermission set runs, by id and by name, in a dependency app and in this app.
    begin
        Initialize();

        Observer.Observe('raise', Publisher.RaiseSkip());
        Observer.Expect('raise', 'BIFT;BITF;BNFT;BNTF;AIFT;AITF;ANFT;ANTF;');
        Observer.Verify();
    end;

    [Test]
    procedure ManualSubscribers_ByIdFromOtherDependency_RunOnlyWhileBound()
    // CLAIM: a manual subscriber of another dependency's codeunit runs only while it is bound, in the place of its app, by id and by name.
    var
        DependencyManual: Codeunit "EVT SubById XB Manual";
        AppManual: Codeunit "EVT SubById Manual";
    begin
        Initialize();

        Observer.Observe('before bind', Publisher.RaisePlain());
        BindSubscription(DependencyManual);
        Observer.Observe('dependency bound', Publisher.RaisePlain());
        BindSubscription(AppManual);
        Observer.Observe('both bound', Publisher.RaisePlain());
        UnbindSubscription(DependencyManual);
        Observer.Observe('app bound', Publisher.RaisePlain());
        UnbindSubscription(AppManual);
        Observer.Observe('after unbind', Publisher.RaisePlain());
        Observer.Expect('before bind', 'BI;BN;CI;CN;AI;AN;');
        Observer.Expect('dependency bound', 'BI;BN;BMI;BMN;CI;CN;AI;AN;');
        Observer.Expect('both bound', 'BI;BN;BMI;BMN;CI;CN;AI;AN;AMI;AMN;');
        Observer.Expect('app bound', 'BI;BN;CI;CN;AI;AN;AMI;AMN;');
        Observer.Expect('after unbind', 'BI;BN;CI;CN;AI;AN;');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Clear(Publisher);
        Clear(Observer);
    end;
}
