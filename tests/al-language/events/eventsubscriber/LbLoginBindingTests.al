// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-manual-binding
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/LbXaLoginBinding.al (publisher, subscribers, holders,
//   table 99198, page 99198, codeunits 99162-99197); XApp B tests/al-language-xapp-b/LbXbLoginBinding.al (52400-52402, 52405);
//   codeunits 71945, 71950, 71952-71954 and 71956 of this app (below).
// Probe (al-runner issue 10624): a manual event binding made during login and kept by a SingleInstance codeunit (or a
//   SingleInstance subscriber), seen from the tests. Codeunit A runs first, codeunit B after it in the same session.
// The login subscribers run for every test codeunit of the run. They do nothing for other tests: they only bind subscribers and
//   fill lists, write nothing to the database, and every bound subscriber listens to an event that only these tests raise, or
//   filters to this probe's own table or caption area.
// BC result, measured on a local BC 28.5 with a standalone copy of these objects (three apps, one session for all test
//   codeunits); 27 and 29 were not measured before this pull request's CI run:
//   holder shape (codeunit and Boolean, a third global, an array, one codeunit level deeper), holder app and subscriber app do not
//   matter; subscriber globals are kept across tests and test codeunits; each bound instance is called once per raise, in binding
//   order; UnbindSubscription ends the binding for the later codeunit too, and BindSubscription there returns true; a List held by
//   the holder and by a keeper is one List; the OnResolveCaptionClass subscriber is raised at the first page open only; the
//   database trigger setup is asked once, in the DeleteAll or the first insert after it, and not at the second insert.
// Not measured: which of the two asks for the database trigger setup; two sessions; a holder of a Microsoft app.
// BC versions: 27 - 29

// held by "LT LB Hold Own"
codeunit 71950 "LT LB Sub Own"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnOwn', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + Tag + ' c' + Format(Calls) + ')';
    end;
}

// singleinstance-shared-on-purpose: both test codeunits reach what the login bound through this holder.
codeunit 71945 "LT LB Hold Own"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB Sub Own";
        Done: Boolean;

    procedure BindAtLogin()
    begin
        if Done then
            exit;
        Sub.SetTag('own');
        Done := BindSubscription(Sub);
    end;

    procedure SetTag(NewTag: Text)
    begin
        Sub.SetTag(NewTag);
    end;
}

// a holder of this app that keeps subscribers of XApp A
codeunit 71952 "LT LB Hold Dep"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Main";
        Sub2: Codeunit "LT LB XA Sub Main2";
        Bound: Boolean;
        Bound2: Boolean;

    procedure BindByDepLogin()
    begin
        if Bound then
            exit;
        Bound := BindSubscription(Sub);
    end;

    procedure BindByMainLogin()
    begin
        if Bound2 then
            exit;
        Bound2 := BindSubscription(Sub2);
    end;
}

codeunit 71953 "LT LB Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Hold: Codeunit "LT LB Hold Own";
        HoldDep: Codeunit "LT LB Hold Dep";
    begin
        Hold.BindAtLogin();
        HoldDep.BindByMainLogin();
    end;

    // raised by XApp A's login subscriber
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnBindInMain', '', false, false)]
    local procedure OnBindInMain()
    var
        HoldDep: Codeunit "LT LB Hold Dep";
    begin
        HoldDep.BindByDepLogin();
    end;
}

