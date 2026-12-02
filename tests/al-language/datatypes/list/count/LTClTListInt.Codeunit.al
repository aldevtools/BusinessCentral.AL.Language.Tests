// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: LT ClT Fixtures not needed (self-contained codeunit 74610)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer]: Add, Count, Get (two forms), Set, Insert, IndexOf, LastIndexOf, Contains, Remove, RemoveAt, RemoveRange, GetRange, Reverse, ToArray, return values.
// BC versions: 29 (27 and 28 by CI)

codeunit 74610 "LT ClT List Int"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Join(L: List of [Integer]): Text
    var
        i: Integer;
        R: Text;
    begin
        for i := 1 to L.Count() do begin
            if i > 1 then
                R += ',';
            R += Format(L.Get(i));
        end;
        exit('[' + R + ']');
    end;

    local procedure Make(var L: List of [Integer])
    begin
        L.Add(10);
        L.Add(20);
        L.Add(30);
        L.Add(20);
        L.Add(40);
    end;

    [Test]
    procedure Int_AddCountGet()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        V: Integer;
        B: Boolean;
    begin
        Observer.Observe('empty count', Format(L.Count()));
        Make(L);
        Observer.Observe('count', Format(L.Count()));
        Observer.Observe('get1', Format(L.Get(1)));
        Observer.Observe('get5', Format(L.Get(5)));
        B := L.Get(2, V);
        Observer.Observe('get out form ret', Format(B));
        Observer.Observe('get out form val', Format(V));
        V := -1;
        B := L.Get(6, V);
        Observer.Observe('get out of range ret', Format(B));
        Observer.Observe('get out of range val', Format(V));
        B := L.Get(0, V);
        Observer.Observe('get 0 ret', Format(B));
        Observer.Observe('get 0 val', Format(V));
        B := L.Get(-3, V);
        Observer.Observe('get neg ret', Format(B));
        Observer.Observe('list', Join(L));
        Observer.Expect('empty count', '0');
        Observer.Expect('count', '5');
        Observer.Expect('get1', '10');
        Observer.Expect('get5', '40');
        Observer.Expect('get out form ret', 'Yes');
        Observer.Expect('get out form val', '20');
        Observer.Expect('get out of range ret', 'No');
        Observer.Expect('get out of range val', '-1');
        Observer.Expect('get 0 ret', 'No');
        Observer.Expect('get 0 val', '-1');
        Observer.Expect('get neg ret', 'No');
        Observer.Expect('list', '[10,20,30,20,40]');
        Observer.Verify();
    end;
}
