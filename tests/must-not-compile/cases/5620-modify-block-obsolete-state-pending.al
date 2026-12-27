// @expect AL0246 | The property 'ObsoleteReason' cannot be customized.
// @expect AL0246 | The property 'ObsoleteState' cannot be customized.
// @expect AL0246 | The property 'ObsoleteTag' cannot be customized.
// A modify block that sets ObsoleteState = Pending: the state, reason and tag cannot be customized in a modify block.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57894 "MNC Host 5620"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57895 "MNC Ext 5620" extends "MNC Host 5620"
{
    fields
    {
        modify(X)
        {
            ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
        }
    }
}
