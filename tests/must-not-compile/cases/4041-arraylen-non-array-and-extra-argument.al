// @expect AL0126 | No overload for method 'ArrayLen' takes 3 arguments. Candidates: built-in method 'ArrayLen(array[] of Joker, [Integer])'
// @expect AL0133 | Argument 1: cannot convert from 'Integer' to 'array[4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Integer' to 'array[] of Joker'
// @expect AL0133 | Argument 1: cannot convert from 'Integer' to 'var array[4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'Text' to 'array[] of Joker'
// ArrayLen needs an array as its first argument and takes at most one dimension (al-runner issue 10634): an Integer and a Text as the array, three arguments, and an element of an array passed to an array parameter, var and by value. ArrayLen with an array row or an array parameter of another shape compiles: tests/al-language/datatypes/system/arraylen/ArrayLenRowsAndDimTypes.al.
codeunit 50000 "MNC ArrayLen Argument"
{
    procedure Measure(var M: array[3, 4] of Integer; I: Integer; T: Text)
    var
        X: Integer;
    begin
        X := ArrayLen(I);
        X := ArrayLen(T);
        X := ArrayLen(M, 1, 2);
        X := TakeOneVar(M[1, 1]);
        X := TakeOneValue(M[1, 1]);
    end;

    local procedure TakeOneVar(var A: array[4] of Integer): Integer
    begin
        exit(ArrayLen(A));
    end;

    local procedure TakeOneValue(A: array[4] of Integer): Integer
    begin
        exit(ArrayLen(A));
    end;
}
