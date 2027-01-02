// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ExtendedWorksheetBlankCellFixtures.al
// Probe: which record a card part of a Worksheet over a temporary host table reads when no row passes its filters, and which filter
//   values that blank record takes (al-runner issue 8230). Cells: the key and PopulateAllFields of the part table, the source of
//   the filter, the filter group of a filter set by code, a Provider, a temporary part table, and a part in the content area.
//   Each test logs the part's OnAfterGetCurrRecord for eight moments: o = open, f = an action that adds three host rows, g =
//   GoToKey(2), t = First, n = Next, then the part rows are deleted (not for filter group 1) and G = GoToKey(3), T = First,
//   N = Next. One log entry: Entry No., Group No., FInt, FCode, FOpt, FBool (T or F), first letter of Other.
//   A test name is <place>_<table>_<source>[_<filter by code>_<filter group>]; the fixtures file explains the letters.
//   The tests of filter group 1, the global group, run last.
// Results on BC 27.5, 28.5 and 29.0 (standalone app).
// BC versions: 27 - 29

namespace AlLanguage.TestPage;

codeunit 93984 "XA HXB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXB Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FB_K_S00()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_VC()
    var
        P: TestPage "XA HXB H FB K VC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_VR()
    var
        P: TestPage "XA HXB H FB K VR";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_LF()
    var
        P: TestPage "XA HXB H FB K LF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,0,2,H2,B,T,i;]t[1,1,1,H1,A,T,r;]n[0,0,2,H2,B,T,i;]G[0,0,1,H1,A,T,i;0,0,2,H2,B,T,i;0,0,3,H3,A,T,i;]T[0,0,1,H1,A,T,i;]N[0,0,2,H2,B,T,i;]');
    end;

    [Test]
    procedure FB_K_LC()
    var
        P: TestPage "XA HXB H FB K LC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_LR()
    var
        P: TestPage "XA HXB H FB K LR";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_PC()
    var
        P: TestPage "XA HXB H FB K PC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_VPS()
    var
        P: TestPage "XA HXB H FB K VPS";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_VPO()
    var
        P: TestPage "XA HXB H FB K VPO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_CPO()
    var
        P: TestPage "XA HXB H FB K CPO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_FP()
    var
        P: TestPage "XA HXB H FB K FP";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,0,2,H2,B,T,i;]t[1,1,1,H1,A,T,r;]n[0,0,2,H2,B,T,i;]G[0,0,1,H1,A,T,i;0,0,2,H2,B,T,i;0,0,3,H3,A,T,i;]T[0,0,1,H1,A,T,i;]N[0,0,2,H2,B,T,i;]');
    end;

    [Test]
    procedure FB_K_VCO()
    var
        P: TestPage "XA HXB H FB K VCO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_VLF()
    var
        P: TestPage "XA HXB H FB K VLF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,2,H2,B,T,i;]f[0,0,0,,Z,T,i;]g[0,0,2,H2,B,T,i;]t[0,0,0,,Z,T,i;]n[0,0,2,H2,B,T,i;]G[0,0,0,,Z,T,i;0,0,2,H2,B,T,i;0,0,0,,Z,T,i;]T[0,0,0,,Z,T,i;]N[0,0,2,H2,B,T,i;]');
    end;

    [Test]
    procedure FB_K_VPX()
    var
        P: TestPage "XA HXB H FB K VPX";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_N_S00()
    var
        P: TestPage "XA HXB H FB N S00";
    begin
        Log.Initialize('', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VC()
    var
        P: TestPage "XA HXB H FB N VC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VR()
    var
        P: TestPage "XA HXB H FB N VR";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_LF()
    var
        P: TestPage "XA HXB H FB N LF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,1,H1,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_LC()
    var
        P: TestPage "XA HXB H FB N LC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_LR()
    var
        P: TestPage "XA HXB H FB N LR";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_PC()
    var
        P: TestPage "XA HXB H FB N PC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VPS()
    var
        P: TestPage "XA HXB H FB N VPS";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VPO()
    var
        P: TestPage "XA HXB H FB N VPO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_CPO()
    var
        P: TestPage "XA HXB H FB N CPO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_FP()
    var
        P: TestPage "XA HXB H FB N FP";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,1,H1,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VCO()
    var
        P: TestPage "XA HXB H FB N VCO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VLF()
    var
        P: TestPage "XA HXB H FB N VLF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_N_VPX()
    var
        P: TestPage "XA HXB H FB N VPX";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_S00()
    var
        P: TestPage "XA HXB H FB A S00";
    begin
        Log.Initialize('', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,2,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_VC()
    var
        P: TestPage "XA HXB H FB A VC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_A_VR()
    var
        P: TestPage "XA HXB H FB A VR";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,2,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_LF()
    var
        P: TestPage "XA HXB H FB A LF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,2,2,H2,B,T,i;]t[1,1,1,H1,A,T,r;]n[0,2,2,H2,B,T,i;]G[0,1,1,H1,A,T,i;0,2,2,H2,B,T,i;0,3,3,H3,A,T,i;]T[0,1,1,H1,A,T,i;]N[0,2,2,H2,B,T,i;]');
    end;

    [Test]
    procedure FB_A_LC()
    var
        P: TestPage "XA HXB H FB A LC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_A_LR()
    var
        P: TestPage "XA HXB H FB A LR";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,2,0,,Z,F,i;]t[1,1,7,K,B,T,r;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_PC()
    var
        P: TestPage "XA HXB H FB A PC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_A_VPS()
    var
        P: TestPage "XA HXB H FB A VPS";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_A_VPO()
    var
        P: TestPage "XA HXB H FB A VPO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,1,0,,Z,F,i;]g[0,2,0,,Z,F,i;]t[0,1,0,,Z,F,i;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_CPO()
    var
        P: TestPage "XA HXB H FB A CPO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_A_FP()
    var
        P: TestPage "XA HXB H FB A FP";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,2,2,H2,B,T,i;]t[1,1,1,H1,A,T,r;]n[0,2,2,H2,B,T,i;]G[0,1,1,H1,A,T,i;0,2,2,H2,B,T,i;0,3,3,H3,A,T,i;]T[0,1,1,H1,A,T,i;]N[0,2,2,H2,B,T,i;]');
    end;

    [Test]
    procedure FB_A_VCO()
    var
        P: TestPage "XA HXB H FB A VCO";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[0,1,0,,Z,F,i;]g[0,2,0,,Z,F,i;]t[0,1,0,,Z,F,i;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_VLF()
    var
        P: TestPage "XA HXB H FB A VLF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,2,H2,B,T,i;]f[0,1,0,,Z,T,i;]g[0,2,2,H2,B,T,i;]t[0,1,0,,Z,T,i;]n[0,2,2,H2,B,T,i;]G[0,1,0,,Z,T,i;0,2,2,H2,B,T,i;0,3,0,,Z,T,i;]T[0,1,0,,Z,T,i;]N[0,2,2,H2,B,T,i;]');
    end;

    [Test]
    procedure FB_A_VPX()
    var
        P: TestPage "XA HXB H FB A VPX";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_SR_0()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SR', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_S00_SR_2()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SR', 2, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[0,0,5,V,A,T,i;0,0,5,V,A,T,i;0,0,5,V,A,T,i;]T[0,0,5,V,A,T,i;]N[0,0,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_SR_3()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SR', 3, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[0,0,5,V,A,T,i;0,0,5,V,A,T,i;0,0,5,V,A,T,i;]T[0,0,5,V,A,T,i;]N[0,0,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_SR_4()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SR', 4, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[0,0,5,V,A,T,i;0,0,5,V,A,T,i;0,0,5,V,A,T,i;]T[0,0,5,V,A,T,i;]N[0,0,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_SR_10()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SR', 10, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[0,0,5,V,A,T,i;0,0,5,V,A,T,i;0,0,5,V,A,T,i;]T[0,0,5,V,A,T,i;]N[0,0,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_A_S00_SR_0()
    var
        P: TestPage "XA HXB H FB A S00";
    begin
        Log.Initialize('SR', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,2,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_S00_SR_2()
    var
        P: TestPage "XA HXB H FB A S00";
    begin
        Log.Initialize('SR', 2, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,2,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,2,5,V,A,T,i;]G[0,1,5,V,A,T,i;0,2,5,V,A,T,i;0,3,5,V,A,T,i;]T[0,1,5,V,A,T,i;]N[0,2,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_A_S00_SR_3()
    var
        P: TestPage "XA HXB H FB A S00";
    begin
        Log.Initialize('SR', 3, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,2,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,2,5,V,A,T,i;]G[0,1,5,V,A,T,i;0,2,5,V,A,T,i;0,3,5,V,A,T,i;]T[0,1,5,V,A,T,i;]N[0,2,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_A_S00_SR_4()
    var
        P: TestPage "XA HXB H FB A S00";
    begin
        Log.Initialize('SR', 4, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,2,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,2,5,V,A,T,i;]G[0,1,5,V,A,T,i;0,2,5,V,A,T,i;0,3,5,V,A,T,i;]T[0,1,5,V,A,T,i;]N[0,2,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_A_S00_SR_10()
    var
        P: TestPage "XA HXB H FB A S00";
    begin
        Log.Initialize('SR', 10, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,2,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,2,5,V,A,T,i;]G[0,1,5,V,A,T,i;0,2,5,V,A,T,i;0,3,5,V,A,T,i;]T[0,1,5,V,A,T,i;]N[0,2,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_K_VC_OTHER_2()
    var
        P: TestPage "XA HXB H FB K VC";
    begin
        Log.Initialize('OTHER', 2, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,F,i;]f[0,0,5,V,A,F,i;]g[0,0,5,V,A,F,i;]t[0,0,5,V,A,F,i;]n[0,0,5,V,A,F,i;]G[0,0,5,V,A,F,i;0,0,5,V,A,F,i;0,0,5,V,A,F,i;]T[0,0,5,V,A,F,i;]N[0,0,5,V,A,F,i;]');
    end;

    [Test]
    procedure FB_K_VC_OTHER_4()
    var
        P: TestPage "XA HXB H FB K VC";
    begin
        Log.Initialize('OTHER', 4, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_LC_OTHER_2()
    var
        P: TestPage "XA HXB H FB K LC";
    begin
        Log.Initialize('OTHER', 2, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,F,i;]f[0,0,0,,Z,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,Z,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_LC_OTHER_4()
    var
        P: TestPage "XA HXB H FB K LC";
    begin
        Log.Initialize('OTHER', 4, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_LF_OTHER_2()
    var
        P: TestPage "XA HXB H FB K LF";
    begin
        Log.Initialize('OTHER', 2, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,F,i;]f[0,0,0,,A,F,i;]g[0,0,0,,Z,F,i;]t[0,0,0,,A,F,i;]n[0,0,0,,Z,F,i;]G[0,0,0,,A,F,i;0,0,0,,Z,F,i;0,0,0,,A,F,i;]T[0,0,0,,A,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_VC_OTHER_2()
    var
        P: TestPage "XA HXB H FB A VC";
    begin
        Log.Initialize('OTHER', 2, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,F,i;]f[0,1,5,V,A,F,i;]g[0,2,5,V,A,F,i;]t[0,1,5,V,A,F,i;]n[0,2,5,V,A,F,i;]G[0,1,5,V,A,F,i;0,2,5,V,A,F,i;0,3,5,V,A,F,i;]T[0,1,5,V,A,F,i;]N[0,2,5,V,A,F,i;]');
    end;

    [Test]
    procedure FB_A_VC_OTHER_4()
    var
        P: TestPage "XA HXB H FB A VC";
    begin
        Log.Initialize('OTHER', 4, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[0,1,0,,Z,F,i;]g[0,2,0,,Z,F,i;]t[0,1,0,,Z,F,i;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_LC_OTHER_2()
    var
        P: TestPage "XA HXB H FB A LC";
    begin
        Log.Initialize('OTHER', 2, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,F,i;]f[0,1,0,,Z,F,i;]g[0,2,0,,Z,F,i;]t[0,1,0,,Z,F,i;]n[0,2,0,,Z,F,i;]G[0,1,0,,Z,F,i;0,2,0,,Z,F,i;0,3,0,,Z,F,i;]T[0,1,0,,Z,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_A_LC_OTHER_4()
    var
        P: TestPage "XA HXB H FB A LC";
    begin
        Log.Initialize('OTHER', 4, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,2,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,2,7,K,B,T,i;]G[0,1,7,K,B,T,i;0,2,7,K,B,T,i;0,3,7,K,B,T,i;]T[0,1,7,K,B,T,i;]N[0,2,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_A_LF_OTHER_2()
    var
        P: TestPage "XA HXB H FB A LF";
    begin
        Log.Initialize('OTHER', 2, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,F,i;]f[0,1,0,,A,F,i;]g[0,2,0,,Z,F,i;]t[0,1,0,,A,F,i;]n[0,2,0,,Z,F,i;]G[0,1,0,,A,F,i;0,2,0,,Z,F,i;0,3,0,,A,F,i;]T[0,1,0,,A,F,i;]N[0,2,0,,Z,F,i;]');
    end;

    [Test]
    procedure FB_K_S00_SF1_2()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SF1', 2, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[0,0,5,V,A,T,i;0,0,5,V,A,T,i;0,0,5,V,A,T,i;]T[0,0,5,V,A,T,i;]N[0,0,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_EQ_2()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('EQ', 2, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[0,0,5,V,A,T,i;0,0,5,V,A,T,i;0,0,5,V,A,T,i;]T[0,0,5,V,A,T,i;]N[0,0,5,V,A,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_RNG_2()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('RNG', 2, 'rng');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,K,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,5,K,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure PROV_K_S00()
    var
        P: TestPage "XA HXB H PROV K S00";
    begin
        Log.Initialize('', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,0,0,,Z,F,i;]G[0,0,0,,Z,F,i;0,0,0,,Z,F,i;0,0,0,,Z,F,i;]T[0,0,0,,Z,F,i;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure PROV_K_VC()
    var
        P: TestPage "XA HXB H PROV K VC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure PROV_K_LF()
    var
        P: TestPage "XA HXB H PROV K LF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,0,2,H2,B,T,i;]t[1,1,1,H1,A,T,r;]n[0,0,2,H2,B,T,i;]G[0,0,1,H1,A,T,i;0,0,2,H2,B,T,i;0,0,3,H3,A,T,i;]T[0,0,1,H1,A,T,i;]N[0,0,2,H2,B,T,i;]');
    end;

    [Test]
    procedure PROV_K_LC()
    var
        P: TestPage "XA HXB H PROV K LC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure PROV_K_PC()
    var
        P: TestPage "XA HXB H PROV K PC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure TEMP_K_S00()
    var
        P: TestPage "XA HXB H TEMP K S00";
    begin
        Log.Initialize('', 0, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,5,V,A,T,r;]g[0,0,0,,Z,F,i;]t[1,1,5,V,A,T,r;]n[0,0,0,,Z,F,i;]G[1,1,5,V,A,T,r;0,0,0,,Z,F,i;3,3,5,V,A,T,r;]T[1,1,5,V,A,T,r;]N[0,0,0,,Z,F,i;]');
    end;

    [Test]
    procedure TEMP_K_VC()
    var
        P: TestPage "XA HXB H TEMP K VC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[1,1,7,K,B,T,r;0,0,7,K,B,T,i;3,3,7,K,B,T,r;]T[1,1,7,K,B,T,r;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure TEMP_K_LF()
    var
        P: TestPage "XA HXB H TEMP K LF";
    begin
        Log.Initialize('', 0, 'row');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,1,H1,A,T,r;]g[0,0,2,H2,B,T,i;]t[1,1,1,H1,A,T,r;]n[0,0,2,H2,B,T,i;]G[1,1,1,H1,A,T,r;0,0,2,H2,B,T,i;3,3,3,H3,A,T,r;]T[1,1,1,H1,A,T,r;]N[0,0,2,H2,B,T,i;]');
    end;

    [Test]
    procedure TEMP_K_LC()
    var
        P: TestPage "XA HXB H TEMP K LC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,0,,Z,F,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[1,1,7,K,B,T,r;0,0,7,K,B,T,i;3,3,7,K,B,T,r;]T[1,1,7,K,B,T,r;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure TEMP_K_PC()
    var
        P: TestPage "XA HXB H TEMP K PC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;]G[1,1,7,K,B,T,r;0,0,7,K,B,T,i;3,3,7,K,B,T,r;]T[1,1,7,K,B,T,r;]N[0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure CONT_K_VC()
    var
        P: TestPage "XA HXB H CONT K VC";
    begin
        Log.Initialize('', 0, 'same');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        Log.ClearRows();
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,7,K,B,T,i;0,0,7,K,B,T,i;]f[1,1,7,K,B,T,r;]g[0,0,7,K,B,T,i;0,0,7,K,B,T,i;]t[1,1,7,K,B,T,r;]n[0,0,7,K,B,T,i;0,0,7,K,B,T,i;]G[0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;0,0,7,K,B,T,i;]T[0,0,7,K,B,T,i;0,0,7,K,B,T,i;]N[0,0,7,K,B,T,i;0,0,7,K,B,T,i;]');
    end;

    [Test]
    procedure FB_K_S00_SR_1()
    var
        P: TestPage "XA HXB H FB K S00";
    begin
        Log.Initialize('SR', 1, 'code');
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,0,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,0,5,V,A,T,i;]G[1,1,5,V,A,T,r;0,0,5,V,A,T,i;3,3,5,V,A,T,r;]T[1,1,5,V,A,T,r;]N[0,0,5,V,A,T,i;]');
    end;

    local procedure Check(Expected: Text)
    begin
        Observer.Observe('log', Log.Taken());
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;
}

// A filter that a part sets in filter group 1 stays on its table for the rest of the session. A later test of the same
// codeunit would run its setup under that filter, so the second group 1 cell has its own test codeunit, log and pages.
codeunit 93998 "XA HXB Group One Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXB Log A";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FB_A_S00_SR_1()
    var
        P: TestPage "XA HXB H FB A S00 SR1";
    begin
        Log.Initialize(1);
        P.OpenEdit();
        Log.Mark('o');
        P.Fill.Invoke();
        Log.Mark('f');
        P.GoToKey(2);
        Log.Mark('g');
        P.First();
        Log.Mark('t');
        P.Next();
        Log.Mark('n');
        P.GoToKey(3);
        Log.Mark('G');
        P.First();
        Log.Mark('T');
        P.Next();
        Log.Mark('N');
        Check('o[0,0,5,V,A,T,i;]f[1,1,5,V,A,T,r;]g[0,2,5,V,A,T,i;]t[1,1,5,V,A,T,r;]n[0,2,5,V,A,T,i;]G[1,1,5,V,A,T,r;0,2,5,V,A,T,i;3,3,5,V,A,T,r;]T[1,1,5,V,A,T,r;]N[0,2,5,V,A,T,i;]');
    end;

    local procedure Check(Expected: Text)
    begin
        Observer.Observe('log', Log.Taken());
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;
}
