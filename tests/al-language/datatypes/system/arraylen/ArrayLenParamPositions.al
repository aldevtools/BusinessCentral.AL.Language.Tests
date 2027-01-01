// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// Array parameters at other places of the parameter list: the array is the second or third parameter, two array parameters of other shapes in one call, an array parameter beside a Text, a Boolean and a Decimal, and the same caller array passed twice (var and var, var and by value).
//   For each procedure the callee calls only ArrayLen(M), ArrayLen(M, 1) and ArrayLen(M, 2) of every array parameter, or also writes one element, and the caller's array is read after the call.
// BC versions: 27, 28, 29
codeunit 99709 "LT Array Len Param Positions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayLenPositions_SecondAndThirdParameter()
    var
        Observer: Codeunit "Probe Observer";
        Same: array[3, 4] of Integer;
        Transposed: array[4, 3] of Integer;
        Small: array[2, 2] of Integer;
    begin
        Fill34(Same);
        Fill43(Transposed);
        Fill22(Small);
        Observer.Observe('second var 3x4', SecondVar(7, Same));
        Observer.Observe('second var 4x3', SecondVar(7, Transposed));
        Observer.Observe('second var 2x2', SecondVar(7, Small));
        Observer.Observe('second value 4x3', SecondValue(7, Transposed));
        Observer.Observe('second value 2x2', SecondValue(7, Small));
        Observer.Observe('third var 4x3', ThirdVar(7, 'x', Transposed));
        Observer.Observe('third var 2x2', ThirdVar(7, 'x', Small));
        Observer.Observe('third value 4x3', ThirdValue(true, 1.5, Transposed));
        Observer.Observe('third value 2x2', ThirdValue(true, 1.5, Small));
        Observer.Observe('caller after', Format(Same[1, 1]) + ' ' + Format(Transposed[1, 1]) + ' ' + Format(Small[1, 1]));
        Observer.Expect('second var 3x4', '7 12/3/4');
        Observer.Expect('second var 4x3', '7 12/4/3');
        Observer.Expect('second var 2x2', '7 4/2/2');
        Observer.Expect('second value 4x3', '7 12/4/3');
        Observer.Expect('second value 2x2', '7 4/2/2');
        Observer.Expect('third var 4x3', '7x 12/4/3 written=9000');
        Observer.Expect('third var 2x2', '7x 4/2/2 written=9000');
        Observer.Expect('third value 4x3', 'Yes1.5 12/4/3 written=9000');
        Observer.Expect('third value 2x2', 'Yes1.5 4/2/2 written=9000');
        Observer.Expect('caller after', '11 9000 9000');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenPositions_TwoArrayParameters()
    var
        Observer: Codeunit "Probe Observer";
        Same: array[3, 4] of Integer;
        Transposed: array[4, 3] of Integer;
        Flat: array[2, 6] of Integer;
        Small: array[2, 2] of Integer;
    begin
        Fill34(Same);
        Fill43(Transposed);
        Fill26(Flat);
        Fill22(Small);
        Observer.Observe('var var 4x3 2x6', TwoVar(Transposed, Flat));
        Observer.Observe('var var 2x2 3x4', TwoVar(Small, Same));
        Observer.Observe('var value 4x3 2x2', VarThenValue(Transposed, Small));
        Observer.Observe('value var 2x2 4x3', ValueThenVar(Small, Transposed));
        Observer.Observe('value value 4x3 2x6', TwoValue(Transposed, Flat));
        Observer.Observe('caller after', Format(Same[1, 1]) + ' ' + Format(Transposed[1, 1]) + ' ' + Format(Flat[1, 1]) + ' ' + Format(Small[1, 1]));
        Observer.Expect('var var 4x3 2x6', '12/4/3 | 12/2/6');
        Observer.Expect('var var 2x2 3x4', '4/2/2 | 12/3/4');
        Observer.Expect('var value 4x3 2x2', '12/4/3 | 4/2/2');
        Observer.Expect('value var 2x2 4x3', '4/2/2 | 12/4/3');
        Observer.Expect('value value 4x3 2x6', '12/4/3 | 12/2/6');
        Observer.Expect('caller after', '11 11 11 11');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLenPositions_SameArrayPassedTwice()
    var
        Observer: Codeunit "Probe Observer";
        Transposed: array[4, 3] of Integer;
        Small: array[2, 2] of Integer;
    begin
        Fill43(Transposed);
        Observer.Observe('var var 4x3', WriteThroughFirst(Transposed, Transposed) + ' caller=' + Format(Transposed[1, 1]));
        Fill43(Transposed);
        Observer.Observe('var value 4x3', WriteThroughFirstValue(Transposed, Transposed) + ' caller=' + Format(Transposed[1, 1]));
        Fill22(Small);
        Observer.Observe('var var 2x2', WriteThroughFirst(Small, Small) + ' caller=' + Format(Small[1, 1]));
        Fill22(Small);
        Observer.Observe('var value 2x2', WriteThroughFirstValue(Small, Small) + ' caller=' + Format(Small[1, 1]));
        Observer.Expect('var var 4x3', '12/4/3 | 12/4/3 second first=9000 caller=9000');
        Observer.Expect('var value 4x3', '12/4/3 | 12/4/3 second first=11 caller=9000');
        Observer.Expect('var var 2x2', '4/2/2 | 4/2/2 second first=9000 caller=9000');
        Observer.Expect('var value 2x2', '4/2/2 | 4/2/2 second first=11 caller=9000');
        Observer.Verify();
    end;

    local procedure Describe(var M: array[3, 4] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure DescribeValue(M: array[3, 4] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure DescribeFlat(var M: array[2, 6] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure DescribeFlatValue(M: array[2, 6] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure SecondVar(I: Integer; var M: array[3, 4] of Integer): Text
    begin
        exit(Format(I) + ' ' + Describe(M));
    end;

    local procedure SecondValue(I: Integer; M: array[3, 4] of Integer): Text
    begin
        exit(Format(I) + ' ' + DescribeValue(M));
    end;

    local procedure ThirdVar(I: Integer; T: Text; var M: array[3, 4] of Integer): Text
    begin
        M[1, 1] := 9000;
        exit(Format(I) + T + ' ' + Describe(M) + ' written=' + Format(M[1, 1]));
    end;

    local procedure ThirdValue(B: Boolean; D: Decimal; M: array[3, 4] of Integer): Text
    begin
        M[1, 1] := 9000;
        exit(Format(B) + Format(D) + ' ' + DescribeValue(M) + ' written=' + Format(M[1, 1]));
    end;

    local procedure TwoVar(var A: array[3, 4] of Integer; var B: array[2, 6] of Integer): Text
    begin
        exit(Describe(A) + ' | ' + DescribeFlat(B));
    end;

    local procedure TwoValue(A: array[3, 4] of Integer; B: array[2, 6] of Integer): Text
    begin
        exit(DescribeValue(A) + ' | ' + DescribeFlatValue(B));
    end;

    local procedure VarThenValue(var A: array[3, 4] of Integer; B: array[3, 4] of Integer): Text
    begin
        exit(Describe(A) + ' | ' + DescribeValue(B));
    end;

    local procedure ValueThenVar(A: array[3, 4] of Integer; var B: array[3, 4] of Integer): Text
    begin
        exit(DescribeValue(A) + ' | ' + Describe(B));
    end;

    local procedure WriteThroughFirst(var A: array[3, 4] of Integer; var B: array[3, 4] of Integer): Text
    begin
        A[1, 1] := 9000;
        exit(Describe(A) + ' | ' + Describe(B) + ' second first=' + Format(B[1, 1]));
    end;

    local procedure WriteThroughFirstValue(var A: array[3, 4] of Integer; B: array[3, 4] of Integer): Text
    begin
        A[1, 1] := 9000;
        exit(Describe(A) + ' | ' + DescribeValue(B) + ' second first=' + Format(B[1, 1]));
    end;

    local procedure Fill34(var A: array[3, 4] of Integer)
    var
        I: Integer;
        J: Integer;
    begin
        for I := 1 to 3 do
            for J := 1 to 4 do
                A[I, J] := 10 * I + J;
    end;

    local procedure Fill43(var A: array[4, 3] of Integer)
    var
        I: Integer;
        J: Integer;
    begin
        for I := 1 to 4 do
            for J := 1 to 3 do
                A[I, J] := 10 * I + J;
    end;

    local procedure Fill26(var A: array[2, 6] of Integer)
    var
        I: Integer;
        J: Integer;
    begin
        for I := 1 to 2 do
            for J := 1 to 6 do
                A[I, J] := 10 * I + J;
    end;

    local procedure Fill22(var A: array[2, 2] of Integer)
    var
        I: Integer;
        J: Integer;
    begin
        for I := 1 to 2 do
            for J := 1 to 2 do
                A[I, J] := 10 * I + J;
    end;
}
