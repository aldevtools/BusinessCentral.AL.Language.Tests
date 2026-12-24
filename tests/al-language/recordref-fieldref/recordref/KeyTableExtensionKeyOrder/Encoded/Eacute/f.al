// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74702 "LT KEO Eacute Second" extends "LT KEO Eacute"
{
    fields
    {
        field(74702; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
