// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67058 "COL RAX T Bnd 1 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Bnd_Variant_W()
    var
        B: array[3] of Codeunit "COL RAX Sub"; A: array[3] of Codeunit "COL RAX Sub"; C: Codeunit "COL RAX Sub"; Pub: Codeunit "COL RAX Pub"; IB: array[3] of Interface "COL RAX IBox"; H: Codeunit "COL RAX SubHolder"; VB: array[3] of Variant;
    begin
        S := '';
        Ask; BindSubscription(C); C.SetVal('a'); VB[1] := C; Clear(VB); Ask; Rd(C.GetVal());
        Want('<>/<[a]>/a/');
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
