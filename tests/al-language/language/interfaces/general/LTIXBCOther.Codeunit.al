// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the interfaces and codeunits of IxEnumBaseAndDerived.al (LT IXB IBase, IDer,
//   IDer2, CBase, CDer, CDer2, CAll); self-contained objects 93665, 93667-93669, 93692-93699, test codeunit 93666
// Facts: al-runner issue 10156 (runner pull request 10163): enums that list a base interface and an interface that extends it,
//   in the shapes next to System Application's "Email Connector" (which also lists the unrelated interface "Default Email Rate
//   Limit" with its own DefaultImplementation). Each enum is read at the default ordinal 0 and at FromInteger(7) (no value has
//   either ordinal), assigned to a variable of the base interface, of each derived interface and of the unrelated interface,
//   under asserterror, a guarded Codeunit.Run and a TryFunction (the assignment and a call through the variable).
//   - No values, the unrelated interface listed, DefaultImplementation of the unrelated and the derived interface (EmptyOther),
//     the same with two derived interfaces (EmptyOther2), and the same with enumextension values (ExtOther): every assignment
//     raises "Enum does not contain value N." (code ArgumentOutOfRange), to the base, the derived and the unrelated interface
//     alike, although the unrelated and the derived interface have a DefaultImplementation. The guarded Codeunit.Run and the
//     TryFunction return false with the same last error.
//   - The enumextension values of ExtOther: a base variable gets the codeunit the value names for the base, a derived variable
//     the one it names for the derived interface, an unrelated variable the one it names for that interface, or the
//     DefaultImplementation when the value names none.
//   - An UnknownValueImplementation (UnknownDer, UnknownDerFirst, UnknownMany, DefBaseUnknownDer): an interface with an
//     UnknownValueImplementation gets that codeunit for the missing ordinals 0 and 7 (no error; the guarded run and the
//     TryFunction return true). An interface without one raises "Unable to cast enum '<enum name>' with value 'N' to interface
//     at index I. Try to recompile dependent extensions." (code Argument), I being the position of the interface in the
//     implements list counted from 0 (0, 1 and 2 measured). A DefaultImplementation of the base does not prevent it
//     (DefBaseUnknownDer).
//   - Lists both, no implementation entry, no values (NoImpl): every assignment raises "Enum does not contain value N."
//     (ArgumentOutOfRange).
//   All of these enums compile (runtime 16.1, 17.1 and 18.0) and publish on 27.5, 28.5 and 29.0.
//   Not measured, so a runner must refuse these shapes: the enum, the interfaces and the enumextension in different apps
//   (System Application's real layout); an UnknownValueImplementation together with values; a List or Dictionary of an
//   interface filled from these enums; interfaces with default members (runtime 18.0) in this family.
// Probe: values measured on BC 27.5, 28.5 and 29.0 (identical on all three), first in a standalone app, then in this app.
// BC versions: 27, 28, 29
interface "LT IXB IOther"
{
    procedure Other(): Text;
}

codeunit 93692 "LT IXB COther" implements "LT IXB IOther"
{
    procedure Other(): Text
    begin
        exit('cother.other');
    end;
}

codeunit 93693 "LT IXB COther2" implements "LT IXB IOther"
{
    procedure Other(): Text
    begin
        exit('cother2.other');
    end;
}

// C1: no values, an unrelated interface in the list, DefaultImplementation of the unrelated and the derived interface
// (System Application's "Email Connector" with "Default Email Rate Limit").
enum 93694 "LT IXB EmptyOther" implements "LT IXB IBase", "LT IXB IDer", "LT IXB IOther"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IOther" = "LT IXB COther", "LT IXB IDer" = "LT IXB CDer";
}

// C2: C1 with two derived interfaces.
enum 93695 "LT IXB EmptyOther2" implements "LT IXB IBase", "LT IXB IDer", "LT IXB IDer2", "LT IXB IOther"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IOther" = "LT IXB COther", "LT IXB IDer" = "LT IXB CDer", "LT IXB IDer2" = "LT IXB CDer2";
}

// C3: C1 plus enumextension values.
enum 93696 "LT IXB ExtOther" implements "LT IXB IBase", "LT IXB IDer", "LT IXB IOther"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IOther" = "LT IXB COther", "LT IXB IDer" = "LT IXB CDer";
}

