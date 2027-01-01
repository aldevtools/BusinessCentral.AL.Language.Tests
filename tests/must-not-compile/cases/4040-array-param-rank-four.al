// @expect AL0133 | Argument 1: cannot convert from 'array[16] of Integer' to 'array[2, 2, 2, 2] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[16] of Integer' to 'var array[2, 2, 2, 2] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 2, 2, 2] of Integer' to 'array[16] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 2, 2, 2] of Integer' to 'array[2, 3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 2, 2, 2] of Integer' to 'var array[16] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 2, 2, 2] of Integer' to 'var array[2, 3, 4] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 3, 4] of Integer' to 'array[2, 2, 2, 2] of Integer'
// @expect AL0133 | Argument 1: cannot convert from 'array[2, 3, 4] of Integer' to 'var array[2, 2, 2, 2] of Integer'
// An array parameter takes only an array of the same number of dimensions (al-runner issue 10634; MNC 4018 and 3962 cover one, two and three dimensions): a four-dimensional parameter called with a three-dimensional or a one-dimensional array, a three-dimensional parameter called with a four-dimensional array and a one-dimensional parameter called with a four-dimensional array, var and by value. Only the number of dimensions has to match: tests/al-language/language/variables/arrays/ArrayParam4D.al.
codeunit 50000 "MNC Array Param Rank Four"
{
    procedure Measure()
    var
        One: array[16] of Integer;
        Three: array[2, 3, 4] of Integer;
        Four: array[2, 2, 2, 2] of Integer;
        X: Integer;
    begin
        X := TakeFourVar(Three);
        X := TakeFourValue(Three);
        X := TakeFourVar(One);
        X := TakeFourValue(One);
        X := TakeThreeVar(Four);
        X := TakeThreeValue(Four);
        X := TakeOneVar(Four);
        X := TakeOneValue(Four);
    end;

    local procedure TakeFourVar(var M: array[2, 2, 2, 2] of Integer): Integer
    begin
        exit(M[1, 1, 1, 1]);
    end;

    local procedure TakeFourValue(M: array[2, 2, 2, 2] of Integer): Integer
    begin
        exit(M[1, 1, 1, 1]);
    end;

    local procedure TakeThreeVar(var M: array[2, 3, 4] of Integer): Integer
    begin
        exit(M[1, 1, 1]);
    end;

    local procedure TakeThreeValue(M: array[2, 3, 4] of Integer): Integer
    begin
        exit(M[1, 1, 1]);
    end;

    local procedure TakeOneVar(var M: array[16] of Integer): Integer
    begin
        exit(M[1]);
    end;

    local procedure TakeOneValue(M: array[16] of Integer): Integer
    begin
        exit(M[1]);
    end;
}
