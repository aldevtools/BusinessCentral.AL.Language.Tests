// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'SqlTimestamp' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'SqlTimestamp' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'SqlTimestamp' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'SqlTimestamp' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// AutoIncrement and SqlTimestamp in a modify of a table extension (al-runner issue 11264): AL0246, with the property's own letter case
// however it is written. For true and false; where the field has the property already; on a FlowFilter, a Pending and a PendingMove field; on a field
// this extension or one with a lower id adds; on SystemRowVersion; and in a table extension of a temporary table.
table 58394 "MNC TXM Base"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; BigInteger) { }
        field(4; C; Integer) { }
        field(5; D; BigInteger) { }
        field(6; Auto; Integer) { AutoIncrement = true; }
        field(7; Flow; Integer) { FieldClass = FlowFilter; }
        field(8; Stamp; BigInteger) { SqlTimestamp = true; }
        field(9; Pend; Integer) { ObsoleteState = Pending; }
        field(10; PendMove; Integer) { ObsoleteState = PendingMove; MovedTo = '22222222-2222-2222-2222-222222222222'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 58395 "MNC TXM Temp"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58394 "MNC TXM Ext A" extends "MNC TXM Base"
{
    fields { field(58394; Lower; Integer) { } }
}

tableextension 58395 "MNC TXM Ext B" extends "MNC TXM Base"
{
    fields
    {
        field(58395; Own; Integer) { }
        modify(A) { AutoIncrement = true; }
        modify(B) { SqlTimestamp = true; }
        modify(C) { autoincrement = FALSE; }
        modify("d") { SQLTIMESTAMP = false; }
        modify(Auto) { AutoIncrement = false; }
        modify(Flow) { AutoIncrement = true; }
        modify(Stamp) { SqlTimestamp = false; }
        modify(Pend) { AutoIncrement = true; }
        modify(PendMove) { AutoIncrement = true; }
        modify(Own) { AutoIncrement = true; }
        modify(Lower) { AutoIncrement = true; }
        modify(SystemRowVersion) { SqlTimestamp = true; }
    }
}

tableextension 58396 "MNC TXM Temp Ext" extends "MNC TXM Temp"
{
    fields { modify(Id) { AutoIncrement = true; } }
}
