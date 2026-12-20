// @expect AL0169 | The option value 'Removed' is not valid.
// A report extension: the OnAfterAfterGetRecord trigger of a modify of a data item (base member with ObsoleteState = Removed) holds `Database::` of the Moved table. AL0797 is not reported for this site: the compiler gives only AL0169 for the Removed data item, which hides it.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53969 "MNC Moved 5663"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 53970 "MNC Host 5663"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 53971 "MNC Rp 5663"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5663")
        { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
            column(Id; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Flt; Flt) { }
            }
        }
        actions
        {
            area(Processing)
            {
                action(Act) { }
            }
        }
    }
    var Flt: Text[10];
}

reportextension 53972 "MNC RpExt 5663" extends "MNC Rp 5663"
{
    dataset
    {
        modify(Hst)
        {
            trigger OnAfterAfterGetRecord()
            begin Message(Format(Database::"MNC Moved 5663")); end;
        }
    }
}
