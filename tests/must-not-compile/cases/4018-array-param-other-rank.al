// @expect AL0133 | Argument 1: cannot convert from 'array[2, 3, 4] of Integer' to 'array[3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 3, 4] of Integer' to 'var array[3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[3, 4] of Integer' to 'array[12] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[3, 4] of Integer' to 'var array[12] of Integer'
// A one-dimensional array parameter called with a two-dimensional array, and a two-dimensional parameter called with a three-dimensional array, var and by value (al-runner PR 10204). Only the number of dimensions has to match: a parameter array[3, 4] called with array[4, 3] or array[2, 6] compiles, see tests/al-language/language/variables/arrays/ArrayParamIndex2D.al.
codeunit 50000 "MNC Array Param Rank Other"
{
    procedure Measure()
    var
        Two: array[3, 4] of Integer;
        Three: array[2, 3, 4] of Integer;
        X: Integer;
    begin
        X := TakeOneVar(Two);
        X := TakeOneValue(Two);
        X := TakeTwoVar(Three);
        X := TakeTwoValue(Three);
    end;

    local procedure TakeOneVar(var M: array[12] of Integer): Integer
    begin
        exit(M[1]);
    end;

    local procedure TakeOneValue(M: array[12] of Integer): Integer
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
}