enumextension 93665 "LT IXB ExtOther Ext" extends "LT IXB ExtOther"
{
    value(93670; AllNamed) { Implementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CAll", "LT IXB IOther" = "LT IXB COther2"; }
    value(93671; OtherDefault) { Implementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CAll"; }
}

// C4: lists both, only an UnknownValueImplementation of the derived interface, no values.
enum 93697 "LT IXB UnknownDer" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    UnknownValueImplementation = "LT IXB IDer" = "LT IXB CDer";
}

// C4 with the derived interface listed first.
enum 93667 "LT IXB UnknownDerFirst" implements "LT IXB IDer", "LT IXB IBase"
{
    Extensible = true;
    UnknownValueImplementation = "LT IXB IDer" = "LT IXB CDer";
}

// C4 with three interfaces: the base listed last, an UnknownValueImplementation of the unrelated and the derived interface.
enum 93668 "LT IXB UnknownMany" implements "LT IXB IOther", "LT IXB IDer", "LT IXB IBase"
{
    Extensible = true;
    UnknownValueImplementation = "LT IXB IOther" = "LT IXB COther", "LT IXB IDer" = "LT IXB CDer";
}

// C4 with a DefaultImplementation of the base and an UnknownValueImplementation of the derived interface.
enum 93669 "LT IXB DefBaseUnknownDer" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IBase" = "LT IXB CBase";
    UnknownValueImplementation = "LT IXB IDer" = "LT IXB CDer";
}

// C5: lists both, no implementation entry, no values.
enum 93698 "LT IXB NoImpl" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
}

