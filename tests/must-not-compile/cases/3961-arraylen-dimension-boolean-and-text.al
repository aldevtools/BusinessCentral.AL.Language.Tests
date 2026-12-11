// @expect AL0133 | Argument 2: cannot convert from 'Boolean' to 'Integer'
// @expect AL0133 | Argument 2: cannot convert from 'Boolean' to 'Integer'
// @expect AL0133 | Argument 2: cannot convert from 'Text' to 'Integer'
// ArrayLen with a Boolean or a Text dimension (al-runner issue 10152): the dimension takes Integer-compatible values only.
codeunit 50000 "MNC ArrayLen Dim Boolean"
{
    procedure Measure()
    var
        A: array[3, 4] of Integer;
        Flag: Boolean;
        X: Integer;
    begin
        X := ArrayLen(A, Flag);
        X := ArrayLen(A, true);
        X := ArrayLen(A, 'a');
    end;
}
