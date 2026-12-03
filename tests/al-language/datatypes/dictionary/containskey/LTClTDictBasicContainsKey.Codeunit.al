// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dictionary/dictionary-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74620
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Dictionary of [Text, Integer]: Add, Set, Get (two forms), Remove, ContainsKey, Keys, Values, Count, TryGetValue, Clear-like behaviour, insertion order.
// BC versions: 29 (27 and 28 by CI)

codeunit 56231 "LT ClT Dict Basic ContainsKey"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dict_ContainsKey()
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        Observer.Observe('empty contains', Format(D.ContainsKey('a')));
        D.Add('a', 0);
        D.Add('', 1);
        Observer.Observe('contains a', Format(D.ContainsKey('a')));
        Observer.Observe('contains empty key', Format(D.ContainsKey('')));
        Observer.Observe('empty key value', Format(D.Get('')));
        Observer.Observe('contains b', Format(D.ContainsKey('b')));
        Observer.Observe('contains a+space', Format(D.ContainsKey('a ')));
        Observer.Observe('contains space', Format(D.ContainsKey(' ')));
        Observer.Expect('empty contains', 'No');
        Observer.Expect('contains a', 'Yes');
        Observer.Expect('contains empty key', 'Yes');
        Observer.Expect('empty key value', '1');
        Observer.Expect('contains b', 'No');
        Observer.Expect('contains a+space', 'No');
        Observer.Expect('contains space', 'No');
        Observer.Verify();
    end;
}
