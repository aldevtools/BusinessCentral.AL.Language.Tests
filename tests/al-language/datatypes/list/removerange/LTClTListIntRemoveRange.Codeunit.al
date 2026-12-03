// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: LT ClT Fixtures not needed (self-contained codeunit 74610)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer]: Add, Count, Get (two forms), Set, Insert, IndexOf, LastIndexOf, Contains, Remove, RemoveAt, RemoveRange, GetRange, Reverse, ToArray, return values.
// BC versions: 29 (27 and 28 by CI)

codeunit 56237 "LT ClT List Int RemoveRange"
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
    procedure Int_RemoveRange()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        B: Boolean;
    begin
        Make(L);
        B := L.RemoveRange(2, 2);
        Observer.Observe('removerange 2,2 ret', Format(B));
        Observer.Observe('after', Join(L));
        Clear(L);
        Make(L);
        B := L.RemoveRange(1, 0);
        Observer.Observe('removerange 1,0 ret', Format(B));
        Observer.Observe('after count0', Join(L));
        B := L.RemoveRange(1, 5);
        Observer.Observe('removerange 1,5 ret', Format(B));
        Observer.Observe('after all', Join(L));
        Clear(L);
        Make(L);
        B := L.RemoveRange(4, 3);
        Observer.Observe('removerange 4,3 (too many) ret', Format(B));
        Observer.Observe('after too many', Join(L));
        B := L.RemoveRange(6, 1);
        Observer.Observe('removerange 6,1 ret', Format(B));
        B := L.RemoveRange(0, 1);
        Observer.Observe('removerange 0,1 ret', Format(B));
        B := L.RemoveRange(1, -1);
        Observer.Observe('removerange 1,-1 ret', Format(B));
        Observer.Observe('after bad', Join(L));
        Observer.Expect('removerange 2,2 ret', 'Yes');
        Observer.Expect('after', '[10,20,40]');
        Observer.Expect('removerange 1,0 ret', 'Yes');
        Observer.Expect('after count0', '[10,20,30,20,40]');
        Observer.Expect('removerange 1,5 ret', 'Yes');
        Observer.Expect('after all', '[]');
        Observer.Expect('removerange 4,3 (too many) ret', 'No');
        Observer.Expect('after too many', '[10,20,30,20,40]');
        Observer.Expect('removerange 6,1 ret', 'No');
        Observer.Expect('removerange 0,1 ret', 'No');
        Observer.Expect('removerange 1,-1 ret', 'No');
        Observer.Expect('after bad', '[10,20,30,20,40]');
        Observer.Verify();
    end;
}
