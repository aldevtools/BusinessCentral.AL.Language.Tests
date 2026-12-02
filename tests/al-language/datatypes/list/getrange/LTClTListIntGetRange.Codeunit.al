// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: LT ClT Fixtures not needed (self-contained codeunit 74610)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer]: Add, Count, Get (two forms), Set, Insert, IndexOf, LastIndexOf, Contains, Remove, RemoveAt, RemoveRange, GetRange, Reverse, ToArray, return values.
// BC versions: 29 (27 and 28 by CI)

codeunit 56238 "LT ClT List Int GetRange"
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
    procedure Int_GetRange()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
    begin
        Make(L);
        R := L.GetRange(2, 3);
        Observer.Observe('getrange 2,3', Join(R));
        R := L.GetRange(1, 0);
        Observer.Observe('getrange 1,0 count', Format(R.Count()));
        R := L.GetRange(1, 5);
        Observer.Observe('getrange 1,5', Join(R));
        R := L.GetRange(5, 1);
        Observer.Observe('getrange 5,1', Join(R));
        R.Add(1);
        Observer.Observe('range is a copy: source', Join(L));
        Observer.Expect('getrange 2,3', '[20,30,20]');
        Observer.Expect('getrange 1,0 count', '0');
        Observer.Expect('getrange 1,5', '[10,20,30,20,40]');
        Observer.Expect('getrange 5,1', '[40]');
        Observer.Expect('range is a copy: source', '[10,20,30,20,40]');
        Observer.Verify();
    end;
}
