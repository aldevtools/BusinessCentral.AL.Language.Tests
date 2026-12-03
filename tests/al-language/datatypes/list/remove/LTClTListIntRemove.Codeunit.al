// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: LT ClT Fixtures not needed (self-contained codeunit 74610)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer]: Add, Count, Get (two forms), Set, Insert, IndexOf, LastIndexOf, Contains, Remove, RemoveAt, RemoveRange, GetRange, Reverse, ToArray, return values.
// BC versions: 29 (27 and 28 by CI)

codeunit 56236 "LT ClT List Int Remove"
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
    procedure Int_Remove()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        B: Boolean;
    begin
        Make(L);
        B := L.Remove(20);
        Observer.Observe('remove 20 ret', Format(B));
        Observer.Observe('after remove 20 (first only?)', Join(L));
        B := L.Remove(99);
        Observer.Observe('remove missing ret', Format(B));
        Observer.Observe('after remove missing', Join(L));
        B := L.RemoveAt(1);
        Observer.Observe('removeat 1 ret', Format(B));
        Observer.Observe('after removeat 1', Join(L));
        B := L.RemoveAt(L.Count());
        Observer.Observe('removeat last ret', Format(B));
        Observer.Observe('after removeat last', Join(L));
        B := L.RemoveAt(10);
        Observer.Observe('removeat 10 ret', Format(B));
        B := L.RemoveAt(0);
        Observer.Observe('removeat 0 ret', Format(B));
        Observer.Observe('after bad removeat', Join(L));
        Observer.Expect('remove 20 ret', 'Yes');
        Observer.Expect('after remove 20 (first only?)', '[10,30,20,40]');
        Observer.Expect('remove missing ret', 'No');
        Observer.Expect('after remove missing', '[10,30,20,40]');
        Observer.Expect('removeat 1 ret', 'Yes');
        Observer.Expect('after removeat 1', '[30,20,40]');
        Observer.Expect('removeat last ret', 'Yes');
        Observer.Expect('after removeat last', '[30,20]');
        Observer.Expect('removeat 10 ret', 'No');
        Observer.Expect('removeat 0 ret', 'No');
        Observer.Expect('after bad removeat', '[30,20]');
        Observer.Verify();
    end;
}
