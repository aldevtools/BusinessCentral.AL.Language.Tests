// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74210
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: Session.LogMessage (all overloads, Verbosity, DataClassification, TelemetryScope), ApplicationArea (get/set), GlobalLanguage (get/set),
// WindowsLanguage, SessionId / IsSessionActive relations.
// BC versions: 29 (27 and 28 by CI)

codeunit 56389 "LT PlT Session ApplicationArea"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ApplicationArea_SetAndRestore()
    var
        Observer: Codeunit "Probe Observer";
        Old: Text;
    begin
        Old := ApplicationArea();
        ApplicationArea('#All');
        Observer.Observe('set_all', ApplicationArea());
        ApplicationArea('#Basic');
        Observer.Observe('set_basic', ApplicationArea());
        ApplicationArea('#Basic,#Suite');
        Observer.Observe('set_two', ApplicationArea());
        ApplicationArea('');
        Observer.Observe('set_empty', ApplicationArea());
        ApplicationArea(Old);
        Observer.Observe('restored', Format(ApplicationArea() = Old));
        Observer.Expect('set_all', '#All');
        Observer.Expect('set_basic', '#Basic');
        Observer.Expect('set_two', '#Basic,#Suite');
        Observer.Expect('set_empty', '');
        Observer.Expect('restored', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ApplicationArea_SetTwiceAndInvalid()
    var
        Observer: Codeunit "Probe Observer";
        Old: Text;
    begin
        Old := ApplicationArea();
        ApplicationArea('#Suite');
        ApplicationArea('#Basic');
        Observer.Observe('last_wins', ApplicationArea());
        asserterror ApplicationArea('NoSuchArea');
        Observer.ObserveError('af168');
        Observer.Observe('unknown_area', ApplicationArea());
        ApplicationArea(Old);
        Observer.Expect('last_wins', '#Basic');
        Observer.Expect('af168|text', '''NoSuchArea'' is not a valid value for the APPLICATIONAREA function parameter.\\    The value must be a text string that contains one or more application area tags.\    A tag must start with # and can be followed by any combination of letters (Aa-Zz) and numbers (0-9).\    Use a comma to separate multiple tags. Example: #Basic,#Suite');
        Observer.Expect('af168|code', 'Argument');
        Observer.Expect('unknown_area', '#Basic');
        Observer.Verify();
    end;
}
