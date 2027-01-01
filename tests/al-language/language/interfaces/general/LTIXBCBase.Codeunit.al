// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 93670-93689, test codeunits 93690, 93691
// Facts: al-runner issues 10162 and 10156: an enum whose `implements` list names a base interface and an interface that extends it
//   (the shape of System Application's "Email Connector"), assigned to a variable of the base and of the derived interface.
//   Lists: base only (control), base then derived, derived then base, base plus two derived interfaces. Values with their own
//   Implementation (one codeunit for every interface, or other codeunits per interface), DefaultImplementation only, no values with
//   a DefaultImplementation of the derived interfaces only and values from an enumextension, an enumextension value on an enum with
//   values. Targets: a base variable, a derived variable, a parameter and a return value of each; `is` and `as` from the base
//   variable to the derived interface; a call through the base and through the derived members.
//   Rule seen on every cell: the variable of an interface gets the codeunit the value names (or the default) for THAT interface. A
//   base variable calls the base implementation even when the value names another codeunit for the derived interface; it `is` the
//   derived interface only when that base codeunit implements the derived interface. Assigning the derived variable to the base
//   keeps the derived codeunit.
//   Ordinals that match no value (test codeunit 93691 and the Unset tests of 93690): the default value 0 of an enum without a value
//   0, and FromInteger of an ordinal that does not exist, assigned to the base or the derived interface; through asserterror, a
//   guarded Codeunit.Run and a TryFunction. FromInteger of a missing ordinal does not raise; the assignment to either interface
//   raises "Enum does not contain value N." (code ArgumentOutOfRange), also when a DefaultImplementation exists for both interfaces.
//   Not a test, because a corpus test must pass: the same assignment without any guard fails the test with that text (measured in
//   the standalone app on 27.5, 28.5 and 29.0).
//   Control not repeated here: an enum whose list names ONLY the derived interface, assigned to the base, does not publish (header of
//   IxMultiExtends.al). Compile-time halves: must-not-compile cases 3926 to 3929 (a value without the base implementation, an
//   enumextension value of the Email Connector shape without one, a derived-only list whose value names the base, a value without
//   the derived implementation).
//   Not measured, so a runner must refuse these shapes: the enum and the interfaces in another app than the enumextension or the
//   assignment (System Application's real layout); a List or Dictionary of the base filled from the enum; a Variant holding the
//   interface; an interface with default members (runtime 18.0) in this family.
// Probe: values measured on BC 27.5, 28.5 and 29.0, first in a standalone app, then in this app.
// BC versions: 27, 28, 29
interface "LT IXB IBase"
{
    procedure Base(): Text;
}

interface "LT IXB IDer" extends "LT IXB IBase"
{
    procedure Der(): Text;
}

interface "LT IXB IDer2" extends "LT IXB IBase"
{
    procedure Der2(): Text;
}

codeunit 93670 "LT IXB CBase" implements "LT IXB IBase"
{
    procedure Base(): Text
    begin
        exit('cbase.base');
    end;
}

codeunit 93671 "LT IXB CDer" implements "LT IXB IDer"
{
    procedure Base(): Text
    begin
        exit('cder.base');
    end;

    procedure Der(): Text
    begin
        exit('cder.der');
    end;
}

codeunit 93672 "LT IXB CDer2" implements "LT IXB IDer2"
{
    procedure Base(): Text
    begin
        exit('cder2.base');
    end;

    procedure Der2(): Text
    begin
        exit('cder2.der2');
    end;
}

codeunit 93673 "LT IXB CAll" implements "LT IXB IDer", "LT IXB IDer2"
{
    procedure Base(): Text
    begin
        exit('call.base');
    end;

    procedure Der(): Text
    begin
        exit('call.der');
    end;

    procedure Der2(): Text
    begin
        exit('call.der2');
    end;
}

// Control: the list names only the base; the implementing codeunit implements the derived interface.
enum 93675 "LT IXB BaseOnly" implements "LT IXB IBase"
{
    Extensible = false;
    value(0; ViaDer) { Implementation = "LT IXB IBase" = "LT IXB CDer"; }
    value(1; ViaBase) { Implementation = "LT IXB IBase" = "LT IXB CBase"; }
}

