// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67068 "COL RAX T Run 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure Run_Elem_N()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 0, 0));
        Want('x,l,xy/xy/');
    end;

    [Test]
    procedure Run_ElemHeld_N()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 0, 1));
        Want('x,l,xy/xy/xy/');
    end;

    [Test]
    procedure Run_ViaVar_N()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 0, 2));
        Want('x,l,xy/xy/xy/');
    end;

    [Test]
    procedure Run_Iface_N()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 0, 3));
        Want('x,l,xy/');
    end;

    [Test]
    procedure Run_IfaceHeld_N()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 0, 4));
        Want('x,l,xy/xy/');
    end;

    [Test]
    procedure Run_Elem_E()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 1, 0));
        Want(',l,y/y/');
    end;

    [Test]
    procedure Run_ElemHeld_E()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 1, 1));
        Want(',l,y/y/y/');
    end;

    [Test]
    procedure Run_ViaVar_E()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 1, 2));
        Want(',l,y/y/y/');
    end;

    [Test]
    procedure Run_Iface_E()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 1, 3));
        Want(',l,y/');
    end;

    [Test]
    procedure Run_IfaceHeld_E()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 1, 4));
        Want(',l,y/y/');
    end;

    [Test]
    procedure Run_Elem_W()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 2, 0));
        Want(',l,y/y/');
    end;

    [Test]
    procedure Run_ElemHeld_W()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 2, 1));
        Want(',l,y/y/y/');
    end;

    [Test]
    procedure Run_ViaVar_W()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 2, 2));
        Want(',l,y/y/y/');
    end;

    [Test]
    procedure Run_Iface_W()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 2, 3));
        Want(',l,y/');
    end;

    [Test]
    procedure Run_IfaceHeld_W()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 2, 4));
        Want(',l,y/y/');
    end;

    [Test]
    procedure Run_Scalar()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 3, 5));
        Want('x,l,xy//');
    end;

    [Test]
    procedure Run_ScalarHeld()
    var
        H: Codeunit "COL RAX RunHolder";
    begin
        S := '';
        Rd(H.Start(H, 3, 6));
        Want('x,l,xy//xy/');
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
