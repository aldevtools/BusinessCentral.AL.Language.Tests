// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures used: Probe Observer (69160); this app's subscribers tests/al-language/events/subscriber-by-id/SbiCodeunitSubs.al (79952 - 79957, 79980, 79981);
//   XApp A tests/al-language-xapp-a/SbiCodeunitXaSubs.al (memo 79950, subscribers 79977, 79978); XApp B tests/al-language-xapp-b/SbiCodeunitXbSubs.al
//   (publisher 79951, subscribers 79970 - 79975); XApp C tests/al-language-xapp-c/SbiCodeunitXcSubs.al (79960, 79961).
// Probe (al-runner issue 10531, follow-up of corpus pull request 2079, which pinned subscribers of Microsoft TABLE events by id): is a subscriber that names
//   a CODEUNIT by object id ([EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)], the Microsoft codeunit "System
//   Initialization") bound and run exactly like the one that names it by name? Cells, each with subscribers in three dependency apps and in the app under
//   test, by id and by name, with the default flags and with SkipOnMissingLicense and SkipOnMissingPermission both true:
//   - a codeunit of XApp B (IntegrationEvent, BusinessEvent, IntegrationEvent with IncludeSender, a var Text parameter the subscribers append to), and
//     manual subscribers of it (BindSubscription / UnbindSubscription) in the app under test and in XApp B;
//   - the events OnBeforeFormatAddr, OnFormatAddrOnAfterGetCountry and OnAfterFormatAddress of the Base Application codeunit "Format Address" (365),
//     raised by one FormatAddr call, and the var parameters AddrArray and IsHandled written by by-id and by-name subscribers;
//   - OnAfterInitialization and OnAfterLogin of the System Application codeunit "System Initialization" (150) and OnCompanyOpen and
//     OnCompanyOpenCompleted of the platform codeunit "Company Triggers" (2000000003), noted when the test session starts, and read in the first and the
//     last test of this codeunit; codeunits with several login subscribers that are declared out of name order and mix by id and by name.
// Probe: written against local BC service tiers (27.5, 28.5 and 29.0); every literal asserted below is what BC produced. The CI matrix checks them again.
// BC result (the same on 27.5, 28.5 and 29.0):
//   1. A subscriber that names the codeunit by id is called exactly like one that names it by name, for a codeunit of a dependency app, for a Microsoft
//      codeunit of the Base Application (365), of the System Application (150) and for a platform codeunit (2000000003), in the app under test and in a
//      dependency app, with the default flags and with SkipOnMissingLicense = true and SkipOnMissingPermission = true.
//   2. Order on one event: the dependency apps in dependency order (XApp A, B, C) before the app under test; inside one app by codeunit id (XApp A: 79977
//      by name, then 79978 by id; XApp C, which has the lowest ids of the dependencies, still runs after XApp B). The form (by id or by name) does not
//      change the order, and neither do app codeunit ids below (79952 - 79957) or above (79980, 79981) those of the dependencies. Inside one codeunit
//      the subscribers run in the alphabetical order of their procedure names, whichever form each uses (Alpha, Bravo, Mike, Zulu).
//   3. One FormatAddr call raises the three events one after the other: all subscribers of OnBeforeFormatAddr, then all of OnFormatAddrOnAfterGetCountry,
//      then all of OnAfterFormatAddress. By-id and by-name subscribers see the var parameters: every subscriber appended its tag to AddrArray[1] in
//      that order, and IsHandled set to true by them made FormatAddr return before OnAfterFormatAddress (no subscriber of that event ran).
//   4. A var Text parameter of the own codeunit events (IntegrationEvent, BusinessEvent, IncludeSender) carries every subscriber's tag back to the
//      caller; with IncludeSender the subscriber's Sender is the publisher codeunit. Manual subscribers, by id and by name, run only while bound, in
//      the place of their app (dependency apps before the app under test).
//   5. The test session raises OnAfterInitialization, OnCompanyOpen, OnAfterLogin and OnCompanyOpenCompleted once, in this order, all subscribers of one
//      event before the next event, in the order of 2; the subscribers are not called again for the later tests of the codeunit.
// Not measured: BusinessEvent and IncludeSender on a Microsoft codeunit (no suitable event could be raised by a test), manual subscribers of a Microsoft
//   codeunit, platform codeunits other than "Company Triggers" from a dependency app, other Microsoft codeunit events than those listed, the order against
//   the subscribers of the login-matrix apps of tests/al-language-login-session and against other apps' login subscribers (they use their own memos).
// BC versions: 27 - 29

