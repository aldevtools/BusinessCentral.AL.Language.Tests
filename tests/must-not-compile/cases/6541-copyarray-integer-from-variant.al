// @expect AL0193 | Argument 2: cannot convert from 'array[2] of Variant' to the type of Argument 1 'array[2] of Integer'
// CopyArray with an Integer array as the destination and a Variant array as the source (al-runner PR 10535). The element types have to match.
codeunit 50000 "MNC CopyArray Int From Variant"
{
    procedure Measure()
    var
        I: array[2] of Integer;
        V: array[2] of Variant;
    begin
        CopyArray(I, V, 1);
    end;
}
