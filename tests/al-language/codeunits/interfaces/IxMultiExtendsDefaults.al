// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 93580-93589, test codeunit 93592
// Facts: al-runner issue 9865, second round: default interface methods (an interface member with a body, runtime 18.0, BC 29) in a
//   family of interfaces that extend a list. A default body in a base interface and in the derived interface; the implementing codeunit
//   omits the member, overrides it, or overrides only some; calls through the derived interface and through each base; a codeunit that
//   implements the bases directly; an enum that implements the derived interface; an interface that extends the derived interface.
//   NOT a test, because it breaks the test: when a base interface has a default member (also with ONE base: `extends IBase`), a call of
//   a default member that the codeunit omits, through a variable of the DERIVED interface, raises "Unexpected CLR exception" ("C#
//   compilation has failed for the application object ... error CS0103: The name 'BaseDef' does not exist in the current context");
//   the test fails, an asserterror does not catch it. It holds for the inherited default members, for a default member of the derived
//   interface itself, for an interface that extends the derived interface, and for an enum. The same call through a variable of a BASE
//   interface works, and so does a call of a member the codeunit overrides, through the derived variable (both below). A derived
//   interface whose bases have only required members can have default members of its own and call them.
//   Runtime 17.1 and earlier refuse a body in an interface, so the whole file is BC29PLUS. Compile-time halves: must-not-compile
//   cases 3896 and later (the same default member in two bases, a derived interface that declares a default member of its base again).
// Probe: values measured on BC 29.0, first in a standalone app, then in this app.
// BC versions: 29
#if BC29PLUS

interface "LT IX IDefBase"
{
    procedure Req(): Text;

    procedure BaseDef(): Text
    begin
        exit('base default');
    end;

    procedure BaseCall(): Text
    begin
        exit('base calls ' + this.Req());
    end;
}

interface "LT IX IDefOther"
{
    procedure OtherDef(): Text
    begin
        exit('other default');
    end;
}

interface "LT IX IDefBoth" extends "LT IX IDefBase", "LT IX IDefOther"
{
    procedure DerivedReq(): Text;

    procedure DerivedDef(): Text
    begin
        exit('derived default');
    end;

    procedure DerivedCall(): Text
    begin
        exit('derived calls ' + this.Req() + ' and ' + this.BaseDef());
    end;
}

interface "LT IX IDefChain" extends "LT IX IDefBoth"
{
    procedure ChainDef(): Text
    begin
        exit('chain default');
    end;
}

codeunit 93580 "LT IX Impl Def Omit" implements "LT IX IDefBoth"
{
    procedure Req(): Text
    begin
        exit('omit req');
    end;

    procedure DerivedReq(): Text
    begin
        exit('omit derived req');
    end;
}

codeunit 93581 "LT IX Impl Def Override" implements "LT IX IDefBoth"
{
    procedure Req(): Text
    begin
        exit('override req');
    end;

    procedure DerivedReq(): Text
    begin
        exit('override derived req');
    end;

    procedure BaseDef(): Text
    begin
        exit('override base def');
    end;

    procedure BaseCall(): Text
    begin
        exit('override base call');
    end;

    procedure OtherDef(): Text
    begin
        exit('override other def');
    end;

    procedure DerivedDef(): Text
    begin
        exit('override derived def');
    end;

    procedure DerivedCall(): Text
    begin
        exit('override derived call');
    end;
}

codeunit 93582 "LT IX Impl Def Part" implements "LT IX IDefBoth"
{
    procedure Req(): Text
    begin
        exit('part req');
    end;

    procedure DerivedReq(): Text
    begin
        exit('part derived req');
    end;

    procedure BaseDef(): Text
    begin
        exit('part base def');
    end;

    procedure DerivedDef(): Text
    begin
        exit('part derived def');
    end;
}

codeunit 93583 "LT IX Impl Def Split" implements "LT IX IDefBase", "LT IX IDefOther"
{
    procedure Req(): Text
    begin
        exit('split req');
    end;
}

codeunit 93584 "LT IX Impl Def Chain" implements "LT IX IDefChain"
{
    procedure Req(): Text
    begin
        exit('chain req');
    end;

    procedure DerivedReq(): Text
    begin
        exit('chain derived req');
    end;
}

enum 93585 "LT IX Def Kind" implements "LT IX IDefBoth"
{
    Extensible = false;

    value(0; Omit)
    {
        Implementation = "LT IX IDefBoth" = "LT IX Impl Def Omit";
    }
    value(1; Override)
    {
        Implementation = "LT IX IDefBoth" = "LT IX Impl Def Override";
    }
}

