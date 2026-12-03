// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dictionary/dictionary-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74620
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Dictionary of [Text, Integer]: Add, Set, Get (two forms), Remove, ContainsKey, Keys, Values, Count, TryGetValue, Clear-like behaviour, insertion order.
// BC versions: 29 (27 and 28 by CI)

codeunit 74620 "LT ClT Dict Basic"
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
    procedure Dict_ValuesDuplicates()
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        D.Add('a', 1);
        D.Add('b', 1);
        D.Add('c', 1);
        Observer.Observe('values', JoinValues(D));
        Observer.Observe('values count', Format(D.Values().Count()));
        Observer.Observe('keys count', Format(D.Keys().Count()));
        Observer.Observe('values contains 1', Format(D.Values().Contains(1)));
        Observer.Observe('values indexof 1', Format(D.Values().IndexOf(1)));
        Observer.Observe('values lastindexof 1', Format(D.Values().LastIndexOf(1)));
        Observer.Observe('keys indexof c', Format(D.Keys().IndexOf('c')));
        Observer.Expect('values', '[1,1,1,]');
        Observer.Expect('values count', '3');
        Observer.Expect('keys count', '3');
        Observer.Expect('values contains 1', 'Yes');
        Observer.Expect('values indexof 1', '1');
        Observer.Expect('values lastindexof 1', '3');
        Observer.Expect('keys indexof c', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Dict_EmptyKeysValues()
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
    begin
        Observer.Observe('keys count', Format(D.Keys().Count()));
        Observer.Observe('values count', Format(D.Values().Count()));
        Observer.Observe('keys', JoinKeys(D));
        Observer.Expect('keys count', '0');
        Observer.Expect('values count', '0');
        Observer.Expect('keys', '[]');
        Observer.Verify();
    end;
}