// Base listed first, then derived.
enum 93676 "LT IXB BothBD" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    value(0; Same) { Implementation = "LT IXB IBase" = "LT IXB CDer", "LT IXB IDer" = "LT IXB CDer"; }
    value(1; Split) { Implementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CDer"; }
    value(2; Cross) { Implementation = "LT IXB IBase" = "LT IXB CAll", "LT IXB IDer" = "LT IXB CDer"; }
}

// Derived listed first, then base.
enum 93677 "LT IXB BothDB" implements "LT IXB IDer", "LT IXB IBase"
{
    Extensible = false;
    value(0; Same) { Implementation = "LT IXB IDer" = "LT IXB CDer", "LT IXB IBase" = "LT IXB CDer"; }
    value(1; Split) { Implementation = "LT IXB IDer" = "LT IXB CDer", "LT IXB IBase" = "LT IXB CBase"; }
}

// Base plus two derived interfaces.
enum 93678 "LT IXB Three" implements "LT IXB IBase", "LT IXB IDer", "LT IXB IDer2"
{
    Extensible = false;
    value(0; Same) { Implementation = "LT IXB IBase" = "LT IXB CAll", "LT IXB IDer" = "LT IXB CAll", "LT IXB IDer2" = "LT IXB CAll"; }
    value(1; Split) { Implementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CDer", "LT IXB IDer2" = "LT IXB CDer2"; }
}

// DefaultImplementation only: values without an Implementation, one value that overrides the derived one.
enum 93679 "LT IXB Defaults" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = false;
    DefaultImplementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CDer";
    value(0; Plain) { }
    value(1; OwnDer) { Implementation = "LT IXB IDer" = "LT IXB CAll"; }
}

// No values, DefaultImplementation of the derived interfaces only (values come from the enumextension).
enum 93680 "LT IXB NoValues" implements "LT IXB IBase", "LT IXB IDer", "LT IXB IDer2"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IDer" = "LT IXB CDer", "LT IXB IDer2" = "LT IXB CDer2";
}

// No values, DefaultImplementation of the one derived interface only.
enum 93681 "LT IXB NoValues2" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IDer" = "LT IXB CDer";
}

enumextension 93686 "LT IXB NoValues Ext" extends "LT IXB NoValues"
{
    value(93670; BaseOnly) { Implementation = "LT IXB IBase" = "LT IXB CBase"; }
    value(93671; AllOwn) { Implementation = "LT IXB IBase" = "LT IXB CAll", "LT IXB IDer" = "LT IXB CAll", "LT IXB IDer2" = "LT IXB CAll"; }
}

enumextension 93687 "LT IXB NoValues2 Ext" extends "LT IXB NoValues2"
{
    value(93670; BaseOnly) { Implementation = "LT IXB IBase" = "LT IXB CBase"; }
    value(93671; BothDer) { Implementation = "LT IXB IBase" = "LT IXB CDer", "LT IXB IDer" = "LT IXB CAll"; }
}

enumextension 93688 "LT IXB BothBD Ext" extends "LT IXB BothBD"
{
    value(93670; ExtSplit) { Implementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CAll"; }
}

// No values anywhere, DefaultImplementation of the derived interface only.
enum 93682 "LT IXB Empty" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IDer" = "LT IXB CDer";
}

// Values from ordinal 1, no DefaultImplementation: ordinal 0 matches no value.
enum 93683 "LT IXB From1" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    value(1; One) { Implementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CDer"; }
}

// Values from ordinal 1, DefaultImplementation of the derived interface only.
enum 93684 "LT IXB From1 DerDef" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IDer" = "LT IXB CDer";
    value(1; One) { Implementation = "LT IXB IBase" = "LT IXB CBase"; }
}

// Values from ordinal 1, DefaultImplementation of both.
enum 93685 "LT IXB From1 BothDef" implements "LT IXB IBase", "LT IXB IDer"
{
    Extensible = true;
    DefaultImplementation = "LT IXB IBase" = "LT IXB CBase", "LT IXB IDer" = "LT IXB CDer";
    value(1; One) { }
}

