// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clear-joker-method
// Scope: in-scope
// Fixtures used: own objects "COL RAClr ..." (ids 86370-86376)
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642 (follow-up of the returned-array cells of ReturnedArrayByValueParam.al).
//   Clear of an element, and of a whole array, of codeunits that share an instance with another holder.
//   One cell (Variant_Whole_Array) is al-runner issue 11508: Clear of a whole array of Variant.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5; the pull request CI run confirms the other versions.
//
// NO TEST IN THIS FILE (probe round r11 on returned arrays: BC ends the test with an exception no AL code catches)
// - r11 element types Record, temporary Record, Codeunit, Interface, Variant: ExitL, ExitLCopy, ExitVal, NamedExitL, FwdVarL in every
//   read form; NamedAssign, NamedCall, NamedCopy, NamedExitR, NamedFromL, NamedFromLAsg, NamedSeeded, NamedVal, NamedValAsg in the forms
//   after one more exit (F1, F2, FN, C1). JsonObject elements never die.

interface "COL RAClr IBox"
{
    procedure GetVal(): Text;
}

codeunit 86370 "COL RAClr Box" implements "COL RAClr IBox"
{
    var
        V: Text;

    procedure SetVal(N: Text)
    begin
        V := N;
    end;

    procedure GetVal(): Text
    begin
        exit(V);
    end;
}

