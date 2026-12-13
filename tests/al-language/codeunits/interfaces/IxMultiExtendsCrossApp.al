// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); interfaces "LT IXF RootA" to "LT IXF RootF", "LT IXF ListAB", "LT IXF ChainAB",
//   "LT IXF RootDef", codeunit "LT IXF Impl ListAB" (61060) and enum "LT IXF Kind" (61061) of the internals fixture app
//   (tests/al-language-internals-fixture/LTIXFCrossAppList.al); self-contained objects 93572-93579, 93593-93596, test codeunits 93598, 93599
// Facts: al-runner issue 9946: interface families that extend a list of interfaces and span two apps (the internals fixture app is a
//   dependency of this app). Every cell calls the members through the list, assigns the list to each base and calls through each base:
//   - TwoRootsOfOtherApp: `X2 extends RootA, RootB`, both roots in the other app. A variable of one root `is` the other root (Yes).
//   - OneRootUnderTwoLists: `XC1 extends RootC, L1` and `XC2 extends RootC, L2` (one root of the other app under two local lists),
//     one codeunit per list: a RootC variable `is` only its own list. _OneCodeunit: one codeunit implements both lists; RootC `is`
//     the other list (Yes) and `as` reaches it.
//   - LocalInterfaceBelowList: `XD extends RootD, L3`, `XD2 extends XD`, calls through XD2, XD, RootD, L3.
//   - LocalBaseIsList: `LL extends L4, L5`, `XE extends RootE, LL`; assignment from LL to L4.
//   - ChainOfOtherApp_LocalCodeunit / ListOfOtherApp_LocalCodeunit: a chain (`ChainAB extends ListAB`) and a list (`ListAB extends
//     RootA, RootB`) declared in the other app, implemented by a codeunit of this app.
//   - LocalExtendsListOfOtherApp: `YL extends ListAB` (a local interface with one base, a list of the other app).
//   - OneRootOfOtherApp_OneBase: `Z1 extends RootF` (one base of the other app, no list).
//   - ListOfOtherApp_CodeunitOfOtherApp / _EnumOfOtherApp: the list of the other app implemented by a codeunit and an enum of the
//     other app, used from this app; the enum held by the list variable assigned to each root.
//   - BC 29 only (default interface members need runtime 18.0): a root of the other app with a default member under a local list,
//     the member overridden (calls through the list and the root) or omitted (call through the root returns the default); a list
//     with a default member of its own over a root of the other app (omitted; called through the list).
//   NOT a test, because it breaks the test: the default member of the root of the other app, omitted by the codeunit and called
//   through a variable of the LIST, raises "Unexpected CLR exception" ("C# compilation has failed for the application object
//   Interface_...") on BC 29.0, the same crash IxMultiExtendsDefaults.al describes for a family in one app.
//   Compile-time halves (must-not-compile cases 3922 to 3925, with the internals fixture app): a codeunit that lacks the member of a
//   root of the other app; a local base and a root of the other app that declare the same member; a list that declares a member of
//   a root of the other app again; assignment from a root of the other app to its list and to the other root.
//   Not measured, so a runner must refuse these shapes: a default member in a list or chain declared in the other app; a codeunit of
//   the other app that implements a list of this app (the fixture app cannot see this app); the two apps published side by side
//   without a dependency (a family cannot span them then); a Variant, Dictionary or List of these interfaces.
// Probe: values measured on BC 27.5, 28.5 and 29.0 (identical on all three), first in a standalone app pair (dependency app plus
//   test app), then in this app.
// BC versions: 27, 28, 29
interface "LT IXC L1"
{
    procedure L1(): Text;
}

interface "LT IXC L2"
{
    procedure L2(): Text;
}

interface "LT IXC L3"
{
    procedure L3(): Text;
}

interface "LT IXC L4"
{
    procedure L4(): Text;
}

interface "LT IXC L5"
{
    procedure L5(): Text;
}

interface "LT IXC X2" extends "LT IXF RootA", "LT IXF RootB"
{
    procedure X2(): Text;
}

interface "LT IXC XC1" extends "LT IXF RootC", "LT IXC L1"
{
    procedure XC1(): Text;
}

interface "LT IXC XC2" extends "LT IXF RootC", "LT IXC L2"
{
    procedure XC2(): Text;
}

interface "LT IXC XD" extends "LT IXF RootD", "LT IXC L3"
{
    procedure XD(): Text;
}

