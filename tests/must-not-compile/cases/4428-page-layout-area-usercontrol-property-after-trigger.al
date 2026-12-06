// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property after the trigger in its layout area usercontrol (al-runner issue 10375): a property after a member ends the object for the compiler, so AL0104 '}' expected and AL0198 at the property's name.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 55030 "MNC LP4428 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

controladdin "MNC LP4428 CA"
{
    Scripts = 'script.js';
    event Ready();
}

page 55031 "MNC LP4428 P"
{
    PageType = List;
    SourceTable = "MNC LP4428 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            usercontrol(U; "MNC LP4428 CA")
            {
                trigger Ready()
                begin
                end;

                ApplicationArea = All;
            }
        }
    }
}
