// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// A page with a property of a text value with Locked = false right after its var section, then a property of a text value (al-runner issue 10375): AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=' and at the Locked's '=', then the three again at the second property's '=': the compiler reads on.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 52758 "MNC LP4605 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 52759 "MNC LP4605 P"
{
    PageType = List;
    SourceTable = "MNC LP4605 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }

    var
        ReadOnlyMode: Boolean;

    AdditionalSearchTerms = 'Late', Locked = false;
    Caption = 'Late';
}
