// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67079 "COL RAX T Src 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SRec_GlobH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         Rd(P.GlobHRec()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_VarH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
        H.Seed(); Rd(P.VarHRec(H)[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_BvH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
        H.Seed(); Rd(P.BvHRec(H)[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_LocHeld_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         Rd(P.LocHeldRec()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_NestNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         Rd(P.NestNamedRec()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_GridGlob_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         Rd(P.GridGlobRec()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_GridNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         Rd(P.GridNamedRec()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_GridInt_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         Rd(P.GridIntRec()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_Direct_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
        H.Seed(); H.RowRec(Grid[1]); Rd(P.EchoVarRec(Grid[1])[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GlobH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         Rd(P.GlobHTmp()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_VarH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
        H.Seed(); Rd(P.VarHTmp(H)[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_BvH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
        H.Seed(); Rd(P.BvHTmp(H)[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_LocHeld_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         Rd(P.LocHeldTmp()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_NestNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         Rd(P.NestNamedTmp()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GridGlob_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         Rd(P.GridGlobTmp()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GridNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         Rd(P.GridNamedTmp()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GridInt_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         Rd(P.GridIntTmp()[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_Direct_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
        H.Seed(); H.RowTmp(Grid[1]); Rd(P.EchoVarTmp(Grid[1])[2].Name);
        Want('v2/');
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

codeunit 67082 "COL RAX T Src 1 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SRec_GlobH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         CopyArray(L, P.GlobHRec(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_VarH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
        H.Seed(); CopyArray(L, P.VarHRec(H), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_BvH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
        H.Seed(); CopyArray(L, P.BvHRec(H), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_LocHeld_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         CopyArray(L, P.LocHeldRec(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_NestNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         CopyArray(L, P.NestNamedRec(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_GridGlob_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         CopyArray(L, P.GridGlobRec(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_GridNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         CopyArray(L, P.GridNamedRec(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_GridInt_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
         CopyArray(L, P.GridIntRec(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure SRec_Direct_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec"; L: array[3] of Record "COL RAX Rec"; One: array[3] of Record "COL RAX Rec";
    begin
        S := '';
        H.Seed(); H.RowRec(Grid[1]); CopyArray(L, P.EchoVarRec(Grid[1]), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GlobH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         CopyArray(L, P.GlobHTmp(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_VarH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
        H.Seed(); CopyArray(L, P.VarHTmp(H), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_BvH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
        H.Seed(); CopyArray(L, P.BvHTmp(H), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_LocHeld_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         CopyArray(L, P.LocHeldTmp(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_NestNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         CopyArray(L, P.NestNamedTmp(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GridGlob_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         CopyArray(L, P.GridGlobTmp(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GridNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         CopyArray(L, P.GridNamedTmp(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_GridInt_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
         CopyArray(L, P.GridIntTmp(), 1); Rd(L[2].Name);
        Want('v2/');
    end;

    [Test]
    procedure STmp_Direct_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Record "COL RAX Rec" temporary; L: array[3] of Record "COL RAX Rec" temporary; One: array[3] of Record "COL RAX Rec" temporary;
    begin
        S := '';
        H.Seed(); H.RowTmp(Grid[1]); CopyArray(L, P.EchoVarTmp(Grid[1]), 1); Rd(L[2].Name);
        Want('v2/');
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

codeunit 67083 "COL RAX T Src 2"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SCu_GlobH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         Rd(P.GlobHCu()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_VarH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
        H.Seed(); Rd(P.VarHCu(H)[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_BvH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
        H.Seed(); Rd(P.BvHCu(H)[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_LocHeld_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         Rd(P.LocHeldCu()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_NestNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         Rd(P.NestNamedCu()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_GridGlob_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         Rd(P.GridGlobCu()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_GridNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         Rd(P.GridNamedCu()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_GridInt_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         Rd(P.GridIntCu()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_Direct_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
        H.Seed(); H.RowCu(Grid[1]); Rd(P.EchoVarCu(Grid[1])[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SVar_GlobH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(Format(P.GlobHVar()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_VarH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); Rd(Format(P.VarHVar(H)[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_BvH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); Rd(Format(P.BvHVar(H)[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_LocHeld_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(Format(P.LocHeldVar()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_NestNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(Format(P.NestNamedVar()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_GridGlob_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(Format(P.GridGlobVar()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_GridNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(Format(P.GridNamedVar()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_GridInt_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(Format(P.GridIntVar()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_Direct_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); H.RowVar(Grid[1]); Rd(Format(P.EchoVarVar(Grid[1])[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GlobH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(NameOf(P.GlobHVRec()[2]));
        Want('v2/');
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

codeunit 67086 "COL RAX T Src 2 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SCu_GlobH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         CopyArray(L, P.GlobHCu(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_VarH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
        H.Seed(); CopyArray(L, P.VarHCu(H), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_BvH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
        H.Seed(); CopyArray(L, P.BvHCu(H), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_LocHeld_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         CopyArray(L, P.LocHeldCu(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_NestNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         CopyArray(L, P.NestNamedCu(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_GridGlob_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         CopyArray(L, P.GridGlobCu(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_GridNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         CopyArray(L, P.GridNamedCu(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_GridInt_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
         CopyArray(L, P.GridIntCu(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SCu_Direct_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Codeunit "COL RAX Box"; L: array[3] of Codeunit "COL RAX Box"; One: array[3] of Codeunit "COL RAX Box";
    begin
        S := '';
        H.Seed(); H.RowCu(Grid[1]); CopyArray(L, P.EchoVarCu(Grid[1]), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SVar_GlobH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GlobHVar(), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_VarH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); CopyArray(L, P.VarHVar(H), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_BvH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); CopyArray(L, P.BvHVar(H), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_LocHeld_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.LocHeldVar(), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_NestNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.NestNamedVar(), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_GridGlob_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GridGlobVar(), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_GridNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GridNamedVar(), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_GridInt_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GridIntVar(), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVar_Direct_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); H.RowVar(Grid[1]); CopyArray(L, P.EchoVarVar(Grid[1]), 1); Rd(Format(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GlobH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GlobHVRec(), 1); Rd(NameOf(L[2]));
        Want('v2/');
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

codeunit 67087 "COL RAX T Src 3"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SVRec_VarH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); Rd(NameOf(P.VarHVRec(H)[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_BvH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); Rd(NameOf(P.BvHVRec(H)[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_LocHeld_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(NameOf(P.LocHeldVRec()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_NestNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(NameOf(P.NestNamedVRec()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GridGlob_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(NameOf(P.GridGlobVRec()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GridNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(NameOf(P.GridNamedVRec()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GridInt_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         Rd(NameOf(P.GridIntVRec()[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_Direct_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); H.RowVRec(Grid[1]); Rd(NameOf(P.EchoVarVRec(Grid[1])[2]));
        Want('v2/');
    end;

    [Test]
    procedure SItf_GlobH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         Rd(P.GlobHItf()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_VarH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
        H.Seed(); Rd(P.VarHItf(H)[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_BvH_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
        H.Seed(); Rd(P.BvHItf(H)[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_LocHeld_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         Rd(P.LocHeldItf()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_NestNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         Rd(P.NestNamedItf()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_GridGlob_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         Rd(P.GridGlobItf()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_GridNamed_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         Rd(P.GridNamedItf()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_GridInt_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         Rd(P.GridIntItf()[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_Direct_Idx()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
        H.Seed(); H.RowItf(Grid[1]); Rd(P.EchoVarItf(Grid[1])[2].GetVal());
        Want('v2/');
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

codeunit 67088 "COL RAX T Src 3 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SVRec_VarH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); CopyArray(L, P.VarHVRec(H), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_BvH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); CopyArray(L, P.BvHVRec(H), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_LocHeld_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.LocHeldVRec(), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_NestNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.NestNamedVRec(), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GridGlob_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GridGlobVRec(), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GridNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GridNamedVRec(), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_GridInt_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
         CopyArray(L, P.GridIntVRec(), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SVRec_Direct_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Variant; L: array[3] of Variant; One: array[3] of Variant;
    begin
        S := '';
        H.Seed(); H.RowVRec(Grid[1]); CopyArray(L, P.EchoVarVRec(Grid[1]), 1); Rd(NameOf(L[2]));
        Want('v2/');
    end;

    [Test]
    procedure SItf_GlobH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         CopyArray(L, P.GlobHItf(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_VarH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
        H.Seed(); CopyArray(L, P.VarHItf(H), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_BvH_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
        H.Seed(); CopyArray(L, P.BvHItf(H), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_LocHeld_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         CopyArray(L, P.LocHeldItf(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_NestNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         CopyArray(L, P.NestNamedItf(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_GridGlob_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         CopyArray(L, P.GridGlobItf(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_GridNamed_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         CopyArray(L, P.GridNamedItf(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_GridInt_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
         CopyArray(L, P.GridIntItf(), 1); Rd(L[2].GetVal());
        Want('v2/');
    end;

    [Test]
    procedure SItf_Direct_Cpy()
    var
        P: Codeunit "COL RAX Get"; H: Codeunit "COL RAX Holder"; Grid: array[2, 3] of Interface "COL RAX IBox"; L: array[3] of Interface "COL RAX IBox"; One: array[3] of Interface "COL RAX IBox";
    begin
        S := '';
        H.Seed(); H.RowItf(Grid[1]); CopyArray(L, P.EchoVarItf(Grid[1]), 1); Rd(L[2].GetVal());
        Want('v2/');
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