codeunit 86371 "COL RAClr Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        S: Text;

    [Test]
    procedure ClrB_ThenSetB()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        R(A[2]);
        Assert.AreEqual('//n/n/b/', S, 'ClrB_ThenSetB');
    end;

    [Test]
    procedure ClrA_ThenSetA()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(A[1]);
        R(A[1]);
        R(B[1]);
        A[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        R(B[2]);
        Assert.AreEqual('//n/n/b/', S, 'ClrA_ThenSetA');
    end;

    [Test]
    procedure ClrB_HolderBefore()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        C := A[1];
        CopyArray(B, A, 1);
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        R(C);
        B[1].SetVal('n');
        R(A[1]);
        R(C);
        Assert.AreEqual('///n/n/', S, 'ClrB_HolderBefore');
    end;

    [Test]
    procedure ClrB_HolderAfter()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C := B[1];
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        R(C);
        B[1].SetVal('n');
        R(A[1]);
        R(C);
        Assert.AreEqual('///n/n/', S, 'ClrB_HolderAfter');
    end;

    [Test]
    procedure ClrHolder()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C := B[1];
        Clear(C);
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('a/a//', S, 'ClrHolder');
    end;

    [Test]
    procedure AssignedElem_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        B[1] := A[1];
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('//', S, 'AssignedElem_Clr');
    end;

    [Test]
    procedure AssignIntoB()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C.SetVal('c');
        B[1] := C;
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('a/c/c/', S, 'AssignIntoB');
    end;

    [Test]
    procedure AssignIntoA()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C.SetVal('c');
        A[1] := C;
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('c/a/c/', S, 'AssignIntoA');
    end;

    [Test]
    procedure AssignIntoB_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C.SetVal('c');
        B[1] := C;
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('a///', S, 'AssignIntoB_Clr');
    end;

    [Test]
    procedure AssignIntoB_Unused()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        CopyArray(B, A, 1);
        C.SetVal('c');
        B[1] := C;
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('/c/c/', S, 'AssignIntoB_Unused');
    end;

    [Test]
    procedure AssignFromUnused()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        B[1] := C;
        C.SetVal('c');
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('a/c/c/', S, 'AssignFromUnused');
    end;

    [Test]
    procedure Unused_Set()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        CopyArray(B, A, 1);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('n/n/', S, 'Unused_Set');
    end;

    [Test]
    procedure Unused_ClrB_Set()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        CopyArray(B, A, 1);
        Clear(B[1]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('n/n/', S, 'Unused_ClrB_Set');
    end;

    [Test]
    procedure Whole_ClrB_Set()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(B);
        R(A[1]);
        R(A[2]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('//n/n/', S, 'Whole_ClrB_Set');
    end;

    [Test]
    procedure Whole_ClrA_Set()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(A);
        R(B[1]);
        R(B[2]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('//n/n/', S, 'Whole_ClrA_Set');
    end;

    [Test]
    procedure Whole_Unused_ClrB()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        CopyArray(B, A, 1);
        Clear(B);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('n/n/', S, 'Whole_Unused_ClrB');
    end;

    [Test]
    procedure Whole_ClrB_Holder()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        C := A[1];
        CopyArray(B, A, 1);
        Clear(B);
        R(A[1]);
        R(B[1]);
        R(C);
        Assert.AreEqual('///', S, 'Whole_ClrB_Holder');
    end;

    [Test]
    procedure Three_ClrD()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        CopyArray(D, B, 1);
        Clear(D[1]);
        R(A[1]);
        R(B[1]);
        R(D[1]);
        D[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('///n/n/', S, 'Three_ClrD');
    end;

    [Test]
    procedure Recopied_ClrB()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        E[1].SetVal('e');
        CopyArray(B, A, 1);
        CopyArray(B, E, 1);
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        R(E[1]);
        Assert.AreEqual('a///', S, 'Recopied_ClrB');
    end;

    [Test]
    procedure Offset_ClrB()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(P, A, 2, 2);
        Clear(P[1]);
        R(A[1]);
        R(A[2]);
        R(A[3]);
        R(P[1]);
        R(P[2]);
        Assert.AreEqual('a//d//d/', S, 'Offset_ClrB');
    end;

    [Test]
    procedure VarParam_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        ClearVar(B[1]);
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('a//', S, 'VarParam_Clr');
    end;

    [Test]
    procedure VarParam_Assign()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C.SetVal('c');
        AssignVar(B[1], C);
        R(A[1]);
        R(B[1]);
        Assert.AreEqual('a/c/', S, 'VarParam_Assign');
    end;

    [Test]
    procedure ByVal_ClrElem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        ByValClear(A);
        R(A[1]);
        R(A[2]);
        Assert.AreEqual('//b/', S, 'ByVal_ClrElem');
    end;

    [Test]
    procedure ByVal_ClrWhole()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        ByValClearAll(A);
        R(A[1]);
        R(A[2]);
        Assert.AreEqual('///', S, 'ByVal_ClrWhole');
    end;

    [Test]
    procedure ByVal_Set()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        ByValSet(A);
        R(A[1]);
        R(A[2]);
        Assert.AreEqual('v/v/b/', S, 'ByVal_Set');
    end;

    [Test]
    procedure ByVal_Assign()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        C.SetVal('c');
        ByValAssign(A, C);
        R(A[1]);
        R(A[2]);
        Assert.AreEqual('c/a/b/', S, 'ByVal_Assign');
    end;

    [Test]
    procedure Row_Dst_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(M[2], A, 1);
        Clear(M[2, 1]);
        R(A[1]);
        R(M[2, 1]);
        R(A[2]);
        R(M[2, 2]);
        Assert.AreEqual('//b/b/', S, 'Row_Dst_Clr');
    end;

    [Test]
    procedure Row_Src_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        M[2, 1].SetVal('m');
        CopyArray(B, M[2], 1);
        Clear(B[1]);
        R(M[2, 1]);
        R(B[1]);
        Assert.AreEqual('//', S, 'Row_Src_Clr');
    end;

    [Test]
    procedure Var_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        VA[1] := A[1];
        CopyArray(VB, VA, 1);
        Clear(VB[1]);
        C := VA[1];
        R(C);
        R(A[1]);
        Assert.AreEqual('a/a/', S, 'Var_Clr');
    end;

    [Test]
    procedure Var_AssignIntoB()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        VA[1] := A[1];
        CopyArray(VB, VA, 1);
        VB[1] := 5;
        S += Format(VA[1].IsCodeunit()) + '/' + Format(VB[1].IsInteger()) + '/';
        Assert.AreEqual('Yes/Yes/', S, 'Var_AssignIntoB');
    end;

    local procedure R(var X: Codeunit "COL RAClr Box") begin S += X.GetVal() + '/'; end;
    local procedure ClearVar(var X: Codeunit "COL RAClr Box") begin Clear(X); end;
    local procedure AssignVar(var X: Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X := Y; end;
    local procedure ByValClear(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X[1]); R(X[1]); end;
    local procedure ByValClearAll(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X); R(X[1]); end;
    local procedure ByValSet(X: array[3] of Codeunit "COL RAClr Box") begin X[1].SetVal('v'); R(X[1]); end;
    local procedure ByValAssign(X: array[3] of Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X[1] := Y; R(X[1]); end;

    [Test]
    procedure Variant_Whole_Array()
    var
        V: array[3] of Variant;
    begin
        V[1] := 5;
        V[2] := 'x';
        Clear(V);
        Assert.AreEqual('No/No/', Format(V[1].IsInteger()) + '/' + Format(V[2].IsText()) + '/' + Format(V[1]), 'Variant_Whole_Array');
    end;
}

codeunit 86372 "COL RAClr Global Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ClrB_ThenSetB_G()
    var
        G: Codeunit "COL RAClr Globals";
    begin
        Assert.AreEqual('//n/n/b/', G.ClrB_ThenSetB_G(), 'ClrB_ThenSetB_G');
    end;

    [Test]
    procedure ClrA_ThenSetA_G()
    var
        G: Codeunit "COL RAClr Globals";
    begin
        Assert.AreEqual('//n/n/b/', G.ClrA_ThenSetA_G(), 'ClrA_ThenSetA_G');
    end;

    [Test]
    procedure ClrB_HolderBefore_G()
    var
        G: Codeunit "COL RAClr Globals";
    begin
        Assert.AreEqual('///n/n/', G.ClrB_HolderBefore_G(), 'ClrB_HolderBefore_G');
    end;

    [Test]
    procedure AssignIntoB_G()
    var
        G: Codeunit "COL RAClr Globals";
    begin
        Assert.AreEqual('a/c/c/', G.AssignIntoB_G(), 'AssignIntoB_G');
    end;

    [Test]
    procedure Unused_ClrB_Set_G()
    var
        G: Codeunit "COL RAClr Globals";
    begin
        Assert.AreEqual('n/n/', G.Unused_ClrB_Set_G(), 'Unused_ClrB_Set_G');
    end;

    [Test]
    procedure Whole_ClrB_Set_G()
    var
        G: Codeunit "COL RAClr Globals";
    begin
        Assert.AreEqual('//n/n/', G.Whole_ClrB_Set_G(), 'Whole_ClrB_Set_G');
    end;
}

// Holds the global arrays of "COL RAClr Global Tests". Each test declares its own instance, so it starts from unused arrays.
codeunit 86375 "COL RAClr Globals"
{
    var
        S: Text;

        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant;

    procedure ClrB_ThenSetB_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        R(A[2]);
        exit(S);
    end;

    procedure ClrA_ThenSetA_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(A[1]);
        R(A[1]);
        R(B[1]);
        A[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        R(B[2]);
        exit(S);
    end;

    procedure ClrB_HolderBefore_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        C := A[1];
        CopyArray(B, A, 1);
        Clear(B[1]);
        R(A[1]);
        R(B[1]);
        R(C);
        B[1].SetVal('n');
        R(A[1]);
        R(C);
        exit(S);
    end;

    procedure AssignIntoB_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        C.SetVal('c');
        B[1] := C;
        R(A[1]);
        R(B[1]);
        R(C);
        exit(S);
    end;

    procedure Unused_ClrB_Set_G(): Text
    begin
        S := '';
        CopyArray(B, A, 1);
        Clear(B[1]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        exit(S);
    end;

    procedure Whole_ClrB_Set_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        CopyArray(B, A, 1);
        Clear(B);
        R(A[1]);
        R(A[2]);
        B[1].SetVal('n');
        R(A[1]);
        R(B[1]);
        exit(S);
    end;

    local procedure R(var X: Codeunit "COL RAClr Box") begin S += X.GetVal() + '/'; end;
    local procedure ClearVar(var X: Codeunit "COL RAClr Box") begin Clear(X); end;
    local procedure AssignVar(var X: Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X := Y; end;
    local procedure ByValClear(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X[1]); R(X[1]); end;
    local procedure ByValClearAll(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X); R(X[1]); end;
    local procedure ByValSet(X: array[3] of Codeunit "COL RAClr Box") begin X[1].SetVal('v'); R(X[1]); end;
    local procedure ByValAssign(X: array[3] of Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X[1] := Y; R(X[1]); end;
}

codeunit 86373 "COL RAClr Holder Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        S: Text;

    [Test]
    procedure Ifc_Unused_Elem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        I1 := A[1];
        Clear(A[1]);
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        Assert.AreEqual('n/n/', S, 'Ifc_Unused_Elem');
    end;

    [Test]
    procedure Ifc_Used_Elem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        I1 := A[1];
        Clear(A[1]);
        S += I1.GetVal() + '/';
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        Assert.AreEqual('/n/n/', S, 'Ifc_Used_Elem');
    end;

    [Test]
    procedure Ifc_Unused_Whole()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        I1 := A[1];
        Clear(A);
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        Assert.AreEqual('n/n/', S, 'Ifc_Unused_Whole');
    end;

    [Test]
    procedure Ifc_Used_Whole()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        I1 := A[1];
        Clear(A);
        S += I1.GetVal() + '/';
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        Assert.AreEqual('/n/n/', S, 'Ifc_Used_Whole');
    end;

    [Test]
    procedure Var_Used_Elem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        VA[1] := A[1];
        Clear(A[1]);
        C := VA[1];
        R(C);
        A[1].SetVal('n');
        R(C);
        R(A[1]);
        Assert.AreEqual('/n/n/', S, 'Var_Used_Elem');
    end;

    [Test]
    procedure Var_Unused_Elem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        VA[1] := A[1];
        Clear(A[1]);
        A[1].SetVal('n');
        C := VA[1];
        R(C);
        R(A[1]);
        Assert.AreEqual('n/n/', S, 'Var_Unused_Elem');
    end;

    [Test]
    procedure List_Used_Elem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        L.Add(A[1]);
        Clear(A[1]);
        S += L.Get(1).GetVal() + '/';
        A[1].SetVal('n');
        S += L.Get(1).GetVal() + '/';
        R(A[1]);
        Assert.AreEqual('/n/n/', S, 'List_Used_Elem');
    end;

    [Test]
    procedure Cu_Unused_Elem()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        C := A[1];
        Clear(A[1]);
        A[1].SetVal('n');
        R(C);
        R(A[1]);
        Assert.AreEqual('n/n/', S, 'Cu_Unused_Elem');
    end;

    [Test]
    procedure IfcArr_Clr()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        IA[1] := A[1];
        IA[2] := A[2];
        IA[3] := A[3];
        CopyArray(IB, IA, 1);
        Clear(IB[1]);
        S += IA[1].GetVal() + '/';
        R(A[1]);
        Assert.AreEqual('//', S, 'IfcArr_Clr');
    end;

    [Test]
    procedure IfcArr_Assign()
    var
        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        IA[1] := A[1];
        IA[2] := A[2];
        IA[3] := A[3];
        CopyArray(IB, IA, 1);
        IB[1] := A[2];
        S += IA[1].GetVal() + '/' + IB[1].GetVal() + '/';
        Assert.AreEqual('a/b/', S, 'IfcArr_Assign');
    end;

    local procedure R(var X: Codeunit "COL RAClr Box") begin S += X.GetVal() + '/'; end;
    local procedure ClearVar(var X: Codeunit "COL RAClr Box") begin Clear(X); end;
    local procedure AssignVar(var X: Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X := Y; end;
    local procedure ByValClear(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X[1]); R(X[1]); end;
    local procedure ByValClearAll(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X); R(X[1]); end;
    local procedure ByValSet(X: array[3] of Codeunit "COL RAClr Box") begin X[1].SetVal('v'); R(X[1]); end;
    local procedure ByValAssign(X: array[3] of Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X[1] := Y; R(X[1]); end;
}

codeunit 86374 "COL RAClr Holder G Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Ifc_Unused_Elem_G()
    var
        G: Codeunit "COL RAClr Holder Globals";
    begin
        Assert.AreEqual('n/n/', G.Ifc_Unused_Elem_G(), 'Ifc_Unused_Elem_G');
    end;

    [Test]
    procedure Ifc_Used_Elem_G()
    var
        G: Codeunit "COL RAClr Holder Globals";
    begin
        Assert.AreEqual('/n/n/', G.Ifc_Used_Elem_G(), 'Ifc_Used_Elem_G');
    end;

    [Test]
    procedure Ifc_Unused_Whole_G()
    var
        G: Codeunit "COL RAClr Holder Globals";
    begin
        Assert.AreEqual('n/n/', G.Ifc_Unused_Whole_G(), 'Ifc_Unused_Whole_G');
    end;

    [Test]
    procedure Ifc_Used_Whole_G()
    var
        G: Codeunit "COL RAClr Holder Globals";
    begin
        Assert.AreEqual('/n/n/', G.Ifc_Used_Whole_G(), 'Ifc_Used_Whole_G');
    end;
}

// Holds the global arrays of "COL RAClr Holder G Tests". Each test declares its own instance, so it starts from unused arrays.
codeunit 86376 "COL RAClr Holder Globals"
{
    var
        S: Text;

        A: array[3] of Codeunit "COL RAClr Box"; B: array[3] of Codeunit "COL RAClr Box"; D: array[3] of Codeunit "COL RAClr Box"; E: array[3] of Codeunit "COL RAClr Box";
        P: array[2] of Codeunit "COL RAClr Box"; M: array[2, 3] of Codeunit "COL RAClr Box"; C: Codeunit "COL RAClr Box";
        IA: array[3] of Interface "COL RAClr IBox"; IB: array[3] of Interface "COL RAClr IBox"; VA: array[3] of Variant; VB: array[3] of Variant; I1: Interface "COL RAClr IBox"; L: List of [Interface "COL RAClr IBox"];

    procedure Ifc_Unused_Elem_G(): Text
    begin
        S := '';
        I1 := A[1];
        Clear(A[1]);
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        exit(S);
    end;

    procedure Ifc_Used_Elem_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        I1 := A[1];
        Clear(A[1]);
        S += I1.GetVal() + '/';
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        exit(S);
    end;

    procedure Ifc_Unused_Whole_G(): Text
    begin
        S := '';
        I1 := A[1];
        Clear(A);
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        exit(S);
    end;

    procedure Ifc_Used_Whole_G(): Text
    begin
        S := '';
        A[1].SetVal('a');
        A[2].SetVal('b');
        A[3].SetVal('d');
        I1 := A[1];
        Clear(A);
        S += I1.GetVal() + '/';
        A[1].SetVal('n');
        S += I1.GetVal() + '/';
        R(A[1]);
        exit(S);
    end;

    local procedure R(var X: Codeunit "COL RAClr Box") begin S += X.GetVal() + '/'; end;
    local procedure ClearVar(var X: Codeunit "COL RAClr Box") begin Clear(X); end;
    local procedure AssignVar(var X: Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X := Y; end;
    local procedure ByValClear(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X[1]); R(X[1]); end;
    local procedure ByValClearAll(X: array[3] of Codeunit "COL RAClr Box") begin Clear(X); R(X[1]); end;
    local procedure ByValSet(X: array[3] of Codeunit "COL RAClr Box") begin X[1].SetVal('v'); R(X[1]); end;
    local procedure ByValAssign(X: array[3] of Codeunit "COL RAClr Box"; Y: Codeunit "COL RAClr Box") begin X[1] := Y; R(X[1]); end;
}
