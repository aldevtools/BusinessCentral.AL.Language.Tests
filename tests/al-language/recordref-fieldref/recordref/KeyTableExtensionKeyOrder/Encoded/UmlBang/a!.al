// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74809 "LT KEO UmlBang First" extends "LT KEO UmlBang"
{
    fields
    {
        field(74809; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
