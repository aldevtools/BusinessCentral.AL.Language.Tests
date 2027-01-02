// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup
// BC versions: 27.5+
// local object: a codeunit, a table, a page and a report with a global array of ErrorInfo are the subject (ClearAll and Clear of the variable that
//   holds it); no shared fixture has one.
// Probe: written against al-runner issue 10653. The elements of an array of ErrorInfo share one object (corpus "LRE ErrorInfo Tests", same folder). This file
//   measures what gives an element another object and what gives the shared one back: CopyArray (whole, from position 2, from the array a procedure
//   returns), `:=` from a variable, an element and a function result, Clear and ClearAll after that, an array, an element or a variable as a by-value
//   and as a `var` argument, a row of a two-dimensional array, ClearAll in a table, a page, a report, an extension and the owner of a codeunit,
//   Clear and Reset of a record, and a page that validates or saves a row of the table with the array.
codeunit 83087 "COL ASO EI Holder"
{
    var
        G: array[3] of ErrorInfo;

    procedure Fill()
    begin
        Wr(G[1], 'a');
    end;

    procedure Replace(X: ErrorInfo)
    begin
        G[2] := X;
    end;

    procedure Read(I: Integer): Text
    begin
        exit(Rd(G[I]));
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    local procedure Wr(var E: ErrorInfo; V: Text)
    begin
        E.Message := V;
    end;

    local procedure Rd(var E: ErrorInfo): Text
    begin
        exit(E.Message);
    end;
}

