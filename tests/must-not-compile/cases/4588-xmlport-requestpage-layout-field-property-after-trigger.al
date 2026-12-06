// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// An xmlport with a property after the trigger in its requestpage layout field (al-runner issue 10375): a property after a member ends the object for the compiler, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
xmlport 52732 "MNC LP4588 X"
{
    schema
    {
        textelement(Root) { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Limit; LimitVar)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                    end;

                    Caption = 'Late';
                }
            }
        }
    }

    var
        LimitVar: Integer;
}
