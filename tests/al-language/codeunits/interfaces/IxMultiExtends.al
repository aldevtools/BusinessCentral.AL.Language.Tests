// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); IALTCrossCompute (internals fixture app); self-contained objects 93550-93559
// Facts: al-runner issue 9865: an interface that extends more than one interface (`interface X extends A, B, C`). Calls of the
//   members of every base through the derived interface; assignment, `is` and `as` between the derived interface and each base;
//   three bases; a diamond (two bases that share a base); a base that is itself a derived interface; two bases that declare
//   overloads of one name; an interface as parameter, return value and List item; an enum that implements the
//   derived interface; a base from another app. Compile-time halves: must-not-compile cases for a missing member of a base, a
//   repeated base, a cycle, a base that is no interface, and the assignments between unrelated interfaces.
// Probe: values observed on a local BC 29.0 tier; 27.5 and 28.5 checked by the corpus CI.
// BC versions: 27, 28, 29
interface "LT IX IFirst"
{
    procedure First(): Text;
}

interface "LT IX ISecond"
{
    procedure Second(): Text;
}

interface "LT IX IThird"
{
    procedure Third(): Text;
}

interface "LT IX IBoth" extends "LT IX IFirst", "LT IX ISecond"
{
    procedure Both(): Text;
}

interface "LT IX IAll" extends "LT IX IFirst", "LT IX ISecond", "LT IX IThird"
{
}

interface "LT IX IChain" extends "LT IX IBoth"
{
    procedure Chain(): Text;
}

interface "LT IX IDiaTop"
{
    procedure Top(): Text;
}

interface "LT IX IDiaLeft" extends "LT IX IDiaTop"
{
    procedure Left(): Text;
}

interface "LT IX IDiaRight" extends "LT IX IDiaTop"
{
    procedure Right(): Text;
}

interface "LT IX IDiaBottom" extends "LT IX IDiaLeft", "LT IX IDiaRight"
{
    procedure Bottom(): Text;
}

interface "LT IX IOverA"
{
    procedure Over(A: Integer): Text;
}

interface "LT IX IOverB"
{
    procedure Over(A: Text): Text;
}

interface "LT IX IOverAB" extends "LT IX IOverA", "LT IX IOverB"
{
}

interface "LT IX IXApp" extends IALTCrossCompute, "LT IX ISecond"
{
    procedure Own(): Text;
}

codeunit 93551 "LT IX Impl Both" implements "LT IX IBoth"
{
    procedure First(): Text
    begin
        exit('first');
    end;

    procedure Second(): Text
    begin
        exit('second');
    end;

    procedure Both(): Text
    begin
        exit('both');
    end;
}

codeunit 93552 "LT IX Impl All" implements "LT IX IAll"
{
    procedure First(): Text
    begin
        exit('first');
    end;

    procedure Second(): Text
    begin
        exit('second');
    end;

    procedure Third(): Text
    begin
        exit('third');
    end;
}

codeunit 93553 "LT IX Impl First Only" implements "LT IX IFirst"
{
    procedure First(): Text
    begin
        exit('first-only');
    end;
}

codeunit 93554 "LT IX Impl Chain" implements "LT IX IChain"
{
    procedure First(): Text
    begin
        exit('first');
    end;

    procedure Second(): Text
    begin
        exit('second');
    end;

    procedure Both(): Text
    begin
        exit('both');
    end;

    procedure Chain(): Text
    begin
        exit('chain');
    end;
}

codeunit 93555 "LT IX Impl Dia" implements "LT IX IDiaBottom"
{
    procedure Top(): Text
    begin
        exit('top');
    end;

    procedure Left(): Text
    begin
        exit('left');
    end;

    procedure Right(): Text
    begin
        exit('right');
    end;

    procedure Bottom(): Text
    begin
        exit('bottom');
    end;
}

codeunit 93557 "LT IX Impl Over" implements "LT IX IOverAB"
{
    procedure Over(A: Integer): Text
    begin
        exit('int ' + Format(A));
    end;

    procedure Over(A: Text): Text
    begin
        exit('text ' + A);
    end;
}

