// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74805 "LT KEO Caret First" extends "LT KEO Caret"
{
    fields
    {
        field(74805; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
