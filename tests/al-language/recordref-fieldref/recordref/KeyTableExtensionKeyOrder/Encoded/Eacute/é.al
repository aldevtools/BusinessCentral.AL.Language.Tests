// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74703 "LT KEO Eacute First" extends "LT KEO Eacute"
{
    fields
    {
        field(74703; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
