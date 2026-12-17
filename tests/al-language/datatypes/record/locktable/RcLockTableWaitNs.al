// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
// Scope: in-scope
// Fixtures used: table 74104 in a namespace, used by RcLockTableWaitShapes.al
// Probe: the table that carries the namespace for the Record.LockTable cells; see RcLockTableWaitShapes.al for the facts.
// BC versions: 27, 28, 29

namespace LtRcLws.Space;

table 74104 "LT RcLWS Spaced"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}
