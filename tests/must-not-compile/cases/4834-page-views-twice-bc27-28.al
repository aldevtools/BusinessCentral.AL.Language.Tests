// @until 28
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Case 4258 on BC 27 and 28 (AL 16.4 on BC 27, AL 17.0 on BC 28): AL0104 and AL0198 at views: the compiler ends the object there.
table 50397 "MNC SO4834 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

page 50398 "MNC SO4834 P"
{
    PageType = List;
    SourceTable = "MNC SO4834 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    views
    {
        view(Big1)
        {
            Caption = 'Big1';
            Filters = where(Id = filter(> 10));
        }
    }
    views
    {
        view(Big2)
        {
            Caption = 'Big2';
            Filters = where(Id = filter(> 10));
        }
    }
}
