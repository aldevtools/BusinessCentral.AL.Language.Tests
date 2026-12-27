// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74810 "LT KEO UmlDollar Second" extends "LT KEO UmlDollar"
{
    fields
    {
        field(74810; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
