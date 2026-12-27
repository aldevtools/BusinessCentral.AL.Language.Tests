// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74803 "LT KEO HashDollar First" extends "LT KEO HashDollar"
{
    fields
    {
        field(74803; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
