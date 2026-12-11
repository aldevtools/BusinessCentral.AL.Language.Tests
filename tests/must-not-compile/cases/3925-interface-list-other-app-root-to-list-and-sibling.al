// @expect AL0122 | Cannot implicitly convert type 'Interface "LT IXF RootA"' to 'Interface "LT IXF ListAB"'. Use an explicit conversion or change the type.
// @expect AL0122 | Cannot implicitly convert type 'Interface "LT IXF RootA"' to 'Interface "LT IXF RootB"'. Use an explicit conversion or change the type.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 9946): assignment from a base of another app (the internals fixture app) to the list
// declared in that app, and from one base to the other.
codeunit 50000 "MNC IXC Assign"
{
    procedure Assign(A: Interface "LT IXF RootA")
    var
        List: Interface "LT IXF ListAB";
        B: Interface "LT IXF RootB";
    begin
        List := A;
        B := A;
    end;
}
