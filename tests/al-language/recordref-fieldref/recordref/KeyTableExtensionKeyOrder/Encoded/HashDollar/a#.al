// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74802 "LT KEO HashDollar Second" extends "LT KEO HashDollar"
{
    fields
    {
        field(74802; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
