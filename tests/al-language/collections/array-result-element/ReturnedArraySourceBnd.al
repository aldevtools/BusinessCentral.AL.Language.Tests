// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67052 "COL RAX T Bnd 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Bnd_CopyHolder_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; CopyArray(B, A, 1); BindSubscription(A[1]); A[1].SetVal('a'); Clear(B); Ask; Rd(A[1].GetVal()); Rd(B[1].GetVal()); A[1].SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[]>///<[n]>/n/');
    end;

    local procedure Want(BC: Text)
    var
        Assert: Codeunit Assert;
    begin
        Assert.AreEqual(BC, S, 'what BC gives');
    end;

    local procedure Rd(T: Text)
    begin
        S += T + '/';
    end;

    local procedure Ask()
    var
        Pub: Codeunit "COL RAX Pub";
    begin
        S += '<' + Pub.Ask() + '>/';
    end;

    local procedure Kind(V: Variant): Text
    begin
        case true of
            V.IsInteger():
                exit('Integer:' + Format(V));
            V.IsRecord():
                exit('Record:' + NameOf(V));
            V.IsCodeunit():
                exit('Codeunit');
            Format(V) = '':
                exit('empty');
        end;
        exit('other:' + Format(V));
    end;

    local procedure NameOf(V: Variant): Text
    var
        Rec: Record "COL RAX Rec";
    begin
        Rec := V;
        exit(Rec.Name);
    end;

    local procedure ClearVarParam(var A: array[3] of Variant)
    begin
        Clear(A);
    end;

    local procedure ClearByValue(A: array[3] of Variant)
    begin
        Clear(A);
    end;
}