codeunit 93558 "LT IX Impl XApp" implements "LT IX IXApp"
{
    procedure Evaluate(X: Integer): Integer
    begin
        exit(X * 5);
    end;

    procedure Second(): Text
    begin
        exit('second');
    end;

    procedure Own(): Text
    begin
        exit('own');
    end;
}

enum 93550 "LT IX Kind" implements "LT IX IBoth"
{
    Extensible = false;

    value(0; Plain)
    {
        Implementation = "LT IX IBoth" = "LT IX Impl Both";
    }
}

codeunit 93559 "LT IX Multi Extends"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Derived_CallsEveryBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both";
        B: Interface "LT IX IBoth";
    begin
        B := Impl;
        Observer.Expect('first', B.First());
        Observer.Expect('second', B.Second());
        Observer.Expect('both', B.Both());
        Observer.Verify();
    end;

    [Test]
    procedure Derived_AssignedToEachBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both";
        B: Interface "LT IX IBoth";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
    begin
        B := Impl;
        F := B;
        S := B;
        Observer.Expect('first', F.First());
        Observer.Expect('second', S.Second());
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_AssignedToBaseOfItsInterface()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
    begin
        F := Impl;
        S := Impl;
        Observer.Expect('first', F.First());
        Observer.Expect('second', S.Second());
        Observer.Verify();
    end;

    [Test]
    procedure IsAndAs_BetweenDerivedAndBases()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both";
        B: Interface "LT IX IBoth";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
        Back: Interface "LT IX IBoth";
    begin
        B := Impl;
        Observer.Expect('derived is first', Format(B is "LT IX IFirst"));
        Observer.Expect('derived is second', Format(B is "LT IX ISecond"));
        Observer.Expect('derived is derived', Format(B is "LT IX IBoth"));
        F := B;
        Observer.Expect('first is derived', Format(F is "LT IX IBoth"));
        Observer.Expect('first is second', Format(F is "LT IX ISecond"));
        S := F as "LT IX ISecond";
        Observer.Expect('second via as', S.Second());
        Back := F as "LT IX IBoth";
        Observer.Expect('derived via as', Back.Both());
        Observer.Verify();
    end;

    [Test]
    procedure IsAndAs_FromImplementationOfOneBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl First Only";
        F: Interface "LT IX IFirst";
    begin
        F := Impl;
        Observer.Expect('first is first', Format(F is "LT IX IFirst"));
        Observer.Expect('first is second', Format(F is "LT IX ISecond"));
        Observer.Expect('first is derived', Format(F is "LT IX IBoth"));
        Observer.Verify();
    end;

    [Test]
    procedure As_ToDerivedFromImplementationOfOneBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl First Only";
        F: Interface "LT IX IFirst";
        B: Interface "LT IX IBoth";
    begin
        F := Impl;
        asserterror B := F as "LT IX IBoth";
        Observer.ObserveError('as derived');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeBases_CallAndAssign()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl All";
        A: Interface "LT IX IAll";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
        T: Interface "LT IX IThird";
    begin
        A := Impl;
        Observer.Expect('first', A.First());
        Observer.Expect('second', A.Second());
        Observer.Expect('third', A.Third());
        F := A;
        S := A;
        T := A;
        Observer.Expect('first via base', F.First());
        Observer.Expect('second via base', S.Second());
        Observer.Expect('third via base', T.Third());
        Observer.Expect('third is all', Format(T is "LT IX IAll"));
        Observer.Expect('third is first', Format(T is "LT IX IFirst"));
        Observer.Verify();
    end;

    [Test]
    procedure BaseThatIsItselfDerived()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Chain";
        C: Interface "LT IX IChain";
        B: Interface "LT IX IBoth";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
    begin
        C := Impl;
        Observer.Expect('first', C.First());
        Observer.Expect('second', C.Second());
        Observer.Expect('both', C.Both());
        Observer.Expect('chain', C.Chain());
        B := C;
        F := C;
        S := C;
        Observer.Expect('both via base', B.Both());
        Observer.Expect('first via base', F.First());
        Observer.Expect('second via base', S.Second());
        Observer.Expect('second is chain', Format(S is "LT IX IChain"));
        Observer.Verify();
    end;

    [Test]
    procedure Diamond_CallAndAssign()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Dia";
        Bottom: Interface "LT IX IDiaBottom";
        Left: Interface "LT IX IDiaLeft";
        Right: Interface "LT IX IDiaRight";
        Top: Interface "LT IX IDiaTop";
    begin
        Bottom := Impl;
        Observer.Expect('top', Bottom.Top());
        Observer.Expect('left', Bottom.Left());
        Observer.Expect('right', Bottom.Right());
        Observer.Expect('bottom', Bottom.Bottom());
        Left := Bottom;
        Right := Bottom;
        Top := Bottom;
        Observer.Expect('left via base', Left.Left());
        Observer.Expect('right via base', Right.Right());
        Observer.Expect('top via base', Top.Top());
        Top := Left;
        Observer.Expect('top via left', Top.Top());
        Top := Right;
        Observer.Expect('top via right', Top.Top());
        Observer.Expect('top is bottom', Format(Top is "LT IX IDiaBottom"));
        Observer.Expect('top is left', Format(Top is "LT IX IDiaLeft"));
        Observer.Expect('top is right', Format(Top is "LT IX IDiaRight"));
        Observer.Verify();
    end;

    [Test]
    procedure BasesThatDeclareOverloadsOfOneName()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Over";
        AB: Interface "LT IX IOverAB";
        A: Interface "LT IX IOverA";
        B: Interface "LT IX IOverB";
    begin
        AB := Impl;
        Observer.Expect('integer', AB.Over(7));
        Observer.Expect('text', AB.Over('x'));
        A := AB;
        B := AB;
        Observer.Expect('integer via base', A.Over(8));
        Observer.Expect('text via base', B.Over('y'));
        Observer.Verify();
    end;

    [Test]
    procedure Derived_AsParameterReturnValueAndListItem()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both";
        B: Interface "LT IX IBoth";
        Items: List of [Interface "LT IX IFirst"];
        Item: Interface "LT IX IFirst";
    begin
        B := Impl;
        Observer.Expect('parameter', TakeFirst(B));
        Observer.Expect('return value', GiveFirst(Impl).First());
        Items.Add(B);
        Items.Get(1, Item);
        Observer.Expect('list item', Item.First());
        Observer.Expect('list item is second', Format(Item is "LT IX ISecond"));
        Observer.Verify();
    end;

    [Test]
    procedure Enum_ImplementsDerived()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT IX Kind";
        B: Interface "LT IX IBoth";
        F: Interface "LT IX IFirst";
    begin
        Kind := Kind::Plain;
        B := Kind;
        Observer.Expect('derived', B.Both());
        Observer.Expect('second', B.Second());
        F := Kind;
        Observer.Expect('first', F.First());
        Observer.Verify();
    end;

    [Test]
    procedure BaseFromAnotherApp()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl XApp";
        X: Interface "LT IX IXApp";
        Compute: Interface IALTCrossCompute;
        S: Interface "LT IX ISecond";
    begin
        X := Impl;
        Observer.Expect('own', X.Own());
        Observer.Expect('second', X.Second());
        Observer.Expect('evaluate', Format(X.Evaluate(4)));
        Compute := X;
        S := X;
        Observer.Expect('evaluate via base', Format(Compute.Evaluate(2)));
        Observer.Expect('second via base', S.Second());
        Observer.Expect('compute is derived', Format(Compute is "LT IX IXApp"));
        Observer.Verify();
    end;

    local procedure TakeFirst(F: Interface "LT IX IFirst"): Text
    begin
        exit(F.First());
    end;

    local procedure GiveFirst(Impl: Codeunit "LT IX Impl Both") F: Interface "LT IX IFirst"
    var
        B: Interface "LT IX IBoth";
    begin
        B := Impl;
        F := B;
    end;
}
