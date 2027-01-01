// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (tests/al-language-xapp-a/IxXeEnums.al: interfaces, enums,
//   default and unknown-value codeunits) and cross-app fixture B (tests/al-language-xapp-b/IxXeEnumExt.al: enumextension values and
//   their codeunits); self-contained objects 93990-93996 (enumextensions and codeunits of the test app, runner 93995, test codeunit 93996)
// Facts: al-runner issue 10156 (runner pull request 10163): the cross-app layout of System Application's "Email Connector": the
//   enum, its interfaces (a base interface, an interface that extends it, an unrelated interface) and the default and unknown-value
//   codeunits are in app A, the enumextension values and the codeunits they name are in app B and in the test app. Variables of
//   each interface are assigned from (1) an extension value, (2) ordinal 0 (default value of the variable) and FromInteger(7) (no value
//   has them), under asserterror, a guarded Codeunit.Run and a TryFunction (same call shapes as IxEnumOtherInterface.al).
//   The enums (all Extensible): Plain (DefaultImplementation of the unrelated and the derived interface), PlainDefAll
//   (DefaultImplementation of all three), Unk (UnknownValueImplementation of the derived and the unrelated interface, one value of its
//   own in app A, extension values), UnkBase (UnknownValueImplementation of the base interface only), UnkBaseDer (of the base and the
//   derived interface), DefUnk (UnknownValueImplementation of the base, DefaultImplementation of the other two).
//   Results are in the Expect lines; they follow the rules of IxEnumOtherInterface.al in every cell: the codeunit a value names for the
//   interface of the variable, else the DefaultImplementation; for a missing ordinal "Enum does not contain value N." (code
//   ArgumentOutOfRange) when the enum has no UnknownValueImplementation at all, else the UnknownValueImplementation of the
//   interface, else "Unable to cast enum ... to interface at index I. ..." (code Argument). Codeunits and values in other apps change nothing.
//   Compile time (not a test): in an enumextension of app B a value must name a codeunit for every listed interface that has no
//   DefaultImplementation (AL0596); an UnknownValueImplementation does not count. That is why Unk, UnkBase and UnkBaseDer have no
//   value that omits an interface (same diagnostic as must-not-compile cases 3926, 3927, 3929, here across apps).
// Probe: values measured on BC 27.5, 28.5 and 29.0, first in standalone apps (A, B and a test app), then in these apps.
// BC versions: 27, 28, 29

codeunit 93992 "LT XE CBaseT" implements "LT XE IBase"
{
    procedure Base(): Text
    begin
        exit('cbaset.base');
    end;
}

codeunit 93993 "LT XE CDerT" implements "LT XE IDer"
{
    procedure Base(): Text
    begin
        exit('cdert.base');
    end;

    procedure Der(): Text
    begin
        exit('cdert.der');
    end;
}

codeunit 93994 "LT XE COtherT" implements "LT XE IOther"
{
    procedure Other(): Text
    begin
        exit('cothert.other');
    end;
}

enumextension 93990 "LT XE Plain Ext T" extends "LT XE Plain"
{
    value(93990; TAll)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseT", "LT XE IDer" = "LT XE CDerT", "LT XE IOther" = "LT XE COtherT";
    }
}

enumextension 93991 "LT XE Unk Ext T" extends "LT XE Unk"
{
    value(93990; TAll)
    {
        Implementation = "LT XE IBase" = "LT XE CBaseT", "LT XE IDer" = "LT XE CDerT", "LT XE IOther" = "LT XE COtherT";
    }
}

