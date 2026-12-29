// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74714 "LT KEO Surrogate Second" extends "LT KEO Surrogate"
{
    fields
    {
        field(74714; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
