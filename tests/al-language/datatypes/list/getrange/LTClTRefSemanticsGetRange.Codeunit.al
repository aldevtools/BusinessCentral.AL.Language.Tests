// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74616
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List and Dictionary copy versus reference: assignment, by-value and var parameters, return values, Clear, foreach while modifying.
// BC versions: 29 (27 and 28 by CI)

codeunit 56240 "LT ClT Ref Semantics GetRange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure List_CopyViaGetRange()
    var
        Observer: Codeunit "Probe Observer";
        A: List of [Integer];
        B: List of [Integer];
    begin
        A.Add(1);
        A.Add(2);
        B := A.GetRange(1, A.Count());
        B.Add(3);
        Observer.Observe('a', Format(A.Count()));
        Observer.Observe('b', Format(B.Count()));
        Observer.Expect('a', '2');
        Observer.Expect('b', '3');
        Observer.Verify();
    end;
}
