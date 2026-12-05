// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property right after its var section, then a procedure and a second property: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=' for the first, then AL0104 '}' expected and AL0198 at the property's name for the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54992 "MNC LP4409 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54993 "MNC LP4409 P"
{
    PageType = List;
    SourceTable = "MNC LP4409 T";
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

    Editable = false;
}