codeunit 79990 "LT SBC Codeunit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Own_IntegrationEvent_Order()
    var
        Publisher: Codeunit "LT SBC XB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('raise', Publisher.RaiseIntegration());
        Observer.Observe('raise again', Publisher.RaiseIntegration());
        Observer.Expect('raise', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('raise again', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Verify();
    end;

    [Test]
    procedure Own_BusinessEvent_Order()
    var
        Publisher: Codeunit "LT SBC XB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('raise', Publisher.RaiseBusiness());
        Observer.Observe('raise again', Publisher.RaiseBusiness());
        Observer.Expect('raise', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('raise again', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Verify();
    end;

    [Test]
    procedure Own_IncludeSender_Order()
    var
        Publisher: Codeunit "LT SBC XB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('raise', Publisher.RaiseSender());
        Observer.Observe('raise again', Publisher.RaiseSender());
        Observer.Expect('raise', 'DI(pub);DN(pub);DSI(pub);DSN(pub);AIL(pub);ANL(pub);ASI(pub);ASN(pub);AIH(pub);ANH(pub);');
        Observer.Expect('raise again', 'DI(pub);DN(pub);DSI(pub);DSN(pub);AIL(pub);ANL(pub);ASI(pub);ASN(pub);AIH(pub);ANH(pub);');
        Observer.Verify();
    end;

    [Test]
    procedure Own_ManualSubscribers_BindUnbind()
    var
        Publisher: Codeunit "LT SBC XB Publisher";
        DepManual: Codeunit "LT SBC XB Manual";
        AppManual: Codeunit "LT SBC Manual";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('before bind', Publisher.RaiseIntegration());
        BindSubscription(AppManual);
        Observer.Observe('app manual bound', Publisher.RaiseIntegration());
        BindSubscription(DepManual);
        Observer.Observe('both bound', Publisher.RaiseIntegration());
        UnbindSubscription(AppManual);
        Observer.Observe('dependency manual bound', Publisher.RaiseIntegration());
        UnbindSubscription(DepManual);
        Observer.Observe('after unbind', Publisher.RaiseIntegration());
        Observer.Expect('before bind', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('app manual bound', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AMI;AMN;AIH;ANH;');
        Observer.Expect('both bound', 'DI;DN;DSI;DSN;DMI;DMN;AIL;ANL;ASI;ASN;AMI;AMN;AIH;ANH;');
        Observer.Expect('dependency manual bound', 'DI;DN;DSI;DSN;DMI;DMN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('after unbind', 'DI;DN;DSI;DSN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Verify();
    end;

    [Test]
    procedure Microsoft_FormatAddress_OneCallSequence()
    var
        FormatAddress: Codeunit "Format Address";
        Memo: Codeunit "LT SBC XA Memo";
        AddrArray: array[8] of Text[100];
        Observer: Codeunit "Probe Observer";
    begin
        Memo.Take();
        FormatAddress.FormatAddr(AddrArray, '', '', '', '', '', '', '', '', 'XQ');
        Observer.Observe('call', Memo.Take());
        FormatAddress.FormatAddr(AddrArray, '', '', '', '', '', '', '', '', 'XQ');
        Observer.Observe('call again', Memo.Take());
        Observer.Expect('call', 'XN:before;XI:before;DI:before;DN:before;DSI:before;DSN:before;CI:before;CN:before;AIL:before;ANL:before;ASI:before;ASN:before;AIH:before;ANH:before;XN:country;XI:country;DI:country;DN:country;DSI:country;DSN:country;CI:country;CN:country;AIL:country;ANL:country;ASI:country;ASN:country;AIH:country;ANH:country;XN:after;XI:after;DI:after;DN:after;DSI:after;DSN:after;CI:after;CN:after;AIL:after;ANL:after;ASI:after;ASN:after;AIH:after;ANH:after;');
        Observer.Expect('call again', 'XN:before;XI:before;DI:before;DN:before;DSI:before;DSN:before;CI:before;CN:before;AIL:before;ANL:before;ASI:before;ASN:before;AIH:before;ANH:before;XN:country;XI:country;DI:country;DN:country;DSI:country;DSN:country;CI:country;CN:country;AIL:country;ANL:country;ASI:country;ASN:country;AIH:country;ANH:country;XN:after;XI:after;DI:after;DN:after;DSI:after;DSN:after;CI:after;CN:after;AIL:after;ANL:after;ASI:after;ASN:after;AIH:after;ANH:after;');
        Observer.Verify();
    end;

    [Test]
    procedure Microsoft_FormatAddress_HandledByVarParameter()
    var
        FormatAddress: Codeunit "Format Address";
        Memo: Codeunit "LT SBC XA Memo";
        AddrArray: array[8] of Text[100];
        Observer: Codeunit "Probe Observer";
    begin
        Memo.Take();
        Memo.SetHandle(true);
        FormatAddress.FormatAddr(AddrArray, 'Name', '', '', '', '', '', '', '', 'XQ');
        Memo.SetHandle(false);
        Observer.Observe('calls', Memo.Take());
        Observer.Observe('line 1', AddrArray[1]);
        Observer.Observe('line 2', AddrArray[2]);
        Observer.Expect('calls', 'XN:before;XI:before;DI:before;DN:before;DSI:before;DSN:before;CI:before;CN:before;AIL:before;ANL:before;ASI:before;ASN:before;AIH:before;ANH:before;XN:country;XI:country;DI:country;DN:country;DSI:country;DSN:country;CI:country;CN:country;AIL:country;ANL:country;ASI:country;ASN:country;AIH:country;ANH:country;');
        Observer.Expect('line 1', 'XN;XI;DI;DN;DSI;DSN;CI;CN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('line 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure SystemInitialization_Login_Sequence()
    var
        Memo: Codeunit "LT SBC XA Memo";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('init', Memo.LoginOf('init'));
        Observer.Observe('open', Memo.LoginOf('open'));
        Observer.Observe('login', Memo.LoginOf('login'));
        Observer.Observe('completed', Memo.LoginOf('completed'));
        Observer.Observe('all', Memo.LoginAll());
        Observer.Expect('init', 'XN;XI;DI;DN;DSI;DSN;CI;CN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('open', 'XN;XI;DI;DN;DSI;DSN;CI;CN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('login', 'XN;XI;DI;DN;DSI;DSN;DA;DB;DM;DZ;CI;CN;AIL;ANL;ASI;ASN;AA;AB;AM;AZ;AIH;ANH;');
        Observer.Expect('completed', 'XN;XI;DI;DN;DSI;DSN;CI;CN;AIL;ANL;ASI;ASN;AIH;ANH;');
        Observer.Expect('all', 'init:XN;init:XI;init:DI;init:DN;init:DSI;init:DSN;init:CI;init:CN;init:AIL;init:ANL;init:ASI;init:ASN;init:AIH;init:ANH;open:XN;open:XI;open:DI;open:DN;open:DSI;open:DSN;open:CI;open:CN;open:AIL;open:ANL;open:ASI;open:ASN;open:AIH;open:ANH;login:XN;login:XI;login:DI;login:DN;login:DSI;login:DSN;login:DA;login:DB;login:DM;login:DZ;login:CI;login:CN;login:AIL;login:ANL;login:ASI;login:ASN;login:AA;login:AB;login:AM;login:AZ;login:AIH;login:ANH;completed:XN;completed:XI;completed:DI;completed:DN;completed:DSI;completed:DSN;completed:CI;completed:CN;completed:AIL;completed:ANL;completed:ASI;completed:ASN;completed:AIH;completed:ANH;');
        Observer.Verify();
    end;

    [Test]
    procedure SystemInitialization_Login_SameAfterTests()
    var
        Memo: Codeunit "LT SBC XA Memo";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('all', Memo.LoginAll());
        Observer.Expect('all', 'init:XN;init:XI;init:DI;init:DN;init:DSI;init:DSN;init:CI;init:CN;init:AIL;init:ANL;init:ASI;init:ASN;init:AIH;init:ANH;open:XN;open:XI;open:DI;open:DN;open:DSI;open:DSN;open:CI;open:CN;open:AIL;open:ANL;open:ASI;open:ASN;open:AIH;open:ANH;login:XN;login:XI;login:DI;login:DN;login:DSI;login:DSN;login:DA;login:DB;login:DM;login:DZ;login:CI;login:CN;login:AIL;login:ANL;login:ASI;login:ASN;login:AA;login:AB;login:AM;login:AZ;login:AIH;login:ANH;completed:XN;completed:XI;completed:DI;completed:DN;completed:DSI;completed:DSN;completed:CI;completed:CN;completed:AIL;completed:ANL;completed:ASI;completed:ASN;completed:AIH;completed:ANH;');
        Observer.Verify();
    end;
}
