// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74817 "LT KEO Percent First" extends "LT KEO Percent"
{
    fields
    {
        field(74817; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