codeunit 93674 "LT IXB Helpers"
{
    procedure BaseOf(B: Interface "LT IXB IBase"): Text
    begin
        exit(B.Base());
    end;

    procedure DerOf(D: Interface "LT IXB IDer"): Text
    begin
        exit(D.Base() + '/' + D.Der());
    end;

    procedure BaseFromBothBD(E: Enum "LT IXB BothBD"): Interface "LT IXB IBase"
    begin
        exit(E);
    end;

    procedure DerFromBothBD(E: Enum "LT IXB BothBD"): Interface "LT IXB IDer"
    begin
        exit(E);
    end;

    procedure BaseFromNoValues(E: Enum "LT IXB NoValues"): Interface "LT IXB IBase"
    begin
        exit(E);
    end;

    procedure DerFromNoValues(E: Enum "LT IXB NoValues"): Interface "LT IXB IDer"
    begin
        exit(E);
    end;

    procedure IsDer(B: Interface "LT IXB IBase"): Text
    var
        D: Interface "LT IXB IDer";
    begin
        if not (B is "LT IXB IDer") then
            exit('no');
        D := B as "LT IXB IDer";
        exit('yes:' + D.Der());
    end;

    procedure IsDer2(B: Interface "LT IXB IBase"): Text
    var
        D: Interface "LT IXB IDer2";
    begin
        if not (B is "LT IXB IDer2") then
            exit('no');
        D := B as "LT IXB IDer2";
        exit('yes:' + D.Der2());
    end;
}

