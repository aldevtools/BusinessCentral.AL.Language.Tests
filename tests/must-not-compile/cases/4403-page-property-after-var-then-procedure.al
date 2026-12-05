// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// A page with a property right after its var section and a procedure after the property: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='; the procedure is read as usual.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54980 "MNC LP4403 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54981 "MNC LP4403 P"
{
    PageType = List;
    SourceTable = "MNC LP4403 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }

    var
        X: Integer;

    Caption = 'Late';

    procedure Answer(): Integer
    begin
        exit(X);
    end;
}
