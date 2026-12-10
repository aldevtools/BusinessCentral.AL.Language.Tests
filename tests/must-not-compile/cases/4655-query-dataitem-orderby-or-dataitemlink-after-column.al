// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// Query data items with a property after their column (al-runner issue 10375). Query 1 has OrderBy, a property of the query object, after the column: AL0104 '}' expected and AL0198 at the property's name only, no AL0124. Query 2 has a cross-joined data item with DataItemLink after its column: AL0104 '}' expected and AL0198 at the property's name only, no AL0365. Alc skips to the next object keyword after a pair, so each object is judged on its own. Controls: master cases 0103, OrderBy on a data item before its column, AL0124, and 0009, DataItemLink on a cross-joined data item before its column, AL0365.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
table 55331 "MNC LP4655 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 55332 "MNC LP4655 Q1"
{
    elements
    {
        dataitem(Row; "MNC LP4655 T")
        {
            column(Id; Id) { }
            OrderBy = ascending(Id);
        }
    }
}

query 55333 "MNC LP4655 Q2"
{
    elements
    {
        dataitem(Parent; "MNC LP4655 T")
        {
            column(ParentId; Id) { }
            dataitem(Child; "MNC LP4655 T")
            {
                SqlJoinType = CrossJoin;
                column(ChildId; Id) { }
                DataItemLink = Id = Parent.Id;
            }
        }
    }
}
