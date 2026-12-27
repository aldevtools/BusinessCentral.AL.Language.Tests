// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74704 "LT KEO Sharps Second" extends "LT KEO Sharps"
{
    fields
    {
        field(74704; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
