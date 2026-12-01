// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); interfaces and codeunits of IxMultiExtends.al (objects 93550-93559); self-contained objects 93560-93579, test codeunits 93590 and 93591
// Facts: al-runner issue 9865, second round: what the first file (IxMultiExtends.al) left open for an interface that extends a list.
//   Split implementation: a codeunit that implements the bases directly (`implements IFirst, ISecond`) but not the derived interface, and
//   one that implements the derived interface and a base (`implements IBoth, IFirst`): `is`, `as`, calls.
//   Implementation shapes in a family with two bases: a member implemented with [Scope('Cloud')], with other parameter names, with a named
//   return value, as an internal procedure.
//   Interface as parameter, as var parameter, as return value and as List item, with the DERIVED interface as the declared type;
//   a failing `as` against a three-base interface and against a variable that holds nothing.
//   Overloads that compile in a family: the same name with zero and one parameter, `var` and non-`var`, Code and Text parameters, the
//   same member reached through two bases of the bases, a derived interface that adds an overload of a base member.
//   Compile-time halves: must-not-compile cases 3896 and later.
// Probe: values measured on BC 27.5, 28.5 and 29.0, first in a standalone app, then in this app.
// BC versions: 27, 28, 29
codeunit 93560 "LT IX Impl Split" implements "LT IX IFirst", "LT IX ISecond"
{
    procedure First(): Text
    begin
        exit('split first');
    end;

    procedure Second(): Text
    begin
        exit('split second');
    end;
}

codeunit 93561 "LT IX Impl Both First" implements "LT IX IBoth", "LT IX IFirst"
{
    procedure First(): Text
    begin
        exit('bf first');
    end;

    procedure Second(): Text
    begin
        exit('bf second');
    end;

    procedure Both(): Text
    begin
        exit('bf both');
    end;
}

interface "LT IX ISigA"
{
    procedure Cloud(): Text;
    procedure Named(A: Integer): Text;
}

interface "LT IX ISigB"
{
    procedure Ret(): Text;
    procedure Intern(): Text;
}

interface "LT IX ISigAB" extends "LT IX ISigA", "LT IX ISigB"
{
}

codeunit 93562 "LT IX Impl Sig" implements "LT IX ISigAB"
{
    [Scope('Cloud')]
    procedure Cloud(): Text
    begin
        exit('cloud');
    end;

    procedure Named(B: Integer): Text
    begin
        exit('named ' + Format(B));
    end;

    procedure Ret() R: Text
    begin
        R := 'ret';
    end;

    internal procedure Intern(): Text
    begin
        exit('intern');
    end;
}

