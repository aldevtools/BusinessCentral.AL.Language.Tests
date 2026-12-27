// @expect AL0162 | 'OnRun' is not a valid trigger for this object type. Check the object documentation for supported triggers.
// OnRun in a query (a query has OnBeforeOpen).
query 57705 "MNC Run Query"
{
    elements { dataitem(Number; Integer) { column(N; Number) { } } }
    trigger OnRun()
    begin
    end;
}
