// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74706 "LT KEO NaCase Second" extends "LT KEO NaCase"
{
    fields
    {
        field(74706; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
