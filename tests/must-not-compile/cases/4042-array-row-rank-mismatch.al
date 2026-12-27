// @expect AL0133 | Argument 1: cannot convert from 'array[3, 4] of Integer' to 'array[2, 3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[3, 4] of Integer' to 'var array[2, 3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[3, 4] of Integer' to 'var array[4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[4] of Integer' to 'array[3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[4] of Integer' to 'var array[3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[4] of Integer' to 'var array[3, 4] of Integer'
// A row of a multi-dimensional array passed to an array parameter of another number of dimensions (al-runner issue 10634): a row of a two-dimensional array is one-dimensional, a row of a three-dimensional array is two-dimensional, a row A[1, 2] of a three-dimensional array is one-dimensional. A row passed to a parameter of the same number of dimensions compiles: tests/al-language/datatypes/system/arraylen/ArrayLenRowsAndDimTypes.al.
codeunit 50000 "MNC Array Row Rank"
{
    procedure Measure()
    var
        Two: array[3, 4] of Integer;
        Three: array[2, 3, 4] of Integer;
        X: Integer;
    begin
        X := TakeTwoVar(Two[1]);
        X := TakeTwoValue(Two[1]);
        X := TakeThreeVar(Three[1]);
        X := TakeThreeValue(Three[1]);
        X := TakeTwoVar(Three[1, 2]);
        X := TakeOneVar(Three[1]);
    end;

    local procedure TakeOneVar(var M: array[4] of Integer): Integer
    begin
        exit(M[1]);
    end;

    local procedure TakeTwoVar(var M: array[3, 4] of Integer): Integer
    begin
        exit(M[1, 1]);
    end;

    local procedure TakeTwoValue(M: array[3, 4] of Integer): Integer
    begin
        exit(M[1, 1]);
    end;

    local procedure TakeThreeVar(var M: array[2, 3, 4] of Integer): Integer
    begin
        exit(M[1, 1, 1]);
    end;

    local procedure TakeThreeValue(M: array[2, 3, 4] of Integer): Integer
    begin
        exit(M[1, 1, 1]);
    end;
}