codeunit 83088 "COL ASO EI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        G: array[3] of ErrorInfo;
        R: array[3] of ErrorInfo;

    [Test]
    procedure ErrorInfo_CopyArray_WriteThroughEitherArray()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        C: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        CopyArray(C, B, 1);
        Wr(C[1], 'b');
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('c2', Rd(C[2]));
        Wr(B[3], 'c');
        Observer.Observe('b1c', Rd(B[1]));
        Observer.Observe('c1c', Rd(C[1]));
        Observer.Observe('c2c', Rd(C[2]));
        Observer.Observe('c3c', Rd(C[3]));
        Observer.Expect('b1', 'b');
        Observer.Expect('b2', 'b');
        Observer.Expect('c2', 'b');
        Observer.Expect('b1c', 'c');
        Observer.Expect('c1c', 'c');
        Observer.Expect('c2c', 'c');
        Observer.Expect('c3c', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_CopyArray_ClearCopy()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        C: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        CopyArray(C, B, 1);
        Clear(C);
        Observer.Observe('c1', Rd(C[1]));
        Observer.Observe('c2', Rd(C[2]));
        Observer.Observe('b1', Rd(B[1]));
        Wr(C[2], 'b');
        Observer.Observe('c1b', Rd(C[1]));
        Observer.Observe('c2b', Rd(C[2]));
        Observer.Observe('b1b', Rd(B[1]));
        Observer.Expect('c1', '');
        Observer.Expect('c2', '');
        Observer.Expect('b1', 'a');
        Observer.Expect('c1b', 'b');
        Observer.Expect('c2b', 'b');
        Observer.Expect('b1b', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_CopyArray_IntoFilledArray_ClearElement_ClearArray()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        C: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(C[1], 'x');
        CopyArray(C, B, 1);
        Observer.Observe('c1', Rd(C[1]));
        Observer.Observe('c3', Rd(C[3]));
        Observer.Observe('b1', Rd(B[1]));
        Clear(C[1]);
        Observer.Observe('d1', Rd(C[1]));
        Observer.Observe('d2', Rd(C[2]));
        Observer.Observe('db', Rd(B[1]));
        Clear(C);
        Observer.Observe('e1', Rd(C[1]));
        Observer.Observe('e2', Rd(C[2]));
        Observer.Observe('eb', Rd(B[1]));
        Observer.Expect('c1', 'a');
        Observer.Expect('c3', 'a');
        Observer.Expect('b1', 'a');
        Observer.Expect('d1', 'x');
        Observer.Expect('d2', 'a');
        Observer.Expect('db', 'a');
        Observer.Expect('e1', 'x');
        Observer.Expect('e2', 'x');
        Observer.Expect('eb', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_CopyArray_FromPosition2_ShorterArray()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        S: array[2] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        B[3] := X;
        CopyArray(S, B, 2);
        Observer.Observe('s1', Rd(S[1]));
        Observer.Observe('s2', Rd(S[2]));
        Wr(S[2], 'y');
        Observer.Observe('s1y', Rd(S[1]));
        Observer.Observe('b1y', Rd(B[1]));
        Observer.Observe('b3y', Rd(B[3]));
        Observer.Observe('xy', Rd(X));
        Observer.Expect('s1', 'a');
        Observer.Expect('s2', 'x');
        Observer.Expect('s1y', 'a');
        Observer.Expect('b1y', 'a');
        Observer.Expect('b3y', 'y');
        Observer.Expect('xy', 'y');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearArray_AfterReplacedElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        B[2] := X;
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Clear(B);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Observe('cx', Rd(X));
        Wr(B[2], 'c');
        Observer.Observe('d1', Rd(B[1]));
        Observer.Observe('d2', Rd(B[2]));
        Observer.Observe('dx', Rd(X));
        Observer.Expect('b1', 'a');
        Observer.Expect('b2', 'x');
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('c3', 'a');
        Observer.Expect('cx', 'x');
        Observer.Expect('d1', 'c');
        Observer.Expect('d2', 'c');
        Observer.Expect('dx', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearArray_AfterEveryElementReplaced()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
        I: Integer;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        for I := 1 to 3 do
            B[I] := X;
        Observer.Observe('b1', Rd(B[1]));
        Clear(B);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('b1', 'x');
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('c3', 'a');
        Observer.Expect('cx', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearElement_AfterEveryElementReplaced()
    var
        Observer: Codeunit "Probe Observer";
        S: array[1] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(S[1], 'a');
        Wr(X, 'x');
        S[1] := X;
        Observer.Observe('s1', Rd(S[1]));
        Clear(S[1]);
        Observer.Observe('c1', Rd(S[1]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('s1', 'x');
        Observer.Expect('c1', 'a');
        Observer.Expect('cx', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearElement_ReplacedTwice()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
        Y: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        Wr(Y, 'y');
        B[1] := X;
        B[1] := Y;
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Clear(B[1]);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('cx', Rd(X));
        Observer.Observe('cy', Rd(Y));
        Observer.Expect('b1', 'y');
        Observer.Expect('b2', 'a');
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('cx', 'x');
        Observer.Expect('cy', 'y');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Assign_FromVariable_DifferentWrites()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        B[1] := X;
        Wr(X, 'y');
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Wr(B[1], 'c');
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('b1', 'y');
        Observer.Expect('b2', '');
        Observer.Expect('c1', 'c');
        Observer.Expect('c2', '');
        Observer.Expect('cx', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Assign_FromElement_DifferentWrites()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        B[2] := B[1];
        X := B[3];
        Wr(X, 'x');
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('bx', Rd(X));
        Wr(B[2], 'b');
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('b1', 'x');
        Observer.Expect('b2', 'x');
        Observer.Expect('bx', 'x');
        Observer.Expect('c1', 'b');
        Observer.Expect('c3', 'b');
        Observer.Expect('cx', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_ClearArray_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        ValClearArray(Observer, B);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Expect('in1', 'a');
        Observer.Expect('in2', 'a');
        Observer.Expect('in1b', 'b');
        Observer.Expect('in2b', 'b');
        Observer.Expect('b1', 'b');
        Observer.Expect('b2', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_ClearElement_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        ValClearElement(Observer, B);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Expect('in1', 'a');
        Observer.Expect('in2', 'a');
        Observer.Expect('in1b', 'b');
        Observer.Expect('in2b', 'b');
        Observer.Expect('b1', 'b');
        Observer.Expect('b2', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_ReplaceElement_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        ValReplace(Observer, B, X);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('bx', Rd(X));
        Observer.Expect('in1', 'x');
        Observer.Expect('in2', 'a');
        Observer.Expect('in1b', 'b');
        Observer.Expect('in2b', 'a');
        Observer.Expect('in1c', 'a');
        Observer.Expect('in2c', 'a');
        Observer.Expect('b1', 'a');
        Observer.Expect('b2', 'a');
        Observer.Expect('bx', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_ReplacedByCaller_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        B[2] := X;
        ValClearArray(Observer, B);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('bx', Rd(X));
        Observer.Expect('in1', 'a');
        Observer.Expect('in2', 'a');
        Observer.Expect('in1b', 'b');
        Observer.Expect('in2b', 'b');
        Observer.Expect('b1', 'b');
        Observer.Expect('b2', 'x');
        Observer.Expect('bx', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_HandedOnTwice()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        ValHandOn(Observer, B);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Expect('in1', 'c');
        Observer.Expect('in2', 'c');
        Observer.Expect('in1b', 'b');
        Observer.Expect('in2b', 'b');
        Observer.Expect('mid1', 'b');
        Observer.Expect('mid2', 'b');
        Observer.Expect('b1', 'b');
        Observer.Expect('b2', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_VarElement_Assign_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        VarAssign(Observer, B[1], X);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Wr(X, 'y');
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Clear(B[1]);
        Observer.Observe('d1', Rd(B[1]));
        Observer.Observe('d2', Rd(B[2]));
        Observer.Expect('in', 'x');
        Observer.Expect('b1', 'x');
        Observer.Expect('b2', 'a');
        Observer.Expect('c1', 'y');
        Observer.Expect('c2', 'a');
        Observer.Expect('d1', 'a');
        Observer.Expect('d2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_VarElement_Clear_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        VarClearElement(Observer, B[1]);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Wr(B[1], 'b');
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Expect('in', '');
        Observer.Expect('b1', '');
        Observer.Expect('b2', '');
        Observer.Expect('c1', 'b');
        Observer.Expect('c2', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_VarElement_Clear_InCallee_ThenClearElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        VarClearElement(Observer, B[1]);
        Wr(B[1], 'b');
        Clear(B[1]);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Expect('in', '');
        Observer.Expect('b1', 'b');
        Observer.Expect('b2', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_VarElement_ClearReplacedElement_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        B[1] := X;
        VarClearElement(Observer, B[1]);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('bx', Rd(X));
        Wr(B[1], 'b');
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('cx', Rd(X));
        Clear(B[1]);
        Observer.Observe('d1', Rd(B[1]));
        Observer.Observe('d2', Rd(B[2]));
        Observer.Expect('in', '');
        Observer.Expect('b1', '');
        Observer.Expect('b2', 'a');
        Observer.Expect('bx', '');
        Observer.Expect('c1', 'b');
        Observer.Expect('c2', 'a');
        Observer.Expect('cx', 'b');
        Observer.Expect('d1', 'a');
        Observer.Expect('d2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_VarElement_OtherElementReadInCallee()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Wr(G[1], 'a');
        VarReadsGlobal(Observer, G[1]);
        Observer.Observe('g1', Rd(G[1]));
        Observer.Observe('g3', Rd(G[3]));
        Clear(G);
        Observer.Expect('in2', 'b');
        Observer.Expect('in', 'c');
        Observer.Expect('g1', 'c');
        Observer.Expect('g3', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueElement_ClearAndAssign_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        Wr(X, 'x');
        ValElement(Observer, B[1], X);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Expect('in', '');
        Observer.Expect('inx', 'x');
        Observer.Expect('b1', '');
        Observer.Expect('b2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ReturnedArray_OfLocal()
    var
        Observer: Codeunit "Probe Observer";
        C: array[3] of ErrorInfo;
    begin
        Initialize();

        CopyArray(C, RetLocal(), 1);
        Observer.Observe('c1', Rd(C[1]));
        Observer.Observe('c2', Rd(C[2]));
        Wr(C[1], 'b');
        Observer.Observe('d1', Rd(C[1]));
        Observer.Observe('d2', Rd(C[2]));
        Clear(C);
        Observer.Observe('e1', Rd(C[1]));
        Observer.Observe('e2', Rd(C[2]));
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('d1', 'b');
        Observer.Expect('d2', 'b');
        Observer.Expect('e1', '');
        Observer.Expect('e2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ReturnedArray_OfGlobal()
    var
        Observer: Codeunit "Probe Observer";
        C: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(R[1], 'a');
        CopyArray(C, RetGlobal(), 1);
        Observer.Observe('c1', Rd(C[1]));
        Observer.Observe('c2', Rd(C[2]));
        Wr(C[1], 'b');
        Observer.Observe('d1', Rd(C[1]));
        Observer.Observe('d2', Rd(C[2]));
        Observer.Observe('g1', Rd(R[1]));
        Observer.Observe('g2', Rd(R[2]));
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('d1', 'b');
        Observer.Expect('d2', 'b');
        Observer.Expect('g1', 'b');
        Observer.Expect('g2', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ReturnedArray_NamedResult()
    var
        Observer: Codeunit "Probe Observer";
        C: array[3] of ErrorInfo;
    begin
        Initialize();

        CopyArray(C, RetNamed(), 1);
        Observer.Observe('c1', Rd(C[1]));
        Observer.Observe('c2', Rd(C[2]));
        Observer.Observe('c3', Rd(C[3]));
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('c3', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ReturnedArray_HandedOn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ValReads(Observer, RetLocal());
        Observer.Expect('in1', 'a');
        Observer.Expect('in2', 'a');
        Observer.Expect('in3', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Row_AsArgument()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 3] of ErrorInfo;
    begin
        Initialize();

        Wr(M[1, 1], 'a');
        VarRow(Observer, M[2]);
        Observer.Observe('m11', Rd(M[1, 1]));
        Observer.Observe('m21', Rd(M[2, 1]));
        Observer.Observe('m23', Rd(M[2, 3]));
        Observer.Expect('in1', 'a');
        Observer.Expect('in3', 'b');
        Observer.Expect('m11', 'b');
        Observer.Expect('m21', 'b');
        Observer.Expect('m23', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Row_AsValueArgument()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 3] of ErrorInfo;
    begin
        Initialize();

        Wr(M[1, 1], 'a');
        ValReads(Observer, M[2]);
        ValWrites(M[2]);
        Observer.Observe('m11', Rd(M[1, 1]));
        Observer.Observe('m21', Rd(M[2, 1]));
        Observer.Expect('in1', 'a');
        Observer.Expect('in2', 'a');
        Observer.Expect('in3', 'a');
        Observer.Expect('m11', 'b');
        Observer.Expect('m21', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Row_ClearInCallee()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 3] of ErrorInfo;
    begin
        Initialize();

        Wr(M[1, 1], 'a');
        VarClearRow(Observer, M[2]);
        Observer.Observe('m11', Rd(M[1, 1]));
        Observer.Observe('m21', Rd(M[2, 1]));
        Observer.Expect('in1', 'a');
        Observer.Expect('in3', 'b');
        Observer.Expect('m11', 'b');
        Observer.Expect('m21', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Row_ClearRow()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 3] of ErrorInfo;
    begin
        Initialize();

        Wr(M[1, 1], 'a');
        Clear(M[2]);
        Observer.Observe('m11', Rd(M[1, 1]));
        Observer.Observe('m21', Rd(M[2, 1]));
        Clear(M[1, 1]);
        Observer.Observe('n11', Rd(M[1, 1]));
        Observer.Observe('n21', Rd(M[2, 1]));
        Observer.Expect('m11', 'a');
        Observer.Expect('m21', 'a');
        Observer.Expect('n11', 'a');
        Observer.Expect('n21', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Row_ClearRow_AfterReplacedElement()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 3] of ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(M[1, 1], 'a');
        Wr(X, 'x');
        M[2, 1] := X;
        Clear(M[2]);
        Observer.Observe('m11', Rd(M[1, 1]));
        Observer.Observe('m21', Rd(M[2, 1]));
        Observer.Observe('m22', Rd(M[2, 2]));
        Observer.Observe('mx', Rd(X));
        Observer.Expect('m11', 'a');
        Observer.Expect('m21', 'a');
        Observer.Expect('m22', 'a');
        Observer.Expect('mx', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_Variable_ClearAndAssign_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        Y: ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(Y, 'a');
        Wr(X, 'x');
        ValElement(Observer, Y, X);
        Observer.Observe('y', Rd(Y));
        Observer.Observe('x', Rd(X));
        Observer.Expect('in', '');
        Observer.Expect('inx', 'x');
        Observer.Expect('y', '');
        Observer.Expect('x', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ValueParameter_Variable_Assign_InCallee()
    var
        Observer: Codeunit "Probe Observer";
        Y: ErrorInfo;
        X: ErrorInfo;
    begin
        Initialize();

        Wr(Y, 'a');
        Wr(X, 'x');
        ValAssign(Observer, Y, X);
        Observer.Observe('y', Rd(Y));
        Observer.Observe('x', Rd(X));
        Observer.Expect('in', 'x');
        Observer.Expect('y', 'a');
        Observer.Expect('x', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_AfterReplacedElement()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO EI Holder";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.Fill();
        H.Replace(X);
        Observer.Observe('b1', H.Read(1));
        Observer.Observe('b2', H.Read(2));
        H.DoClearAll();
        Observer.Observe('c1', H.Read(1));
        Observer.Observe('c2', H.Read(2));
        Observer.Observe('c3', H.Read(3));
        Observer.Expect('b1', 'a');
        Observer.Expect('b2', 'x');
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Expect('c3', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InTablePageReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Row";
        P: Page "COL ASO Page";
        Q: Report "COL ASO Report";
    begin
        Initialize();

        H.FillEI();
        Observer.Observe('t2', H.ReadEI(2));
        H.DoClearAll();
        Observer.Observe('tc1', H.ReadEI(1));
        Observer.Observe('tc2', H.ReadEI(2));
        P.FillEI();
        Observer.Observe('p2', P.ReadEI(2));
        P.DoClearAll();
        Observer.Observe('pc1', P.ReadEI(1));
        Observer.Observe('pc2', P.ReadEI(2));
        Q.FillEI();
        Observer.Observe('r2', Q.ReadEI(2));
        Q.DoClearAll();
        Observer.Observe('rc1', Q.ReadEI(1));
        Observer.Observe('rc2', Q.ReadEI(2));
        Observer.Expect('t2', 'a');
        Observer.Expect('tc1', 'a');
        Observer.Expect('tc2', 'a');
        Observer.Expect('p2', 'a');
        Observer.Expect('pc1', 'a');
        Observer.Expect('pc2', 'a');
        Observer.Expect('r2', 'a');
        Observer.Expect('rc1', 'a');
        Observer.Expect('rc2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InTablePageReport_AfterReplacedElement()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Row";
        P: Page "COL ASO Page";
        Q: Report "COL ASO Report";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        Observer.Observe('t2', H.ReadEI(2));
        H.DoClearAll();
        Observer.Observe('tc1', H.ReadEI(1));
        Observer.Observe('tc2', H.ReadEI(2));
        P.FillEI();
        P.ReplaceEI(X);
        Observer.Observe('p2', P.ReadEI(2));
        P.DoClearAll();
        Observer.Observe('pc1', P.ReadEI(1));
        Observer.Observe('pc2', P.ReadEI(2));
        Q.FillEI();
        Q.ReplaceEI(X);
        Observer.Observe('r2', Q.ReadEI(2));
        Q.DoClearAll();
        Observer.Observe('rc1', Q.ReadEI(1));
        Observer.Observe('rc2', Q.ReadEI(2));
        Observer.Observe('x', Rd(X));
        Observer.Expect('t2', 'x');
        Observer.Expect('tc1', 'a');
        Observer.Expect('tc2', 'a');
        Observer.Expect('p2', 'x');
        Observer.Expect('pc1', 'a');
        Observer.Expect('pc2', 'a');
        Observer.Expect('r2', 'x');
        Observer.Expect('rc1', 'a');
        Observer.Expect('rc2', 'a');
        Observer.Expect('x', 'x');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InTableExtension_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Row";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        Observer.Observe('fb1', H.ReadEI(1));
        Observer.Observe('fb2', H.ReadEI(2));
        Observer.Observe('fe1', H.ReadExtEI(1));
        Observer.Observe('fe2', H.ReadExtEI(2));
        H.DoClearAllExt();
        Observer.Observe('cb1', H.ReadEI(1));
        Observer.Observe('cb2', H.ReadEI(2));
        Observer.Observe('ce1', H.ReadExtEI(1));
        Observer.Observe('ce2', H.ReadExtEI(2));
        Observer.Expect('fb1', 'a');
        Observer.Expect('fb2', 'x');
        Observer.Expect('fe1', 'a');
        Observer.Expect('fe2', 'x');
        Observer.Expect('cb1', 'a');
        Observer.Expect('cb2', 'a');
        Observer.Expect('ce1', 'a');
        Observer.Expect('ce2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InTable_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Row";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        H.DoClearAll();
        Observer.Observe('cb1', H.ReadEI(1));
        Observer.Observe('cb2', H.ReadEI(2));
        Observer.Observe('ce1', H.ReadExtEI(1));
        Observer.Observe('ce2', H.ReadExtEI(2));
        Observer.Expect('cb1', 'a');
        Observer.Expect('cb2', 'a');
        Observer.Expect('ce1', 'a');
        Observer.Expect('ce2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearVariable_Table_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Row";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        Clear(H);
        Observer.Observe('cb1', H.ReadEI(1));
        Observer.Observe('cb2', H.ReadEI(2));
        Observer.Observe('ce1', H.ReadExtEI(1));
        Observer.Observe('ce2', H.ReadExtEI(2));
        Observer.Expect('cb1', 'a');
        Observer.Expect('cb2', 'a');
        Observer.Expect('ce1', 'a');
        Observer.Expect('ce2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InPageExtension_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Page";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        Observer.Observe('fb1', H.ReadEI(1));
        Observer.Observe('fb2', H.ReadEI(2));
        Observer.Observe('fe1', H.ReadExtEI(1));
        Observer.Observe('fe2', H.ReadExtEI(2));
        H.DoClearAllExt();
        Observer.Observe('cb1', H.ReadEI(1));
        Observer.Observe('cb2', H.ReadEI(2));
        Observer.Observe('ce1', H.ReadExtEI(1));
        Observer.Observe('ce2', H.ReadExtEI(2));
        Observer.Expect('fb1', 'a');
        Observer.Expect('fb2', 'x');
        Observer.Expect('fe1', 'a');
        Observer.Expect('fe2', 'x');
        Observer.Expect('cb1', 'a');
        Observer.Expect('cb2', 'a');
        Observer.Expect('ce1', 'a');
        Observer.Expect('ce2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InPage_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Page";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        H.DoClearAll();
        Observer.Observe('cb1', H.ReadEI(1));
        Observer.Observe('cb2', H.ReadEI(2));
        Observer.Observe('ce1', H.ReadExtEI(1));
        Observer.Observe('ce2', H.ReadExtEI(2));
        Observer.Expect('cb1', 'a');
        Observer.Expect('cb2', 'a');
        Observer.Expect('ce1', 'a');
        Observer.Expect('ce2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearVariable_Page_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Page";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        Clear(H);
        Observer.Observe('cb1', H.ReadEI(1));
        Observer.Observe('cb2', H.ReadEI(2));
        Observer.Observe('ce1', H.ReadExtEI(1));
        Observer.Observe('ce2', H.ReadExtEI(2));
        Observer.Expect('cb1', '');
        Observer.Expect('cb2', '');
        Observer.Expect('ce1', '');
        Observer.Expect('ce2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ResetAndInit_Table_BaseAndExtensionArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Row";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        H.FillExtEI();
        H.ReplaceExtEI(X);
        H.Init();
        Observer.Observe('ib1', H.ReadEI(1));
        Observer.Observe('ib2', H.ReadEI(2));
        Observer.Observe('ie1', H.ReadExtEI(1));
        Observer.Observe('ie2', H.ReadExtEI(2));
        H.Reset();
        Observer.Observe('rb1', H.ReadEI(1));
        Observer.Observe('rb2', H.ReadEI(2));
        Observer.Observe('re1', H.ReadExtEI(1));
        Observer.Observe('re2', H.ReadExtEI(2));
        Observer.Expect('ib1', 'a');
        Observer.Expect('ib2', 'x');
        Observer.Expect('ie1', 'a');
        Observer.Expect('ie2', 'x');
        Observer.Expect('rb1', 'a');
        Observer.Expect('rb2', 'a');
        Observer.Expect('re1', 'a');
        Observer.Expect('re2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearVariable_Report()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Report";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        H.FillEI();
        H.ReplaceEI(X);
        Clear(H);
        Observer.Observe('c1', H.ReadEI(1));
        Observer.Observe('c2', H.ReadEI(2));
        Observer.Expect('c1', '');
        Observer.Expect('c2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InOwnerOfSharedCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Owner";
        H: Codeunit "COL ASO EI Holder";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        O.HandEI(H);
        H.Fill();
        H.Replace(X);
        Observer.Observe('f2', H.Read(2));
        O.DoClearAll();
        Observer.Observe('h1', H.Read(1));
        Observer.Observe('h2', H.Read(2));
        O.HandEI(H);
        Observer.Observe('o1', H.Read(1));
        Observer.Observe('o2', H.Read(2));
        Observer.Expect('f2', 'x');
        Observer.Expect('h1', 'a');
        Observer.Expect('h2', 'a');
        Observer.Expect('o1', 'a');
        Observer.Expect('o2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearAll_InOwnerOfOwnCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Owner";
        X: ErrorInfo;
    begin
        Initialize();

        Wr(X, 'x');
        O.FillEI(X);
        Observer.Observe('f2', O.ReadEI(2));
        O.DoClearAll();
        Observer.Observe('c1', O.ReadEI(1));
        Observer.Observe('c2', O.ReadEI(2));
        Observer.Expect('f2', 'x');
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ClearInstance_NewArray()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO EI Holder";
    begin
        Initialize();

        H.Fill();
        Observer.Observe('b2', H.Read(2));
        Clear(H);
        Observer.Observe('c1', H.Read(1));
        Observer.Observe('c2', H.Read(2));
        Observer.Expect('b2', 'a');
        Observer.Expect('c1', '');
        Observer.Expect('c2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Page_SetValueAfterFill_ArrayOfSourceTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Paged";
        Card: TestPage "COL ASO Paged Card";
    begin
        Initialize();

        OpenPaged(Card);
        Card.Fill.Invoke();
        Card.Payload.SetValue(5);
        Card.Show.Invoke();
        Observer.Observe('shown', SelectStr(3, Card.Shown.Value()));
        Observer.Observe('shownext', SelectStr(3, Card.ShownExt.Value()));
        Observer.Observe('counter', Card.ShownCounter.Value());
        Card.Close();
        Row.Get(1);
        Observer.Observe('validate', SelectStr(3, Row.SeenInValidate));
        Observer.Observe('save', SelectStr(3, Row.SeenInSave));
        Observer.Expect('shown', '<a/a>');
        Observer.Expect('shownext', '<a/a>');
        Observer.Expect('counter', '0');
        Observer.Expect('validate', '<a/a>');
        Observer.Expect('save', '<a/a>');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Page_ActionsOnly_ArrayOfSourceTable()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "COL ASO Paged Card";
    begin
        Initialize();

        OpenPaged(Card);
        Card.Fill.Invoke();
        Card.Show.Invoke();
        Observer.Observe('shown', SelectStr(3, Card.Shown.Value()));
        Observer.Observe('shownext', SelectStr(3, Card.ShownExt.Value()));
        Observer.Observe('counter', Card.ShownCounter.Value());
        Card.Close();
        Observer.Expect('shown', '<a/x>');
        Observer.Expect('shownext', '<a/x>');
        Observer.Expect('counter', '7');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Page_SaveAfterFill_ArrayOfSourceTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Paged";
        Card: TestPage "COL ASO Paged Card";
    begin
        Initialize();

        OpenPaged(Card);
        Card.Payload.SetValue(5);
        Card.Fill.Invoke();
        Card.Payload.SetValue(6);
        Card.Fill.Invoke();
        Card.Close();
        Row.Get(1);
        Observer.Observe('validate', SelectStr(3, Row.SeenInValidate));
        Observer.Observe('save', SelectStr(3, Row.SeenInSave));
        Observer.Expect('validate', '<a/a>');
        Observer.Expect('save', '<a/a>');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Page_NewRowKeySetByAction_ArrayOfSourceTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Paged";
        Card: TestPage "COL ASO Paged Card";
    begin
        Initialize();

        Row.DeleteAll();
        Card.OpenNew();
        Card.FillAndSetKey.Invoke();
        Card.Close();
        Row.Get(9);
        Observer.Observe('save', SelectStr(3, Row.SeenInSave));
        Observer.Expect('save', '<a/a>');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Page_NewRowKeyTyped_ArrayOfSourceTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Paged";
        Card: TestPage "COL ASO Paged Card";
    begin
        Initialize();

        Row.DeleteAll();
        Card.OpenNew();
        Card.Fill.Invoke();
        Card.Id.SetValue(8);
        Card.Fill.Invoke();
        Card.Show.Invoke();
        Observer.Observe('shown', SelectStr(3, Card.Shown.Value()));
        Observer.Observe('shownext', SelectStr(3, Card.ShownExt.Value()));
        Observer.Observe('counter', Card.ShownCounter.Value());
        Card.Close();
        Row.Get(8);
        Observer.Observe('save', SelectStr(3, Row.SeenInSave));
        Observer.Expect('shown', '<a/x>');
        Observer.Expect('shownext', '<a/x>');
        Observer.Expect('counter', '7');
        Observer.Expect('save', '<a/a>');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_Create_IntoElements()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        B[1] := ErrorInfo.Create('x');
        B[2] := ErrorInfo.Create('y');
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('b3', Rd(B[3]));
        Clear(B[1]);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Expect('b1', 'x');
        Observer.Expect('b2', 'y');
        Observer.Expect('b3', 'a');
        Observer.Expect('c1', 'a');
        Observer.Expect('c2', 'y');
        Observer.Expect('c3', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_OtherMembers_ThroughOtherElements()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
    begin
        Initialize();

        B[1].Title := 't';
        B[2].DetailedMessage := 'd';
        B[3].Collectible := true;
        Observer.Observe('title3', B[3].Title);
        Observer.Observe('detail1', B[1].DetailedMessage);
        Observer.Observe('collectible2', Format(B[2].Collectible));
        B[1].CustomDimensions.Add('k', 'v');
        Observer.Observe('dims2', Format(B[2].CustomDimensions.Count()));
        Observer.Expect('title3', 't');
        Observer.Expect('detail1', 'd');
        Observer.Expect('collectible2', 'Yes');
        Observer.Expect('dims2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorInfo_ErrorInfoList_FromElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of ErrorInfo;
        L: List of [ErrorInfo];
        X: ErrorInfo;
    begin
        Initialize();

        Wr(B[1], 'a');
        L.Add(B[2]);
        Wr(B[3], 'b');
        X := L.Get(1);
        Observer.Observe('x', Rd(X));
        Observer.Expect('x', 'b');
        Observer.Verify();
    end;

    local procedure OpenPaged(var Card: TestPage "COL ASO Paged Card")
    var
        Row: Record "COL ASO Paged";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    local procedure Made(V: Text): ErrorInfo
    var
        E: ErrorInfo;
    begin
        Wr(E, V);
        exit(E);
    end;

    local procedure RetLocal(): array[3] of ErrorInfo
    var
        L: array[3] of ErrorInfo;
    begin
        Wr(L[1], 'a');
        exit(L);
    end;

    local procedure RetGlobal(): array[3] of ErrorInfo
    begin
        exit(R);
    end;

    local procedure RetNamed() Result: array[3] of ErrorInfo
    begin
        Wr(Result[1], 'a');
    end;

    local procedure ValClearArray(var Observer: Codeunit "Probe Observer"; A: array[3] of ErrorInfo)
    begin
        Clear(A);
        Observer.Observe('in1', Rd(A[1]));
        Observer.Observe('in2', Rd(A[2]));
        Wr(A[1], 'b');
        Observer.Observe('in1b', Rd(A[1]));
        Observer.Observe('in2b', Rd(A[2]));
    end;

    local procedure ValClearElement(var Observer: Codeunit "Probe Observer"; A: array[3] of ErrorInfo)
    begin
        Clear(A[1]);
        Observer.Observe('in1', Rd(A[1]));
        Observer.Observe('in2', Rd(A[2]));
        Wr(A[1], 'b');
        Observer.Observe('in1b', Rd(A[1]));
        Observer.Observe('in2b', Rd(A[2]));
    end;

    local procedure ValReplace(var Observer: Codeunit "Probe Observer"; A: array[3] of ErrorInfo; X: ErrorInfo)
    begin
        A[1] := X;
        Observer.Observe('in1', Rd(A[1]));
        Observer.Observe('in2', Rd(A[2]));
        Wr(A[1], 'b');
        Observer.Observe('in1b', Rd(A[1]));
        Observer.Observe('in2b', Rd(A[2]));
        Clear(A[1]);
        Observer.Observe('in1c', Rd(A[1]));
        Observer.Observe('in2c', Rd(A[2]));
    end;

    local procedure ValHandOn(var Observer: Codeunit "Probe Observer"; A: array[3] of ErrorInfo)
    begin
        Wr(A[2], 'c');
        ValClearArray(Observer, A);
        Observer.Observe('mid1', Rd(A[1]));
        Observer.Observe('mid2', Rd(A[2]));
    end;

    local procedure ValReads(var Observer: Codeunit "Probe Observer"; A: array[3] of ErrorInfo)
    begin
        Observer.Observe('in1', Rd(A[1]));
        Observer.Observe('in2', Rd(A[2]));
        Observer.Observe('in3', Rd(A[3]));
    end;

    local procedure ValWrites(A: array[3] of ErrorInfo)
    begin
        Wr(A[1], 'b');
    end;

    local procedure VarRow(var Observer: Codeunit "Probe Observer"; var A: array[3] of ErrorInfo)
    begin
        Observer.Observe('in1', Rd(A[1]));
        Wr(A[2], 'b');
        Observer.Observe('in3', Rd(A[3]));
    end;

    local procedure VarClearRow(var Observer: Codeunit "Probe Observer"; var A: array[3] of ErrorInfo)
    begin
        Clear(A);
        Observer.Observe('in1', Rd(A[1]));
        Wr(A[2], 'b');
        Observer.Observe('in3', Rd(A[3]));
    end;

    local procedure VarAssign(var Observer: Codeunit "Probe Observer"; var E: ErrorInfo; X: ErrorInfo)
    begin
        E := X;
        Observer.Observe('in', Rd(E));
    end;

    local procedure VarClearElement(var Observer: Codeunit "Probe Observer"; var E: ErrorInfo)
    begin
        Clear(E);
        Observer.Observe('in', Rd(E));
    end;

    local procedure VarReadsGlobal(var Observer: Codeunit "Probe Observer"; var E: ErrorInfo)
    begin
        Wr(E, 'b');
        Observer.Observe('in2', Rd(G[2]));
        Wr(G[3], 'c');
        Observer.Observe('in', Rd(E));
    end;

    local procedure ValAssign(var Observer: Codeunit "Probe Observer"; E: ErrorInfo; X: ErrorInfo)
    begin
        E := X;
        Observer.Observe('in', Rd(E));
    end;

    local procedure ValElement(var Observer: Codeunit "Probe Observer"; E: ErrorInfo; X: ErrorInfo)
    begin
        Clear(E);
        Observer.Observe('in', Rd(E));
        E := X;
        Observer.Observe('inx', Rd(E));
    end;

    local procedure Wr(var E: ErrorInfo; V: Text)
    begin
        E.Message := V;
    end;

    local procedure Rd(var E: ErrorInfo): Text
    begin
        exit(E.Message);
    end;
}
