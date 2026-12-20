// @expect AL0169 | The option value 'Removed' is not valid.
// A report extension: the OnAfterValidate trigger of a modify of a request page control (base member with ObsoleteState = Removed) holds `Database::` of the Moved table. AL0797 is not reported for this site: the compiler gives only AL0169 for the Removed request page control, which hides it.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53985 "MNC Moved 5667"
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

table 53986 "MNC Host 5667"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 53987 "MNC Rp 5667"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5667")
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

reportextension 53988 "MNC RpExt 5667" extends "MNC Rp 5667"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnAfterValidate()
                begin Message(Format(Database::"MNC Moved 5667")); end;
            }
        }
    }
}
