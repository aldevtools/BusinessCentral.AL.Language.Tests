// Probe (AL Runner issue 10802). Codeunit 73826 "LT RKR Removed Key Rows" reads these objects.
tableextension 73836 "LT RKR Paths Z" extends "LT RKR Paths"
{
    fields
    {
        field(73838; QGone; Integer) { }
        field(73839; QLive; Integer) { }
    }
    keys
    {
        key(QGoneKey; QGone) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(QLiveKey; QLive) { }
    }
}
