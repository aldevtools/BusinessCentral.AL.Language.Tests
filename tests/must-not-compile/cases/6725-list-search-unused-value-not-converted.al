// @depends
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Action' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Action' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Action' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'PromptMode' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'PromptMode' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'PromptMode' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'TextEncoding' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'TextEncoding' to 'Integer'
// @expect AL0133 | Argument 1: cannot convert from 'TextEncoding' to 'Integer'
// A List search called as a statement for a value that does not convert to the element type: AL0133 alone, not AL0192
// (al-runner issue 12930; the converting values are in 6720 and 6721).
codeunit 53929 "MNC LSU Not Converted"
{
    procedure P()
    var
        L: List of [Integer];
        T: Text;
        Act: Action;
        Pm: PromptMode;
        Te: TextEncoding;
    begin
        L.Contains(T);
        L.IndexOf(T);
        L.LastIndexOf(T);
        L.Contains(Act);
        L.IndexOf(Act);
        L.LastIndexOf(Act);
        L.Contains(Pm);
        L.IndexOf(Pm);
        L.LastIndexOf(Pm);
        L.Contains(Te);
        L.IndexOf(Te);
        L.LastIndexOf(Te);
    end;
}
