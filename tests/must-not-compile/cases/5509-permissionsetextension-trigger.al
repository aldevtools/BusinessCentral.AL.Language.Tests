// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A trigger in a permission set extension: no triggers, a syntax error (no AL0162).
permissionset 57711 "MNC Ext Base PS"
{
    Assignable = true;
}
permissionsetextension 57712 "MNC Run PS Ext" extends "MNC Ext Base PS"
{
    trigger OnRun()
    begin
    end;
}
