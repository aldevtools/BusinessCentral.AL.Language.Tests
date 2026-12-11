// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Related pins: ArrayParamIndex2D.al and ArrayParamIndex3D.al (array parameters indexed in the caller's coordinates), ArrayLenShapes.al and ArrayLenRuntimeDim.al (ArrayLen reports the caller's shape; runtime dimension argument).
// Context: al-runner PR 10204.
// This file: ArrayLen on arrays of rank 4 and 5, local and global, with no dimension argument, with a constant dimension argument and with a run-time dimension argument.
//   Includes the dimension arguments that are out of range (0 and one past the rank), which raise OutsidePermittedRange with the text recorded below.
codeunit 97956 "LT ArrayLen Runtime Dim 4D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        G4: array[2, 3, 4, 5] of Integer;
        G5: array[2, 3, 2, 3, 2] of Integer;

    [Test]
    procedure ArrayLen_Local4D_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
        R: Integer;
    begin
        if TryAllL4(R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryCL4(D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryRtL4(D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('all', '120');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '5');
        Observer.Expect('const d2', '4');
        Observer.Expect('const d3', '3');
        Observer.Expect('const d4', '2');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '5');
        Observer.Expect('rt d2', '4');
        Observer.Expect('rt d3', '3');
        Observer.Expect('rt d4', '2');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Global4D_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
        R: Integer;
    begin
        if TryAllG4(R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 5 do
            if TryCG4(D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 5 do
            if TryRtG4(D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('all', '120');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3', '4');
        Observer.Expect('const d4', '5');
        Observer.Expect('const d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('const d5|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3', '4');
        Observer.Expect('rt d4', '5');
        Observer.Expect('rt d5|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 4.');
        Observer.Expect('rt d5|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Local5D_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
        R: Integer;
    begin
        if TryAllL5(R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 6 do
            if TryCL5(D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 6 do
            if TryRtL5(D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('all', '108');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '3');
        Observer.Expect('const d2', '2');
        Observer.Expect('const d3', '3');
        Observer.Expect('const d4', '2');
        Observer.Expect('const d5', '3');
        Observer.Expect('const d6|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('const d6|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 5.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '3');
        Observer.Expect('rt d2', '2');
        Observer.Expect('rt d3', '3');
        Observer.Expect('rt d4', '2');
        Observer.Expect('rt d5', '3');
        Observer.Expect('rt d6|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('rt d6|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Global5D_RuntimeDim()
    var
        Observer: Codeunit "Probe Observer";
        D: Integer;
        R: Integer;
    begin
        if TryAllG5(R) then
            Observer.Observe('all', Format(R))
        else
            Observer.ObserveError('all');
        for D := 0 to 6 do
            if TryCG5(D, R) then
                Observer.Observe('const d' + Format(D), Format(R))
            else
                Observer.ObserveError('const d' + Format(D));
        for D := -1 to 6 do
            if TryRtG5(D, R) then
                Observer.Observe('rt d' + Format(D), Format(R))
            else
                Observer.ObserveError('rt d' + Format(D));
        Observer.Expect('all', '72');
        Observer.Expect('const d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('const d0|code', 'OutsidePermittedRange');
        Observer.Expect('const d1', '2');
        Observer.Expect('const d2', '3');
        Observer.Expect('const d3', '2');
        Observer.Expect('const d4', '3');
        Observer.Expect('const d5', '2');
        Observer.Expect('const d6|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('const d6|code', 'OutsidePermittedRange');
        Observer.Expect('rt d-1|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 5.');
        Observer.Expect('rt d-1|code', 'OutsidePermittedRange');
        Observer.Expect('rt d0|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('rt d0|code', 'OutsidePermittedRange');
        Observer.Expect('rt d1', '2');
        Observer.Expect('rt d2', '3');
        Observer.Expect('rt d3', '2');
        Observer.Expect('rt d4', '3');
        Observer.Expect('rt d5', '2');
        Observer.Expect('rt d6|text', 'The value of ARRAYLEN parameter 2 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('rt d6|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryAllL4(var R: Integer)
    var
        L4: array[5, 4, 3, 2] of Integer;
    begin
        R := ArrayLen(L4);
    end;

    [TryFunction]
    local procedure TryRtL4(Dim: Integer; var R: Integer)
    var
        L4: array[5, 4, 3, 2] of Integer;
    begin
        R := ArrayLen(L4, Dim);
    end;

    [TryFunction]
    local procedure TryCL4(Which: Integer; var R: Integer)
    var
        L4: array[5, 4, 3, 2] of Integer;
    begin
        case Which of
            0:
                R := ArrayLen(L4, 0);
            1:
                R := ArrayLen(L4, 1);
            2:
                R := ArrayLen(L4, 2);
            3:
                R := ArrayLen(L4, 3);
            4:
                R := ArrayLen(L4, 4);
            5:
                R := ArrayLen(L4, 5);
        end;
    end;

    [TryFunction]
    local procedure TryAllG4(var R: Integer)
    begin
        R := ArrayLen(G4);
    end;

    [TryFunction]
    local procedure TryRtG4(Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(G4, Dim);
    end;

    [TryFunction]
    local procedure TryCG4(Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(G4, 0);
            1:
                R := ArrayLen(G4, 1);
            2:
                R := ArrayLen(G4, 2);
            3:
                R := ArrayLen(G4, 3);
            4:
                R := ArrayLen(G4, 4);
            5:
                R := ArrayLen(G4, 5);
        end;
    end;

    [TryFunction]
    local procedure TryAllL5(var R: Integer)
    var
        L5: array[3, 2, 3, 2, 3] of Integer;
    begin
        R := ArrayLen(L5);
    end;

    [TryFunction]
    local procedure TryRtL5(Dim: Integer; var R: Integer)
    var
        L5: array[3, 2, 3, 2, 3] of Integer;
    begin
        R := ArrayLen(L5, Dim);
    end;

    [TryFunction]
    local procedure TryCL5(Which: Integer; var R: Integer)
    var
        L5: array[3, 2, 3, 2, 3] of Integer;
    begin
        case Which of
            0:
                R := ArrayLen(L5, 0);
            1:
                R := ArrayLen(L5, 1);
            2:
                R := ArrayLen(L5, 2);
            3:
                R := ArrayLen(L5, 3);
            4:
                R := ArrayLen(L5, 4);
            5:
                R := ArrayLen(L5, 5);
            6:
                R := ArrayLen(L5, 6);
        end;
    end;

    [TryFunction]
    local procedure TryAllG5(var R: Integer)
    begin
        R := ArrayLen(G5);
    end;

    [TryFunction]
    local procedure TryRtG5(Dim: Integer; var R: Integer)
    begin
        R := ArrayLen(G5, Dim);
    end;

    [TryFunction]
    local procedure TryCG5(Which: Integer; var R: Integer)
    begin
        case Which of
            0:
                R := ArrayLen(G5, 0);
            1:
                R := ArrayLen(G5, 1);
            2:
                R := ArrayLen(G5, 2);
            3:
                R := ArrayLen(G5, 3);
            4:
                R := ArrayLen(G5, 4);
            5:
                R := ArrayLen(G5, 5);
            6:
                R := ArrayLen(G5, 6);
        end;
    end;

}
