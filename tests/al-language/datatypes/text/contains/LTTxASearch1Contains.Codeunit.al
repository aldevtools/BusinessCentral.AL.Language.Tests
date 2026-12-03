// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70000
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.Contains, StartsWith, EndsWith, IndexOf, LastIndexOf, IndexOfAny on variables and literals.
// BC versions: 29 (27 and 28 by CI)

codeunit 56964 "LT TxA Search 1 Contains"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Contains_Variable()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'Hello World';
        Observer.Observe('contains_World', Format(T.Contains('World')));
        Observer.Observe('contains_world_lower', Format(T.Contains('world')));
        Observer.Observe('contains_empty', Format(T.Contains('')));
        Observer.Observe('contains_self', Format(T.Contains('Hello World')));
        Observer.Observe('contains_longer', Format(T.Contains('Hello World!')));
        Observer.Observe('contains_space', Format(T.Contains(' ')));
        Observer.Observe('contains_first', Format(T.Contains('H')));
        Observer.Observe('contains_last', Format(T.Contains('d')));
        Observer.Observe('empty_contains_empty', Format(E.Contains('')));
        Observer.Observe('empty_contains_a', Format(E.Contains('a')));
        Observer.Observe('contains_trailing_space', Format('abc'.Contains('c ')));
        Observer.Expect('contains_World', 'Yes');
        Observer.Expect('contains_world_lower', 'No');
        Observer.Expect('contains_empty', 'Yes');
        Observer.Expect('contains_self', 'Yes');
        Observer.Expect('contains_longer', 'No');
        Observer.Expect('contains_space', 'Yes');
        Observer.Expect('contains_first', 'Yes');
        Observer.Expect('contains_last', 'Yes');
        Observer.Expect('empty_contains_empty', 'Yes');
        Observer.Expect('empty_contains_a', 'No');
        Observer.Expect('contains_trailing_space', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Contains_Literal_Unicode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('lit_contains', Format('abcdef'.Contains('cd')));
        Observer.Observe('lit_contains_case', Format('abcdef'.Contains('CD')));
        Observer.Observe('lit_empty_empty', Format(''.Contains('')));
        Observer.Observe('lit_empty_a', Format(''.Contains('a')));
        Observer.Observe('uml_contains', Format('Straße'.Contains('ss')));
        Observer.Observe('uml_contains_sz', Format('Straße'.Contains('ß')));
        Observer.Observe('uml_upper', Format('Ärger'.Contains('ä')));
        Observer.Observe('uml_exact', Format('Ärger'.Contains('Är')));
        Observer.Observe('turkish_i', Format('Istanbul'.Contains('i')));
        Observer.Observe('turkish_dotted', Format('İstanbul'.Contains('i')));
        Observer.Expect('lit_contains', 'Yes');
        Observer.Expect('lit_contains_case', 'No');
        Observer.Expect('lit_empty_empty', 'Yes');
        Observer.Expect('lit_empty_a', 'No');
        Observer.Expect('uml_contains', 'No');
        Observer.Expect('uml_contains_sz', 'Yes');
        Observer.Expect('uml_upper', 'No');
        Observer.Expect('uml_exact', 'Yes');
        Observer.Expect('turkish_i', 'No');
        Observer.Expect('turkish_dotted', 'No');
        Observer.Verify();
    end;
}
