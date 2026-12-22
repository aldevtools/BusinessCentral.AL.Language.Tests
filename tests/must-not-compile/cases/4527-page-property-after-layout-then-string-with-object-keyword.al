// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// A page with a property after its layout, then a procedure whose string holds 'page 50001' (al-runner issue 10375): AL0104 '}' expected and AL0198 at the property's name; a string is not an object keyword, so the compiler skips it and gives nothing more.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 59739 "MNC LP4527 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59740 "MNC LP4527 P"
{
    PageType = List;
    SourceTable = "MNC LP4527 T";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Id; Rec.Id) { } }
        }
    }
    Caption = 'Late';

    procedure Name(): Text
    begin
        exit('page 50001');
    end;
}

codeunit 59741 "MNC LP4527 C"
{
    procedure Answer(): Integer
    begin
        exit(1);
    end;
}
