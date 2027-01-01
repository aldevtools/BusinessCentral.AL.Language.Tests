// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: none; tableextension 59295, of table 59292 "LT FIX Files" of FieldIndexKeyOrder.al
// Probe (AL Runner issue 10886): no test here. One of the four table extensions of the cell Order_ThreeFiles in FieldIndexKeyOrder.al, which are in three files.
// BC versions: 27, 28, 29 by CI
tableextension 59295 "LT FIX Files Ext A" extends "LT FIX Files"
{
    fields
    {
        field(59299; "LT FIX Of File 2"; Integer) { DataClassification = SystemMetadata; }
    }
}