codeunit 93590 "LT IX Multi Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Split_CallsAndIs()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Split";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
    begin
        F := Impl;
        S := Impl;
        Observer.Observe('first', F.First());
        Observer.Observe('second', S.Second());
        Observer.Observe('first is first', Format(F is "LT IX IFirst"));
        Observer.Observe('first is second', Format(F is "LT IX ISecond"));
        Observer.Observe('first is derived', Format(F is "LT IX IBoth"));
        Observer.Observe('second is first', Format(S is "LT IX IFirst"));
        Observer.Observe('second is derived', Format(S is "LT IX IBoth"));
        Observer.Expect('first', 'split first');
        Observer.Expect('second', 'split second');
        Observer.Expect('first is first', 'Yes');
        Observer.Expect('first is second', 'Yes');
        Observer.Expect('first is derived', 'No');
        Observer.Expect('second is first', 'Yes');
        Observer.Expect('second is derived', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Split_AsBaseAndAsDerived()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Split";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
        B: Interface "LT IX IBoth";
    begin
        F := Impl;
        S := F as "LT IX ISecond";
        Observer.Observe('second via as', S.Second());
        asserterror B := F as "LT IX IBoth";
        Observer.ObserveError('as derived');
        Observer.Expect('second via as', 'split second');
        Observer.Expect('as derived|text', 'The expression cannot be the target interface.');
        Observer.Expect('as derived|code', 'UnableToCast');
        Observer.Verify();
    end;

    [Test]
    procedure Split_AsThreeBaseInterface()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Split";
        F: Interface "LT IX IFirst";
        A: Interface "LT IX IAll";
        T: Interface "LT IX IThird";
    begin
        F := Impl;
        asserterror A := F as "LT IX IAll";
        Observer.ObserveError('as all');
        asserterror T := F as "LT IX IThird";
        Observer.ObserveError('as third');
        Observer.Observe('first is all', Format(F is "LT IX IAll"));
        Observer.Observe('first is third', Format(F is "LT IX IThird"));
        Observer.Expect('as all|text', 'The expression cannot be the target interface.');
        Observer.Expect('as all|code', 'UnableToCast');
        Observer.Expect('as third|text', 'The expression cannot be the target interface.');
        Observer.Expect('as third|code', 'UnableToCast');
        Observer.Expect('first is all', 'No');
        Observer.Expect('first is third', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure BothAndFirst_IsAndAs()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both First";
        F: Interface "LT IX IFirst";
        S: Interface "LT IX ISecond";
        B: Interface "LT IX IBoth";
    begin
        F := Impl;
        Observer.Observe('first', F.First());
        Observer.Observe('first is second', Format(F is "LT IX ISecond"));
        Observer.Observe('first is derived', Format(F is "LT IX IBoth"));
        B := F as "LT IX IBoth";
        Observer.Observe('derived via as', B.Both());
        S := F as "LT IX ISecond";
        Observer.Observe('second via as', S.Second());
        S := Impl;
        Observer.Observe('second is derived', Format(S is "LT IX IBoth"));
        Observer.Expect('first', 'bf first');
        Observer.Expect('first is second', 'Yes');
        Observer.Expect('first is derived', 'Yes');
        Observer.Expect('derived via as', 'bf both');
        Observer.Expect('second via as', 'bf second');
        Observer.Expect('second is derived', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_IsAndAs()
    var
        Observer: Codeunit "Probe Observer";
        F: Interface "LT IX IFirst";
        B: Interface "LT IX IBoth";
    begin
        Observer.Observe('unset is first', Format(F is "LT IX IFirst"));
        Observer.Observe('unset is derived', Format(F is "LT IX IBoth"));
        asserterror B := F as "LT IX IBoth";
        Observer.ObserveError('unset as derived');
        asserterror B.Both();
        Observer.ObserveError('unset call');
        Observer.Expect('unset is first', 'No');
        Observer.Expect('unset is derived', 'No');
        Observer.Expect('unset as derived|text', 'The expression cannot be the target interface.');
        Observer.Expect('unset as derived|code', 'UnableToCast');
        Observer.Expect('unset call|text', 'Interface not initialized');
        Observer.Expect('unset call|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Signature_Shapes()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Sig";
        AB: Interface "LT IX ISigAB";
        A: Interface "LT IX ISigA";
        B: Interface "LT IX ISigB";
    begin
        AB := Impl;
        Observer.Observe('cloud', AB.Cloud());
        Observer.Observe('named', AB.Named(3));
        Observer.Observe('ret', AB.Ret());
        Observer.Observe('intern', AB.Intern());
        A := AB;
        B := AB;
        Observer.Observe('cloud via base', A.Cloud());
        Observer.Observe('named via base', A.Named(4));
        Observer.Observe('ret via base', B.Ret());
        Observer.Observe('intern via base', B.Intern());
        Observer.Expect('cloud', 'cloud');
        Observer.Expect('named', 'named 3');
        Observer.Expect('ret', 'ret');
        Observer.Expect('intern', 'intern');
        Observer.Expect('cloud via base', 'cloud');
        Observer.Expect('named via base', 'named 4');
        Observer.Expect('ret via base', 'ret');
        Observer.Expect('intern via base', 'intern');
        Observer.Verify();
    end;

    [Test]
    procedure Derived_AsParameterReturnValueAndListItem()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Both";
        B: Interface "LT IX IBoth";
        Back: Interface "LT IX IBoth";
        Items: List of [Interface "LT IX IBoth"];
        Item: Interface "LT IX IBoth";
    begin
        B := Impl;
        Observer.Observe('parameter', TakeBoth(B));
        Observer.Observe('parameter codeunit', TakeBoth(Impl));
        Observer.Observe('var parameter', TakeBothVar(B));
        Back := GiveBoth(Impl);
        Observer.Observe('return value', Back.Both());
        Observer.Observe('return value second', GiveBoth(Impl).Second());
        Items.Add(B);
        Items.Add(GiveBoth(Impl));
        Observer.Observe('count', Format(Items.Count()));
        Items.Get(1, Item);
        Observer.Observe('item first', Item.First());
        Observer.Observe('item both', Item.Both());
        Items.Get(2, Item);
        Observer.Observe('item second', Item.Second());
        Observer.Expect('parameter', 'first/second/both');
        Observer.Expect('parameter codeunit', 'first/second/both');
        Observer.Expect('var parameter', 'both');
        Observer.Expect('return value', 'both');
        Observer.Expect('return value second', 'second');
        Observer.Expect('count', '2');
        Observer.Expect('item first', 'first');
        Observer.Expect('item both', 'both');
        Observer.Expect('item second', 'second');
        Observer.Verify();
    end;

    local procedure TakeBoth(B: Interface "LT IX IBoth"): Text
    begin
        exit(B.First() + '/' + B.Second() + '/' + B.Both());
    end;

    local procedure TakeBothVar(var B: Interface "LT IX IBoth"): Text
    begin
        exit(B.Both());
    end;

    local procedure GiveBoth(Impl: Codeunit "LT IX Impl Both") B: Interface "LT IX IBoth"
    begin
        B := Impl;
    end;
}
