// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-listresources-method
// Scope: in-scope
// Fixtures used: none; the resources in session/res added here: top.lrd (root) and lrd/ (4 files, lrd/chr/ 12 files)
// local object: ids 93747 to 93750 are free in the whole tree (check-object-ids and the cross-PR check).
// Probe (al-runner PR 10804, follow-up of NavAppResourceListJson.al): which names NavApp.ListResources(Filter) returns for names the
//   earlier cells did not hold: a root file, a name that continues after the filter (dup.lrdx), a name with an extra letter inside
//   the extension (dup.lXrd), names with one special character (_ + ( [ % and a-umlaut) next to a decoy without it, and filters with a
//   star in every position. Each cell is one filter and the sorted names of THIS file's resources it returns (BC's own order changes
//   from run to run); other resources of the app are not counted. 99 cells.
//   Facts (BC 27.5, 28.5 and 29.0 equal):
//   - A filter without a star finds every name that CONTAINS it, not only names that end in it: `dup.lrd` finds lrd/dup.lrdx, `top.lr`
//     finds top.lrd, `chr` finds the 12 names in lrd/chr, `lrd` finds all 17, `p1.lrg` finds lrd/chr/pp1.lrg. The contained text must
//     be contiguous (`dup.lXr` finds lrd/m/dup.lXrd, `dup.lrd` does not find it) and a trailing `/` finds nothing.
//   - With a star, the text before the first star must be the start of the name (`lr*` finds 16 names, not top.lrd; `r*`, `du*p.lrd`,
//     `u_*.lrg` and `a.*` find none). After a leading star every following character may be preceded by other characters, in
//     order: `*.lrd` finds lrd/m/dup.lXrd, lrd/m/pud.lrd and top.lrd, `*d*p.lrd` finds two names, `*pud.lrd` only pud.lrd.
//   - A trailing star needs at least one more character: `top.lrd*`, `lrd/dup.lrdx*` and `*m/dup.lrd*` find nothing, `lrd/dup.lrd*`,
//     `*dup.lrd*` and `*.lrd*` find lrd/dup.lrdx only (not lrd/m/dup.lXrd).
//   - `_ + ( [ %` and the a-umlaut are plain characters in a name and in a filter: `u_1.lrg` finds only u_1.lrg (not uX1.lrg), `p+1.lrg` only
//     p+1.lrg, `a1.lrg` only a1.lrg (not the umlaut name); `p1.lrg` finds pp1.lrg, `*p1.lrg` finds p+1.lrg and pp1.lrg. `""`, `*` list every name.
//   - A name with `#` in the file name cannot be packaged: the app fails to publish ("Part URI cannot contain a Fragment component"),
//     so no cell holds one.
//   - The readings are the same in a test and in the install code of the app (OnInstallAppPerCompany stores them; Names_InstallEqualsTest
//     compares the stored text with the test reading for the first 68 filters; no value is typed for that test).
//   Measured with a standalone app on local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session) on 2026-12-15.
// BC versions: 27, 28, 29 by CI
table 93747 "ListRes Install Store"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Filter; Text[100]) { }
        field(3; Val; Text[2048]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 93748 "ListRes Matrix"
{
    procedure Sorted(Filter: Text): Text
    var
        Names: List of [Text];
        Sorted: List of [Text];
        Name: Text;
        I: Integer;
        R: Text;
    begin
        if not TryList(Filter, Names) then begin
            R := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
            ClearLastError();
            exit(R);
        end;
        foreach Name in Names do
            if Mine(Name) then begin
                I := 1;
                while Before(Sorted, I, Name) do
                    I += 1;
                if I > Sorted.Count() then
                    Sorted.Add(Name)
                else
                    Sorted.Insert(I, Name);
            end;
        R := Format(Sorted.Count());
        foreach Name in Sorted do
            R += ' [' + Name + ']';
        exit(R);
    end;

    local procedure Mine(Name: Text): Boolean
    begin
        exit((Name = 'top.lrd') or Name.StartsWith('lrd/'));
    end;

    local procedure Before(L: List of [Text]; I: Integer; Name: Text): Boolean
    begin
        if I > L.Count() then
            exit(false);
        exit(L.Get(I) < Name);
    end;

    [TryFunction]
    local procedure TryList(Filter: Text; var Names: List of [Text])
    begin
        Names := NavApp.ListResources(Filter);
    end;

    procedure InstallFilters(var Filters: List of [Text])
    begin
        Filters.Add('top.lrd');
        Filters.Add('top.l*');
        Filters.Add('top.lrd*');
        Filters.Add('top.lr');
        Filters.Add('*top.lrd');
        Filters.Add('*op.lrd');
        Filters.Add('t*p.lrd');
        Filters.Add('dup.lrdx');
        Filters.Add('lrd/dup.lrdx');
        Filters.Add('lrd/dup.lrd*');
        Filters.Add('*dup.lrd*');
        Filters.Add('*dup.lrdx');
        Filters.Add('*dup.lrd');
        Filters.Add('dup.lrd');
        Filters.Add('*up.lrd*');
        Filters.Add('*.lrdx');
        Filters.Add('*lrdx');
        Filters.Add('*.lrd');
        Filters.Add('*.lrd*');
        Filters.Add('*m/dup.lrd');
        Filters.Add('*m/dup.lrd*');
        Filters.Add('m/dup.lXrd');
        Filters.Add('*dup.lXrd');
        Filters.Add('*pud.lrd');
        Filters.Add('*du*p.lrd');
        Filters.Add('du*p.lrd');
        Filters.Add('*d*p.lrd');
        Filters.Add('*.*');
        Filters.Add('lrd/*.*');
        Filters.Add('lrd/a.*');
        Filters.Add('lrd/a.l*');
        Filters.Add('a.*');
        Filters.Add('*a.*');
        Filters.Add('lrd/m/*.*');
        Filters.Add('lrd/m/*');
        Filters.Add('lrd/*');
        Filters.Add('*m/d*');
        Filters.Add('*');
        Filters.Add('');
        Filters.Add('chr');
        Filters.Add('rd/d');
        Filters.Add('up.lr');
        Filters.Add('dup.lXr');
        Filters.Add('m/pud');
        Filters.Add('lrd');
        Filters.Add('/dup.lrdx');
        Filters.Add('dup.lrdx/');
        Filters.Add('l*d/dup.lrdx');
        Filters.Add('lrd/*dup.lrdx');
        Filters.Add('lr*');
        Filters.Add('r*');
        Filters.Add('*/dup.lrdx');
        Filters.Add('*lrd/dup.lrdx');
        Filters.Add('lrd/d*p.lrdx');
        Filters.Add('lrd/d*.lrdx');
        Filters.Add('lrd/d*lrdx');
        Filters.Add('lrd/du*lrdx');
        Filters.Add('lrd/dup.l*dx');
        Filters.Add('lrd/dup.lr*dx');
        Filters.Add('lrd/dup.lrd*x');
        Filters.Add('lrd/dup.lrdx*');
        Filters.Add('lrd/dup*');
        Filters.Add('lrd/m/du*');
        Filters.Add('*u*');
        Filters.Add('*lrd*');
        Filters.Add('*.lr*');
        Filters.Add('*d');
        Filters.Add('*x');
    end;
}

codeunit 93749 "ListRes Matrix Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Store: Record "ListRes Install Store";
        Matrix: Codeunit "ListRes Matrix";
        Filters: List of [Text];
        Filter: Text;
    begin
        Matrix.InstallFilters(Filters);
        foreach Filter in Filters do begin
            Store.Id := Store.Count() + 1;
            Store.Filter := CopyStr(Filter, 1, MaxStrLen(Store.Filter));
            Store.Val := CopyStr(Matrix.Sorted(Filter), 1, MaxStrLen(Store.Val));
            if Store.Insert() then;
        end;
    end;
}

