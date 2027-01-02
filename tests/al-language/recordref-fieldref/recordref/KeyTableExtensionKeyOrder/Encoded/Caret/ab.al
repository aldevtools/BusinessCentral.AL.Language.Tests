// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74804 "LT KEO Caret Second" extends "LT KEO Caret"
{
    fields
    {
        field(74804; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