codeunit 93666 "LT IXB Other Cases"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Cells: 1 EmptyOther, 2 EmptyOther2, 3 ExtOther, 4 UnknownDer, 5 NoImpl, 6 UnknownDerFirst, 7 UnknownMany,
    // 8 DefBaseUnknownDer. Targets: 1 base, 2 derived, 3 second derived, 4 unrelated.

    [Test]
    procedure EmptyOther_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 1, '1,2,4');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyOther_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 1, '1,2,4');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.run', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other.run', 'No');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.run', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other.run', 'No');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyOther_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 1, '1,2,4');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.try', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other.try', 'No');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.try', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other.try', 'No');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyOther2_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 2, '1,2,3,4');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der2|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der2|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der2|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der2|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyOther2_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 2, '1,2,3,4');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.run', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der2.run', 'No');
        Observer.Expect('o0.der2|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der2|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other.run', 'No');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.run', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der2.run', 'No');
        Observer.Expect('o7.der2|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der2|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other.run', 'No');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyOther2_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 2, '1,2,3,4');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.try', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der2.try', 'No');
        Observer.Expect('o0.der2|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der2|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other.try', 'No');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.try', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der2.try', 'No');
        Observer.Expect('o7.der2|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der2|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other.try', 'No');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOther_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 3, '1,2,4');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOther_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 3, '1,2,4');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.run', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other.run', 'No');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.run', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other.run', 'No');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOther_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 3, '1,2,4');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.try', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.other.try', 'No');
        Observer.Expect('o0.other|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.other|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.try', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.other.try', 'No');
        Observer.Expect('o7.other|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.other|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOther_Values()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT IXB Other Runner";
    begin
        Observer.Observe('allnamed.base', Runner.Assign(3, 93670, 1));
        Observer.Observe('allnamed.der', Runner.Assign(3, 93670, 2));
        Observer.Observe('allnamed.other', Runner.Assign(3, 93670, 4));
        Observer.Observe('otherdefault.base', Runner.Assign(3, 93671, 1));
        Observer.Observe('otherdefault.der', Runner.Assign(3, 93671, 2));
        Observer.Observe('otherdefault.other', Runner.Assign(3, 93671, 4));
        Observer.Expect('allnamed.base', 'cbase.base');
        Observer.Expect('allnamed.der', 'call.base/call.der');
        Observer.Expect('allnamed.other', 'cother2.other');
        Observer.Expect('otherdefault.base', 'cbase.base');
        Observer.Expect('otherdefault.der', 'call.base/call.der');
        Observer.Expect('otherdefault.other', 'cother.other');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownDer_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 4, '1,2');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownDer'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o0.der|code', 'Dialog');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownDer'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o7.der|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownDer_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 4, '1,2');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownDer'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.run', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownDer'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.run', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownDer_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 4, '1,2');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownDer'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.try', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownDer'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.try', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownDerFirst_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 6, '1,2');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownDerFirst'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o0.der|code', 'Dialog');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownDerFirst'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o7.der|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownDerFirst_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 6, '1,2');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownDerFirst'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.run', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownDerFirst'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.run', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownDerFirst_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 6, '1,2');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownDerFirst'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.try', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownDerFirst'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.try', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownMany_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 7, '1,2,4');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownMany'' with value ''0'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o0.der|code', 'Dialog');
        Observer.Expect('o0.other|text', 'called:cother.other');
        Observer.Expect('o0.other|code', 'Dialog');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownMany'' with value ''7'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o7.der|code', 'Dialog');
        Observer.Expect('o7.other|text', 'called:cother.other');
        Observer.Expect('o7.other|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownMany_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 7, '1,2,4');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownMany'' with value ''0'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.run', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o0.other.run', 'Yes');
        Observer.Expect('o0.other.result', 'cother.other');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownMany'' with value ''7'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.run', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.other.run', 'Yes');
        Observer.Expect('o7.other.result', 'cother.other');
        Observer.Verify();
    end;

    [Test]
    procedure UnknownMany_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 7, '1,2,4');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB UnknownMany'' with value ''0'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.try', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o0.other.try', 'Yes');
        Observer.Expect('o0.other.result', 'cother.other');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB UnknownMany'' with value ''7'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.try', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.other.try', 'Yes');
        Observer.Expect('o7.other.result', 'cother.other');
        Observer.Verify();
    end;

    [Test]
    procedure DefBaseUnknownDer_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 8, '1,2');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB DefBaseUnknownDer'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o0.der|code', 'Dialog');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB DefBaseUnknownDer'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der|text', 'called:cder.base/cder.der');
        Observer.Expect('o7.der|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure DefBaseUnknownDer_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 8, '1,2');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB DefBaseUnknownDer'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.run', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB DefBaseUnknownDer'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.run', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure DefBaseUnknownDer_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 8, '1,2');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT IXB DefBaseUnknownDer'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.try', 'Yes');
        Observer.Expect('o0.der.result', 'cder.base/cder.der');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT IXB DefBaseUnknownDer'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.try', 'Yes');
        Observer.Expect('o7.der.result', 'cder.base/cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure NoImpl_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 5, '1,2');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure NoImpl_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 5, '1,2');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.run', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.run', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure NoImpl_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 5, '1,2');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o0.der.try', 'No');
        Observer.Expect('o0.der|text', 'Enum does not contain value 0.');
        Observer.Expect('o0.der|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.base|code', 'ArgumentOutOfRange');
        Observer.Expect('o7.der.try', 'No');
        Observer.Expect('o7.der|text', 'Enum does not contain value 7.');
        Observer.Expect('o7.der|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    local procedure AssertCells(var Observer: Codeunit "Probe Observer"; Cell: Integer; Targets: Text)
    var
        Target: Text;
        Ordinal: Integer;
    begin
        foreach Ordinal in Ordinals() do
            foreach Target in Targets.Split(',') do
                AssertCase(Observer, Cell, Ordinal, ToTarget(Target));
    end;

    local procedure RunCells(var Observer: Codeunit "Probe Observer"; Cell: Integer; Targets: Text)
    var
        Target: Text;
        Ordinal: Integer;
    begin
        foreach Ordinal in Ordinals() do
            foreach Target in Targets.Split(',') do
                RunCase(Observer, Cell, Ordinal, ToTarget(Target));
    end;

    local procedure TryCells(var Observer: Codeunit "Probe Observer"; Cell: Integer; Targets: Text)
    var
        Target: Text;
        Ordinal: Integer;
    begin
        foreach Ordinal in Ordinals() do
            foreach Target in Targets.Split(',') do
                TryCase(Observer, Cell, Ordinal, ToTarget(Target));
    end;

    local procedure AssertCase(var Observer: Codeunit "Probe Observer"; Cell: Integer; Ordinal: Integer; Target: Integer)
    var
        Runner: Codeunit "LT IXB Other Runner";
        Res: Text;
    begin
        asserterror
        begin
            Res := Runner.Assign(Cell, Ordinal, Target);
            Error('called:' + Res);
        end;
        Observer.ObserveError(CaseName(Ordinal, Target));
    end;

    local procedure RunCase(var Observer: Codeunit "Probe Observer"; Cell: Integer; Ordinal: Integer; Target: Integer)
    var
        Runner: Codeunit "LT IXB Other Runner";
        Ok: Boolean;
    begin
        ClearLastError();
        Runner.SetCase(Cell, Ordinal, Target);
        Ok := Runner.Run();
        Observer.Observe(CaseName(Ordinal, Target) + '.run', Format(Ok));
        if Ok then
            Observer.Observe(CaseName(Ordinal, Target) + '.result', Runner.GetResult())
        else
            Observer.ObserveError(CaseName(Ordinal, Target));
    end;

    local procedure TryCase(var Observer: Codeunit "Probe Observer"; Cell: Integer; Ordinal: Integer; Target: Integer)
    var
        Runner: Codeunit "LT IXB Other Runner";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := Runner.TryAssign(Cell, Ordinal, Target);
        Observer.Observe(CaseName(Ordinal, Target) + '.try', Format(Ok));
        if Ok then
            Observer.Observe(CaseName(Ordinal, Target) + '.result', Runner.GetResult())
        else
            Observer.ObserveError(CaseName(Ordinal, Target));
    end;

    local procedure Ordinals() Result: List of [Integer]
    begin
        Result.Add(0);
        Result.Add(7);
    end;

    local procedure ToTarget(Target: Text) Result: Integer
    begin
        Evaluate(Result, Target);
    end;

    local procedure CaseName(Ordinal: Integer; Target: Integer): Text
    begin
        case Target of
            1:
                exit('o' + Format(Ordinal) + '.base');
            2:
                exit('o' + Format(Ordinal) + '.der');
            3:
                exit('o' + Format(Ordinal) + '.der2');
            4:
                exit('o' + Format(Ordinal) + '.other');
        end;
    end;
}

