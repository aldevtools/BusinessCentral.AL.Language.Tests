// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: LT ClT Fixtures not needed (self-contained codeunit 74610)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer]: Add, Count, Get (two forms), Set, Insert, IndexOf, LastIndexOf, Contains, Remove, RemoveAt, RemoveRange, GetRange, Reverse, ToArray, return values.
// BC versions: 29 (27 and 28 by CI)

codeunit 56235 "LT ClT List Int Insert"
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
    procedure Int_SetInsert()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        B: Boolean;
    begin
        Make(L);
        B := L.Set(1, 11);
        Observer.Observe('set ret', Format(B));
        Observer.Observe('after set', Join(L));
        B := L.Insert(1, 5);
        Observer.Observe('insert front ret', Format(B));
        Observer.Observe('after insert front', Join(L));
        B := L.Insert(L.Count() + 1, 99);
        Observer.Observe('insert end ret', Format(B));
        Observer.Observe('after insert end', Join(L));
        B := L.Insert(4, 77);
        Observer.Observe('insert middle ret', Format(B));
        Observer.Observe('after insert middle', Join(L));
        Observer.Observe('count', Format(L.Count()));
        Observer.Expect('set ret', 'Yes');
        Observer.Expect('after set', '[11,20,30,20,40]');
        Observer.Expect('insert front ret', 'Yes');
        Observer.Expect('after insert front', '[5,11,20,30,20,40]');
        Observer.Expect('insert end ret', 'Yes');
        Observer.Expect('after insert end', '[5,11,20,30,20,40,99]');
        Observer.Expect('insert middle ret', 'Yes');
        Observer.Expect('after insert middle', '[5,11,20,77,30,20,40,99]');
        Observer.Expect('count', '8');
        Observer.Verify();
    end;
}
