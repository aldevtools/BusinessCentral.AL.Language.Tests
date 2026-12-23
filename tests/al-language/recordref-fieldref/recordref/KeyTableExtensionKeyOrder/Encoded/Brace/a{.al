// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74801 "LT KEO Brace First" extends "LT KEO Brace"
{
    fields
    {
        field(74801; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
