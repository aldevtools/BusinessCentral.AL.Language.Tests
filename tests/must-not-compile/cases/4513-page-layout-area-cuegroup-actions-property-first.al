// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property first in its layout area cuegroup actions (al-runner issue 10375): the actions body takes no property, not even before its members, so AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 55161 "MNC LP4513 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 55162 "MNC LP4513 P"
{
    PageType = CardPart;
    SourceTable = "MNC LP4513 T";

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Id; Rec.Id) { }
                actions
                {
                    Caption = 'Late';
                    action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
                }
            }
        }
    }
}
