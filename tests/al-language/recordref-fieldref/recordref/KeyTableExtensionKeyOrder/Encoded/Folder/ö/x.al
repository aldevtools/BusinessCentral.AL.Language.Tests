// Probe (AL Runner issue 10802). Codeunit 74760 "LT KEO Encoded Path Order" reads these objects.
tableextension 74709 "LT KEO Folder First" extends "LT KEO Folder"
{
    fields
    {
        field(74709; First; Integer) { }
    }
    keys
    {
        key(FirstKey; First) { }
    }
}
