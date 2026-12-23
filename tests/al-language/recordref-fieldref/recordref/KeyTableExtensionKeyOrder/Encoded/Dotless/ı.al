// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74713 "LT KEO Dotless First" extends "LT KEO Dotless"
{
    fields
    {
        field(74713; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
