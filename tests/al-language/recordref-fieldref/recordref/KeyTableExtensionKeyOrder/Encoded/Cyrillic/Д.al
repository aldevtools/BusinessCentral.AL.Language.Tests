// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74711 "LT KEO Cyrillic First" extends "LT KEO Cyrillic"
{
    fields
    {
        field(74711; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
