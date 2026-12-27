// @expect AL0162 | 'OnRun' is not a valid trigger for this object type. Check the object documentation for supported triggers.
// OnRun in a report extension.
report 57703 "MNC Base Report"
{
    dataset { dataitem(Number; Integer) { } }
}
reportextension 57704 "MNC Run Report Ext" extends "MNC Base Report"
{
    trigger OnRun()
    begin
    end;
}
