// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A report whose request page has actions before layout, with a report property after the request page: AL0926 at the request page's layout, then AL0104 '}' expected and AL0198 at the property's name; a section out of its place in the request page does not reach the report's own members.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4913.
table 54962 "MNC LP4394 T"
{
    fields { field(1; Id; Integer) { } }
}

report 54963 "MNC LP4394 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4394 T") { }
    }
    requestpage
    {
        actions { }
        layout { }
    }

    Caption = 'Late';
}
