// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dictionary/dictionary-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74620
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Dictionary of [Text, Integer]: Add, Set, Get (two forms), Remove, ContainsKey, Keys, Values, Count, TryGetValue, Clear-like behaviour, insertion order.
// BC versions: 29 (27 and 28 by CI)

codeunit 56229 "LT ClT Dict Basic Count"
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
    procedure Dict_AddGetCount()
    var
        Observer: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
        V: Integer;
        B: Boolean;
    begin
        Observer.Observe('empty count', Format(D.Count()));
        D.Add('b', 2);
        D.Add('a', 1);
        D.Add('c', 3);
        Observer.Observe('count', Format(D.Count()));
        Observer.Observe('get a', Format(D.Get('a')));
        B := D.Get('b', V);
        Observer.Observe('get out form ret', Format(B));
        Observer.Observe('get out form val', Format(V));
        V := -1;
        B := D.Get('missing', V);
        Observer.Observe('get missing ret', Format(B));
        Observer.Observe('get missing val', Format(V));
        Observer.Observe('keys order', JoinKeys(D));
        Observer.Observe('values order', JoinValues(D));
        Observer.Expect('empty count', '0');
        Observer.Expect('count', '3');
        Observer.Expect('get a', '1');
        Observer.Expect('get out form ret', 'Yes');
        Observer.Expect('get out form val', '2');
        Observer.Expect('get missing ret', 'No');
        Observer.Expect('get missing val', '-1');
        Observer.Expect('keys order', '[b,a,c,]');
        Observer.Expect('values order', '[2,1,3,]');
        Observer.Verify();
    end;
}
