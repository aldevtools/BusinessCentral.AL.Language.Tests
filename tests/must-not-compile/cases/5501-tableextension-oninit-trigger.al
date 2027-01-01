// @expect AL0162 | 'OnInit' is not a valid trigger for this object type. Check the object documentation for supported triggers.
// OnInit in a table extension.
table 57701 "MNC Ext Base Table"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
tableextension 57702 "MNC Init Table Ext" extends "MNC Ext Base Table"
{
    trigger OnInit()
    begin
    end;
}
