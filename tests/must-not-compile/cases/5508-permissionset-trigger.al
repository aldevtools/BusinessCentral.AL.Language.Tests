// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A trigger in a permission set: no triggers, a syntax error (no AL0162).
permissionset 57710 "MNC Run PS"
{
    Assignable = true;
    trigger OnRun()
    begin
    end;
}
