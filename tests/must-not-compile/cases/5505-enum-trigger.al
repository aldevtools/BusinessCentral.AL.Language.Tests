// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A trigger in an enum: an enum has no triggers, so the parser stops at the trigger (no AL0162).
enum 57707 "MNC Run Enum"
{
    value(0; Zero) { }
    trigger OnRun()
    begin
    end;
}