interface "LT IXC XD2" extends "LT IXC XD"
{
    procedure XD2(): Text;
}

interface "LT IXC LL" extends "LT IXC L4", "LT IXC L5"
{
    procedure LL(): Text;
}

interface "LT IXC XE" extends "LT IXF RootE", "LT IXC LL"
{
    procedure XE(): Text;
}

interface "LT IXC YL" extends "LT IXF ListAB"
{
    procedure YL(): Text;
}

interface "LT IXC Z1" extends "LT IXF RootF"
{
    procedure Z1(): Text;
}

codeunit 93572 "LT IXC Impl X2" implements "LT IXC X2"
{
    procedure RootA(): Text
    begin
        exit('a');
    end;

    procedure RootB(): Text
    begin
        exit('b');
    end;

    procedure X2(): Text
    begin
        exit('x2');
    end;
}

codeunit 93573 "LT IXC Impl XC1" implements "LT IXC XC1"
{
    procedure RootC(): Text
    begin
        exit('c via xc1');
    end;

    procedure L1(): Text
    begin
        exit('l1');
    end;

    procedure XC1(): Text
    begin
        exit('xc1');
    end;
}

codeunit 93574 "LT IXC Impl XC2" implements "LT IXC XC2"
{
    procedure RootC(): Text
    begin
        exit('c via xc2');
    end;

    procedure L2(): Text
    begin
        exit('l2');
    end;

    procedure XC2(): Text
    begin
        exit('xc2');
    end;
}

codeunit 93596 "LT IXC Impl XC12" implements "LT IXC XC1", "LT IXC XC2"
{
    procedure RootC(): Text
    begin
        exit('c both');
    end;

    procedure L1(): Text
    begin
        exit('l1 both');
    end;

    procedure L2(): Text
    begin
        exit('l2 both');
    end;

    procedure XC1(): Text
    begin
        exit('xc1 both');
    end;

    procedure XC2(): Text
    begin
        exit('xc2 both');
    end;
}

codeunit 93575 "LT IXC Impl XD2" implements "LT IXC XD2"
{
    procedure RootD(): Text
    begin
        exit('d');
    end;

    procedure L3(): Text
    begin
        exit('l3');
    end;

    procedure XD(): Text
    begin
        exit('xd');
    end;

    procedure XD2(): Text
    begin
        exit('xd2');
    end;
}

codeunit 93576 "LT IXC Impl XE" implements "LT IXC XE"
{
    procedure RootE(): Text
    begin
        exit('e');
    end;

    procedure L4(): Text
    begin
        exit('l4');
    end;

    procedure L5(): Text
    begin
        exit('l5');
    end;

    procedure LL(): Text
    begin
        exit('ll');
    end;

    procedure XE(): Text
    begin
        exit('xe');
    end;
}

codeunit 93577 "LT IXC Impl Chain" implements "LT IXF ChainAB"
{
    procedure RootA(): Text
    begin
        exit('chain a');
    end;

    procedure RootB(): Text
    begin
        exit('chain b');
    end;

    procedure ListAB(): Text
    begin
        exit('chain list');
    end;

    procedure ChainAB(): Text
    begin
        exit('chain');
    end;
}

codeunit 93578 "LT IXC Impl YL" implements "LT IXC YL"
{
    procedure RootA(): Text
    begin
        exit('yl a');
    end;

    procedure RootB(): Text
    begin
        exit('yl b');
    end;

    procedure ListAB(): Text
    begin
        exit('yl list');
    end;

    procedure YL(): Text
    begin
        exit('yl');
    end;
}

codeunit 93579 "LT IXC Impl Z1" implements "LT IXC Z1"
{
    procedure RootF(): Text
    begin
        exit('f');
    end;

    procedure Z1(): Text
    begin
        exit('z1');
    end;
}