codeunit 71954 "LT LB Login Binding A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure HolderShapes_EventsOnly()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "LT LB XA Pub";
    begin
        // No holder is read here: the bound instances are reached by raising events only.
        Observer.Observe('holder with a Boolean', Pub.Ask('Plain'));
        Observer.Observe('holder with a third global', Pub.Ask('Third'));
        Observer.Observe('holder in another app than the subscriber', Pub.Ask('Other'));
        Observer.Observe('subscriber of another app with a global', Pub.Ask('OtherG'));
        Observer.Observe('holder in the app under test, bound at the dependency login', Pub.Ask('MainByDep'));
        Observer.Observe('holder in the app under test, bound at its own login', Pub.Ask('MainByMain'));
        Observer.Expect('holder with a Boolean', '(plain)');
        Observer.Expect('holder with a third global', '(third)');
        Observer.Expect('holder in another app than the subscriber', '(plain)');
        Observer.Expect('subscriber of another app with a global', '(c1)');
        Observer.Expect('holder in the app under test, bound at the dependency login', '(main)');
        Observer.Expect('holder in the app under test, bound at its own login', '(main2)');
        Observer.Verify();
    end;

    [Test]
    procedure BoundInstances_ReadThenChange()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "LT LB XA Pub";
        G: Codeunit "LT LB XA Hold G";
        Two: Codeunit "LT LB XA Hold Two";
        SI: Codeunit "LT LB XA Sub SI";
        Arr: Codeunit "LT LB XA Hold Arr";
        Deep: Codeunit "LT LB XA Hold Deep";
        HInt: Codeunit "LT LB XA Hold Int";
        Own: Codeunit "LT LB Hold Own";
    begin
        Observer.Observe('holder global', Pub.Ask('G'));
        Observer.Observe('holder global state', G.State());
        Observer.Observe('two instances', Pub.Ask('Two'));
        Observer.Observe('two instances bound in reverse', Pub.Ask('Rev'));
        Observer.Observe('SingleInstance subscriber', Pub.Ask('SI'));
        Observer.Observe('array', Pub.Ask('Arr'));
        Observer.Observe('one level deeper', Pub.Ask('Deep'));
        Observer.Observe('holder with Boolean and Integer', Pub.Ask('Int'));
        Observer.Observe('holder with Boolean and Integer state', HInt.State());
        Observer.Observe('own holder and subscriber', Pub.Ask('Own'));

        G.SetTag('changedA');
        Two.SetTag('changedA');
        SI.SetTag('changedA');
        Arr.SetTag('changedA');
        Deep.SetTag('changedA');
        HInt.Bump();
        Own.SetTag('changedA');

        Observer.Expect('holder global', '(login c1)');
        Observer.Expect('holder global state', 'login c1 b=Yes');
        Observer.Expect('two instances', '(first c1)(second c1)');
        Observer.Expect('two instances bound in reverse', '(second c1)(first c1)');
        Observer.Expect('SingleInstance subscriber', '(si c1)');
        Observer.Expect('array', '(arr1 c1)(arr2 c1)');
        Observer.Expect('one level deeper', '(deep c1)');
        Observer.Expect('holder with Boolean and Integer', '(c1)');
        Observer.Expect('holder with Boolean and Integer state', 'Yes 42');
        Observer.Expect('own holder and subscriber', '(own c1)');
        Observer.Verify();
    end;

    [Test]
    procedure BoundInstances_NextTest()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "LT LB XA Pub";
        SI: Codeunit "LT LB XA Sub SI";
        HInt: Codeunit "LT LB XA Hold Int";
    begin
        Observer.Observe('holder global', Pub.Ask('G'));
        Observer.Observe('two instances', Pub.Ask('Two'));
        Observer.Observe('SingleInstance subscriber', Pub.Ask('SI'));
        Observer.Observe('SingleInstance subscriber state', SI.State());
        Observer.Observe('array', Pub.Ask('Arr'));
        Observer.Observe('one level deeper', Pub.Ask('Deep'));
        Observer.Observe('holder with Boolean and Integer state', HInt.State());
        Observer.Observe('subscriber of another app with a global', Pub.Ask('OtherG'));
        Observer.Observe('own holder and subscriber', Pub.Ask('Own'));
        Observer.Expect('holder global', '(changedA c2)');
        Observer.Expect('two instances', '(changedA c2)(second c2)');
        Observer.Expect('SingleInstance subscriber', '(changedA c2)');
        Observer.Expect('SingleInstance subscriber state', 'changedA c2');
        Observer.Expect('array', '(changedA c2)(arr2 c2)');
        Observer.Expect('one level deeper', '(changedA c2)');
        Observer.Expect('holder with Boolean and Integer state', 'Yes 43');
        Observer.Expect('subscriber of another app with a global', '(c2)');
        Observer.Expect('own holder and subscriber', '(changedA c2)');
        Observer.Verify();
    end;

    [Test]
    procedure SharedList_SameAndOtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Keeper: Codeunit "LT LB XA Keeper";
        HOwn: Codeunit "LT LB XA Hold List";
        HOther: Codeunit "LT LB XB Hold List";
    begin
        // The keeper adds first; no holder has been read yet.
        Keeper.AddOwn('own');
        Keeper.AddOther('other');
        Observer.Observe('holder of the same app', HOwn.Join());
        Observer.Observe('holder of another app', HOther.Join());
        HOwn.Add('holder');
        HOther.Add('holder');
        Observer.Observe('keeper, list of the same app', Keeper.JoinOwn());
        Observer.Observe('keeper, list of another app', Keeper.JoinOther());
        Observer.Expect('holder of the same app', 'login;own;');
        Observer.Expect('holder of another app', 'login;other;');
        Observer.Expect('keeper, list of the same app', 'login;own;holder;');
        Observer.Expect('keeper, list of another app', 'login;other;holder;');
        Observer.Verify();
    end;

    [Test]
    procedure PageWithOwnCaptionArea_FirstOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT LB XA Log";
        Card: TestPage "LT LB XA Row Card";
    begin
        Observer.Observe('before the open', Log.Take());
        Card.OpenView();
        Observer.Observe('first open', Log.Take());
        Observer.Observe('first caption', Card.Val.Caption());
        Observer.Observe('at the Caption call', Log.Take());
        Card.Close();
        Observer.Expect('before the open', '');
        Observer.Expect('first open', '(static)(bound)');
        Observer.Expect('first caption', 'SB');
        Observer.Expect('at the Caption call', '');
        Observer.Verify();
    end;

    [Test]
    procedure PageWithOwnCaptionArea_SecondOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT LB XA Log";
        Card: TestPage "LT LB XA Row Card";
    begin
        Log.Take();
        Card.OpenView();
        Observer.Observe('second open', Log.Take());
        Observer.Observe('second caption', Card.Val.Caption());
        Card.Close();
        Observer.Expect('second open', '');
        Observer.Expect('second caption', 'SB');
        Observer.Verify();
    end;

    [Test]
    procedure TriggerSetup_FirstAndSecondInsert()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT LB XA Log";
        Row: Record "LT LB XA Row";
    begin
        Log.Take();
        Row.DeleteAll();
        Row."Entry No." := 1;
        Row.Insert();
        Observer.Observe('DeleteAll and first insert', Log.Take());
        Row."Entry No." := 2;
        Row.Insert(true);
        Observer.Observe('second insert', Log.Take());
        Observer.Expect('DeleteAll and first insert','(setup asked)(bound insert)(database insert)');
        Observer.Expect('second insert', '(bound insert)(database insert)');
        Observer.Verify();
    end;

    [Test]
    procedure Unbind_EndsTheBinding()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "LT LB XA Pub";
        Unb: Codeunit "LT LB XA Hold Unbind";
    begin
        Observer.Observe('before', Pub.Ask('Unbind'));
        Observer.Observe('unbound', Format(Unb.Unbind()));
        Observer.Observe('after', Pub.Ask('Unbind'));
        Observer.Expect('before', '(c1)');
        Observer.Expect('unbound', 'Yes');
        Observer.Expect('after', '');
        Observer.Verify();
    end;
}

