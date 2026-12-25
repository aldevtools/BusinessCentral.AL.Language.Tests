// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67070 "COL RAX T Row 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Kinds_CopyHeld_W()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        A[1].Fill(); CopyArray(B, A, 1); Clear(B); Rd(B[1].Dump()); Rd(A[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/0,,1,,,,0,0,{},0,,0/');
    end;

    [Test]
    procedure Tmp_CopyHeld_W()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        A[1].Fill(); CopyArray(B, A, 1); Clear(B); Rd(B[1].Dump()); Rd(A[1].Dump());
        Want('0,1,/0,1,/');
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

codeunit 67074 "COL RAX T Row 1 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Kinds_Alone_E()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        B[1].Fill(); Clear(B[1]); Rd(B[1].Dump()); B[1].Fill(); Rd(B[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/1,t,2tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Kinds_VarHeld_E()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        B[1].Fill(); C := B[1]; Clear(B[1]); Rd(B[1].Dump()); Rd(C.Dump()); C.Fill(); Rd(B[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/0,,1,,,,0,0,{},0,,0/1,t,2tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Kinds_CopyHeld_E()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        A[1].Fill(); CopyArray(B, A, 1); Clear(B[1]); Rd(B[1].Dump()); Rd(A[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/0,,1,,,,0,0,{},0,,0/');
    end;

    [Test]
    procedure Kinds_Iface_E()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        C.Fill(); IB[1] := C; IB[2] := D; IB[3] := D; Clear(IB[1]); Rd(C.Dump());
        Want('0,,1,,,,0,0,{},0,,0/');
    end;

    [Test]
    procedure Tmp_Alone_E()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        B[1].Fill(); Clear(B[1]); Rd(B[1].Dump()); B[1].Fill(); Rd(B[1].Dump());
        Want('0,1,/1,2,tmp/');
    end;

    [Test]
    procedure Tmp_VarHeld_E()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        B[1].Fill(); C := B[1]; Clear(B[1]); Rd(B[1].Dump()); Rd(C.Dump()); C.Fill(); Rd(B[1].Dump());
        Want('0,1,/0,1,/1,2,tmp/');
    end;

    [Test]
    procedure Tmp_CopyHeld_E()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        A[1].Fill(); CopyArray(B, A, 1); Clear(B[1]); Rd(B[1].Dump()); Rd(A[1].Dump());
        Want('0,1,/0,1,/');
    end;

    [Test]
    procedure Tmp_Iface_E()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        C.Fill(); IB[1] := C; IB[2] := D; IB[3] := D; Clear(IB[1]); Rd(C.Dump());
        Want('0,1,/');
    end;

    [Test]
    procedure Kinds_Bound_E()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        BindSubscription(B[1]); B[1].Fill(); Clear(B[1]); Rd(B[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/');
    end;

    [Test]
    procedure Kinds_Alone_W()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        B[1].Fill(); Clear(B); Rd(B[1].Dump()); B[1].Fill(); Rd(B[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/1,t,2tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Kinds_VarHeld_W()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        B[1].Fill(); C := B[1]; Clear(B); Rd(B[1].Dump()); Rd(C.Dump()); C.Fill(); Rd(B[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/0,,1,,,,0,0,{},0,,0/1,t,2tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Kinds_Iface_W()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        C.Fill(); IB[1] := C; IB[2] := D; IB[3] := D; Clear(IB); Rd(C.Dump());
        Want('0,,1,,,,0,0,{},0,,0/');
    end;

    [Test]
    procedure Tmp_Alone_W()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        B[1].Fill(); Clear(B); Rd(B[1].Dump()); B[1].Fill(); Rd(B[1].Dump());
        Want('0,1,/1,2,tmp/');
    end;

    [Test]
    procedure Tmp_VarHeld_W()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        B[1].Fill(); C := B[1]; Clear(B); Rd(B[1].Dump()); Rd(C.Dump()); C.Fill(); Rd(B[1].Dump());
        Want('0,1,/0,1,/1,2,tmp/');
    end;

    [Test]
    procedure Tmp_Iface_W()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        C.Fill(); IB[1] := C; IB[2] := D; IB[3] := D; Clear(IB); Rd(C.Dump());
        Want('0,1,/');
    end;

    [Test]
    procedure Kinds_Bound_W()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        BindSubscription(B[1]); B[1].Fill(); Clear(B); Rd(B[1].Dump());
        Want('0,,1,,,,0,0,{},0,,0/');
    end;

    [Test]
    procedure Kinds_Alone_N()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        B[1].Fill();  Rd(B[1].Dump()); B[1].Fill(); Rd(B[1].Dump());
        Want('1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/2,tt,2tmp,rec,Name: f,box,2,1,{"j":1},2,9,2/');
    end;

    [Test]
    procedure Kinds_VarHeld_N()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        B[1].Fill(); C := B[1];  Rd(B[1].Dump()); Rd(C.Dump()); C.Fill(); Rd(B[1].Dump());
        Want('1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/2,tt,2tmp,rec,Name: f,box,2,1,{"j":1},2,9,2/');
    end;

    [Test]
    procedure Kinds_CopyHeld_N()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        A[1].Fill(); CopyArray(B, A, 1);  Rd(B[1].Dump()); Rd(A[1].Dump());
        Want('1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Kinds_Iface_N()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        C.Fill(); IB[1] := C; IB[2] := D; IB[3] := D;  Rd(C.Dump());
        Want('1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Tmp_Alone_N()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        B[1].Fill();  Rd(B[1].Dump()); B[1].Fill(); Rd(B[1].Dump());
        Want('1,1,tmp/2,2,tmp/');
    end;

    [Test]
    procedure Tmp_VarHeld_N()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        B[1].Fill(); C := B[1];  Rd(B[1].Dump()); Rd(C.Dump()); C.Fill(); Rd(B[1].Dump());
        Want('1,1,tmp/1,1,tmp/2,2,tmp/');
    end;

    [Test]
    procedure Tmp_CopyHeld_N()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        A[1].Fill(); CopyArray(B, A, 1);  Rd(B[1].Dump()); Rd(A[1].Dump());
        Want('1,1,tmp/1,1,tmp/');
    end;

    [Test]
    procedure Tmp_Iface_N()
    var
        B: array[3] of Codeunit "COL RAX Tmp"; A: array[3] of Codeunit "COL RAX Tmp"; C: Codeunit "COL RAX Tmp"; D: Codeunit "COL RAX Tmp"; IB: array[3] of Interface "COL RAX ITmp";
    begin
        S := '';
        C.Fill(); IB[1] := C; IB[2] := D; IB[3] := D;  Rd(C.Dump());
        Want('1,1,tmp/');
    end;

    [Test]
    procedure Kinds_Bound_N()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        BindSubscription(B[1]); B[1].Fill();  Rd(B[1].Dump());
        Want('1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
    end;

    [Test]
    procedure Kinds_Scalar()
    var
        B: array[3] of Codeunit "COL RAX Kinds"; A: array[3] of Codeunit "COL RAX Kinds"; C: Codeunit "COL RAX Kinds"; D: Codeunit "COL RAX Kinds"; IB: array[3] of Interface "COL RAX IKinds";
    begin
        S := '';
        C.Fill(); D := C; Clear(C); Rd(C.Dump()); Rd(D.Dump());
        Want('0,,0,,,,0,0,{},0,,0/1,t,1tmp,rec,Name: f,box,1,1,{"j":1},1,9,1/');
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
