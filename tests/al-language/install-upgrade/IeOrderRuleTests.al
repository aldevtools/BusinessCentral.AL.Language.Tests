// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp O "LT IO Log" (50291, read through a RecordRef), "LT IO Writer" (tests/al-language-xapp-o/IoLog.al); XApp U, V, W, Y
//   "LT IO Ord Delta", "Bravo", "Alpha", "Charlie" (tests/al-language-xapp-s, -x, -w, -y: IoUSubs.al .. IoYSubs.al).
// Probe: al-runner issue 10774. IeInstallSessionTests.al pins that the subscribers of several apps run in a later app's install session in
//   the order A, D, E, T, which is neither ascending codeunit id nor install order. Which property of the app or the subscriber decides it?
//   Four apps U, V, W, Y publish right after the fixture (before A), each with one subscriber of OnCompanyOpen and OnCompanyOpenCompleted
//   that logs into XApp O's table. Y depends on U, so the order of a walk that places dependencies first differs from the plain order.
//   Every candidate predicts another order of the four apps (the properties are fixed on purpose, CONTRIBUTING.md "Multi-app fixtures"):
//     property                          order of the apps (first to last)
//     app name (Alpha, Bravo, Charlie, Delta)           Y U W V
//     publisher (Apple, Banana, Cherry, Date)           U W Y V
//     app id as text (first group 1a.., 2a.., 3a.., 4a..)  V Y U W
//     app id by SQL Server rules (last group)           U Y V W
//     app id by the bytes of the Guid (last byte of the first group)  V W U Y
//     subscriber codeunit id (50287 .. 50290)           W Y V U
//     subscriber codeunit name (Alpha .. Delta)         W V Y U
//     publish order                                     U V W Y
//   and each of them as a walk with dependencies first (Y after U): name U Y W V, publisher unchanged, id as text unchanged, SQL unchanged,
//   Guid bytes unchanged, codeunit id W U Y V, codeunit name W V U Y.
// Measured on BC 27.5, 28.5 and 29.0 (local observe of the CI legs, 2026-12-13), the same result on all three: V U Y W, in both events and
//   both companies, in every install session of an app installed after them (the sessions of U, V and W hold the apps installed so far:
//   U; V U; V U W). That is the app id as text, ascending, walking each app's dependencies first (V 1a.., then Y 2a.. after its dependency
//   U 3a.., then W 4a..). It is not app name, publisher, SQL or byte order of the id, codeunit id, codeunit name or publish order, and not
//   the plain id order (V Y U W): the dependency walk changes it. The same rule gives A, D, E, T for the older fixtures
//   (IeInstallSessionTests.al): XApp M (0b3f..) comes first and has A (cd6a..) as a dependency, XApp C (0df0..) has D (e92b..) as a dependency,
//   both before E (b4f0..), and T (f7c3..) is last. It is the rule TtSubscriberOrderTests.al measured for the subscribers of a table event in
//   a test session.
// Not measured here: apps whose dependencies form a longer chain, a dependency declared on a lower id after a higher one, equal app ids
//   with another version.
// BC versions: 27 - 29
codeunit 50286 "LT IE Order Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Tag(Company: Text): Text
    begin
        if Company = CompanyName() then
            exit('session company');
        exit('other company');
    end;

    // The app letters of one event in one company, per install session (sessions in write order), each session's letters in write order.
    // The test app does not depend on XApp O (its dependency count is asserted elsewhere), so the table 50291 is read through a RecordRef.
    local procedure OrdersOf(Kind: Text; CompanyTag: Text): Text
    var
        RecRef: RecordRef;
        Sessions: List of [Integer];
        Orders: Dictionary of [Integer, Text];
        SessionNo: Integer;
        Text: Text;
    begin
        RecRef.Open(50291);
        RecRef.Field(3).SetRange(Kind);
        if RecRef.FindSet() then
            repeat
                if Tag(Format(RecRef.Field(4).Value)) = CompanyTag then begin
                    SessionNo := RecRef.Field(5).Value;
                    if not Sessions.Contains(SessionNo) then begin
                        Sessions.Add(SessionNo);
                        Orders.Add(SessionNo, '');
                    end;
                    Orders.Set(SessionNo, Orders.Get(SessionNo) + Format(RecRef.Field(2).Value));
                end;
            until RecRef.Next() = 0;
        RecRef.Close();
        foreach SessionNo in Sessions do
            Text += Orders.Get(SessionNo) + ';';
        exit(Text);
    end;

    [Test]
    procedure InstallSession_SubscriberOrderRule_FourAppsOfDifferentProperties()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('OnCompanyOpen session company', OrdersOf('OnCompanyOpen', 'session company'));
        Observer.Observe('OnCompanyOpen other company', OrdersOf('OnCompanyOpen', 'other company'));
        Observer.Observe('OnCompanyOpenCompleted session company', OrdersOf('OnCompanyOpenCompleted', 'session company'));
        Observer.Observe('OnCompanyOpenCompleted other company', OrdersOf('OnCompanyOpenCompleted', 'other company'));
        Observer.Expect('OnCompanyOpen session company', 'U;VU;VUW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;');
        Observer.Expect('OnCompanyOpen other company', 'U;VU;VUW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;');
        Observer.Expect('OnCompanyOpenCompleted session company', 'U;VU;VUW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;');
        Observer.Expect('OnCompanyOpenCompleted other company', 'U;VU;VUW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;VUYW;');
        Observer.Verify();
    end;
}
