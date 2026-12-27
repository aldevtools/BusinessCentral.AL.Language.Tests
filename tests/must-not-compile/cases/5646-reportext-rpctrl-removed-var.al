// @expect AL0169 | The option value 'Removed' is not valid.
// @expect AL0797 | Table 'MNC Moved 5646' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the OnAfterValidate trigger of a modify of a request page control (base member with ObsoleteState = Removed) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52834 "MNC Moved 5646"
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

table 52835 "MNC Host 5646"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 52836 "MNC Rp 5646"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5646")
        {
            column(Id; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Flt; Flt) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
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

reportextension 52837 "MNC RpExt 5646" extends "MNC Rp 5646"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnAfterValidate()
                var R: Record "MNC Moved 5646"; begin R.Init(); end;
            }
        }
    }
}
