// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sharedlayout-property
// Scope: in-scope
// Fixtures used: table 60000 "ALT Universal"; page 67027
// local object: the page's own views are what the file checks.
// Probe: a compile check (al-runner issue 10398, AL 16.10 on BC 27, AL 17.10 on BC 28, AL 18.0 on BC 29 and AL 30 on each): a view may change the
// layout when its SharedLayout is false, in any case of the property name and the value, with modify and with movefirst. Without SharedLayout =
// false the same view is AL0577 (must-not-compile cases 4717, 4718 and 4720 to 4729). The page runs no test; it only has to compile.
// BC versions: 27 and newer
page 67027 "PG ViewLayout List"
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
                field(EntryNo; Rec."Entry No.") { }
                field(DecimalField; Rec."Decimal Field") { }
                field(TextField; Rec."Text Field") { }
            }
        }
    }

    views
    {
        view(SharedLayoutFalse)
        {
            Caption = 'SharedLayout = false';
            SharedLayout = false;
            layout
            {
                modify(DecimalField) { Visible = false; }
            }
        }
        view(SharedLayoutValueUpperCase)
        {
            Caption = 'SharedLayout = FALSE';
            SharedLayout = FALSE;
            layout
            {
                modify(TextField) { Visible = false; }
            }
        }
        view(SharedLayoutNameLowerCaseMoveFirst)
        {
            Caption = 'sharedlayout = False, movefirst';
            sharedlayout = False;
            layout
            {
                movefirst(Rows; TextField)
            }
        }
    }
}
