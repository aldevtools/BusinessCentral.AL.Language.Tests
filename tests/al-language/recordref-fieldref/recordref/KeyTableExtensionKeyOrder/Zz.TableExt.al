// Probe (AL Runner issue 10802). Codeunit 73826 "LT RKR Removed Key Rows" reads these objects.
tableextension 73835 "LT RKR Paths A" extends "LT RKR Paths"
{
    fields
    {
        field(73836; PGone; Integer) { }
        field(73837; PLive; Integer) { }
    }
    keys
    {
        key(PGoneKey; PGone) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(PLiveKey; PLive) { }
    }
}
