// @expect AL0132 | 'Decimal' does not contain a definition for 'Foo'
// A report column source with a member the field's type does not have, as in 3840, with one fact changed:
// the data item names its table with a namespace.
namespace Probe.Ns;

table 50000 "MNC Dq Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 50001 "MNC Dq Report"
{
    dataset
    {
        dataitem("Dq. Row"; Probe.Ns."MNC Dq Row")
        {
            column(X; "Dq. Row".Qty.Foo) { }
        }
    }
}
