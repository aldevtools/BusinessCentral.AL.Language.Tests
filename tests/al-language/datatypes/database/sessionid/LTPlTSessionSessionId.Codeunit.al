// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74210
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: Session.LogMessage (all overloads, Verbosity, DataClassification, TelemetryScope), ApplicationArea (get/set), GlobalLanguage (get/set),
// WindowsLanguage, SessionId / IsSessionActive relations.
// BC versions: 29 (27 and 28 by CI)

codeunit 56390 "LT PlT Session SessionId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SessionId_Relations()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('positive', Format(SessionId() > 0));
        Observer.Observe('twice_equal', Format(SessionId() = SessionId()));
        Observer.Observe('active', Format(Session.IsSessionActive(SessionId())));
        Observer.Observe('active_zero', Format(Session.IsSessionActive(0)));
        Observer.Observe('active_huge', Format(Session.IsSessionActive(2147483647)));
        Observer.Expect('positive', 'Yes');
        Observer.Expect('twice_equal', 'Yes');
        Observer.Expect('active', 'Yes');
        Observer.Expect('active_zero', 'No');
        Observer.Expect('active_huge', 'No');
        Observer.Verify();
    end;
}
