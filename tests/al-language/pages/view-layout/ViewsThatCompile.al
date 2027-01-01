// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-views
// Scope: in-scope
// Fixtures used: table 60000 "ALT Universal"; page 67027 "PG ViewLayout List" (ViewLayoutSharedLayoutFalse.al); pages 69936,
// 69937; page extensions 69938, 69939
// local object: the pages' and extensions' own views are what the file checks.
// Probe: a compile check (al-runner issues 10398 and 10399, AL 16.10 on BC 27, AL 17.10 on BC 28, AL 18.0 on BC 29 and AL 30 on
// each): views that compile next to the AL0537 and AL0577 cases (must-not-compile 4717 to 4759). A view with Filters and no
// layout; views on a page with `PageType = list` in lower case; an empty `views { }` on a Card page and in a page extension of it;
// a page extension of a List page that adds views with addfirst, addlast, addafter and addbefore, one of them with a layout and
// SharedLayout = false. The file runs no test; it only has to compile.
// BC versions: 27 and newer
page 69936 "PG ViewLayout List Lowercase"
{
    PageType = list;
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
            }
        }
    }

    views
    {
        view(FiltersOnly)
        {
            Caption = 'Filters only';
            Filters = where("Decimal Field" = filter(> 0));
        }
    }
}

page 69937 "PG ViewLayout Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(EntryNo; Rec."Entry No.") { }
            }
        }
    }

    views
    {
    }
}

pageextension 69938 "PG ViewLayout Card Ext" extends "PG ViewLayout Card"
{
    views
    {
    }
}

pageextension 69939 "PG ViewLayout List Ext" extends "PG ViewLayout List"
{
    views
    {
        addfirst
        {
            view(AddedFirst)
            {
                Caption = 'Added first';
                Filters = where("Decimal Field" = filter(> 0));
            }
        }
        addlast
        {
            view(AddedLast)
            {
                Caption = 'Added last, SharedLayout = false';
                SharedLayout = false;
                layout
                {
                    modify(TextField) { Visible = false; }
                }
            }
        }
        addafter(SharedLayoutFalse)
        {
            view(AddedAfter)
            {
                Caption = 'Added after';
                Filters = where("Decimal Field" = filter(< 0));
            }
        }
        addbefore(SharedLayoutFalse)
        {
            view(AddedBefore)
            {
                Caption = 'Added before';
                Filters = where("Decimal Field" = const(0));
            }
        }
    }
}