codeunit 93996 "LT XE Cross App Cases"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Cells: 1 Plain, 2 PlainDefAll, 3 Unk, 4 UnkBase, 5 UnkBaseDer, 6 DefUnk. Targets: 1 base, 2 derived, 4 unrelated.
    // Ordinals: 0 (default value of the variable), 7 (FromInteger, no value has it), then the values by name.

    [Test]
    procedure Plain_Missing_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 1, '0=o0,7=o7', '1,2,4');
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
    procedure Plain_Missing_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 1, '0=o0,7=o7', '1,2,4');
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
    procedure Plain_Missing_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 1, '0=o0,7=o7', '1,2,4');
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
    procedure Plain_Values_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 1, '93980=BAll,93981=BNoOther,93982=BBaseOnly,93990=TAll', '1,2,4');
        Observer.Expect('BAll.base|text', 'called:cbaseb.base');
        Observer.Expect('BAll.base|code', 'Dialog');
        Observer.Expect('BAll.der|text', 'called:cderb.base/cderb.der');
        Observer.Expect('BAll.der|code', 'Dialog');
        Observer.Expect('BAll.other|text', 'called:cotherb.other');
        Observer.Expect('BAll.other|code', 'Dialog');
        Observer.Expect('BNoOther.base|text', 'called:cbaseb.base');
        Observer.Expect('BNoOther.base|code', 'Dialog');
        Observer.Expect('BNoOther.der|text', 'called:cderb.base/cderb.der');
        Observer.Expect('BNoOther.der|code', 'Dialog');
        Observer.Expect('BNoOther.other|text', 'called:cotherd.other');
        Observer.Expect('BNoOther.other|code', 'Dialog');
        Observer.Expect('BBaseOnly.base|text', 'called:cbaseb.base');
        Observer.Expect('BBaseOnly.base|code', 'Dialog');
        Observer.Expect('BBaseOnly.der|text', 'called:cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.der|code', 'Dialog');
        Observer.Expect('BBaseOnly.other|text', 'called:cotherd.other');
        Observer.Expect('BBaseOnly.other|code', 'Dialog');
        Observer.Expect('TAll.base|text', 'called:cbaset.base');
        Observer.Expect('TAll.base|code', 'Dialog');
        Observer.Expect('TAll.der|text', 'called:cdert.base/cdert.der');
        Observer.Expect('TAll.der|code', 'Dialog');
        Observer.Expect('TAll.other|text', 'called:cothert.other');
        Observer.Expect('TAll.other|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Values_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 1, '93980=BAll,93981=BNoOther,93982=BBaseOnly,93990=TAll', '1,2,4');
        Observer.Expect('BAll.base.run', 'Yes');
        Observer.Expect('BAll.base.result', 'cbaseb.base');
        Observer.Expect('BAll.der.run', 'Yes');
        Observer.Expect('BAll.der.result', 'cderb.base/cderb.der');
        Observer.Expect('BAll.other.run', 'Yes');
        Observer.Expect('BAll.other.result', 'cotherb.other');
        Observer.Expect('BNoOther.base.run', 'Yes');
        Observer.Expect('BNoOther.base.result', 'cbaseb.base');
        Observer.Expect('BNoOther.der.run', 'Yes');
        Observer.Expect('BNoOther.der.result', 'cderb.base/cderb.der');
        Observer.Expect('BNoOther.other.run', 'Yes');
        Observer.Expect('BNoOther.other.result', 'cotherd.other');
        Observer.Expect('BBaseOnly.base.run', 'Yes');
        Observer.Expect('BBaseOnly.base.result', 'cbaseb.base');
        Observer.Expect('BBaseOnly.der.run', 'Yes');
        Observer.Expect('BBaseOnly.der.result', 'cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.other.run', 'Yes');
        Observer.Expect('BBaseOnly.other.result', 'cotherd.other');
        Observer.Expect('TAll.base.run', 'Yes');
        Observer.Expect('TAll.base.result', 'cbaset.base');
        Observer.Expect('TAll.der.run', 'Yes');
        Observer.Expect('TAll.der.result', 'cdert.base/cdert.der');
        Observer.Expect('TAll.other.run', 'Yes');
        Observer.Expect('TAll.other.result', 'cothert.other');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Values_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 1, '93980=BAll,93981=BNoOther,93982=BBaseOnly,93990=TAll', '1,2,4');
        Observer.Expect('BAll.base.try', 'Yes');
        Observer.Expect('BAll.base.result', 'cbaseb.base');
        Observer.Expect('BAll.der.try', 'Yes');
        Observer.Expect('BAll.der.result', 'cderb.base/cderb.der');
        Observer.Expect('BAll.other.try', 'Yes');
        Observer.Expect('BAll.other.result', 'cotherb.other');
        Observer.Expect('BNoOther.base.try', 'Yes');
        Observer.Expect('BNoOther.base.result', 'cbaseb.base');
        Observer.Expect('BNoOther.der.try', 'Yes');
        Observer.Expect('BNoOther.der.result', 'cderb.base/cderb.der');
        Observer.Expect('BNoOther.other.try', 'Yes');
        Observer.Expect('BNoOther.other.result', 'cotherd.other');
        Observer.Expect('BBaseOnly.base.try', 'Yes');
        Observer.Expect('BBaseOnly.base.result', 'cbaseb.base');
        Observer.Expect('BBaseOnly.der.try', 'Yes');
        Observer.Expect('BBaseOnly.der.result', 'cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.other.try', 'Yes');
        Observer.Expect('BBaseOnly.other.result', 'cotherd.other');
        Observer.Expect('TAll.base.try', 'Yes');
        Observer.Expect('TAll.base.result', 'cbaset.base');
        Observer.Expect('TAll.der.try', 'Yes');
        Observer.Expect('TAll.der.result', 'cdert.base/cdert.der');
        Observer.Expect('TAll.other.try', 'Yes');
        Observer.Expect('TAll.other.result', 'cothert.other');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDefAll_Missing_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 2, '0=o0,7=o7', '1,2,4');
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
    procedure PlainDefAll_Missing_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 2, '0=o0,7=o7', '1,2,4');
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
    procedure PlainDefAll_Missing_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 2, '0=o0,7=o7', '1,2,4');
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
    procedure PlainDefAll_Values_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 2, '93980=BBaseOnly', '1,2,4');
        Observer.Expect('BBaseOnly.base|text', 'called:cbaseb.base');
        Observer.Expect('BBaseOnly.base|code', 'Dialog');
        Observer.Expect('BBaseOnly.der|text', 'called:cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.der|code', 'Dialog');
        Observer.Expect('BBaseOnly.other|text', 'called:cotherd.other');
        Observer.Expect('BBaseOnly.other|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDefAll_Values_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 2, '93980=BBaseOnly', '1,2,4');
        Observer.Expect('BBaseOnly.base.run', 'Yes');
        Observer.Expect('BBaseOnly.base.result', 'cbaseb.base');
        Observer.Expect('BBaseOnly.der.run', 'Yes');
        Observer.Expect('BBaseOnly.der.result', 'cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.other.run', 'Yes');
        Observer.Expect('BBaseOnly.other.result', 'cotherd.other');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDefAll_Values_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 2, '93980=BBaseOnly', '1,2,4');
        Observer.Expect('BBaseOnly.base.try', 'Yes');
        Observer.Expect('BBaseOnly.base.result', 'cbaseb.base');
        Observer.Expect('BBaseOnly.der.try', 'Yes');
        Observer.Expect('BBaseOnly.der.result', 'cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.other.try', 'Yes');
        Observer.Expect('BBaseOnly.other.result', 'cotherd.other');
        Observer.Verify();
    end;

    [Test]
    procedure Unk_Missing_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 3, '0=o0,7=o7', '1,2,4');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT XE Unk'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der|text', 'called:cderu.base/cderu.der');
        Observer.Expect('o0.der|code', 'Dialog');
        Observer.Expect('o0.other|text', 'called:cotheru.other');
        Observer.Expect('o0.other|code', 'Dialog');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT XE Unk'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der|text', 'called:cderu.base/cderu.der');
        Observer.Expect('o7.der|code', 'Dialog');
        Observer.Expect('o7.other|text', 'called:cotheru.other');
        Observer.Expect('o7.other|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Unk_Missing_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 3, '0=o0,7=o7', '1,2,4');
        Observer.Expect('o0.base.run', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT XE Unk'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.run', 'Yes');
        Observer.Expect('o0.der.result', 'cderu.base/cderu.der');
        Observer.Expect('o0.other.run', 'Yes');
        Observer.Expect('o0.other.result', 'cotheru.other');
        Observer.Expect('o7.base.run', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT XE Unk'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.run', 'Yes');
        Observer.Expect('o7.der.result', 'cderu.base/cderu.der');
        Observer.Expect('o7.other.run', 'Yes');
        Observer.Expect('o7.other.result', 'cotheru.other');
        Observer.Verify();
    end;

    [Test]
    procedure Unk_Missing_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 3, '0=o0,7=o7', '1,2,4');
        Observer.Expect('o0.base.try', 'No');
        Observer.Expect('o0.base|text', 'Unable to cast enum ''LT XE Unk'' with value ''0'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o0.base|code', 'Argument');
        Observer.Expect('o0.der.try', 'Yes');
        Observer.Expect('o0.der.result', 'cderu.base/cderu.der');
        Observer.Expect('o0.other.try', 'Yes');
        Observer.Expect('o0.other.result', 'cotheru.other');
        Observer.Expect('o7.base.try', 'No');
        Observer.Expect('o7.base|text', 'Unable to cast enum ''LT XE Unk'' with value ''7'' to interface at index 0. Try to recompile dependent extensions.');
        Observer.Expect('o7.base|code', 'Argument');
        Observer.Expect('o7.der.try', 'Yes');
        Observer.Expect('o7.der.result', 'cderu.base/cderu.der');
        Observer.Expect('o7.other.try', 'Yes');
        Observer.Expect('o7.other.result', 'cotheru.other');
        Observer.Verify();
    end;

    [Test]
    procedure Unk_Values_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 3, '93960=ValA,93980=BAll,93990=TAll', '1,2,4');
        Observer.Expect('ValA.base|text', 'called:cbasev.base');
        Observer.Expect('ValA.base|code', 'Dialog');
        Observer.Expect('ValA.der|text', 'called:cderv.base/cderv.der');
        Observer.Expect('ValA.der|code', 'Dialog');
        Observer.Expect('ValA.other|text', 'called:cotherv.other');
        Observer.Expect('ValA.other|code', 'Dialog');
        Observer.Expect('BAll.base|text', 'called:cbaseb.base');
        Observer.Expect('BAll.base|code', 'Dialog');
        Observer.Expect('BAll.der|text', 'called:cderb.base/cderb.der');
        Observer.Expect('BAll.der|code', 'Dialog');
        Observer.Expect('BAll.other|text', 'called:cotherb.other');
        Observer.Expect('BAll.other|code', 'Dialog');
        Observer.Expect('TAll.base|text', 'called:cbaset.base');
        Observer.Expect('TAll.base|code', 'Dialog');
        Observer.Expect('TAll.der|text', 'called:cdert.base/cdert.der');
        Observer.Expect('TAll.der|code', 'Dialog');
        Observer.Expect('TAll.other|text', 'called:cothert.other');
        Observer.Expect('TAll.other|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Unk_Values_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 3, '93960=ValA,93980=BAll,93990=TAll', '1,2,4');
        Observer.Expect('ValA.base.run', 'Yes');
        Observer.Expect('ValA.base.result', 'cbasev.base');
        Observer.Expect('ValA.der.run', 'Yes');
        Observer.Expect('ValA.der.result', 'cderv.base/cderv.der');
        Observer.Expect('ValA.other.run', 'Yes');
        Observer.Expect('ValA.other.result', 'cotherv.other');
        Observer.Expect('BAll.base.run', 'Yes');
        Observer.Expect('BAll.base.result', 'cbaseb.base');
        Observer.Expect('BAll.der.run', 'Yes');
        Observer.Expect('BAll.der.result', 'cderb.base/cderb.der');
        Observer.Expect('BAll.other.run', 'Yes');
        Observer.Expect('BAll.other.result', 'cotherb.other');
        Observer.Expect('TAll.base.run', 'Yes');
        Observer.Expect('TAll.base.result', 'cbaset.base');
        Observer.Expect('TAll.der.run', 'Yes');
        Observer.Expect('TAll.der.result', 'cdert.base/cdert.der');
        Observer.Expect('TAll.other.run', 'Yes');
        Observer.Expect('TAll.other.result', 'cothert.other');
        Observer.Verify();
    end;

    [Test]
    procedure Unk_Values_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 3, '93960=ValA,93980=BAll,93990=TAll', '1,2,4');
        Observer.Expect('ValA.base.try', 'Yes');
        Observer.Expect('ValA.base.result', 'cbasev.base');
        Observer.Expect('ValA.der.try', 'Yes');
        Observer.Expect('ValA.der.result', 'cderv.base/cderv.der');
        Observer.Expect('ValA.other.try', 'Yes');
        Observer.Expect('ValA.other.result', 'cotherv.other');
        Observer.Expect('BAll.base.try', 'Yes');
        Observer.Expect('BAll.base.result', 'cbaseb.base');
        Observer.Expect('BAll.der.try', 'Yes');
        Observer.Expect('BAll.der.result', 'cderb.base/cderb.der');
        Observer.Expect('BAll.other.try', 'Yes');
        Observer.Expect('BAll.other.result', 'cotherb.other');
        Observer.Expect('TAll.base.try', 'Yes');
        Observer.Expect('TAll.base.result', 'cbaset.base');
        Observer.Expect('TAll.der.try', 'Yes');
        Observer.Expect('TAll.der.result', 'cdert.base/cdert.der');
        Observer.Expect('TAll.other.try', 'Yes');
        Observer.Expect('TAll.other.result', 'cothert.other');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBase_Missing_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 4, '0=o0,7=o7', '1,2');
        Observer.Expect('o0.base|text', 'called:cbaseu.base');
        Observer.Expect('o0.base|code', 'Dialog');
        Observer.Expect('o0.der|text', 'Unable to cast enum ''LT XE UnkBase'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.der|code', 'Argument');
        Observer.Expect('o7.base|text', 'called:cbaseu.base');
        Observer.Expect('o7.base|code', 'Dialog');
        Observer.Expect('o7.der|text', 'Unable to cast enum ''LT XE UnkBase'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.der|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBase_Missing_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 4, '0=o0,7=o7', '1,2');
        Observer.Expect('o0.base.run', 'Yes');
        Observer.Expect('o0.base.result', 'cbaseu.base');
        Observer.Expect('o0.der.run', 'No');
        Observer.Expect('o0.der|text', 'Unable to cast enum ''LT XE UnkBase'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.der|code', 'Argument');
        Observer.Expect('o7.base.run', 'Yes');
        Observer.Expect('o7.base.result', 'cbaseu.base');
        Observer.Expect('o7.der.run', 'No');
        Observer.Expect('o7.der|text', 'Unable to cast enum ''LT XE UnkBase'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.der|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBase_Missing_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 4, '0=o0,7=o7', '1,2');
        Observer.Expect('o0.base.try', 'Yes');
        Observer.Expect('o0.base.result', 'cbaseu.base');
        Observer.Expect('o0.der.try', 'No');
        Observer.Expect('o0.der|text', 'Unable to cast enum ''LT XE UnkBase'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.der|code', 'Argument');
        Observer.Expect('o7.base.try', 'Yes');
        Observer.Expect('o7.base.result', 'cbaseu.base');
        Observer.Expect('o7.der.try', 'No');
        Observer.Expect('o7.der|text', 'Unable to cast enum ''LT XE UnkBase'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.der|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBase_Values_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 4, '93980=BBaseDer', '1,2');
        Observer.Expect('BBaseDer.base|text', 'called:cbaseb.base');
        Observer.Expect('BBaseDer.base|code', 'Dialog');
        Observer.Expect('BBaseDer.der|text', 'called:cderb.base/cderb.der');
        Observer.Expect('BBaseDer.der|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBase_Values_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 4, '93980=BBaseDer', '1,2');
        Observer.Expect('BBaseDer.base.run', 'Yes');
        Observer.Expect('BBaseDer.base.result', 'cbaseb.base');
        Observer.Expect('BBaseDer.der.run', 'Yes');
        Observer.Expect('BBaseDer.der.result', 'cderb.base/cderb.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBase_Values_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 4, '93980=BBaseDer', '1,2');
        Observer.Expect('BBaseDer.base.try', 'Yes');
        Observer.Expect('BBaseDer.base.result', 'cbaseb.base');
        Observer.Expect('BBaseDer.der.try', 'Yes');
        Observer.Expect('BBaseDer.der.result', 'cderb.base/cderb.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBaseDer_Missing_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 5, '0=o0,7=o7', '1,2');
        Observer.Expect('o0.base|text', 'called:cbaseu.base');
        Observer.Expect('o0.base|code', 'Dialog');
        Observer.Expect('o0.der|text', 'called:cderu.base/cderu.der');
        Observer.Expect('o0.der|code', 'Dialog');
        Observer.Expect('o7.base|text', 'called:cbaseu.base');
        Observer.Expect('o7.base|code', 'Dialog');
        Observer.Expect('o7.der|text', 'called:cderu.base/cderu.der');
        Observer.Expect('o7.der|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBaseDer_Missing_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 5, '0=o0,7=o7', '1,2');
        Observer.Expect('o0.base.run', 'Yes');
        Observer.Expect('o0.base.result', 'cbaseu.base');
        Observer.Expect('o0.der.run', 'Yes');
        Observer.Expect('o0.der.result', 'cderu.base/cderu.der');
        Observer.Expect('o7.base.run', 'Yes');
        Observer.Expect('o7.base.result', 'cbaseu.base');
        Observer.Expect('o7.der.run', 'Yes');
        Observer.Expect('o7.der.result', 'cderu.base/cderu.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBaseDer_Missing_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 5, '0=o0,7=o7', '1,2');
        Observer.Expect('o0.base.try', 'Yes');
        Observer.Expect('o0.base.result', 'cbaseu.base');
        Observer.Expect('o0.der.try', 'Yes');
        Observer.Expect('o0.der.result', 'cderu.base/cderu.der');
        Observer.Expect('o7.base.try', 'Yes');
        Observer.Expect('o7.base.result', 'cbaseu.base');
        Observer.Expect('o7.der.try', 'Yes');
        Observer.Expect('o7.der.result', 'cderu.base/cderu.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBaseDer_Values_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 5, '93980=BBaseDer', '1,2');
        Observer.Expect('BBaseDer.base|text', 'called:cbaseb.base');
        Observer.Expect('BBaseDer.base|code', 'Dialog');
        Observer.Expect('BBaseDer.der|text', 'called:cderb.base/cderb.der');
        Observer.Expect('BBaseDer.der|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBaseDer_Values_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 5, '93980=BBaseDer', '1,2');
        Observer.Expect('BBaseDer.base.run', 'Yes');
        Observer.Expect('BBaseDer.base.result', 'cbaseb.base');
        Observer.Expect('BBaseDer.der.run', 'Yes');
        Observer.Expect('BBaseDer.der.result', 'cderb.base/cderb.der');
        Observer.Verify();
    end;

    [Test]
    procedure UnkBaseDer_Values_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 5, '93980=BBaseDer', '1,2');
        Observer.Expect('BBaseDer.base.try', 'Yes');
        Observer.Expect('BBaseDer.base.result', 'cbaseb.base');
        Observer.Expect('BBaseDer.der.try', 'Yes');
        Observer.Expect('BBaseDer.der.result', 'cderb.base/cderb.der');
        Observer.Verify();
    end;

    [Test]
    procedure DefUnk_Missing_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 6, '0=o0,7=o7', '1,2,4');
        Observer.Expect('o0.base|text', 'called:cbaseu.base');
        Observer.Expect('o0.base|code', 'Dialog');
        Observer.Expect('o0.der|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.der|code', 'Argument');
        Observer.Expect('o0.other|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''0'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o0.other|code', 'Argument');
        Observer.Expect('o7.base|text', 'called:cbaseu.base');
        Observer.Expect('o7.base|code', 'Dialog');
        Observer.Expect('o7.der|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.der|code', 'Argument');
        Observer.Expect('o7.other|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''7'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o7.other|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure DefUnk_Missing_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 6, '0=o0,7=o7', '1,2,4');
        Observer.Expect('o0.base.run', 'Yes');
        Observer.Expect('o0.base.result', 'cbaseu.base');
        Observer.Expect('o0.der.run', 'No');
        Observer.Expect('o0.der|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.der|code', 'Argument');
        Observer.Expect('o0.other.run', 'No');
        Observer.Expect('o0.other|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''0'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o0.other|code', 'Argument');
        Observer.Expect('o7.base.run', 'Yes');
        Observer.Expect('o7.base.result', 'cbaseu.base');
        Observer.Expect('o7.der.run', 'No');
        Observer.Expect('o7.der|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.der|code', 'Argument');
        Observer.Expect('o7.other.run', 'No');
        Observer.Expect('o7.other|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''7'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o7.other|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure DefUnk_Missing_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 6, '0=o0,7=o7', '1,2,4');
        Observer.Expect('o0.base.try', 'Yes');
        Observer.Expect('o0.base.result', 'cbaseu.base');
        Observer.Expect('o0.der.try', 'No');
        Observer.Expect('o0.der|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''0'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o0.der|code', 'Argument');
        Observer.Expect('o0.other.try', 'No');
        Observer.Expect('o0.other|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''0'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o0.other|code', 'Argument');
        Observer.Expect('o7.base.try', 'Yes');
        Observer.Expect('o7.base.result', 'cbaseu.base');
        Observer.Expect('o7.der.try', 'No');
        Observer.Expect('o7.der|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''7'' to interface at index 1. Try to recompile dependent extensions.');
        Observer.Expect('o7.der|code', 'Argument');
        Observer.Expect('o7.other.try', 'No');
        Observer.Expect('o7.other|text', 'Unable to cast enum ''LT XE DefUnk'' with value ''7'' to interface at index 2. Try to recompile dependent extensions.');
        Observer.Expect('o7.other|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure DefUnk_Values_Asserterror()
    var
        Observer: Codeunit "Probe Observer";
    begin
        AssertCells(Observer, 6, '93980=BBaseOnly', '1,2,4');
        Observer.Expect('BBaseOnly.base|text', 'called:cbaseb.base');
        Observer.Expect('BBaseOnly.base|code', 'Dialog');
        Observer.Expect('BBaseOnly.der|text', 'called:cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.der|code', 'Dialog');
        Observer.Expect('BBaseOnly.other|text', 'called:cotherd.other');
        Observer.Expect('BBaseOnly.other|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure DefUnk_Values_GuardedRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCells(Observer, 6, '93980=BBaseOnly', '1,2,4');
        Observer.Expect('BBaseOnly.base.run', 'Yes');
        Observer.Expect('BBaseOnly.base.result', 'cbaseb.base');
        Observer.Expect('BBaseOnly.der.run', 'Yes');
        Observer.Expect('BBaseOnly.der.result', 'cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.other.run', 'Yes');
        Observer.Expect('BBaseOnly.other.result', 'cotherd.other');
        Observer.Verify();
    end;

    [Test]
    procedure DefUnk_Values_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCells(Observer, 6, '93980=BBaseOnly', '1,2,4');
        Observer.Expect('BBaseOnly.base.try', 'Yes');
        Observer.Expect('BBaseOnly.base.result', 'cbaseb.base');
        Observer.Expect('BBaseOnly.der.try', 'Yes');
        Observer.Expect('BBaseOnly.der.result', 'cderd.base/cderd.der');
        Observer.Expect('BBaseOnly.other.try', 'Yes');
        Observer.Expect('BBaseOnly.other.result', 'cotherd.other');
        Observer.Verify();
    end;

    local procedure AssertCells(var Observer: Codeunit "Probe Observer"; Cell: Integer; Ordinals: Text; Targets: Text)
    var
        Runner: Codeunit "LT XE Cross App Runner";
        Pair: Text;
        Target: Text;
        Res: Text;
    begin
        foreach Pair in Ordinals.Split(',') do
            foreach Target in Targets.Split(',') do begin
                asserterror
                begin
                    Res := Runner.Assign(Cell, OrdinalOf(Pair), ToTarget(Target));
                    Error('called:' + Res);
                end;
                Observer.ObserveError(CaseName(Pair, ToTarget(Target)));
            end;
    end;

    local procedure RunCells(var Observer: Codeunit "Probe Observer"; Cell: Integer; Ordinals: Text; Targets: Text)
    var
        Runner: Codeunit "LT XE Cross App Runner";
        Pair: Text;
        Target: Text;
        Ok: Boolean;
    begin
        foreach Pair in Ordinals.Split(',') do
            foreach Target in Targets.Split(',') do begin
                ClearLastError();
                Runner.SetCase(Cell, OrdinalOf(Pair), ToTarget(Target));
                Ok := Runner.Run();
                Observer.Observe(CaseName(Pair, ToTarget(Target)) + '.run', Format(Ok));
                if Ok then
                    Observer.Observe(CaseName(Pair, ToTarget(Target)) + '.result', Runner.GetResult())
                else
                    Observer.ObserveError(CaseName(Pair, ToTarget(Target)));
            end;
    end;

    local procedure TryCells(var Observer: Codeunit "Probe Observer"; Cell: Integer; Ordinals: Text; Targets: Text)
    var
        Runner: Codeunit "LT XE Cross App Runner";
        Pair: Text;
        Target: Text;
        Ok: Boolean;
    begin
        foreach Pair in Ordinals.Split(',') do
            foreach Target in Targets.Split(',') do begin
                ClearLastError();
                Ok := Runner.TryAssign(Cell, OrdinalOf(Pair), ToTarget(Target));
                Observer.Observe(CaseName(Pair, ToTarget(Target)) + '.try', Format(Ok));
                if Ok then
                    Observer.Observe(CaseName(Pair, ToTarget(Target)) + '.result', Runner.GetResult())
                else
                    Observer.ObserveError(CaseName(Pair, ToTarget(Target)));
            end;
    end;

    // A pair is '<ordinal>=<label>'.
    local procedure OrdinalOf(Pair: Text) Result: Integer
    begin
        Evaluate(Result, Pair.Split('=').Get(1));
    end;

    local procedure ToTarget(Target: Text) Result: Integer
    begin
        Evaluate(Result, Target);
    end;

    local procedure CaseName(Pair: Text; Target: Integer): Text
    begin
        case Target of
            1:
                exit(Pair.Split('=').Get(2) + '.base');
            2:
                exit(Pair.Split('=').Get(2) + '.der');
            4:
                exit(Pair.Split('=').Get(2) + '.other');
        end;
    end;

}

codeunit 93995 "LT XE Cross App Runner"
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
                exit(AssignPlain(Ordinal, Target));
            2:
                exit(AssignPlainDefAll(Ordinal, Target));
            3:
                exit(AssignUnk(Ordinal, Target));
            4:
                exit(AssignUnkBase(Ordinal, Target));
            5:
                exit(AssignUnkBaseDer(Ordinal, Target));
            6:
                exit(AssignDefUnk(Ordinal, Target));
        end;
    end;

    local procedure AssignPlain(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT XE Plain";
        B: Interface "LT XE IBase";
        D: Interface "LT XE IDer";
        O: Interface "LT XE IOther";
    begin
        case Ordinal of
            0:
                ;
            93980:
                E := E::BAll;
            93981:
                E := E::BNoOther;
            93982:
                E := E::BBaseOnly;
            93990:
                E := E::TAll;
            else
                E := Enum::"LT XE Plain".FromInteger(Ordinal);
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

    local procedure AssignPlainDefAll(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT XE PlainDefAll";
        B: Interface "LT XE IBase";
        D: Interface "LT XE IDer";
        O: Interface "LT XE IOther";
    begin
        case Ordinal of
            0:
                ;
            93980:
                E := E::BBaseOnly;
            else
                E := Enum::"LT XE PlainDefAll".FromInteger(Ordinal);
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

    local procedure AssignUnk(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT XE Unk";
        B: Interface "LT XE IBase";
        D: Interface "LT XE IDer";
        O: Interface "LT XE IOther";
    begin
        case Ordinal of
            0:
                ;
            93960:
                E := E::ValA;
            93980:
                E := E::BAll;
            93990:
                E := E::TAll;
            else
                E := Enum::"LT XE Unk".FromInteger(Ordinal);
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

    local procedure AssignUnkBase(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT XE UnkBase";
        B: Interface "LT XE IBase";
        D: Interface "LT XE IDer";
        O: Interface "LT XE IOther";
    begin
        case Ordinal of
            0:
                ;
            93980:
                E := E::BBaseDer;
            else
                E := Enum::"LT XE UnkBase".FromInteger(Ordinal);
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
        end;
    end;

    local procedure AssignUnkBaseDer(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT XE UnkBaseDer";
        B: Interface "LT XE IBase";
        D: Interface "LT XE IDer";
        O: Interface "LT XE IOther";
    begin
        case Ordinal of
            0:
                ;
            93980:
                E := E::BBaseDer;
            else
                E := Enum::"LT XE UnkBaseDer".FromInteger(Ordinal);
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
        end;
    end;

    local procedure AssignDefUnk(Ordinal: Integer; Target: Integer): Text
    var
        E: Enum "LT XE DefUnk";
        B: Interface "LT XE IBase";
        D: Interface "LT XE IDer";
        O: Interface "LT XE IOther";
    begin
        case Ordinal of
            0:
                ;
            93980:
                E := E::BBaseOnly;
            else
                E := Enum::"LT XE DefUnk".FromInteger(Ordinal);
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

}
