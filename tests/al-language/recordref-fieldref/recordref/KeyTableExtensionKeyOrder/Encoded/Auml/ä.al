// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74701 "LT KEO Auml First" extends "LT KEO Auml"
{
    fields
    {
        field(74701; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
