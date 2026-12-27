// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74700 "LT KEO Auml Second" extends "LT KEO Auml"
{
    fields
    {
        field(74700; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
