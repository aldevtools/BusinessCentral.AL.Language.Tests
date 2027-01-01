// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74712 "LT KEO Dotless Second" extends "LT KEO Dotless"
{
    fields
    {
        field(74712; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
