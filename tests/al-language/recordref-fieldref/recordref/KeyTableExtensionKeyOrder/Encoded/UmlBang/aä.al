// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74808 "LT KEO UmlBang Second" extends "LT KEO UmlBang"
{
    fields
    {
        field(74808; Second; Integer) { }
    }
    keys
    {
        key(SecondKey; Second) { }
    }
}
