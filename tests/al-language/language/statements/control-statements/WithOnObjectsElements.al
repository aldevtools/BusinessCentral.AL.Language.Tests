// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: WithOnObjectsThisFixtures.al, test codeunit 86114, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every expected value is what that tier produced.
// Facts: "with" on an array element of a codeunit or an interface: the index expression is evaluated again at every
// member reference (not at all for an empty block), before the arguments of that call, and each reference uses the
// element the index names at that moment.
// Not measured: other BC versions.
codeunit 86114 "WOBElements"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Trace: Text;
        Counter: Integer;

    [Test]
    procedure E01_CodeunitConstantIndex()
    var
        C: array[10] of Codeunit "WOBThisOuter";
    begin
        with C[2] do
            SetNum(9);
        Assert.AreEqual('0,9,0', Three(C), 'E01');
    end;

    [Test]
    procedure E02_CodeunitFunctionIndex()
    var
        C: array[10] of Codeunit "WOBThisOuter";
        R: Integer;
    begin
        Reset();
        C[3].SetNum(33);
        with C[NextIdx()] do begin
            SetNum(11);
            SetNum(12);
            R := GetNum();
        end;
        Assert.AreEqual('idx1;idx2;idx3;/33/11,12,33', Trace + '/' + Format(R) + '/' + Three(C), 'E02');
    end;

    [Test]
    procedure E03_CodeunitEmptyBlock()
    var
        C: array[10] of Codeunit "WOBThisOuter";
    begin
        Reset();
        with C[NextIdx()] do begin
        end;
        Assert.AreEqual('', Trace, 'E03');
    end;

    [Test]
    procedure E04_CodeunitIndexBeforeArgument()
    var
        C: array[10] of Codeunit "WOBThisOuter";
    begin
        Reset();
        with C[NextIdx()] do
            SetNum(NextIdx());
        Assert.AreEqual('idx1;idx2;/2,0,0', Trace + '/' + Three(C), 'E04');
    end;

    [Test]
    procedure E05_CodeunitTwoDimensions()
    var
        C: array[2, 2] of Codeunit "WOBThisOuter";
    begin
        Reset();
        with C[Dimension('row', 2), Dimension('col', 1)] do begin
            SetNum(4);
            SetNum(5);
        end;
        Assert.AreEqual('row;col;row;col;/0,5', Trace + '/' + Format(C[1, 2].GetNum()) + ',' + Format(C[2, 1].GetNum()), 'E05');
    end;

    [Test]
    procedure E06_InterfaceConstantIndex()
    var
        S1, S2, S3 : Codeunit "WOBElemImpl";
        A: array[3] of Interface "WOBElem";
    begin
        A[1] := S1;
        A[2] := S2;
        A[3] := S3;
        with A[2] do
            SetNum(9);
        Assert.AreEqual('0,9,0', Format(S1.GetNum()) + ',' + Format(S2.GetNum()) + ',' + Format(S3.GetNum()), 'E06');
    end;

    [Test]
    procedure E07_InterfaceFunctionIndex()
    var
        S1, S2, S3 : Codeunit "WOBElemImpl";
        A: array[3] of Interface "WOBElem";
        R: Integer;
    begin
        A[1] := S1;
        A[2] := S2;
        A[3] := S3;
        S3.SetNum(33);
        Reset();
        with A[NextIdx()] do begin
            SetNum(11);
            SetNum(12);
            R := GetNum();
        end;
        Assert.AreEqual(
            'idx1;idx2;idx3;/33/11,12,33',
            Trace + '/' + Format(R) + '/' + Format(S1.GetNum()) + ',' + Format(S2.GetNum()) + ',' + Format(S3.GetNum()), 'E07');
    end;

    [Test]
    procedure E08_InterfaceEmptyBlock()
    var
        S1: Codeunit "WOBElemImpl";
        A: array[3] of Interface "WOBElem";
    begin
        A[1] := S1;
        Reset();
        with A[NextIdx()] do begin
        end;
        Assert.AreEqual('', Trace, 'E08');
    end;

    [Test]
    procedure E09_InterfaceIndexChangedInside()
    var
        S1, S2 : Codeunit "WOBElemImpl";
        A: array[2] of Interface "WOBElem";
        I: Integer;
    begin
        A[1] := S1;
        A[2] := S2;
        I := 1;
        with A[I] do begin
            SetNum(1);
            I := 2;
            SetNum(2);
        end;
        Assert.AreEqual('1,2', Format(S1.GetNum()) + ',' + Format(S2.GetNum()), 'E09');
    end;

    [Test]
    procedure E10_InterfaceIndexBeforeArgument()
    var
        S1, S2, S3 : Codeunit "WOBElemImpl";
        A: array[3] of Interface "WOBElem";
    begin
        A[1] := S1;
        A[2] := S2;
        A[3] := S3;
        Reset();
        with A[NextIdx()] do
            SetNum(NextIdx());
        Assert.AreEqual(
            'idx1;idx2;/2,0,0', Trace + '/' + Format(S1.GetNum()) + ',' + Format(S2.GetNum()) + ',' + Format(S3.GetNum()), 'E10');
    end;

    local procedure Reset()
    begin
        Trace := '';
        Counter := 0;
    end;

    local procedure NextIdx(): Integer
    begin
        Counter += 1;
        Trace += 'idx' + Format(Counter) + ';';
        exit(Counter);
    end;

    local procedure Dimension(Name: Text; Value: Integer): Integer
    begin
        Trace += Name + ';';
        exit(Value);
    end;

    local procedure Three(var C: array[10] of Codeunit "WOBThisOuter"): Text
    begin
        exit(Format(C[1].GetNum()) + ',' + Format(C[2].GetNum()) + ',' + Format(C[3].GetNum()));
    end;
}
