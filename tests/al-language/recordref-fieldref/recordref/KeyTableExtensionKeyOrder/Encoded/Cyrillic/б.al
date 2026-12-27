// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74710 "LT KEO Cyrillic Second" extends "LT KEO Cyrillic"
{
    fields
    {
        field(74710; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
