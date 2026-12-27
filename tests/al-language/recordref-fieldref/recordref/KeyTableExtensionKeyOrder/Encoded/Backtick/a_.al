// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74818 "LT KEO Backtick Second" extends "LT KEO Backtick"
{
    fields
    {
        field(74818; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
