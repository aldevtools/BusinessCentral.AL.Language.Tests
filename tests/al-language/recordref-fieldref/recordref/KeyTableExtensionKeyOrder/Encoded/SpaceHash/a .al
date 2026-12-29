// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74813 "LT KEO SpaceHash First" extends "LT KEO SpaceHash"
{
    fields
    {
        field(74813; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
