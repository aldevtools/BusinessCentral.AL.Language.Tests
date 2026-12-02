// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70000
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.Contains, StartsWith, EndsWith, IndexOf, LastIndexOf, IndexOfAny on variables and literals.
// BC versions: 29 (27 and 28 by CI)

codeunit 56966 "LT TxA Search 1 StartsWith"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure StartsWith_EndsWith()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'Hello World';
        Observer.Observe('sw_Hello', Format(T.StartsWith('Hello')));
        Observer.Observe('sw_hello_lower', Format(T.StartsWith('hello')));
        Observer.Observe('sw_empty', Format(T.StartsWith('')));
        Observer.Observe('sw_self', Format(T.StartsWith(T)));
        Observer.Observe('sw_longer', Format(T.StartsWith('Hello World and more')));
        Observer.Observe('sw_World', Format(T.StartsWith('World')));
        Observer.Observe('ew_World', Format(T.EndsWith('World')));
        Observer.Observe('ew_world_lower', Format(T.EndsWith('world')));
        Observer.Observe('ew_empty', Format(T.EndsWith('')));
        Observer.Observe('ew_self', Format(T.EndsWith(T)));
        Observer.Observe('ew_longer', Format(T.EndsWith('Say Hello World')));
        Observer.Observe('ew_Hello', Format(T.EndsWith('Hello')));
        Observer.Observe('empty_sw_empty', Format(E.StartsWith('')));
        Observer.Observe('empty_ew_empty', Format(E.EndsWith('')));
        Observer.Observe('empty_sw_a', Format(E.StartsWith('a')));
        Observer.Observe('empty_ew_a', Format(E.EndsWith('a')));
        Observer.Observe('lit_sw', Format('abc'.StartsWith('ab')));
        Observer.Observe('lit_ew', Format('abc'.EndsWith('bc')));
        Observer.Observe('lit_sw_trailing_space', Format('abc '.EndsWith('c')));
        Observer.Observe('lit_ew_space', Format('abc '.EndsWith(' ')));
        Observer.Observe('uml_sw', Format('Ärger'.StartsWith('ä')));
        Observer.Observe('uml_ew', Format('Straße'.EndsWith('ße')));
        Observer.Expect('sw_Hello', 'Yes');
        Observer.Expect('sw_hello_lower', 'No');
        Observer.Expect('sw_empty', 'Yes');
        Observer.Expect('sw_self', 'Yes');
        Observer.Expect('sw_longer', 'No');
        Observer.Expect('sw_World', 'No');
        Observer.Expect('ew_World', 'Yes');
        Observer.Expect('ew_world_lower', 'No');
        Observer.Expect('ew_empty', 'Yes');
        Observer.Expect('ew_self', 'Yes');
        Observer.Expect('ew_longer', 'No');
        Observer.Expect('ew_Hello', 'No');
        Observer.Expect('empty_sw_empty', 'Yes');
        Observer.Expect('empty_ew_empty', 'Yes');
        Observer.Expect('empty_sw_a', 'No');
        Observer.Expect('empty_ew_a', 'No');
        Observer.Expect('lit_sw', 'Yes');
        Observer.Expect('lit_ew', 'Yes');
        Observer.Expect('lit_sw_trailing_space', 'No');
        Observer.Expect('lit_ew_space', 'Yes');
        Observer.Expect('uml_sw', 'No');
        Observer.Expect('uml_ew', 'Yes');
        Observer.Verify();
    end;
}
