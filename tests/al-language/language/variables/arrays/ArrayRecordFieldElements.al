// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects "LRE Rec", "LRE Counter", "LRE Iface", "LRE Iface Impl", "LRE Query", "LRE RecordField Holder", "LRE RecordField Tests"
// Probe: written against al-runner issue 10653 (array of Record "LRE Rec"). What it measures: the elements of an array of Record "LRE Rec": does
//   a write through element 1 show in elements 2 and 3, what Clear(array), Clear(element), assignment of an element, CopyArray, a var and a by-value
//   array parameter, a by-value element parameter, a global array (also in a second instance of its codeunit), a two-dimensional array,
//   two array variables, a local array across two calls and an array of one element do to that. Write: `E.Id := 5; E.Name := 'a'`; read: `R := Format(E.Id) + '/' + E.Name`.
//   The write and the read run in a TryFunction; a failing one is observed as 'ERR:' and the error text.
// Result: the elements are independent instances (a write through one element is not seen through another).
// Measured on: BC 27.5, 28.5, 29.0 (same result on all three, no version guard). The tables of every cell are the Expect lines of the tests.

codeunit 55673 "LRE RecordField Holder"
{
    var
        G: array[3] of Record "LRE Rec";
        M: array[2, 2] of Record "LRE Rec";

    procedure WrG(i: Integer): Text
    begin
        exit(Wr(G[i]));
    end;

    procedure RdG(i: Integer): Text
    begin
        exit(Rd(G[i]));
    end;

    procedure ClearG()
    begin
        Clear(G);
    end;

    procedure ClearGi(i: Integer)
    begin
        Clear(G[i]);
    end;

    procedure ClearAllG()
    begin
        ClearAll();
    end;

    procedure WrViaVar()
    begin
        VarArr(G);
    end;

    procedure WrViaValue()
    begin
        ValArr(G);
    end;

    procedure RdViaValue(i: Integer): Text
    begin
        exit(ValRd(G, i));
    end;

    procedure WrM(i: Integer; j: Integer): Text
    begin
        exit(Wr(M[i, j]));
    end;

    procedure RdM(i: Integer; j: Integer): Text
    begin
        exit(Rd(M[i, j]));
    end;

    procedure ClearM()
    begin
        Clear(M);
    end;

    local procedure VarArr(var A: array[3] of Record "LRE Rec")
    begin
        Wr(A[1]);
    end;

    local procedure ValArr(A: array[3] of Record "LRE Rec")
    begin
        Wr(A[1]);
    end;

    local procedure ValRd(A: array[3] of Record "LRE Rec"; i: Integer): Text
    begin
        exit(Rd(A[i]));
    end;

    local procedure Wr(var E: Record "LRE Rec"): Text
    begin
        if TryWr(E) then
            exit('w');
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryWr(var E: Record "LRE Rec")
    begin
        E.Id := 5; E.Name := 'a';
    end;

    local procedure Rd(var E: Record "LRE Rec"): Text
    var
        R: Text;
    begin
        if TryRd(E, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRd(var E: Record "LRE Rec"; var R: Text)
    begin
        R := Format(E.Id) + '/' + E.Name;
    end;
}

codeunit 55674 "LRE RecordField Tests"
{
    Subtype = Test;

    var
        Extra: Text;

    [Test]
    procedure Fresh_Read()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
        X: Record "LRE Rec";
    begin
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Observer.Observe('rx', Rd(X));
        Observer.Expect('r1', '0/');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Expect('rx', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Write1_Read()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Observer.Observe('w', Wr(B[1]));
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Observer.Expect('w', 'w');
        Observer.Expect('r1', '5/a');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Write1_Write2_Read()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Observer.Observe('w1', Wr(B[1]));
        Observer.Observe('w2', Wr(B[2]));
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Observer.Expect('w1', 'w');
        Observer.Expect('w2', 'w');
        Observer.Expect('r1', '5/a');
        Observer.Expect('r2', '5/a');
        Observer.Expect('r3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Write1_ClearArray()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Wr(B[1]);
        Clear(B);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Wr(B[3]);
        Observer.Observe('d1', Rd(B[1]));
        Observer.Observe('d2', Rd(B[2]));
        Observer.Observe('d3', Rd(B[3]));
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '0/');
        Observer.Expect('c3', '0/');
        Observer.Expect('d1', '0/');
        Observer.Expect('d2', '0/');
        Observer.Expect('d3', '5/a');
        Observer.Verify();
    end;

    [Test]
    procedure Write1_ClearElement1()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Wr(B[1]);
        Clear(B[1]);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Wr(B[2]);
        Observer.Observe('d1', Rd(B[1]));
        Observer.Observe('d2', Rd(B[2]));
        Observer.Observe('d3', Rd(B[3]));
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '0/');
        Observer.Expect('c3', '0/');
        Observer.Expect('d1', '0/');
        Observer.Expect('d2', '5/a');
        Observer.Expect('d3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Write1_ClearElement2()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Wr(B[1]);
        Clear(B[2]);
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Observer.Expect('r1', '5/a');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_FromVariable()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
        X: Record "LRE Rec";
    begin
        Observer.Observe('wx', Wr(X));
        B[1] := X;
        Observer.Observe('a1', Rd(B[1]));
        Observer.Observe('a2', Rd(B[2]));
        Observer.Observe('ax', Rd(X));
        Wr(X);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('bx', Rd(X));
        Wr(B[1]);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('wx', 'w');
        Observer.Expect('a1', '5/a');
        Observer.Expect('a2', '0/');
        Observer.Expect('ax', '5/a');
        Observer.Expect('b1', '5/a');
        Observer.Expect('b2', '0/');
        Observer.Expect('bx', '5/a');
        Observer.Expect('c1', '5/a');
        Observer.Expect('c2', '0/');
        Observer.Expect('cx', '5/a');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_FromElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
        X: Record "LRE Rec";
    begin
        Wr(B[1]);
        B[2] := B[1];
        Observer.Observe('a1', Rd(B[1]));
        Observer.Observe('a2', Rd(B[2]));
        Observer.Observe('a3', Rd(B[3]));
        Wr(B[2]);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('b3', Rd(B[3]));
        X := B[3];
        Wr(X);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('a1', '5/a');
        Observer.Expect('a2', '5/a');
        Observer.Expect('a3', '0/');
        Observer.Expect('b1', '5/a');
        Observer.Expect('b2', '5/a');
        Observer.Expect('b3', '0/');
        Observer.Expect('c1', '5/a');
        Observer.Expect('c2', '5/a');
        Observer.Expect('c3', '0/');
        Observer.Expect('cx', '5/a');
        Observer.Verify();
    end;

    [Test]
    procedure CopyArray_Write()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
        C: array[3] of Record "LRE Rec";
    begin
        Wr(B[1]);
        CopyArray(C, B, 1);
        Observer.Observe('c1', Rd(C[1]));
        Observer.Observe('c2', Rd(C[2]));
        Observer.Observe('c3', Rd(C[3]));
        Wr(C[1]);
        Observer.Observe('d1', Rd(B[1]));
        Observer.Observe('d2', Rd(B[2]));
        Observer.Observe('dc1', Rd(C[1]));
        Observer.Observe('dc2', Rd(C[2]));
        Clear(C);
        Observer.Observe('e1', Rd(B[1]));
        Observer.Observe('e2', Rd(B[2]));
        Observer.Expect('c1', '5/a');
        Observer.Expect('c2', '0/');
        Observer.Expect('c3', '0/');
        Observer.Expect('d1', '5/a');
        Observer.Expect('d2', '0/');
        Observer.Expect('dc1', '5/a');
        Observer.Expect('dc2', '0/');
        Observer.Expect('e1', '5/a');
        Observer.Expect('e2', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_Write()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        VarArr(B);
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Observer.Expect('r1', '5/a');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_Clear_Read()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Wr(B[1]);
        Observer.Observe('in1', VarRd(B, 1));
        Observer.Observe('in2', VarRd(B, 2));
        Observer.Observe('in3', VarRd(B, 3));
        VarClear(B);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Expect('in1', '5/a');
        Observer.Expect('in2', '0/');
        Observer.Expect('in3', '0/');
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '0/');
        Observer.Expect('c3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure ValueParameter_Write()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        ValArr(B);
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Observer.Expect('r1', '0/');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure ValueParameter_Clear_Read()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Wr(B[1]);
        Observer.Observe('in1', ValRd(B, 1));
        Observer.Observe('in2', ValRd(B, 2));
        Observer.Observe('in3', ValRd(B, 3));
        ValClear(B);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Expect('in1', '5/a');
        Observer.Expect('in2', '0/');
        Observer.Expect('in3', '0/');
        Observer.Expect('c1', '5/a');
        Observer.Expect('c2', '0/');
        Observer.Expect('c3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure ValueElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
    begin
        Observer.Observe('ve', ValElem(B[1]));
        Observer.Observe('r1', Rd(B[1]));
        Observer.Observe('r2', Rd(B[2]));
        Observer.Observe('r3', Rd(B[3]));
        Wr(B[1]);
        Observer.Observe('r2in', ValElemRd(B[2]));
        Observer.Observe('r1in', ValElemRd(B[1]));
        Observer.Expect('ve', '5/a');
        Observer.Expect('r1', '0/');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Expect('r2in', '0/');
        Observer.Expect('r1in', '5/a');
        Observer.Verify();
    end;

    [Test]
    procedure Global_Write_Clear()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LRE RecordField Holder";
    begin
        Observer.Observe('w', H.WrG(1));
        Observer.Observe('r1', H.RdG(1));
        Observer.Observe('r2', H.RdG(2));
        Observer.Observe('r3', H.RdG(3));
        H.ClearG();
        Observer.Observe('c1', H.RdG(1));
        Observer.Observe('c2', H.RdG(2));
        Observer.Observe('c3', H.RdG(3));
        Observer.Expect('w', 'w');
        Observer.Expect('r1', '5/a');
        Observer.Expect('r2', '0/');
        Observer.Expect('r3', '0/');
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '0/');
        Observer.Expect('c3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Global_ClearElement_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LRE RecordField Holder";
    begin
        H.WrG(1);
        H.ClearGi(1);
        Observer.Observe('c1', H.RdG(1));
        Observer.Observe('c2', H.RdG(2));
        H.WrG(2);
        Observer.Observe('d1', H.RdG(1));
        Observer.Observe('d2', H.RdG(2));
        Observer.Observe('d3', H.RdG(3));
        H.ClearAllG();
        Observer.Observe('e1', H.RdG(1));
        Observer.Observe('e2', H.RdG(2));
        Observer.Observe('e3', H.RdG(3));
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '0/');
        Observer.Expect('d1', '0/');
        Observer.Expect('d2', '5/a');
        Observer.Expect('d3', '0/');
        Observer.Expect('e1', '0/');
        Observer.Expect('e2', '0/');
        Observer.Expect('e3', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Global_TwoInstances()
    var
        Observer: Codeunit "Probe Observer";
        H1: Codeunit "LRE RecordField Holder";
        H2: Codeunit "LRE RecordField Holder";
    begin
        H1.WrG(1);
        Observer.Observe('h1r1', H1.RdG(1));
        Observer.Observe('h1r2', H1.RdG(2));
        Observer.Observe('h2r1', H2.RdG(1));
        Observer.Observe('h2r2', H2.RdG(2));
        H2.WrG(3);
        Observer.Observe('h1r3', H1.RdG(3));
        Observer.Observe('h2r3', H2.RdG(3));
        Observer.Expect('h1r1', '5/a');
        Observer.Expect('h1r2', '0/');
        Observer.Expect('h2r1', '0/');
        Observer.Expect('h2r2', '0/');
        Observer.Expect('h1r3', '0/');
        Observer.Expect('h2r3', '5/a');
        Observer.Verify();
    end;

    [Test]
    procedure Global_Parameters()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LRE RecordField Holder";
    begin
        H.WrViaVar();
        Observer.Observe('v1', H.RdG(1));
        Observer.Observe('v2', H.RdG(2));
        Observer.Observe('v3', H.RdG(3));
        H.WrViaValue();
        Observer.Observe('p1', H.RdG(1));
        Observer.Observe('p2', H.RdG(2));
        Observer.Observe('p3', H.RdG(3));
        Observer.Observe('q1', H.RdViaValue(1));
        Observer.Observe('q2', H.RdViaValue(2));
        Observer.Expect('v1', '5/a');
        Observer.Expect('v2', '0/');
        Observer.Expect('v3', '0/');
        Observer.Expect('p1', '5/a');
        Observer.Expect('p2', '0/');
        Observer.Expect('p3', '0/');
        Observer.Expect('q1', '5/a');
        Observer.Expect('q2', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure MultiDimensional()
    var
        Observer: Codeunit "Probe Observer";
        M: array[2, 2] of Record "LRE Rec";
        H: Codeunit "LRE RecordField Holder";
    begin
        Observer.Observe('w', Wr(M[1, 1]));
        Observer.Observe('r11', Rd(M[1, 1]));
        Observer.Observe('r12', Rd(M[1, 2]));
        Observer.Observe('r21', Rd(M[2, 1]));
        Observer.Observe('r22', Rd(M[2, 2]));
        Clear(M);
        Observer.Observe('c11', Rd(M[1, 1]));
        Observer.Observe('c22', Rd(M[2, 2]));
        Observer.Observe('gw', H.WrM(1, 1));
        Observer.Observe('g11', H.RdM(1, 1));
        Observer.Observe('g12', H.RdM(1, 2));
        Observer.Observe('g21', H.RdM(2, 1));
        Observer.Observe('g22', H.RdM(2, 2));
        H.ClearM();
        Observer.Observe('gc11', H.RdM(1, 1));
        Observer.Observe('gc22', H.RdM(2, 2));
        Observer.Expect('w', 'w');
        Observer.Expect('r11', '5/a');
        Observer.Expect('r12', '0/');
        Observer.Expect('r21', '0/');
        Observer.Expect('r22', '0/');
        Observer.Expect('c11', '0/');
        Observer.Expect('c22', '0/');
        Observer.Expect('gw', 'w');
        Observer.Expect('g11', '5/a');
        Observer.Expect('g12', '0/');
        Observer.Expect('g21', '0/');
        Observer.Expect('g22', '0/');
        Observer.Expect('gc11', '0/');
        Observer.Expect('gc22', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure TwoArrays_TwoVariables()
    var
        Observer: Codeunit "Probe Observer";
        A: array[3] of Record "LRE Rec";
        B: array[3] of Record "LRE Rec";
        X: Record "LRE Rec";
        Y: Record "LRE Rec";
    begin
        Wr(A[1]);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('x', Rd(X));
        Wr(X);
        Observer.Observe('a1', Rd(A[1]));
        Observer.Observe('a2', Rd(A[2]));
        Observer.Observe('y', Rd(Y));
        Observer.Observe('b1b', Rd(B[1]));
        Observer.Expect('b1', '0/');
        Observer.Expect('b2', '0/');
        Observer.Expect('x', '0/');
        Observer.Expect('a1', '5/a');
        Observer.Expect('a2', '0/');
        Observer.Expect('y', '0/');
        Observer.Expect('b1b', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure LocalArray_TwoCalls()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('first', LocalOnce());
        Observer.Observe('second', LocalOnce());
        Observer.Expect('first', '0/');
        Observer.Expect('second', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure SingleElementArray()
    var
        Observer: Codeunit "Probe Observer";
        S: array[1] of Record "LRE Rec";
    begin
        Observer.Observe('w', Wr(S[1]));
        Observer.Observe('r', Rd(S[1]));
        Clear(S);
        Observer.Observe('c', Rd(S[1]));
        Observer.Expect('w', 'w');
        Observer.Expect('r', '5/a');
        Observer.Expect('c', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_Clear()
    var
        Observer: Codeunit "Probe Observer";
        X: Record "LRE Rec";
    begin
        Observer.Observe('w', Wr(X));
        Observer.Observe('a', Rd(X));
        Clear(X);
        Observer.Observe('b', Rd(X));
        Observer.Expect('w', 'w');
        Observer.Expect('a', '5/a');
        Observer.Expect('b', '0/');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_ThenClear()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of Record "LRE Rec";
        X: Record "LRE Rec";
    begin
        Wr(X);
        B[1] := X;
        Clear(B[1]);
        Observer.Observe('b1', Rd(B[1]));
        Observer.Observe('b2', Rd(B[2]));
        Observer.Observe('bx', Rd(X));
        Wr(B[2]);
        Observer.Observe('c1', Rd(B[1]));
        Observer.Observe('c2', Rd(B[2]));
        Observer.Observe('c3', Rd(B[3]));
        Observer.Observe('cx', Rd(X));
        Observer.Expect('b1', '0/');
        Observer.Expect('b2', '0/');
        Observer.Expect('bx', '5/a');
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '5/a');
        Observer.Expect('c3', '0/');
        Observer.Expect('cx', '5/a');
        Observer.Verify();
    end;


    [Test]
    procedure Inline_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('i1', DirectRd(1));
        Observer.Observe('i2', DirectRd(2));
        Observer.Observe('i3', DirectRd(3));
        Observer.Observe('c1', DirectClearRd(1));
        Observer.Observe('c2', DirectClearRd(2));
        Observer.Observe('e1', DirectClearElementRd(1));
        Observer.Observe('e2', DirectClearElementRd(2));
        Observer.Expect('i1', '5/a');
        Observer.Expect('i2', '0/');
        Observer.Expect('i3', '0/');
        Observer.Expect('c1', '0/');
        Observer.Expect('c2', '0/');
        Observer.Expect('e1', '0/');
        Observer.Expect('e2', '0/');
        Observer.Verify();
    end;

    local procedure LocalOnce(): Text
    var
        L: array[3] of Record "LRE Rec";
        Seen: Text;
    begin
        Seen := Rd(L[2]);
        Wr(L[1]);
        exit(Seen);
    end;

    local procedure DirectRd(i: Integer): Text
    var
        R: Text;
    begin
        if TryDirect(i, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryDirect(i: Integer; var R: Text)
    var
        B: array[3] of Record "LRE Rec";
    begin
        B[1].Id := 5; B[1].Name := 'a';
        R := Format(B[i].Id) + '/' + B[i].Name;
    end;

    local procedure DirectClearRd(i: Integer): Text
    var
        R: Text;
    begin
        if TryDirectClear(i, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryDirectClear(i: Integer; var R: Text)
    var
        B: array[3] of Record "LRE Rec";
    begin
        B[1].Id := 5; B[1].Name := 'a';
        Clear(B);
        R := Format(B[i].Id) + '/' + B[i].Name;
    end;

    local procedure DirectClearElementRd(i: Integer): Text
    var
        R: Text;
    begin
        if TryDirectClearElement(i, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryDirectClearElement(i: Integer; var R: Text)
    var
        B: array[3] of Record "LRE Rec";
    begin
        B[1].Id := 5; B[1].Name := 'a';
        Clear(B[1]);
        R := Format(B[i].Id) + '/' + B[i].Name;
    end;

    local procedure VarArr(var A: array[3] of Record "LRE Rec")
    begin
        Wr(A[1]);
    end;

    local procedure VarClear(var A: array[3] of Record "LRE Rec")
    begin
        Clear(A);
    end;

    local procedure VarRd(var A: array[3] of Record "LRE Rec"; i: Integer): Text
    begin
        exit(Rd(A[i]));
    end;

    local procedure ValArr(A: array[3] of Record "LRE Rec")
    begin
        Wr(A[1]);
    end;

    local procedure ValClear(A: array[3] of Record "LRE Rec")
    begin
        Clear(A);
    end;

    local procedure ValRd(A: array[3] of Record "LRE Rec"; i: Integer): Text
    begin
        exit(Rd(A[i]));
    end;

    local procedure ValElem(E: Record "LRE Rec"): Text
    begin
        Wr(E);
        exit(Rd(E));
    end;

    local procedure ValElemRd(E: Record "LRE Rec"): Text
    begin
        exit(Rd(E));
    end;

    local procedure Wr(var E: Record "LRE Rec"): Text
    begin
        if TryWr(E) then
            exit('w');
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryWr(var E: Record "LRE Rec")
    begin
        E.Id := 5; E.Name := 'a';
    end;

    local procedure Rd(var E: Record "LRE Rec"): Text
    var
        R: Text;
    begin
        if TryRd(E, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRd(var E: Record "LRE Rec"; var R: Text)
    begin
        R := Format(E.Id) + '/' + E.Name;
    end;
}
