// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected. Provide a valid name (letters, digits, and underscores only).
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Properties set to a value that is none of their values where alc does not read them as properties (al-runner issue 10375). Page 1 has PageType = Sideways right after its var section: it is read as a variable declaration and gives AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '=', then AL0104 ':' expected and AL0107 at its ';', and no AL0169. Page 2 has an action with Gesture = Sideways after its trigger: AL0104 '}' expected and AL0198 at the property's name only, no AL0169. Each value before the member gives AL0169.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
page 55334 "MNC LP4656 P1"
{
    var
        X: Integer;

    PageType = Sideways;
}

page 55335 "MNC LP4656 P2"
{
    actions
    {
        area(Processing)
        {
            action(A)
            {
                trigger OnAction()
                begin
                end;

                Gesture = Sideways;
            }
        }
    }
}