codeunit 93690 "LT IXB Enum Base Derived"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT IXB Helpers";

    [Test]
    procedure BaseOnly_ToBase()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BaseOnly";
        B: Interface "LT IXB IBase";
    begin
        B := E::ViaDer;
        Observer.Observe('viader.base', B.Base());
        Observer.Observe('viader.isder', H.IsDer(B));
        B := E::ViaBase;
        Observer.Observe('viabase.base', B.Base());
        Observer.Observe('viabase.isder', H.IsDer(B));
        Observer.Expect('viader.base', 'cder.base');
        Observer.Expect('viader.isder', 'yes:cder.der');
        Observer.Expect('viabase.base', 'cbase.base');
        Observer.Expect('viabase.isder', 'no');
        Observer.Verify();
    end;

    [Test]
    procedure BothBD_Same()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothBD";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Same;
        B := E;
        D := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Expect('b.base', 'cder.base');
        Observer.Expect('b.isder', 'yes:cder.der');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure BothBD_Split()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothBD";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Split;
        B := E;
        D := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        B := D;
        Observer.Observe('b:=d.base', B.Base());
        Observer.Expect('b.base', 'cbase.base');
        Observer.Expect('b.isder', 'no');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Expect('b:=d.base', 'cder.base');
        Observer.Verify();
    end;

    [Test]
    procedure BothBD_Cross()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothBD";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Cross;
        B := E;
        D := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Expect('b.base', 'call.base');
        Observer.Expect('b.isder', 'yes:call.der');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure BothBD_ExtValue()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothBD";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::ExtSplit;
        B := E;
        D := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Expect('b.base', 'cbase.base');
        Observer.Expect('b.isder', 'no');
        Observer.Expect('d.base', 'call.base');
        Observer.Expect('d.der', 'call.der');
        Observer.Verify();
    end;

    [Test]
    procedure BothDB_Same()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothDB";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Same;
        B := E;
        D := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Expect('b.base', 'cder.base');
        Observer.Expect('b.isder', 'yes:cder.der');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure BothDB_Split()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothDB";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Split;
        B := E;
        D := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Expect('b.base', 'cbase.base');
        Observer.Expect('b.isder', 'no');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Verify();
    end;

    [Test]
    procedure Three_Same()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB Three";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        D2: Interface "LT IXB IDer2";
    begin
        E := E::Same;
        B := E;
        D := E;
        D2 := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('b.isder2', H.IsDer2(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Observe('d2.base', D2.Base());
        Observer.Observe('d2.der2', D2.Der2());
        Observer.Expect('b.base', 'call.base');
        Observer.Expect('b.isder', 'yes:call.der');
        Observer.Expect('b.isder2', 'yes:call.der2');
        Observer.Expect('d.base', 'call.base');
        Observer.Expect('d.der', 'call.der');
        Observer.Expect('d2.base', 'call.base');
        Observer.Expect('d2.der2', 'call.der2');
        Observer.Verify();
    end;

    [Test]
    procedure Three_Split()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB Three";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        D2: Interface "LT IXB IDer2";
    begin
        E := E::Split;
        B := E;
        D := E;
        D2 := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('b.isder2', H.IsDer2(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Observe('d2.base', D2.Base());
        Observer.Observe('d2.der2', D2.Der2());
        Observer.Expect('b.base', 'cbase.base');
        Observer.Expect('b.isder', 'no');
        Observer.Expect('b.isder2', 'no');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Expect('d2.base', 'cder2.base');
        Observer.Expect('d2.der2', 'cder2.der2');
        Observer.Verify();
    end;

    [Test]
    procedure Defaults_Values()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB Defaults";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Plain;
        B := E;
        D := E;
        Observer.Observe('plain.b.base', B.Base());
        Observer.Observe('plain.b.isder', H.IsDer(B));
        Observer.Observe('plain.d.base', D.Base());
        Observer.Observe('plain.d.der', D.Der());
        E := E::OwnDer;
        B := E;
        D := E;
        Observer.Observe('ownder.b.base', B.Base());
        Observer.Observe('ownder.b.isder', H.IsDer(B));
        Observer.Observe('ownder.d.base', D.Base());
        Observer.Observe('ownder.d.der', D.Der());
        Observer.Expect('plain.b.base', 'cbase.base');
        Observer.Expect('plain.b.isder', 'no');
        Observer.Expect('plain.d.base', 'cder.base');
        Observer.Expect('plain.d.der', 'cder.der');
        Observer.Expect('ownder.b.base', 'cbase.base');
        Observer.Expect('ownder.b.isder', 'no');
        Observer.Expect('ownder.d.base', 'call.base');
        Observer.Expect('ownder.d.der', 'call.der');
        Observer.Verify();
    end;

    [Test]
    procedure NoValues_BaseOnlyExt()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB NoValues";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        D2: Interface "LT IXB IDer2";
    begin
        E := E::BaseOnly;
        B := E;
        D := E;
        D2 := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('b.isder2', H.IsDer2(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Observe('d2.base', D2.Base());
        Observer.Observe('d2.der2', D2.Der2());
        Observer.Expect('b.base', 'cbase.base');
        Observer.Expect('b.isder', 'no');
        Observer.Expect('b.isder2', 'no');
        Observer.Expect('d.base', 'cder.base');
        Observer.Expect('d.der', 'cder.der');
        Observer.Expect('d2.base', 'cder2.base');
        Observer.Expect('d2.der2', 'cder2.der2');
        Observer.Verify();
    end;

    [Test]
    procedure NoValues_AllOwnExt()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB NoValues";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
        D2: Interface "LT IXB IDer2";
    begin
        E := E::AllOwn;
        B := E;
        D := E;
        D2 := E;
        Observer.Observe('b.base', B.Base());
        Observer.Observe('b.isder', H.IsDer(B));
        Observer.Observe('d.base', D.Base());
        Observer.Observe('d.der', D.Der());
        Observer.Observe('d2.der2', D2.Der2());
        Observer.Expect('b.base', 'call.base');
        Observer.Expect('b.isder', 'yes:call.der');
        Observer.Expect('d.base', 'call.base');
        Observer.Expect('d.der', 'call.der');
        Observer.Expect('d2.der2', 'call.der2');
        Observer.Verify();
    end;

    [Test]
    procedure NoValues2_Ext()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB NoValues2";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::BaseOnly;
        B := E;
        D := E;
        Observer.Observe('baseonly.b.base', B.Base());
        Observer.Observe('baseonly.b.isder', H.IsDer(B));
        Observer.Observe('baseonly.d.base', D.Base());
        Observer.Observe('baseonly.d.der', D.Der());
        E := E::BothDer;
        B := E;
        D := E;
        Observer.Observe('bothder.b.base', B.Base());
        Observer.Observe('bothder.b.isder', H.IsDer(B));
        Observer.Observe('bothder.d.base', D.Base());
        Observer.Observe('bothder.d.der', D.Der());
        Observer.Expect('baseonly.b.base', 'cbase.base');
        Observer.Expect('baseonly.b.isder', 'no');
        Observer.Expect('baseonly.d.base', 'cder.base');
        Observer.Expect('baseonly.d.der', 'cder.der');
        Observer.Expect('bothder.b.base', 'cder.base');
        Observer.Expect('bothder.b.isder', 'yes:cder.der');
        Observer.Expect('bothder.d.base', 'call.base');
        Observer.Expect('bothder.d.der', 'call.der');
        Observer.Verify();
    end;

    [Test]
    procedure NoValues_UnsetToBase()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB NoValues";
        B: Interface "LT IXB IBase";
    begin
        Observer.Observe('ordinal', Format(E.AsInteger()));
        asserterror
        begin
            B := E;
            Error('assigned');
        end;
        Observer.Observe('assign', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('ordinal', '0');
        Observer.Expect('assign', 'Enum does not contain value 0.');
        Observer.Expect('code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure NoValues_UnsetToDer()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB NoValues";
        D: Interface "LT IXB IDer";
    begin
        asserterror
        begin
            D := E;
            Error('assigned:' + D.Der());
        end;
        Observer.Observe('assign', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('assign', 'Enum does not contain value 0.');
        Observer.Expect('code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure Targets_ParamAndReturn()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB BothBD";
        N: Enum "LT IXB NoValues";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        E := E::Split;
        Observer.Observe('param.base', H.BaseOf(E));
        Observer.Observe('param.der', H.DerOf(E));
        B := H.BaseFromBothBD(E);
        Observer.Observe('ret.base', B.Base());
        Observer.Observe('ret.base.isder', H.IsDer(B));
        D := H.DerFromBothBD(E);
        Observer.Observe('ret.der', D.Base() + '/' + D.Der());
        N := N::BaseOnly;
        Observer.Observe('nv.param.base', H.BaseOf(N));
        Observer.Observe('nv.param.der', H.DerOf(N));
        B := H.BaseFromNoValues(N);
        Observer.Observe('nv.ret.base', B.Base());
        D := H.DerFromNoValues(N);
        Observer.Observe('nv.ret.der', D.Base() + '/' + D.Der());
        Observer.Expect('param.base', 'cbase.base');
        Observer.Expect('param.der', 'cder.base/cder.der');
        Observer.Expect('ret.base', 'cbase.base');
        Observer.Expect('ret.base.isder', 'no');
        Observer.Expect('ret.der', 'cder.base/cder.der');
        Observer.Expect('nv.param.base', 'cbase.base');
        Observer.Expect('nv.param.der', 'cder.base/cder.der');
        Observer.Expect('nv.ret.base', 'cbase.base');
        Observer.Expect('nv.ret.der', 'cder.base/cder.der');
        Observer.Verify();
    end;
}

codeunit 93691 "LT IXB Enum Unmatched"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Empty_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB Empty";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        Observer.Observe('ordinal', Format(E.AsInteger()));
        asserterror
        begin
            B := E;
            Error('assigned');
        end;
        Observer.ObserveError('tobase');
        asserterror
        begin
            D := E;
            Error('assigned');
        end;
        Observer.ObserveError('toder');
        asserterror
        begin
            D := E;
            Error('called:' + D.Der());
        end;
        Observer.ObserveError('toder.call');
        Observer.Expect('ordinal', '0');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Expect('toder|text', 'Enum does not contain value 0.');
        Observer.Expect('toder|code', 'ArgumentOutOfRange');
        Observer.Expect('toder.call|text', 'Enum does not contain value 0.');
        Observer.Expect('toder.call|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure Empty_FromInteger()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB Empty";
        B: Interface "LT IXB IBase";
    begin
        asserterror
        begin
            E := Enum::"LT IXB Empty".FromInteger(7);
            Error('converted:' + Format(E.AsInteger()));
        end;
        Observer.ObserveError('frominteger');
        asserterror
        begin
            E := Enum::"LT IXB Empty".FromInteger(7);
            B := E;
            Error('assigned');
        end;
        Observer.ObserveError('tobase');
        Observer.Expect('frominteger|text', 'converted:7');
        Observer.Expect('frominteger|code', 'Dialog');
        Observer.Expect('tobase|text', 'Enum does not contain value 7.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure From1_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB From1";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        Observer.Observe('ordinal', Format(E.AsInteger()));
        asserterror
        begin
            B := E;
            Error('assigned');
        end;
        Observer.ObserveError('tobase');
        asserterror
        begin
            D := E;
            Error('assigned');
        end;
        Observer.ObserveError('toder');
        Observer.Expect('ordinal', '0');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Expect('toder|text', 'Enum does not contain value 0.');
        Observer.Expect('toder|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure From1DerDef_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB From1 DerDef";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        asserterror
        begin
            B := E;
            Error('assigned');
        end;
        Observer.ObserveError('tobase');
        asserterror
        begin
            D := E;
            Error('called:' + D.Base() + '/' + D.Der());
        end;
        Observer.ObserveError('toder');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Expect('toder|text', 'Enum does not contain value 0.');
        Observer.Expect('toder|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure From1BothDef_Unmatched()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT IXB From1 BothDef";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        asserterror
        begin
            B := E;
            Error('called:' + B.Base());
        end;
        Observer.ObserveError('tobase');
        asserterror
        begin
            D := E;
            Error('called:' + D.Base() + '/' + D.Der());
        end;
        Observer.ObserveError('toder');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Expect('toder|text', 'Enum does not contain value 0.');
        Observer.Expect('toder|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure Empty_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT IXB Cast Runner";
    begin
        ClearLastError();
        Runner.SetMode(1);
        Observer.Observe('tobase.run', Format(Runner.Run()));
        Observer.ObserveError('tobase');
        Clear(Runner);
        Runner.SetMode(2);
        Observer.Observe('toder.run', Format(Runner.Run()));
        Observer.ObserveError('toder');
        Observer.Expect('tobase.run', 'No');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Expect('toder.run', 'No');
        Observer.Expect('toder|text', 'Enum does not contain value 0.');
        Observer.Expect('toder|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure From1_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT IXB Cast Runner";
    begin
        ClearLastError();
        Runner.SetMode(3);
        Observer.Observe('tobase.run', Format(Runner.Run()));
        Observer.ObserveError('tobase');
        Clear(Runner);
        Runner.SetMode(4);
        Observer.Observe('toder.run', Format(Runner.Run()));
        Observer.ObserveError('toder');
        Observer.Expect('tobase.run', 'No');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Expect('toder.run', 'No');
        Observer.Expect('toder|text', 'Enum does not contain value 0.');
        Observer.Expect('toder|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure Empty_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT IXB Cast Runner";
    begin
        ClearLastError();
        Observer.Observe('tobase.try', Format(Runner.TryToBase()));
        Observer.ObserveError('tobase');
        Observer.Expect('tobase.try', 'No');
        Observer.Expect('tobase|text', 'Enum does not contain value 0.');
        Observer.Expect('tobase|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;
}

codeunit 93689 "LT IXB Cast Runner"
{
    var
        Mode: Integer;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;

    trigger OnRun()
    var
        Empty: Enum "LT IXB Empty";
        From1: Enum "LT IXB From1";
        B: Interface "LT IXB IBase";
        D: Interface "LT IXB IDer";
    begin
        case Mode of
            1:
                B := Empty;
            2:
                D := Empty;
            3:
                B := From1;
            4:
                D := From1;
        end;
    end;

    [TryFunction]
    procedure TryToBase()
    var
        Empty: Enum "LT IXB Empty";
        B: Interface "LT IXB IBase";
    begin
        B := Empty;
    end;
}
