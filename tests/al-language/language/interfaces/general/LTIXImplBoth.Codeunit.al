// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); IALTCrossCompute (internals fixture app); self-contained objects 93550-93559
// Facts: al-runner issue 9865: an interface that extends more than one interface (`interface X extends A, B, C`). Calls of the
//   members of every base through the derived interface; assignment, `is` and `as` between the derived interface and each base;
//   three bases; a diamond (two bases that share a base); a base that is itself a derived interface; two bases that declare
//   overloads of one name (different parameter types); an interface as parameter, return value and List item; an enum that
//   implements the derived interface; a base from another app. `as` to the derived interface from a codeunit that implements
//   only one base fails with the error text and code asserted below. Compile-time halves: must-not-compile cases 3880 to 3895
//   (missing member of a base, same member in two bases, repeated base, cycle, trailing comma, assignments between bases).
//   Not a test, because the app does not publish: an enum that implements the derived interface, assigned to a variable of a
//   BASE interface (`F := Kind;`). It compiles, but the server fails to emit the method ("This program location is thought
//   to be unreachable") on 27.5, 28.5 and 29.0, with one base (`extends IFirst`) as with a list. An enum that implements two
//   unrelated interfaces directly can be assigned to both. Assigning the enum to the derived interface itself works (below).
//   Not measured, so a runner must refuse these shapes: a Variant that holds a derived interface (`is`, `as`, assignment); a Dictionary
//   of the derived interface; a List of a base filled from a derived interface; a default member in a list or chain that another app declares
//   (the cross-app shapes, with and without defaults of a root of the other app, are in IxMultiExtendsCrossApp.al); a table field or `Format` of an
//   interface (not applicable); AL0185 with one bad base in a list (the compiler reports it once or twice from run to run for the same
//   file, so no must-not-compile case can hold); a parameter redeclared as Code[10] in one base and Text in another as a run-time cell
//   (it compiles, no AL0867; no call was made); `var` versus value parameter of one name in two bases (compiles, not called).
// Probe: values measured on BC 27.5, 28.5 and 29.0 (identical on all three), first in a standalone app, then in this app.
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
        Observer.Observe('first', B.First());
        Observer.Observe('second', B.Second());
        Observer.Observe('both', B.Both());
        Observer.Expect('first', 'first');
        Observer.Expect('second', 'second');
        Observer.Expect('both', 'both');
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
        Observer.Observe('first', F.First());
        Observer.Observe('second', S.Second());
        Observer.Expect('first', 'first');
        Observer.Expect('second', 'second');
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
        Observer.Observe('first', F.First());
        Observer.Observe('second', S.Second());
        Observer.Expect('first', 'first');
        Observer.Expect('second', 'second');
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
        Observer.Observe('derived is first', Format(B is "LT IX IFirst"));
        Observer.Observe('derived is second', Format(B is "LT IX ISecond"));
        Observer.Observe('derived is derived', Format(B is "LT IX IBoth"));
        F := B;
        Observer.Observe('first is derived', Format(F is "LT IX IBoth"));
        Observer.Observe('first is second', Format(F is "LT IX ISecond"));
        S := F as "LT IX ISecond";
        Observer.Observe('second via as', S.Second());
        Back := F as "LT IX IBoth";
        Observer.Observe('derived via as', Back.Both());
        Observer.Expect('derived is first', 'Yes');
        Observer.Expect('derived is second', 'Yes');
        Observer.Expect('derived is derived', 'Yes');
        Observer.Expect('first is derived', 'Yes');
        Observer.Expect('first is second', 'Yes');
        Observer.Expect('second via as', 'second');
        Observer.Expect('derived via as', 'both');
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
        Observer.Observe('first is first', Format(F is "LT IX IFirst"));
        Observer.Observe('first is second', Format(F is "LT IX ISecond"));
        Observer.Observe('first is derived', Format(F is "LT IX IBoth"));
        Observer.Expect('first is first', 'Yes');
        Observer.Expect('first is second', 'No');
        Observer.Expect('first is derived', 'No');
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
        Observer.Expect('as derived|text', 'The expression cannot be the target interface.');
        Observer.Expect('as derived|code', 'UnableToCast');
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
        Observer.Observe('first', A.First());
        Observer.Observe('second', A.Second());
        Observer.Observe('third', A.Third());
        F := A;
        S := A;
        T := A;
        Observer.Observe('first via base', F.First());
        Observer.Observe('second via base', S.Second());
        Observer.Observe('third via base', T.Third());
        Observer.Observe('third is all', Format(T is "LT IX IAll"));
        Observer.Observe('third is first', Format(T is "LT IX IFirst"));
        Observer.Expect('first', 'first');
        Observer.Expect('second', 'second');
        Observer.Expect('third', 'third');
        Observer.Expect('first via base', 'first');
        Observer.Expect('second via base', 'second');
        Observer.Expect('third via base', 'third');
        Observer.Expect('third is all', 'Yes');
        Observer.Expect('third is first', 'Yes');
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
        Observer.Observe('first', C.First());
        Observer.Observe('second', C.Second());
        Observer.Observe('both', C.Both());
        Observer.Observe('chain', C.Chain());
        B := C;
        F := C;
        S := C;
        Observer.Observe('both via base', B.Both());
        Observer.Observe('first via base', F.First());
        Observer.Observe('second via base', S.Second());
        Observer.Observe('second is chain', Format(S is "LT IX IChain"));
        Observer.Expect('first', 'first');
        Observer.Expect('second', 'second');
        Observer.Expect('both', 'both');
        Observer.Expect('chain', 'chain');
        Observer.Expect('both via base', 'both');
        Observer.Expect('first via base', 'first');
        Observer.Expect('second via base', 'second');
        Observer.Expect('second is chain', 'Yes');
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
        Observer.Observe('top', Bottom.Top());
        Observer.Observe('left', Bottom.Left());
        Observer.Observe('right', Bottom.Right());
        Observer.Observe('bottom', Bottom.Bottom());
        Left := Bottom;
        Right := Bottom;
        Top := Bottom;
        Observer.Observe('left via base', Left.Left());
        Observer.Observe('right via base', Right.Right());
        Observer.Observe('top via base', Top.Top());
        Top := Left;
        Observer.Observe('top via left', Top.Top());
        Top := Right;
        Observer.Observe('top via right', Top.Top());
        Observer.Observe('top is bottom', Format(Top is "LT IX IDiaBottom"));
        Observer.Observe('top is left', Format(Top is "LT IX IDiaLeft"));
        Observer.Observe('top is right', Format(Top is "LT IX IDiaRight"));
        Observer.Expect('top', 'top');
        Observer.Expect('left', 'left');
        Observer.Expect('right', 'right');
        Observer.Expect('bottom', 'bottom');
        Observer.Expect('left via base', 'left');
        Observer.Expect('right via base', 'right');
        Observer.Expect('top via base', 'top');
        Observer.Expect('top via left', 'top');
        Observer.Expect('top via right', 'top');
        Observer.Expect('top is bottom', 'Yes');
        Observer.Expect('top is left', 'Yes');
        Observer.Expect('top is right', 'Yes');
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
        Observer.Observe('integer', AB.Over(7));
        Observer.Observe('text', AB.Over('x'));
        A := AB;
        B := AB;
        Observer.Observe('integer via base', A.Over(8));
        Observer.Observe('text via base', B.Over('y'));
        Observer.Expect('integer', 'int 7');
        Observer.Expect('text', 'text x');
        Observer.Expect('integer via base', 'int 8');
        Observer.Expect('text via base', 'text y');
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
        Observer.Observe('parameter', TakeFirst(B));
        Observer.Observe('return value', GiveFirst(Impl).First());
        Items.Add(B);
        Items.Get(1, Item);
        Observer.Observe('list item', Item.First());
        Observer.Observe('list item is second', Format(Item is "LT IX ISecond"));
        Observer.Expect('parameter', 'first');
        Observer.Expect('return value', 'first');
        Observer.Expect('list item', 'first');
        Observer.Expect('list item is second', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_ImplementsDerived()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT IX Kind";
        B: Interface "LT IX IBoth";
    begin
        Kind := Kind::Plain;
        B := Kind;
        Observer.Observe('derived', B.Both());
        Observer.Observe('second', B.Second());
        Observer.Expect('derived', 'both');
        Observer.Expect('second', 'second');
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
        Observer.Observe('own', X.Own());
        Observer.Observe('second', X.Second());
        Observer.Observe('evaluate', Format(X.Evaluate(4)));
        Compute := X;
        S := X;
        Observer.Observe('evaluate via base', Format(Compute.Evaluate(2)));
        Observer.Observe('second via base', S.Second());
        Observer.Observe('compute is derived', Format(Compute is "LT IX IXApp"));
        Observer.Expect('own', 'own');
        Observer.Expect('second', 'second');
        Observer.Expect('evaluate', '20');
        Observer.Expect('evaluate via base', '10');
        Observer.Expect('second via base', 'second');
        Observer.Expect('compute is derived', 'Yes');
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
