// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74705 "LT KEO Sharps First" extends "LT KEO Sharps"
{
    fields
    {
        field(74705; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
