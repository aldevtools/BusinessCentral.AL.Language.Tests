// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74811 "LT KEO UmlDollar First" extends "LT KEO UmlDollar"
{
    fields
    {
        field(74811; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
