// @expect AL0104 | Syntax error, 'tabledata' expected
// A codeunit Permissions property with a `table` entry (not `tabledata`) that names a table that is not Moved.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57892 "MNC Plain 5619"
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

codeunit 58251 "MNC CU 5619"
{
    Permissions = table "MNC Plain 5619" = X;

    procedure P()
    begin
    end;
}
