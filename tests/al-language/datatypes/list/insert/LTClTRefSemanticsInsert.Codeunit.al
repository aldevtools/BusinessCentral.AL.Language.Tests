// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74616
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List and Dictionary copy versus reference: assignment, by-value and var parameters, return values, Clear, foreach while modifying.
// BC versions: 29 (27 and 28 by CI)

codeunit 56244 "LT ClT Ref Semantics Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryInsertWhileIterating(var L: List of [Integer]; var Visited: Text)
    var
        X: Integer;
        Guard: Integer;
    begin
        foreach X in L do begin
            Visited += Format(X) + ',';
            Guard += 1;
            if Guard < 10 then
                L.Insert(1, 0);
        end;
    end;

    [Test]
    procedure Foreach_ListInsertWhileIterating()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        Visited: Text;
    begin
        L.Add(1);
        L.Add(2);
        Observer.Observe('ok', Format(TryInsertWhileIterating(L, Visited)));
        Observer.ObserveError('insert while iterating');
        Observer.Observe('visited', Visited);
        Observer.Observe('count', Format(L.Count()));
        Observer.Expect('ok', 'No');
        Observer.Expect('insert while iterating|text', 'Collection was modified; enumeration operation may not execute.');
        Observer.Expect('insert while iterating|code', 'AL:InvalidOperation');
        Observer.Expect('visited', '1,');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;
}
