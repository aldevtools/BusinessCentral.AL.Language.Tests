// @expect AL0797 | Table 'MNC Moved 5666' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the OnAfterValidate trigger of a modify of a request page control (base member with ObsoleteState = Pending) holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53981 "MNC Moved 5666"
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

table 53982 "MNC Host 5666"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 53983 "MNC Rp 5666"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5666")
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
                field(Flt; Flt) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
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

reportextension 53984 "MNC RpExt 5666" extends "MNC Rp 5666"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnAfterValidate()
                begin Message(Format(Database::"MNC Moved 5666")); end;
            }
        }
    }
}
