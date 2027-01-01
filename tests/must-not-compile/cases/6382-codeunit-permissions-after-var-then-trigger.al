// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0162 | 'OnInsert' is not a valid trigger
// A Permissions property right after the var section is read as variable declarations. The compiler reads on, so the
// trigger after it is judged.
table 57737 "MNC TN Table 6382"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
}

codeunit 55719 "MNC TN Codeunit 6382"
{
    var
        Number: Integer;

    Permissions = tabledata "MNC TN Table 6382" = r;

    trigger OnInsert()
    begin
    end;
}
