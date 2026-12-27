// @expect AL0124 | The property 'Permissions' cannot be used in this context
// A report extension holding Permissions that names a table that is not Moved: the property is not valid on a report extension.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57889 "MNC Plain 5618"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

report 57890 "MNC Base Report 5618"
{
    dataset { }
}

reportextension 57891 "MNC Ext 5618" extends "MNC Base Report 5618"
{
    Permissions = tabledata "MNC Plain 5618" = R;
}
