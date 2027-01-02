// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67089 "COL RAX T Var 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Var_Control()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V[1] := 5; V[2] := Rec; V[3] := C; for I := 1 to 3 do Rd(Kind(V[I])); Rd(Rec.Name); Rd(C.GetVal());
        Want('Integer:5/Record:r/Codeunit/r/c/');
    end;

    [Test]
    procedure Var_Local()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V[1] := 5; V[2] := Rec; V[3] := C; Clear(V); for I := 1 to 3 do Rd(Kind(V[I])); Rd(Rec.Name); Rd(C.GetVal());
        Want('empty/empty/empty/r/c/');
    end;

    [Test]
    procedure Var_Each()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V[1] := 5; V[2] := Rec; V[3] := C; Clear(V[1]); Clear(V[2]); Clear(V[3]); for I := 1 to 3 do Rd(Kind(V[I])); Rd(Rec.Name); Rd(C.GetVal());
        Want('empty/empty/empty/r/c/');
    end;

    [Test]
    procedure Var_Refill()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V[1] := 5; V[2] := Rec; V[3] := C; Clear(V); V[1] := 7; V[2] := Rec; V[3] := C; for I := 1 to 3 do Rd(Kind(V[I])); Rd(Rec.Name); Rd(C.GetVal());
        Want('Integer:7/Record:r/Codeunit/r/c/');
    end;

    [Test]
    procedure Var_Global()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); H.Fill(Rec, C); H.ClearIt(); for I := 1 to 3 do Rd(Kind(H.Get(I))); Rd(Rec.Name); Rd(C.GetVal());
        Want('empty/empty/empty/r/c/');
    end;

    [Test]
    procedure Var_VarParam()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V[1] := 5; V[2] := Rec; V[3] := C; ClearVarParam(V); for I := 1 to 3 do Rd(Kind(V[I])); Rd(Rec.Name); Rd(C.GetVal());
        Want('empty/empty/empty/r/c/');
    end;

    [Test]
    procedure Var_ByValue()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V[1] := 5; V[2] := Rec; V[3] := C; ClearByValue(V); for I := 1 to 3 do Rd(Kind(V[I])); Rd(Rec.Name); Rd(C.GetVal());
        Want('Integer:5/Record:r/Codeunit/r/c/');
    end;

    [Test]
    procedure Var_TwoDim()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V2[1, 1] := 5; V2[1, 2] := Rec; V2[2, 3] := C; Clear(V2); Rd(Kind(V2[1, 1])); Rd(Kind(V2[1, 2])); Rd(Kind(V2[2, 3])); Rd(Rec.Name); Rd(C.GetVal());
        Want('empty/empty/empty/r/c/');
    end;

    [Test]
    procedure Var_Row()
    var
        V: array[3] of Variant; V2: array[2, 3] of Variant; Rec: Record "COL RAX Rec"; C: Codeunit "COL RAX Box"; H: Codeunit "COL RAX VarHolder"; I: Integer;
    begin
        S := '';
        Rec.Name := 'r'; C.SetVal('c'); V2[1, 1] := 5; V2[2, 1] := 6; V2[2, 3] := C; ClearVarParam(V2[2]); Rd(Kind(V2[1, 1])); Rd(Kind(V2[2, 1])); Rd(Kind(V2[2, 3])); Rd(Rec.Name); Rd(C.GetVal());
        Want('Integer:5/empty/empty/r/c/');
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
