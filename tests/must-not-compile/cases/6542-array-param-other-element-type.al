// @expect AL0133 | Argument 1: cannot convert from 'array[2] of Integer' to 'var array[2] of Text'
// @expect AL0133 | Argument 1: cannot convert from 'array[2] of Integer' to 'var array[2] of Variant'
// An Integer array passed for a var array parameter of Text or Variant (al-runner PR 10535). Only the element type differs from the parameter: array[2] of Integer against array[2] of Text and array[2] of Variant.
codeunit 50000 "MNC Array Param Elem Type"
{
    procedure Measure()
    var
        I: array[2] of Integer;
    begin
        TakeText(I);
        TakeVariant(I);
    end;

    local procedure TakeText(var A: array[2] of Text)
    begin
        A[1] := 'abc';
    end;

    local procedure TakeVariant(var A: array[2] of Variant)
    begin
        A[1] := 'abc';
    end;
}
