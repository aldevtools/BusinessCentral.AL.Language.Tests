// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A trigger in an enum extension: no triggers, a syntax error (no AL0162).
enum 57708 "MNC Ext Base Enum"
{
    Extensible = true;
    value(0; Zero) { }
}
enumextension 57709 "MNC Run Enum Ext" extends "MNC Ext Base Enum"
{
    value(1; One) { }
    trigger OnRun()
    begin
    end;
}
