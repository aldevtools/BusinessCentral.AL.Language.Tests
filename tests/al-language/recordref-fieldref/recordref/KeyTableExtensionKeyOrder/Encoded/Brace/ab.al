// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74800 "LT KEO Brace Second" extends "LT KEO Brace"
{
    fields
    {
        field(74800; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
