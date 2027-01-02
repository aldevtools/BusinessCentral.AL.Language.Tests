// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74707 "LT KEO NaCase First" extends "LT KEO NaCase"
{
    fields
    {
        field(74707; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
