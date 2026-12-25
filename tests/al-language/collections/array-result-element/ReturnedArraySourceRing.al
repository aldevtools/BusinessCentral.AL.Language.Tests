// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX Ring ..."
// local object: the cells need codeunits that hold each other and a table with global arrays.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. An element of a returned array stays usable when the codeunits
//   that own the array hold each other in a circle, and when the array is a global of a record variable that outlives the
//   procedure, also when a table extension declares the global, or a global of a SingleInstance codeunit. With a local or temporary record variable, or without the circle, BC ends the test with an exception no AL code
//   catches, so those cells are not tests.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.
codeunit 67319 "COL RAX Ring Box"
{
    var
        V: Text;

    procedure SetVal(T: Text)
    begin
        V := T;
    end;

    procedure GetVal(): Text
    begin
        exit(V);
    end;
}

codeunit 67320 "COL RAX Ring Node"
{
    var
        B: array[3] of Codeunit "COL RAX Ring Box";
        Nxt: Codeunit "COL RAX Ring Node";

    procedure Seed()
    begin
        B[2].SetVal('b');
    end;

    procedure SetNext(N: Codeunit "COL RAX Ring Node")
    begin
        Nxt := N;
    end;

    procedure Boxes(): array[3] of Codeunit "COL RAX Ring Box"
    begin
        exit(B);
    end;
}

codeunit 67326 "COL RAX Ring Single"
{
    SingleInstance = true;

    var
        B: array[3] of Codeunit "COL RAX Ring Box";

    procedure Seed()
    begin
        B[2].SetVal('b');
    end;

    procedure Boxes(): array[3] of Codeunit "COL RAX Ring Box"
    begin
        exit(B);
    end;
}

table 67112 "COL RAX Ring Rec"
{
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { } }

    var
        BR: array[3] of Record "COL RAX Ring Rec";
        BC: array[3] of Codeunit "COL RAX Ring Box";
        BV: array[3] of Variant;

    procedure Seed()
    begin
        BR[2].Name := 'b';
        BC[2].SetVal('b');
        BV[2] := 'b';
    end;

    procedure Recs(): array[3] of Record "COL RAX Ring Rec"
    begin
        exit(BR);
    end;

    procedure Cus(): array[3] of Codeunit "COL RAX Ring Box"
    begin
        exit(BC);
    end;

    procedure Vars(): array[3] of Variant
    begin
        exit(BV);
    end;
}

tableextension 67113 "COL RAX Ring Ext" extends "COL RAX Ring Rec"
{
    var
        BX: array[3] of Codeunit "COL RAX Ring Box";

    procedure SeedExt()
    begin
        BX[2].SetVal('b');
    end;

    procedure ExtCus(): array[3] of Codeunit "COL RAX Ring Box"
    begin
        exit(BX);
    end;
}

codeunit 67323 "COL RAX Ring Tests"
{
    Subtype = Test;

    var
        GR: Record "COL RAX Ring Rec";

    local procedure Ring1(): array[3] of Codeunit "COL RAX Ring Box"
    var
        H1: Codeunit "COL RAX Ring Node";
    begin
        H1.Seed();
        H1.SetNext(H1); 
        exit(H1.Boxes());
    end;

    [Test]
    procedure Read_Ring1()
    begin
        Check(Ring1()[2].GetVal());
    end;

    [Test]
    procedure Copy_Ring1()
    var
        L: array[3] of Codeunit "COL RAX Ring Box";
    begin
        CopyArray(L, Ring1(), 1);
        Check(L[2].GetVal());
    end;

    local procedure Ring2(): array[3] of Codeunit "COL RAX Ring Box"
    var
        H1, H2: Codeunit "COL RAX Ring Node";
    begin
        H1.Seed();
        H1.SetNext(H2); H2.SetNext(H1); 
        exit(H1.Boxes());
    end;

    [Test]
    procedure Read_Ring2()
    begin
        Check(Ring2()[2].GetVal());
    end;

    [Test]
    procedure Copy_Ring2()
    var
        L: array[3] of Codeunit "COL RAX Ring Box";
    begin
        CopyArray(L, Ring2(), 1);
        Check(L[2].GetVal());
    end;

    local procedure Ring3(): array[3] of Codeunit "COL RAX Ring Box"
    var
        H1, H2, H3: Codeunit "COL RAX Ring Node";
    begin
        H1.Seed();
        H1.SetNext(H2); H2.SetNext(H3); H3.SetNext(H1); 
        exit(H1.Boxes());
    end;

    [Test]
    procedure Read_Ring3()
    begin
        Check(Ring3()[2].GetVal());
    end;

    [Test]
    procedure Copy_Ring3()
    var
        L: array[3] of Codeunit "COL RAX Ring Box";
    begin
        CopyArray(L, Ring3(), 1);
        Check(L[2].GetVal());
    end;

    local procedure RecGlobal(): array[3] of Record "COL RAX Ring Rec"
    begin
        GR.Seed();
        exit(GR.Recs());
    end;

    [Test]
    procedure Read_RecGlobal()
    begin
        Check(RecGlobal()[2].Name);
    end;

    [Test]
    procedure Copy_RecGlobal()
    var
        L: array[3] of Record "COL RAX Ring Rec";
    begin
        CopyArray(L, RecGlobal(), 1);
        Check(L[2].Name);
    end;

    local procedure CuGlobal(): array[3] of Codeunit "COL RAX Ring Box"
    begin
        GR.Seed();
        exit(GR.Cus());
    end;

    [Test]
    procedure Read_CuGlobal()
    begin
        Check(CuGlobal()[2].GetVal());
    end;

    [Test]
    procedure Copy_CuGlobal()
    var
        L: array[3] of Codeunit "COL RAX Ring Box";
    begin
        CopyArray(L, CuGlobal(), 1);
        Check(L[2].GetVal());
    end;

    local procedure VarGlobal(): array[3] of Variant
    begin
        GR.Seed();
        exit(GR.Vars());
    end;

    [Test]
    procedure Read_VarGlobal()
    begin
        Check(Format(VarGlobal()[2]));
    end;

    [Test]
    procedure Copy_VarGlobal()
    var
        L: array[3] of Variant;
    begin
        CopyArray(L, VarGlobal(), 1);
        Check(Format(L[2]));
    end;

    local procedure ExtGlobal(): array[3] of Codeunit "COL RAX Ring Box"
    begin
        GR.SeedExt();
        exit(GR.ExtCus());
    end;

    [Test]
    procedure Read_ExtGlobal()
    begin
        Check(ExtGlobal()[2].GetVal());
    end;

    [Test]
    procedure Copy_ExtGlobal()
    var
        L: array[3] of Codeunit "COL RAX Ring Box";
    begin
        CopyArray(L, ExtGlobal(), 1);
        Check(L[2].GetVal());
    end;

    local procedure Single(): array[3] of Codeunit "COL RAX Ring Box"
    var
        S: Codeunit "COL RAX Ring Single";
    begin
        S.Seed();
        exit(S.Boxes());
    end;

    [Test]
    procedure Read_Single()
    begin
        Check(Single()[2].GetVal());
    end;

    [Test]
    procedure Copy_Single()
    var
        L: array[3] of Codeunit "COL RAX Ring Box";
    begin
        CopyArray(L, Single(), 1);
        Check(L[2].GetVal());
    end;

    local procedure Check(T: Text)
    begin
        if T <> 'b' then
            Error('value=<%1>', T);
    end;
}