codeunit 93599 "LT IX CrossApp Test"
{
    Subtype = Test;

    [Test]
    procedure TwoRootsOfOtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl X2";
        X: Interface "LT IXC X2";
        A: Interface "LT IXF RootA";
        B: Interface "LT IXF RootB";
    begin
        X := Impl;
        Observer.Observe('list own', X.X2());
        Observer.Observe('list root a', X.RootA());
        Observer.Observe('list root b', X.RootB());
        A := X;
        B := X;
        Observer.Observe('base a', A.RootA());
        Observer.Observe('base b', B.RootB());
        Observer.Observe('base a is list', Format(A is "LT IXC X2"));
        Observer.Observe('base b is list', Format(B is "LT IXC X2"));
        Observer.Observe('base a is root b', Format(A is "LT IXF RootB"));
        Observer.Expect('list own', 'x2');
        Observer.Expect('list root a', 'a');
        Observer.Expect('list root b', 'b');
        Observer.Expect('base a', 'a');
        Observer.Expect('base b', 'b');
        Observer.Expect('base a is list', 'Yes');
        Observer.Expect('base b is list', 'Yes');
        Observer.Expect('base a is root b', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneRootUnderTwoLists()
    var
        Observer: Codeunit "Probe Observer";
        Impl1: Codeunit "LT IXC Impl XC1";
        Impl2: Codeunit "LT IXC Impl XC2";
        X1: Interface "LT IXC XC1";
        X2: Interface "LT IXC XC2";
        C1: Interface "LT IXF RootC";
        C2: Interface "LT IXF RootC";
        L1: Interface "LT IXC L1";
        L2: Interface "LT IXC L2";
    begin
        X1 := Impl1;
        X2 := Impl2;
        Observer.Observe('xc1 own', X1.XC1());
        Observer.Observe('xc1 root c', X1.RootC());
        Observer.Observe('xc1 l1', X1.L1());
        Observer.Observe('xc2 own', X2.XC2());
        Observer.Observe('xc2 root c', X2.RootC());
        Observer.Observe('xc2 l2', X2.L2());
        C1 := X1;
        C2 := X2;
        L1 := X1;
        L2 := X2;
        Observer.Observe('root c from xc1', C1.RootC());
        Observer.Observe('root c from xc2', C2.RootC());
        Observer.Observe('l1 from xc1', L1.L1());
        Observer.Observe('l2 from xc2', L2.L2());
        Observer.Observe('root c from xc1 is xc1', Format(C1 is "LT IXC XC1"));
        Observer.Observe('root c from xc1 is xc2', Format(C1 is "LT IXC XC2"));
        Observer.Observe('root c from xc2 is xc2', Format(C2 is "LT IXC XC2"));
        Observer.Observe('root c from xc2 is xc1', Format(C2 is "LT IXC XC1"));
        Observer.Expect('xc1 own', 'xc1');
        Observer.Expect('xc1 root c', 'c via xc1');
        Observer.Expect('xc1 l1', 'l1');
        Observer.Expect('xc2 own', 'xc2');
        Observer.Expect('xc2 root c', 'c via xc2');
        Observer.Expect('xc2 l2', 'l2');
        Observer.Expect('root c from xc1', 'c via xc1');
        Observer.Expect('root c from xc2', 'c via xc2');
        Observer.Expect('l1 from xc1', 'l1');
        Observer.Expect('l2 from xc2', 'l2');
        Observer.Expect('root c from xc1 is xc1', 'Yes');
        Observer.Expect('root c from xc1 is xc2', 'No');
        Observer.Expect('root c from xc2 is xc2', 'Yes');
        Observer.Expect('root c from xc2 is xc1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OneRootUnderTwoLists_OneCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl XC12";
        X1: Interface "LT IXC XC1";
        X2: Interface "LT IXC XC2";
        C: Interface "LT IXF RootC";
    begin
        X1 := Impl;
        Observer.Observe('xc1 own', X1.XC1());
        Observer.Observe('xc1 root c', X1.RootC());
        Observer.Observe('xc1 l1', X1.L1());
        C := X1;
        Observer.Observe('root c from xc1', C.RootC());
        Observer.Observe('root c is xc2', Format(C is "LT IXC XC2"));
        X2 := C as "LT IXC XC2";
        Observer.Observe('xc2 via as', X2.XC2());
        Observer.Observe('xc2 l2 via as', X2.L2());
        Observer.Observe('xc2 root c via as', X2.RootC());
        Observer.Expect('xc1 own', 'xc1 both');
        Observer.Expect('xc1 root c', 'c both');
        Observer.Expect('xc1 l1', 'l1 both');
        Observer.Expect('root c from xc1', 'c both');
        Observer.Expect('root c is xc2', 'Yes');
        Observer.Expect('xc2 via as', 'xc2 both');
        Observer.Expect('xc2 l2 via as', 'l2 both');
        Observer.Expect('xc2 root c via as', 'c both');
        Observer.Verify();
    end;

    [Test]
    procedure LocalInterfaceBelowList()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl XD2";
        X2: Interface "LT IXC XD2";
        X: Interface "LT IXC XD";
        D: Interface "LT IXF RootD";
        L3: Interface "LT IXC L3";
    begin
        X2 := Impl;
        Observer.Observe('xd2 own', X2.XD2());
        Observer.Observe('xd2 list member', X2.XD());
        Observer.Observe('xd2 root d', X2.RootD());
        Observer.Observe('xd2 l3', X2.L3());
        X := X2;
        D := X2;
        L3 := X2;
        Observer.Observe('list xd', X.XD());
        Observer.Observe('list root d', X.RootD());
        Observer.Observe('list l3', X.L3());
        Observer.Observe('root d', D.RootD());
        Observer.Observe('l3', L3.L3());
        D := X;
        Observer.Observe('root d from list', D.RootD());
        Observer.Observe('root d is xd2', Format(D is "LT IXC XD2"));
        Observer.Observe('l3 is xd', Format(L3 is "LT IXC XD"));
        Observer.Expect('xd2 own', 'xd2');
        Observer.Expect('xd2 list member', 'xd');
        Observer.Expect('xd2 root d', 'd');
        Observer.Expect('xd2 l3', 'l3');
        Observer.Expect('list xd', 'xd');
        Observer.Expect('list root d', 'd');
        Observer.Expect('list l3', 'l3');
        Observer.Expect('root d', 'd');
        Observer.Expect('l3', 'l3');
        Observer.Expect('root d from list', 'd');
        Observer.Expect('root d is xd2', 'Yes');
        Observer.Expect('l3 is xd', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LocalBaseIsList()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl XE";
        X: Interface "LT IXC XE";
        E: Interface "LT IXF RootE";
        LL: Interface "LT IXC LL";
        L4: Interface "LT IXC L4";
        L5: Interface "LT IXC L5";
    begin
        X := Impl;
        Observer.Observe('xe own', X.XE());
        Observer.Observe('xe root e', X.RootE());
        Observer.Observe('xe ll', X.LL());
        Observer.Observe('xe l4', X.L4());
        Observer.Observe('xe l5', X.L5());
        E := X;
        LL := X;
        L4 := X;
        L5 := X;
        Observer.Observe('root e', E.RootE());
        Observer.Observe('ll', LL.LL());
        Observer.Observe('ll l4', LL.L4());
        Observer.Observe('ll l5', LL.L5());
        Observer.Observe('l4', L4.L4());
        Observer.Observe('l5', L5.L5());
        L4 := LL;
        Observer.Observe('l4 from ll', L4.L4());
        Observer.Observe('root e is xe', Format(E is "LT IXC XE"));
        Observer.Observe('l5 is root e', Format(L5 is "LT IXF RootE"));
        Observer.Expect('xe own', 'xe');
        Observer.Expect('xe root e', 'e');
        Observer.Expect('xe ll', 'll');
        Observer.Expect('xe l4', 'l4');
        Observer.Expect('xe l5', 'l5');
        Observer.Expect('root e', 'e');
        Observer.Expect('ll', 'll');
        Observer.Expect('ll l4', 'l4');
        Observer.Expect('ll l5', 'l5');
        Observer.Expect('l4', 'l4');
        Observer.Expect('l5', 'l5');
        Observer.Expect('l4 from ll', 'l4');
        Observer.Expect('root e is xe', 'Yes');
        Observer.Expect('l5 is root e', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ChainOfOtherApp_LocalCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl Chain";
        Chain: Interface "LT IXF ChainAB";
        List: Interface "LT IXF ListAB";
        A: Interface "LT IXF RootA";
        B: Interface "LT IXF RootB";
    begin
        Chain := Impl;
        Observer.Observe('chain own', Chain.ChainAB());
        Observer.Observe('chain list', Chain.ListAB());
        Observer.Observe('chain root a', Chain.RootA());
        Observer.Observe('chain root b', Chain.RootB());
        List := Chain;
        A := Chain;
        B := List;
        Observer.Observe('list', List.ListAB());
        Observer.Observe('list root a', List.RootA());
        Observer.Observe('root a', A.RootA());
        Observer.Observe('root b from list', B.RootB());
        Observer.Observe('root b is chain', Format(B is "LT IXF ChainAB"));
        Observer.Expect('chain own', 'chain');
        Observer.Expect('chain list', 'chain list');
        Observer.Expect('chain root a', 'chain a');
        Observer.Expect('chain root b', 'chain b');
        Observer.Expect('list', 'chain list');
        Observer.Expect('list root a', 'chain a');
        Observer.Expect('root a', 'chain a');
        Observer.Expect('root b from list', 'chain b');
        Observer.Expect('root b is chain', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ListOfOtherApp_LocalCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl YL";
        List: Interface "LT IXF ListAB";
        A: Interface "LT IXF RootA";
        B: Interface "LT IXF RootB";
    begin
        List := Impl;
        Observer.Observe('list', List.ListAB());
        Observer.Observe('list root a', List.RootA());
        Observer.Observe('list root b', List.RootB());
        A := List;
        B := List;
        Observer.Observe('root a', A.RootA());
        Observer.Observe('root b', B.RootB());
        Observer.Observe('root a is list', Format(A is "LT IXF ListAB"));
        Observer.Expect('list', 'yl list');
        Observer.Expect('list root a', 'yl a');
        Observer.Expect('list root b', 'yl b');
        Observer.Expect('root a', 'yl a');
        Observer.Expect('root b', 'yl b');
        Observer.Expect('root a is list', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LocalExtendsListOfOtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl YL";
        Y: Interface "LT IXC YL";
        List: Interface "LT IXF ListAB";
        A: Interface "LT IXF RootA";
        B: Interface "LT IXF RootB";
    begin
        Y := Impl;
        Observer.Observe('yl own', Y.YL());
        Observer.Observe('yl list', Y.ListAB());
        Observer.Observe('yl root a', Y.RootA());
        Observer.Observe('yl root b', Y.RootB());
        List := Y;
        A := Y;
        B := Y;
        Observer.Observe('list', List.ListAB());
        Observer.Observe('root a', A.RootA());
        Observer.Observe('root b', B.RootB());
        Observer.Observe('list is yl', Format(List is "LT IXC YL"));
        Observer.Observe('root b is yl', Format(B is "LT IXC YL"));
        Observer.Expect('yl own', 'yl');
        Observer.Expect('yl list', 'yl list');
        Observer.Expect('yl root a', 'yl a');
        Observer.Expect('yl root b', 'yl b');
        Observer.Expect('list', 'yl list');
        Observer.Expect('root a', 'yl a');
        Observer.Expect('root b', 'yl b');
        Observer.Expect('list is yl', 'Yes');
        Observer.Expect('root b is yl', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneRootOfOtherApp_OneBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl Z1";
        Z: Interface "LT IXC Z1";
        F: Interface "LT IXF RootF";
    begin
        Z := Impl;
        Observer.Observe('z1 own', Z.Z1());
        Observer.Observe('z1 root f', Z.RootF());
        F := Z;
        Observer.Observe('root f', F.RootF());
        Observer.Observe('root f is z1', Format(F is "LT IXC Z1"));
        Observer.Expect('z1 own', 'z1');
        Observer.Expect('z1 root f', 'f');
        Observer.Expect('root f', 'f');
        Observer.Expect('root f is z1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ListOfOtherApp_CodeunitOfOtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXF Impl ListAB";
        List: Interface "LT IXF ListAB";
        A: Interface "LT IXF RootA";
        B: Interface "LT IXF RootB";
    begin
        List := Impl;
        Observer.Observe('list', List.ListAB());
        Observer.Observe('list root a', List.RootA());
        Observer.Observe('list root b', List.RootB());
        A := List;
        B := List;
        Observer.Observe('root a', A.RootA());
        Observer.Observe('root b', B.RootB());
        Observer.Observe('root a is list', Format(A is "LT IXF ListAB"));
        Observer.Expect('list', 'fixture list');
        Observer.Expect('list root a', 'fixture a');
        Observer.Expect('list root b', 'fixture b');
        Observer.Expect('root a', 'fixture a');
        Observer.Expect('root b', 'fixture b');
        Observer.Expect('root a is list', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ListOfOtherApp_EnumOfOtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT IXF Kind";
        List: Interface "LT IXF ListAB";
        A: Interface "LT IXF RootA";
        B: Interface "LT IXF RootB";
    begin
        Kind := Kind::Plain;
        List := Kind;
        Observer.Observe('list', List.ListAB());
        Observer.Observe('list root a', List.RootA());
        Observer.Observe('list root b', List.RootB());
        A := List;
        B := List;
        Observer.Observe('root a', A.RootA());
        Observer.Observe('root b', B.RootB());
        Observer.Expect('list', 'fixture list');
        Observer.Expect('list root a', 'fixture a');
        Observer.Expect('list root b', 'fixture b');
        Observer.Expect('root a', 'fixture a');
        Observer.Expect('root b', 'fixture b');
        Observer.Verify();
    end;
}
#if BC29PLUS

interface "LT IXC XDef" extends "LT IXF RootDef", "LT IXC L1"
{
    procedure XDef(): Text;
}

interface "LT IXC XOwnDef" extends "LT IXF RootF", "LT IXC L2"
{
    procedure Req(): Text;

    procedure OwnDef(): Text
    begin
        exit('own default');
    end;
}

codeunit 93593 "LT IXC Impl DefOver" implements "LT IXC XDef"
{
    procedure Req(): Text
    begin
        exit('req');
    end;

    procedure Def(): Text
    begin
        exit('overridden');
    end;

    procedure L1(): Text
    begin
        exit('l1');
    end;

    procedure XDef(): Text
    begin
        exit('xdef');
    end;
}

codeunit 93594 "LT IXC Impl DefOmit" implements "LT IXC XDef"
{
    procedure Req(): Text
    begin
        exit('req');
    end;

    procedure L1(): Text
    begin
        exit('l1');
    end;

    procedure XDef(): Text
    begin
        exit('xdef');
    end;
}

codeunit 93595 "LT IXC Impl OwnDef" implements "LT IXC XOwnDef"
{
    procedure RootF(): Text
    begin
        exit('f');
    end;

    procedure L2(): Text
    begin
        exit('l2');
    end;

    procedure Req(): Text
    begin
        exit('req');
    end;
}

codeunit 93598 "LT IX CrossApp Default Test"
{
    Subtype = Test;

    [Test]
    procedure DefaultInRootOfOtherApp_Overridden()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl DefOver";
        X: Interface "LT IXC XDef";
        R: Interface "LT IXF RootDef";
        L: Interface "LT IXC L1";
    begin
        X := Impl;
        Observer.Observe('list own', X.XDef());
        Observer.Observe('list req', X.Req());
        Observer.Observe('list def', X.Def());
        Observer.Observe('list l1', X.L1());
        R := X;
        L := X;
        Observer.Observe('root req', R.Req());
        Observer.Observe('root def', R.Def());
        Observer.Observe('l1', L.L1());
        Observer.Expect('list own', 'xdef');
        Observer.Expect('list req', 'req');
        Observer.Expect('list def', 'overridden');
        Observer.Expect('list l1', 'l1');
        Observer.Expect('root req', 'req');
        Observer.Expect('root def', 'overridden');
        Observer.Expect('l1', 'l1');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultInRootOfOtherApp_Omitted_ViaBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl DefOmit";
        X: Interface "LT IXC XDef";
        R: Interface "LT IXF RootDef";
        L: Interface "LT IXC L1";
    begin
        X := Impl;
        Observer.Observe('list own', X.XDef());
        Observer.Observe('list req', X.Req());
        Observer.Observe('list l1', X.L1());
        R := X;
        L := X;
        Observer.Observe('root req', R.Req());
        Observer.Observe('root def', R.Def());
        Observer.Observe('l1', L.L1());
        Observer.Expect('list own', 'xdef');
        Observer.Expect('list req', 'req');
        Observer.Expect('list l1', 'l1');
        Observer.Expect('root req', 'req');
        Observer.Expect('root def', 'fixture default');
        Observer.Expect('l1', 'l1');
        Observer.Verify();
    end;

    [Test]
    procedure OwnDefault_RootOfOtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IXC Impl OwnDef";
        X: Interface "LT IXC XOwnDef";
        F: Interface "LT IXF RootF";
        L: Interface "LT IXC L2";
    begin
        X := Impl;
        Observer.Observe('list own default', X.OwnDef());
        Observer.Observe('list req', X.Req());
        Observer.Observe('list root f', X.RootF());
        Observer.Observe('list l2', X.L2());
        F := X;
        L := X;
        Observer.Observe('root f', F.RootF());
        Observer.Observe('l2', L.L2());
        Observer.Observe('root f is list', Format(F is "LT IXC XOwnDef"));
        Observer.Expect('list own default', 'own default');
        Observer.Expect('list req', 'req');
        Observer.Expect('list root f', 'f');
        Observer.Expect('list l2', 'l2');
        Observer.Expect('root f', 'f');
        Observer.Expect('l2', 'l2');
        Observer.Expect('root f is list', 'Yes');
        Observer.Verify();
    end;
}

#endif
