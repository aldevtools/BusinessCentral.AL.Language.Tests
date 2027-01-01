// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: none; tableextensions 59296 and 59294, of table 59292 "LT FIX Files" of FieldIndexKeyOrder.al
// Probe (AL Runner issue 10886): no test here. Two of the four table extensions of the cell Order_ThreeFiles in FieldIndexKeyOrder.al, which are in three files. The higher id is the first here.
// BC versions: 27, 28, 29 by CI
tableextension 59296 "LT FIX Files Ext D" extends "LT FIX Files"
{
    fields
    {
        field(59297; "LT FIX Of File 1 First"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 59294 "LT FIX Files Ext C" extends "LT FIX Files"
{
    fields
    {
        field(59296; "LT FIX Of File 1 Second"; Integer) { DataClassification = SystemMetadata; }
    }
}
