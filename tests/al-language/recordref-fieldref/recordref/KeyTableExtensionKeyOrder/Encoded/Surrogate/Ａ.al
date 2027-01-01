// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74715 "LT KEO Surrogate First" extends "LT KEO Surrogate"
{
    fields
    {
        field(74715; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