// Ordinal 0 is the default value of the enum variable; any other ordinal comes from FromInteger.
codeunit 93699 "LT IXB Other Runner"
{
    var
        RunCell: Integer;
        RunOrdinal: Integer;
        RunTarget: Integer;
        Result: Text;

    trigger OnRun()
    begin
        Result := Assign(RunCell, RunOrdinal, RunTarget);
    end;

    procedure SetCase(Cell: Integer; Ordinal: Integer; Target: Integer)
    begin
        RunCell := Cell;
        RunOrdinal := Ordinal;
        RunTarget := Target;
    end;

    procedure GetResult(): Text
    begin
        exit(Result);
    end;

    [TryFunction]
    procedure TryAssign(Cell: Integer; Ordinal: Integer; Target: Integer)
    begin
        Result := Assign(Cell, Ordinal, Target);
    end;

    procedure Assign(Cell: Integer; Ordinal: Integer; Target: Integer): Text
    begin
        case Cell of
            1:
                exit(AssignEmptyOther(Ordinal, Target));
            2:
                exit(AssignEmptyOther2(Ordinal, Target));
            3:
                exit(AssignExtOther(Ordinal, Target));
            4:
                exit(AssignUnknownDer(Ordinal, Target));
            5:
                exit(AssignNoImpl(Ordinal, Target));
            6:
                exit(AssignUnknownDerFirst(Ordinal, Target));
            7:
                exit(AssignUnknownMany(Ordinal, Target));
            8:
                exit(AssignDefBaseUnknownDer(Ordinal, Target));
        end;
    end;

    local procedure AssignEmptyOther(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB EmptyOther";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        O: Interface "LT IXB IOther";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB EmptyOther".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
            4:
                begin
                    O := E;
                    exit(O.Other());
                end;
        end;
    end;

    local procedure AssignEmptyOther2(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB EmptyOther2";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        D2: Interface "LT IXB IDer2";
        O: Interface "LT IXB IOther";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB EmptyOther2".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
            3:
                begin
                    D2 := E;
                    exit(D2.Base() + '/' + D2.Der2());
                end;
            4:
                begin
                    O := E;
                    exit(O.Other());
                end;
        end;
    end;

    local procedure AssignExtOther(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB ExtOther";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        O: Interface "LT IXB IOther";
    begin
        case Ordinal of
            0:
                ;
            93670:
                E := E::AllNamed;
            93671:
                E := E::OtherDefault;
            else
                E := Enum::"LT IXB ExtOther".FromInteger(Ordinal);
        end;
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
            4:
                begin
                    O := E;
                    exit(O.Other());
                end;
        end;
    end;

    local procedure AssignUnknownDer(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB UnknownDer";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB UnknownDer".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
        end;
    end;

    local procedure AssignNoImpl(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB NoImpl";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB NoImpl".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
        end;
    end;

    local procedure AssignUnknownDerFirst(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB UnknownDerFirst";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB UnknownDerFirst".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
        end;
    end;

    local procedure AssignUnknownMany(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB UnknownMany";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        O: Interface "LT IXB IOther";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB UnknownMany".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
            4:
                begin
                    O := E;
                    exit(O.Other());
                end;
        end;
    end;

    local procedure AssignDefBaseUnknownDer(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT IXB DefBaseUnknownDer";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        if Ordinal <> 0 then
            E := Enum::"LT IXB DefBaseUnknownDer".FromInteger(Ordinal);
        case Target of
            1:
                begin
                    B := E;
                    exit(B.Base());
                end;
            2:
                begin
                    D := E;
                    exit(D.Base() + '/' + D.Der());
                end;
        end;
    end;
}