codeunit 93592 "LT IX Multi Defaults"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Omitted_CalledThroughBaseVariables()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Def Omit";
        B: Interface "LT IX IDefBoth";
        D: Interface "LT IX IDefBase";
        O: Interface "LT IX IDefOther";
    begin
        B := Impl;
        Observer.Observe('req', B.Req());
        Observer.Observe('derived req', B.DerivedReq());
        D := B;
        O := B;
        Observer.Observe('base default via base', D.BaseDef());
        Observer.Observe('base call via base', D.BaseCall());
        Observer.Observe('other default via base', O.OtherDef());
        D := Impl;
        O := Impl;
        Observer.Observe('base default from codeunit', D.BaseDef());
        Observer.Observe('other default from codeunit', O.OtherDef());
        Observer.Expect('req', 'omit req');
        Observer.Expect('derived req', 'omit derived req');
        Observer.Expect('base default via base', 'base default');
        Observer.Expect('base call via base', 'base calls omit req');
        Observer.Expect('other default via base', 'other default');
        Observer.Expect('base default from codeunit', 'base default');
        Observer.Expect('other default from codeunit', 'other default');
        Observer.Verify();
    end;

    [Test]
    procedure Overridden_DerivedAndBases()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Def Override";
        B: Interface "LT IX IDefBoth";
        D: Interface "LT IX IDefBase";
        O: Interface "LT IX IDefOther";
    begin
        B := Impl;
        Observer.Observe('base default', B.BaseDef());
        Observer.Observe('base call', B.BaseCall());
        Observer.Observe('other default', B.OtherDef());
        Observer.Observe('derived default', B.DerivedDef());
        Observer.Observe('derived call', B.DerivedCall());
        D := B;
        O := B;
        Observer.Observe('base default via base', D.BaseDef());
        Observer.Observe('base call via base', D.BaseCall());
        Observer.Observe('other default via base', O.OtherDef());
        Observer.Expect('base default', 'override base def');
        Observer.Expect('base call', 'override base call');
        Observer.Expect('other default', 'override other def');
        Observer.Expect('derived default', 'override derived def');
        Observer.Expect('derived call', 'override derived call');
        Observer.Expect('base default via base', 'override base def');
        Observer.Expect('base call via base', 'override base call');
        Observer.Expect('other default via base', 'override other def');
        Observer.Verify();
    end;

    [Test]
    procedure Partial_OverriddenThroughDerivedOmittedThroughBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Def Part";
        B: Interface "LT IX IDefBoth";
        D: Interface "LT IX IDefBase";
        O: Interface "LT IX IDefOther";
    begin
        B := Impl;
        Observer.Observe('base default', B.BaseDef());
        Observer.Observe('derived default', B.DerivedDef());
        D := B;
        O := B;
        Observer.Observe('base default via base', D.BaseDef());
        Observer.Observe('base call via base', D.BaseCall());
        Observer.Observe('other default via base', O.OtherDef());
        Observer.Expect('base default', 'part base def');
        Observer.Expect('derived default', 'part derived def');
        Observer.Expect('base default via base', 'part base def');
        Observer.Expect('base call via base', 'base calls part req');
        Observer.Expect('other default via base', 'other default');
        Observer.Verify();
    end;

    [Test]
    procedure Split_ImplementsBasesDirectly()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Def Split";
        D: Interface "LT IX IDefBase";
        O: Interface "LT IX IDefOther";
    begin
        D := Impl;
        O := Impl;
        Observer.Observe('req', D.Req());
        Observer.Observe('base default', D.BaseDef());
        Observer.Observe('base call', D.BaseCall());
        Observer.Observe('other default', O.OtherDef());
        Observer.Observe('base is derived', Format(D is "LT IX IDefBoth"));
        Observer.Observe('base is other', Format(D is "LT IX IDefOther"));
        Observer.Expect('req', 'split req');
        Observer.Expect('base default', 'base default');
        Observer.Expect('base call', 'base calls split req');
        Observer.Expect('other default', 'other default');
        Observer.Expect('base is derived', 'No');
        Observer.Expect('base is other', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtendsDerived()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Def Chain";
        C: Interface "LT IX IDefChain";
        B: Interface "LT IX IDefBoth";
        D: Interface "LT IX IDefBase";
        O: Interface "LT IX IDefOther";
    begin
        C := Impl;
        Observer.Observe('req', C.Req());
        Observer.Observe('derived req', C.DerivedReq());
        B := C;
        D := C;
        O := C;
        Observer.Observe('base default via base', D.BaseDef());
        Observer.Observe('base call via base', D.BaseCall());
        Observer.Observe('other default via base', O.OtherDef());
        Observer.Observe('derived req via derived', B.DerivedReq());
        Observer.Expect('req', 'chain req');
        Observer.Expect('derived req', 'chain derived req');
        Observer.Expect('base default via base', 'base default');
        Observer.Expect('base call via base', 'base calls chain req');
        Observer.Expect('other default via base', 'other default');
        Observer.Expect('derived req via derived', 'chain derived req');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_OmitAndOverride()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT IX Def Kind";
        B: Interface "LT IX IDefBoth";
        D: Interface "LT IX IDefBase";
    begin
        Kind := Kind::Omit;
        B := Kind;
        D := B;
        Observer.Observe('omit base default via base', D.BaseDef());
        Observer.Observe('omit derived req', B.DerivedReq());
        Kind := Kind::Override;
        B := Kind;
        Observer.Observe('override base default', B.BaseDef());
        Observer.Observe('override derived call', B.DerivedCall());
        Observer.Expect('omit base default via base', 'base default');
        Observer.Expect('omit derived req', 'omit derived req');
        Observer.Expect('override base default', 'override base def');
        Observer.Expect('override derived call', 'override derived call');
        Observer.Verify();
    end;
}

#endif
