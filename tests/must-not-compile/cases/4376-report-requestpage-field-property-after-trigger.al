// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A field of a report's request page with a property after its trigger: AL0104 '}' expected and AL0198 at the property's name.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 54779 "MNC LP4376 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54780 "MNC LP4376 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4376 T") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Amount; Amount)
                {
                    trigger OnValidate()
                    begin
                    end;

                    ApplicationArea = All;
                }
            }
        }
    }

    var
        Amount: Integer;
}
