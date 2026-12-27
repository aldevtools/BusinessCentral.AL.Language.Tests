// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74807 "LT KEO UmlHyphen First" extends "LT KEO UmlHyphen"
{
    fields
    {
        field(74807; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
