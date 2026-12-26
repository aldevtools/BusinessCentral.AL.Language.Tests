// @expect AL0133 | Argument 1: cannot convert from 'array[12] of Integer' to 'var array[3, 4] of Integer'
// A one-dimensional array passed to a var parameter declared as a two-dimensional array (al-runner issue 10152). A transposed or reshaped
// two-dimensional array of the same element count is accepted, see tests/al-language/datatypes/system/arraylen/ArrayLenShapes.al.
codeunit 50000 "MNC ArrayLen Param Rank"
{
    procedure Measure()
    var
        One: array[12] of Integer;
        X: Integer;
    begin
        X := TakeTwoDim(One);
    end;

    local procedure TakeTwoDim(var M: array[3, 4] of Integer): Integer
    begin
        exit(ArrayLen(M, 1));
    end;
}
