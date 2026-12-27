// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74812 "LT KEO SpaceHash Second" extends "LT KEO SpaceHash"
{
    fields
    {
        field(74812; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