codeunit 67058 "COL RAX T Bnd 1 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Bnd_Local_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Ask; Clear(B[1]); Ask; Rd(B[1].GetVal()); B[1].SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/<[]>//<[n]>/n/');
    end;

    [Test]
    procedure Bnd_SetFirst_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; B[1].SetVal('a'); BindSubscription(B[1]); Ask; Clear(B[1]); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/<[]>//');
    end;

    [Test]
    procedure Bnd_Unbind_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Clear(B[1]); Rd(Format(UnbindSubscription(B[1]), 0, 9)); Ask;
        Want('<>/true/<>/');
    end;

    [Test]
    procedure Bnd_Rebind_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Clear(B[1]); Rd(Format(BindSubscription(B[1]), 0, 9)); B[1].SetVal('n'); Ask;
        Want('<>/false/<[n]>/');
    end;

    [Test]
    procedure Bnd_CopyHolder_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; CopyArray(B, A, 1); BindSubscription(A[1]); A[1].SetVal('a'); Clear(B[1]); Ask; Rd(A[1].GetVal()); Rd(B[1].GetVal()); A[1].SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[]>///<[n]>/n/');
    end;

    [Test]
    procedure Bnd_VarHolder_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; C := B[1]; BindSubscription(C); C.SetVal('a'); Clear(B[1]); Ask; Rd(C.GetVal()); Rd(B[1].GetVal()); C.SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[]>///<[n]>/n/');
    end;

    [Test]
    procedure Bnd_VarHolderB_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; C := B[1]; BindSubscription(B[1]); C.SetVal('a'); Clear(B[1]); Ask; Rd(C.GetVal()); Rd(B[1].GetVal()); C.SetVal('n'); Ask; Rd(Format(UnbindSubscription(C), 0, 9)); Ask;
        Want('<>/<[]>///<[n]>/true/<>/');
    end;

    [Test]
    procedure Bnd_Two_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); BindSubscription(B[2]); B[1].SetVal('a'); B[2].SetVal('b'); Clear(B[1]); Ask; Rd(B[1].GetVal()); Rd(B[2].GetVal());
        Want('<>/<[][b]>//b/');
    end;

    [Test]
    procedure Bnd_Iface_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); IB[1] := C; IB[2] := C; IB[3] := C; Clear(IB[1]); Ask; Rd(C.GetVal());
        Want('<>/<[]>//');
    end;

    [Test]
    procedure Bnd_Variant_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); VB[1] := C; Clear(VB[1]); Ask; Rd(C.GetVal());
        Want('<>/<[a]>/a/');
    end;

    [Test]
    procedure Bnd_Local_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Ask; Clear(B); Ask; Rd(B[1].GetVal()); B[1].SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/<[]>//<[n]>/n/');
    end;

    [Test]
    procedure Bnd_SetFirst_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; B[1].SetVal('a'); BindSubscription(B[1]); Ask; Clear(B); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/<[]>//');
    end;

    [Test]
    procedure Bnd_Unbind_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Clear(B); Rd(Format(UnbindSubscription(B[1]), 0, 9)); Ask;
        Want('<>/true/<>/');
    end;

    [Test]
    procedure Bnd_Rebind_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Clear(B); Rd(Format(BindSubscription(B[1]), 0, 9)); B[1].SetVal('n'); Ask;
        Want('<>/false/<[n]>/');
    end;

    [Test]
    procedure Bnd_VarHolder_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; C := B[1]; BindSubscription(C); C.SetVal('a'); Clear(B); Ask; Rd(C.GetVal()); Rd(B[1].GetVal()); C.SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[]>///<[n]>/n/');
    end;

    [Test]
    procedure Bnd_VarHolderB_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; C := B[1]; BindSubscription(B[1]); C.SetVal('a'); Clear(B); Ask; Rd(C.GetVal()); Rd(B[1].GetVal()); C.SetVal('n'); Ask; Rd(Format(UnbindSubscription(C), 0, 9)); Ask;
        Want('<>/<[]>///<[n]>/true/<>/');
    end;

    [Test]
    procedure Bnd_Two_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); BindSubscription(B[2]); B[1].SetVal('a'); B[2].SetVal('b'); Clear(B); Ask; Rd(B[1].GetVal()); Rd(B[2].GetVal());
        Want('<>/<[][]>///');
    end;

    [Test]
    procedure Bnd_Iface_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); IB[1] := C; IB[2] := C; IB[3] := C; Clear(IB); Ask; Rd(C.GetVal());
        Want('<>/<[]>//');
    end;

    [Test]
    procedure Bnd_Variant_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); VB[1] := C; Clear(VB); Ask; Rd(C.GetVal());
        Want('<>/<[a]>/a/');
    end;

    [Test]
    procedure Bnd_Local_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a'); Ask;  Ask; Rd(B[1].GetVal()); B[1].SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/<[a]>/a/<[n]>/n/');
    end;

    [Test]
    procedure Bnd_SetFirst_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; B[1].SetVal('a'); BindSubscription(B[1]); Ask;  Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/<[a]>/a/');
    end;

    [Test]
    procedure Bnd_Unbind_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a');  Rd(Format(UnbindSubscription(B[1]), 0, 9)); Ask;
        Want('<>/true/<>/');
    end;

    [Test]
    procedure Bnd_Rebind_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); B[1].SetVal('a');  Rd(Format(BindSubscription(B[1]), 0, 9)); B[1].SetVal('n'); Ask;
        Want('<>/false/<[n]>/');
    end;

    [Test]
    procedure Bnd_CopyHolder_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; CopyArray(B, A, 1); BindSubscription(A[1]); A[1].SetVal('a');  Ask; Rd(A[1].GetVal()); Rd(B[1].GetVal()); A[1].SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/a/a/<[n]>/n/');
    end;

    [Test]
    procedure Bnd_VarHolder_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; C := B[1]; BindSubscription(C); C.SetVal('a');  Ask; Rd(C.GetVal()); Rd(B[1].GetVal()); C.SetVal('n'); Ask; Rd(B[1].GetVal());
        Want('<>/<[a]>/a/a/<[n]>/n/');
    end;

    [Test]
    procedure Bnd_VarHolderB_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; C := B[1]; BindSubscription(B[1]); C.SetVal('a');  Ask; Rd(C.GetVal()); Rd(B[1].GetVal()); C.SetVal('n'); Ask; Rd(Format(UnbindSubscription(C), 0, 9)); Ask;
        Want('<>/<[a]>/a/a/<[n]>/true/<>/');
    end;

    [Test]
    procedure Bnd_Two_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(B[1]); BindSubscription(B[2]); B[1].SetVal('a'); B[2].SetVal('b');  Ask; Rd(B[1].GetVal()); Rd(B[2].GetVal());
        Want('<>/<[a][b]>/a/b/');
    end;

    [Test]
    procedure Bnd_Iface_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); IB[1] := C; IB[2] := C; IB[3] := C;  Ask; Rd(C.GetVal());
        Want('<>/<[a]>/a/');
    end;

    [Test]
    procedure Bnd_Variant_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); VB[1] := C;  Ask; Rd(C.GetVal());
        Want('<>/<[a]>/a/');
    end;

    [Test]
    procedure Bnd_Global_E()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; H.Bind(); H.SetVal('a'); H.ClearIt(1); Ask; Rd(H.GetVal()); H.SetVal('n'); Ask;
        Want('<>/<[]>//<[n]>/');
    end;

    [Test]
    procedure Bnd_Global_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; H.Bind(); H.SetVal('a'); H.ClearIt(2); Ask; Rd(H.GetVal()); H.SetVal('n'); Ask;
        Want('<>/<[]>//<[n]>/');
    end;

    [Test]
    procedure Bnd_Global_N()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; H.Bind(); H.SetVal('a'); H.ClearIt(0); Ask; Rd(H.GetVal()); H.SetVal('n'); Ask;
        Want('<>/<[a]>/a/<[n]>/');
    end;

    [Test]
    procedure Bnd_Scalar()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); Clear(C); Ask; Rd(C.GetVal());
        Want('<>/<>//');
    end;

    [Test]
    procedure Bnd_ScalarHeld()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); B[1] := C; Clear(C); Ask; Rd(C.GetVal()); Rd(B[1].GetVal());
        Want('<>/<[a]>//a/');
    end;

    local procedure Want(BC: Text)
    var
        Assert: Codeunit Assert;
    begin
        Assert.AreEqual(BC, S, 'what BC gives');
    end;

    local procedure Rd(T: Text)
    begin
        S += T + '/';
    end;

    local procedure Ask()
    var
        Pub: Codeunit "COL RAX Pub";
    begin
        S += '<' + Pub.Ask() + '>/';
    end;

    local procedure Kind(V: Variant): Text
    begin
        case true of
            V.IsInteger():
                exit('Integer:' + Format(V));
            V.IsRecord():
                exit('Record:' + NameOf(V));
            V.IsCodeunit():
                exit('Codeunit');
            Format(V) = '':
                exit('empty');
        end;
        exit('other:' + Format(V));
    end;

    local procedure NameOf(V: Variant): Text
    var
        Rec: Record "COL RAX Rec";
    begin
        Rec := V;
        exit(Rec.Name);
    end;

    local procedure ClearVarParam(var A: array[3] of Variant)
    begin
        Clear(A);
    end;

    local procedure ClearByValue(A: array[3] of Variant)
    begin
        Clear(A);
    end;
}
