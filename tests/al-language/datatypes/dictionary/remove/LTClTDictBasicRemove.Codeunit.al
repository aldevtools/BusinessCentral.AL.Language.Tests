// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dictionary/dictionary-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74620
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Dictionary of [Text, Integer]: Add, Set, Get (two forms), Remove, ContainsKey, Keys, Values, Count, TryGetValue, Clear-like behaviour, insertion order.
// BC versions: 29 (27 and 28 by CI)

codeunit 56230 "LT ClT Dict Basic Remove"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure JoinKeys(D: Dictionary of [Text, Integer]): Text
    var
        K: Text;
        R: Text;
    begin
        foreach K in D.Keys() do
            R += K + ',';
        exit('[' + R + ']');
    end;

    local procedure JoinValues(D: Dictionary of [Text, Integer]): Text
    var
        V: Integer;
        R: Text;
    begin
        foreach V in D.Values() do
            R += Format(V) + ',';
        exit('[' + R + ']');
    end;

    [Test]
    procedure Dict_SetRemove()
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        D.Add('a', 1);
        D.Add('b', 2);
        D.Set('a', 10);
        Observer.Observe('a', Format(D.Get('a')));
        Observer.Observe('keys after set existing', JoinKeys(D));
        D.Set('c', 3);
        Observer.Observe('count', Format(D.Count()));
        Observer.Observe('keys after set new', JoinKeys(D));
        Observer.Observe('remove existing', Format(D.Remove('b')));
        Observer.Observe('remove missing', Format(D.Remove('b')));
        Observer.Observe('count after remove', Format(D.Count()));
        D.Add('b', 22);
        Observer.Observe('keys after re-add', JoinKeys(D));
        Observer.Observe('values after re-add', JoinValues(D));
        Observer.Expect('a', '10');
        Observer.Expect('keys after set existing', '[a,b,]');
        Observer.Expect('count', '3');
        Observer.Expect('keys after set new', '[a,b,c,]');
        Observer.Expect('remove existing', 'Yes');
        Observer.Expect('remove missing', 'No');
        Observer.Expect('count after remove', '2');
        Observer.Expect('keys after re-add', '[a,b,c,]');
        Observer.Expect('values after re-add', '[10,22,3,]');
        Observer.Verify();
    end;
}
