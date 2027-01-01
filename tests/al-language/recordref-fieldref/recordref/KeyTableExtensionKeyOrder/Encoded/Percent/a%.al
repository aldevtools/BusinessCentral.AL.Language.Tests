// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74816 "LT KEO Percent Second" extends "LT KEO Percent"
{
    fields
    {
        field(74816; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