codeunit 71956 "LT LB Login Binding B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure BoundInstances_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "LT LB XA Pub";
        HInt: Codeunit "LT LB XA Hold Int";
    begin
        Observer.Observe('holder global', Pub.Ask('G'));
        Observer.Observe('two instances', Pub.Ask('Two'));
        Observer.Observe('two instances bound in reverse', Pub.Ask('Rev'));
        Observer.Observe('SingleInstance subscriber', Pub.Ask('SI'));
        Observer.Observe('array', Pub.Ask('Arr'));
        Observer.Observe('one level deeper', Pub.Ask('Deep'));
        Observer.Observe('holder with Boolean and Integer state', HInt.State());
        Observer.Observe('holder with a Boolean', Pub.Ask('Plain'));
        Observer.Observe('subscriber of another app with a global', Pub.Ask('OtherG'));
        Observer.Observe('holder in the app under test, bound at the dependency login', Pub.Ask('MainByDep'));
        Observer.Observe('own holder and subscriber', Pub.Ask('Own'));
        Observer.Expect('holder global', '(changedA c3)');
        Observer.Expect('two instances', '(changedA c3)(second c3)');
        Observer.Expect('two instances bound in reverse', '(second c2)(first c2)');
        Observer.Expect('SingleInstance subscriber', '(changedA c3)');
        Observer.Expect('array', '(changedA c3)(arr2 c3)');
        Observer.Expect('one level deeper', '(changedA c3)');
        Observer.Expect('holder with Boolean and Integer state', 'Yes 43');
        Observer.Expect('holder with a Boolean', '(plain)');
        Observer.Expect('subscriber of another app with a global', '(c3)');
        Observer.Expect('holder in the app under test, bound at the dependency login', '(main)');
        Observer.Expect('own holder and subscriber', '(changedA c3)');
        Observer.Verify();
    end;

    [Test]
    procedure SharedList_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Keeper: Codeunit "LT LB XA Keeper";
        HOwn: Codeunit "LT LB XA Hold List";
        HOther: Codeunit "LT LB XB Hold List";
    begin
        Observer.Observe('holder of the same app', HOwn.Join());
        Observer.Observe('holder of another app', HOther.Join());
        Observer.Observe('keeper, list of the same app', Keeper.JoinOwn());
        Observer.Observe('keeper, list of another app', Keeper.JoinOther());
        Observer.Expect('holder of the same app', 'login;own;holder;');
        Observer.Expect('holder of another app', 'login;other;holder;');
        Observer.Expect('keeper, list of the same app', 'login;own;holder;');
        Observer.Expect('keeper, list of another app', 'login;other;holder;');
        Observer.Verify();
    end;

    [Test]
    procedure PageAndInsert_SecondCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT LB XA Log";
        Card: TestPage "LT LB XA Row Card";
        Row: Record "LT LB XA Row";
    begin
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('caption', Card.Val.Caption());
        Card.Close();
        Row.DeleteAll();
        Log.Take();
        Row."Entry No." := 1;
        Row.Insert();
        Observer.Observe('insert', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('caption', 'SB');
        Observer.Expect('insert', '(bound insert)(database insert)');
        Observer.Verify();
    end;

    [Test]
    procedure Unbind_StaysAndBindsAgain()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "LT LB XA Pub";
        Unb: Codeunit "LT LB XA Hold Unbind";
    begin
        Observer.Observe('before', Pub.Ask('Unbind'));
        Observer.Observe('bound again', Format(Unb.BindAgain()));
        Observer.Observe('after', Pub.Ask('Unbind'));
        Observer.Expect('before', '');
        Observer.Expect('bound again', 'Yes');
        Observer.Expect('after', '(c2)');
        Observer.Verify();
    end;
}
