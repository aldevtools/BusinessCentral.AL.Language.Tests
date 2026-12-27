// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74819 "LT KEO Backtick First" extends "LT KEO Backtick"
{
    fields
    {
        field(74819; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
