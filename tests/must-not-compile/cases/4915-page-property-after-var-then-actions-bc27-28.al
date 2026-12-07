// @until 28
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4408 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): the property right after the var section is read as a variable declaration: AL0104 ':' expected, AL0107 and AL0104 ';' expected at its '='; then AL0104 and AL0198 at actions: the compiler ends the object there. AL 16.4's AL0107 text ends at 'identifier expected' and AL 17.0's goes on, so the case holds the start the two share.
table 51918 "MNC LP4915 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 51919 "MNC LP4915 P"
{
    PageType = List;
    SourceTable = "MNC LP4915 T";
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
    actions
    {
        area(Processing)
        {
            action(Go) { ApplicationArea = All; trigger OnAction() begin end; }
        }
    }
}
