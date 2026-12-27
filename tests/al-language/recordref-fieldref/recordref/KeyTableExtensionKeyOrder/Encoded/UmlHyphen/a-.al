// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74806 "LT KEO UmlHyphen Second" extends "LT KEO UmlHyphen"
{
    fields
    {
        field(74806; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
