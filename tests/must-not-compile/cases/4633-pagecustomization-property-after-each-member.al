// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Each of these page customizations ends with a late property (al-runner issue 10375). Page customization 1, with a property after its actions section: AL0104 '}' expected and AL0198 at the property's name. Page customization 2, with a property after its views section: AL0104 '}' expected and AL0198 at the property's name. Alc skips to the next object keyword after a pair, so each object is judged on its own.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 54832 "MNC LP4633 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 54833 "MNC LP4633 P"
{
    PageType = List;
    SourceTable = "MNC LP4633 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                begin
                end;
            }
        }
    }

    views
    {
        view(All) { }
    }
}

pagecustomization "MNC LP4633 PC1" customizes "MNC LP4633 P"
{
    actions
    {
        modify(Go)
        {
            Visible = false;
        }
    }

    Description = 'Late';
}

pagecustomization "MNC LP4633 PC2" customizes "MNC LP4633 P"
{
    views
    {
        addlast
        {
            view(Mine) { }
        }
    }

    Description = 'Late';
}
