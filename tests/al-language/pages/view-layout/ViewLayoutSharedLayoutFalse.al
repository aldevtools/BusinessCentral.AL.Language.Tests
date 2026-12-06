// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sharedlayout-property
// Scope: in-scope
// Fixtures used: self-contained table 54032, page 54033
// Probe: a compile check (al-runner issue 10398, AL 30 on BC 27, 28 and 29): a view may change the layout when its SharedLayout is
// false, in any case of the property name and the value, with modify and with movefirst. Without SharedLayout = false the same view
// is AL0577 (must-not-compile cases 4720 to 4727). The objects run no test; they only have to compile.
// BC versions: 27 and newer
table 54032 "PG ViewLayout Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Txt; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 54033 "PG ViewLayout List"
{
    PageType = List;
    SourceTable = "PG ViewLayout Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Amount; Rec.Amount) { }
                field(Txt; Rec.Txt) { }
            }
        }
    }

    views
    {
        view(OwnLayout)
        {
            Caption = 'Own layout';
            SharedLayout = false;
            layout
            {
                modify(Amount) { Visible = false; }
            }
        }
        view(OwnLayoutUpper)
        {
            Caption = 'Own layout, FALSE';
            SharedLayout = FALSE;
            layout
            {
                modify(Txt) { Visible = false; }
            }
        }
        view(OwnLayoutMoved)
        {
            Caption = 'Own layout, moved';
            sharedlayout = False;
            Filters = where(Id = filter('>1'));
            layout
            {
                movefirst(Rows; Txt)
            }
        }
    }
}
