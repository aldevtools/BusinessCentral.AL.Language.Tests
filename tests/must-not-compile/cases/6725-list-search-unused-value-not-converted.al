// @depends
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'Integer'
// A List search called as a statement for a value that does not convert to the element type: AL0133 alone, not AL0192
// (al-runner issue 12930; the converting values are in 6720 and 6721).
codeunit 53929 "MNC LSU Not Converted"
{
    procedure P()
    var
        L: List of [Integer];
        T: Text;
    begin
        L.Contains(T);
        L.IndexOf(T);
        L.LastIndexOf(T);
    end;
}
