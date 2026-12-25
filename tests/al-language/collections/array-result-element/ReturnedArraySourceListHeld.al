// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67033 "COL RAX LS Box"
{
    var
        T: Text;

    procedure SetVal(V: Text) begin T := V; end;
    procedure GetVal(): Text begin exit(T); end;
}

codeunit 67034 "COL RAX LS Holder"
{
    var
        A: array[3] of Codeunit "COL RAX LS Box";

    procedure Seed() begin A[2].SetVal('s'); end;
    procedure Arr(): array[3] of Codeunit "COL RAX LS Box" begin exit(A); end;
}

codeunit 67035 "COL RAX LS Src"
{
    var
        GL: List of [Codeunit "COL RAX LS Holder"];

    procedure LocalList(): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
        L: List of [Codeunit "COL RAX LS Holder"];
    begin
        H.Seed();
        L.Add(H);
        exit(H.Arr());
    end;

    procedure ListOnly(): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
    begin
        H.Seed();
        GL.Add(H);
        exit(GL.Get(1).Arr());
    end;
}

codeunit 67037 "COL RAX LS T"
{
    Subtype = Test;

    [Test]
    procedure ListOnly_Idx()
    var
        S: Codeunit "COL RAX LS Src";
    begin
        if S.ListOnly()[2].GetVal() <> 's' then
            Error('BC reads s');
    end;
}

codeunit 67038 "COL RAX LS Src2"
{
    var
        GD: Dictionary of [Integer, Codeunit "COL RAX LS Holder"];

    procedure LocalListOnly(): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
        L: List of [Codeunit "COL RAX LS Holder"];
    begin
        H.Seed();
        L.Add(H);
        Clear(H);
        exit(L.Get(1).Arr());
    end;

    procedure LocalDict(): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
        D: Dictionary of [Integer, Codeunit "COL RAX LS Holder"];
    begin
        H.Seed();
        D.Add(1, H);
        exit(H.Arr());
    end;

    procedure GlobalDict(): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
    begin
        H.Seed();
        GD.Add(1, H);
        exit(H.Arr());
    end;

    procedure CallerList(var L: List of [Codeunit "COL RAX LS Holder"]): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
    begin
        H.Seed();
        L.Add(H);
        exit(H.Arr());
    end;

    procedure NoList(): array[3] of Codeunit "COL RAX LS Box"
    var
        H: Codeunit "COL RAX LS Holder";
    begin
        H.Seed();
        exit(H.Arr());
    end;
}

codeunit 67039 "COL RAX LS T2"
{
    Subtype = Test;

    [Test]
    procedure GlobalDict_Idx()
    var
        S: Codeunit "COL RAX LS Src2";
    begin
        if S.GlobalDict()[2].GetVal() <> 's' then
            Error('BC reads s');
    end;

    [Test]
    procedure CallerList_Idx()
    var
        S: Codeunit "COL RAX LS Src2";
        L: List of [Codeunit "COL RAX LS Holder"];
    begin
        if S.CallerList(L)[2].GetVal() <> 's' then
            Error('BC reads s');
    end;

}