codeunit 93750 "ListRes Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Cell(Filter: Text; Expected: Text)
    var
        Matrix: Codeunit "ListRes Matrix";
        Actual: Text;
    begin
        Actual := Matrix.Sorted(Filter);
        if Actual <> Expected then
            Error('%1 => %2', Filter, Actual);
    end;

    [Test]
    procedure Names_01_TestSession()
    begin
        Cell('top.lrd', '1 [top.lrd]');
        Cell('top.l*', '1 [top.lrd]');
        Cell('top.lrd*', '0');
        Cell('top.lr', '1 [top.lrd]');
        Cell('*top.lrd', '1 [top.lrd]');
        Cell('*op.lrd', '1 [top.lrd]');
    end;

    [Test]
    procedure Names_02_TestSession()
    begin
        Cell('t*p.lrd', '1 [top.lrd]');
        Cell('dup.lrdx', '1 [lrd/dup.lrdx]');
        Cell('lrd/dup.lrdx', '1 [lrd/dup.lrdx]');
        Cell('lrd/dup.lrd*', '1 [lrd/dup.lrdx]');
        Cell('*dup.lrd*', '1 [lrd/dup.lrdx]');
        Cell('*dup.lrdx', '1 [lrd/dup.lrdx]');
    end;

    [Test]
    procedure Names_03_TestSession()
    begin
        Cell('*dup.lrd', '1 [lrd/m/dup.lXrd]');
        Cell('dup.lrd', '1 [lrd/dup.lrdx]');
        Cell('*up.lrd*', '1 [lrd/dup.lrdx]');
        Cell('*.lrdx', '1 [lrd/dup.lrdx]');
        Cell('*lrdx', '1 [lrd/dup.lrdx]');
        Cell('*.lrd', '3 [lrd/m/dup.lXrd] [lrd/m/pud.lrd] [top.lrd]');
    end;

    [Test]
    procedure Names_04_TestSession()
    begin
        Cell('*.lrd*', '1 [lrd/dup.lrdx]');
        Cell('*m/dup.lrd', '1 [lrd/m/dup.lXrd]');
        Cell('*m/dup.lrd*', '0');
        Cell('m/dup.lXrd', '1 [lrd/m/dup.lXrd]');
        Cell('*dup.lXrd', '1 [lrd/m/dup.lXrd]');
        Cell('*pud.lrd', '1 [lrd/m/pud.lrd]');
    end;

    [Test]
    procedure Names_05_TestSession()
    begin
        Cell('*du*p.lrd', '1 [lrd/m/dup.lXrd]');
        Cell('du*p.lrd', '0');
        Cell('*d*p.lrd', '2 [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('*.*', '17 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd] [top.lrd]');
        Cell('lrd/*.*', '16 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('lrd/a.*', '1 [lrd/a.lre]');
    end;

    [Test]
    procedure Names_06_TestSession()
    begin
        Cell('lrd/a.l*', '1 [lrd/a.lre]');
        Cell('a.*', '0');
        Cell('*a.*', '2 [lrd/a.lre] [lrd/chr/a1.lrg]');
        Cell('lrd/m/*.*', '2 [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('lrd/m/*', '2 [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('lrd/*', '16 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
    end;

    [Test]
    procedure Names_07_TestSession()
    begin
        Cell('*m/d*', '2 [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('*', '17 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd] [top.lrd]');
        Cell('', '17 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd] [top.lrd]');
        Cell('chr', '12 [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg]');
        Cell('rd/d', '1 [lrd/dup.lrdx]');
        Cell('up.lr', '1 [lrd/dup.lrdx]');
    end;

    [Test]
    procedure Names_08_TestSession()
    begin
        Cell('dup.lXr', '1 [lrd/m/dup.lXrd]');
        Cell('m/pud', '1 [lrd/m/pud.lrd]');
        Cell('lrd', '17 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd] [top.lrd]');
        Cell('/dup.lrdx', '1 [lrd/dup.lrdx]');
        Cell('dup.lrdx/', '0');
        Cell('l*d/dup.lrdx', '1 [lrd/dup.lrdx]');
    end;

    [Test]
    procedure Names_09_TestSession()
    begin
        Cell('lrd/*dup.lrdx', '1 [lrd/dup.lrdx]');
        Cell('lr*', '16 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('r*', '0');
        Cell('*/dup.lrdx', '1 [lrd/dup.lrdx]');
        Cell('*lrd/dup.lrdx', '1 [lrd/dup.lrdx]');
        Cell('lrd/d*p.lrdx', '1 [lrd/dup.lrdx]');
    end;

    [Test]
    procedure Names_10_TestSession()
    begin
        Cell('lrd/d*.lrdx', '1 [lrd/dup.lrdx]');
        Cell('lrd/d*lrdx', '1 [lrd/dup.lrdx]');
        Cell('lrd/du*lrdx', '1 [lrd/dup.lrdx]');
        Cell('lrd/dup.l*dx', '1 [lrd/dup.lrdx]');
        Cell('lrd/dup.lr*dx', '1 [lrd/dup.lrdx]');
        Cell('lrd/dup.lrd*x', '1 [lrd/dup.lrdx]');
    end;

    [Test]
    procedure Names_11_TestSession()
    begin
        Cell('lrd/dup.lrdx*', '0');
        Cell('lrd/dup*', '1 [lrd/dup.lrdx]');
        Cell('lrd/m/du*', '1 [lrd/m/dup.lXrd]');
        Cell('*u*', '5 [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('*lrd*', '16 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd]');
        Cell('*.lr*', '17 [lrd/a.lre] [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg] [lrd/dup.lrdx] [lrd/m/dup.lXrd] [lrd/m/pud.lrd] [top.lrd]');
    end;

    [Test]
    procedure Names_12_TestSession()
    begin
        Cell('*d', '1 [top.lrd]');
        Cell('*x', '1 [lrd/dup.lrdx]');
    end;

    [Test]
    procedure SpecialCharacters_01_TestSession()
    begin
        Cell('u_1.lrg', '1 [lrd/chr/u_1.lrg]');
        Cell('*u_1.lrg', '1 [lrd/chr/u_1.lrg]');
        Cell('u_*.lrg', '0');
        Cell('p+1.lrg', '1 [lrd/chr/p+1.lrg]');
        Cell('*p+1.lrg', '1 [lrd/chr/p+1.lrg]');
        Cell('p+*.lrg', '0');
    end;

    [Test]
    procedure SpecialCharacters_02_TestSession()
    begin
        Cell('o(1.lrg', '1 [lrd/chr/o(1.lrg]');
        Cell('*o(1.lrg', '1 [lrd/chr/o(1.lrg]');
        Cell('o(*.lrg', '0');
        Cell('b[1.lrg', '1 [lrd/chr/b[1.lrg]');
        Cell('*b[1.lrg', '1 [lrd/chr/b[1.lrg]');
        Cell('b[*.lrg', '0');
    end;

    [Test]
    procedure SpecialCharacters_03_TestSession()
    begin
        Cell('c%1.lrg', '1 [lrd/chr/c%1.lrg]');
        Cell('*c%1.lrg', '1 [lrd/chr/c%1.lrg]');
        Cell('c%*.lrg', '0');
        Cell('ä1.lrg', '1 [lrd/chr/ä1.lrg]');
        Cell('*ä1.lrg', '1 [lrd/chr/ä1.lrg]');
        Cell('ä1*.lrg', '0');
    end;

    [Test]
    procedure SpecialCharacters_04_TestSession()
    begin
        Cell('a1.lrg', '1 [lrd/chr/a1.lrg]');
        Cell('*a1.lrg', '1 [lrd/chr/a1.lrg]');
        Cell('uX1.lrg', '1 [lrd/chr/uX1.lrg]');
        Cell('pp1.lrg', '1 [lrd/chr/pp1.lrg]');
        Cell('p1.lrg', '1 [lrd/chr/pp1.lrg]');
        Cell('*p1.lrg', '2 [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg]');
    end;

    [Test]
    procedure SpecialCharacters_05_TestSession()
    begin
        Cell('o1.lrg', '1 [lrd/chr/oo1.lrg]');
        Cell('b1.lrg', '1 [lrd/chr/bb1.lrg]');
        Cell('c1.lrg', '0');
        Cell('chr/*.lrg', '0');
        Cell('lrd/chr/*', '12 [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg]');
        Cell('lrd/chr/*1.lrg', '12 [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg]');
    end;

    [Test]
    procedure SpecialCharacters_06_TestSession()
    begin
        Cell('*1.lrg', '12 [lrd/chr/a1.lrg] [lrd/chr/ä1.lrg] [lrd/chr/b[1.lrg] [lrd/chr/bb1.lrg] [lrd/chr/c%1.lrg] [lrd/chr/cX1.lrg] [lrd/chr/o(1.lrg] [lrd/chr/oo1.lrg] [lrd/chr/p+1.lrg] [lrd/chr/pp1.lrg] [lrd/chr/u_1.lrg] [lrd/chr/uX1.lrg]');
    end;

    [Test]
    procedure Names_InstallEqualsTest()
    var
        Store: Record "ListRes Install Store";
        Matrix: Codeunit "ListRes Matrix";
        Filters: List of [Text];
        Filter: Text;
        Bad: Text;
    begin
        Matrix.InstallFilters(Filters);
        foreach Filter in Filters do begin
            Store.SetRange(Filter, CopyStr(Filter, 1, MaxStrLen(Store.Filter)));
            if not Store.FindFirst() then
                Bad += ' | ' + Filter + ' not stored'
            else
                if Store.Val <> Matrix.Sorted(Filter) then
                    Bad += ' | ' + Filter + ' install ' + Store.Val + ' test ' + Matrix.Sorted(Filter);
        end;
        if Bad <> '' then
            Error('%1', Bad);
    end;
}
