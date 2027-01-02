// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-views
// Scope: in-scope
// Fixtures used: table 60000 "ALT Universal"; page "LT WD XA Apply" (cross-app fixture A, a List page)
// local object: page 69947, page extension 69940 and page customization "PG ViewLayout VarCust" are what the file checks.
// Probe: a compile check (al-runner issue 12907), observed with the AL compilers of BC 27, 28 and 29. A page extension of a
// List page of another app adds views with SharedLayout = false and a layout; a page customization names a `protected var`
// of the page it customizes in an Editable expression. The file runs no test; it only has to compile.
// BC versions: 27 and newer
pageextension 69940 "PG ViewLayout OtherApp" extends "LT WD XA Apply"
{
    views
    {
        addfirst
        {
            view(PGOtherAppFirst)
            {
                SharedLayout = false;
                layout { }
            }
        }
        addlast
        {
            view(PGOtherAppLast)
            {
                SharedLayout = false;
                layout { }
            }
        }
    }
}

page 69947 "PG ViewLayout Vars"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DecimalField; Rec."Decimal Field") { }
            }
        }
    }

    protected var
        ProtectedFlag: Boolean;
}

pagecustomization "PG ViewLayout VarCust" customizes "PG ViewLayout Vars"
{
    layout
    {
        modify(DecimalField)
        {
            Editable = ProtectedFlag;
        }
    }
}
