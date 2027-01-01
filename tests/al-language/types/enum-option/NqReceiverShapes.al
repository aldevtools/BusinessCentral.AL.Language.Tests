// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-overview
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021 "Assert"); enum 70021 "NQ Probe Kind" (NqEnumDefs.al), enum 94800 NqPlainShapeKind (NqShapeEnum.al)
// Probe: al-runner issue 10633. Receiver forms of a namespace-qualified enum name without `using`, from a file with another
//   namespace: Names, Ordinals, an unquoted enum name, quoted namespace parts, other letter case, and local variables that
//   carry the name of the enum or of a namespace part. The rejected forms are must-not-compile cases.
// BC versions: 27, 28, 29
namespace XYZ.Probe.Callers;

codeunit 94804 "NQ Receiver Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure QualifiedReceiver_NamesAndOrdinals()
    begin
        Assert.AreEqual('One', XYZ.Probe.Kinds."NQ Probe Kind".Names().Get(2), 'Names');
        Assert.AreEqual(1, XYZ.Probe.Kinds."NQ Probe Kind".Ordinals().Get(2), 'Ordinals');
        Assert.AreEqual('P1', XYZ.Probe.Kinds.NqPlainShapeKind.Names().Get(2), 'Names, unquoted enum name');
    end;

    [Test]
    procedure QualifiedReceiver_UnquotedQuotedPartsAndCase()
    begin
        Assert.AreEqual('P1', Format(XYZ.Probe.Kinds.NqPlainShapeKind.FromInteger(3)), 'unquoted enum name');
        Assert.AreEqual('P1', Format(XYZ.Probe.Kinds.NqPlainShapeKind::P1), 'unquoted enum name, ::');
        Assert.AreEqual('One', Format("XYZ"."Probe"."Kinds"."NQ Probe Kind".FromInteger(1)), 'quoted namespace parts');
        Assert.AreEqual('One', Format(xyz.PROBE.kinds."nq probe kind".FromInteger(1)), 'other letter case');
    end;

    [Test]
    procedure QualifiedName_LocalVariableWithLastPartName()
    var
        Kinds: Integer;
    begin
        Kinds := 1;
        Assert.AreEqual('One', Format(XYZ.Probe.Kinds."NQ Probe Kind".FromInteger(Kinds)), 'variable named like the last part');
    end;

    [Test]
    procedure EnumKeyword_IgnoresAVariableWithTheFirstPartName()
    var
        XYZ: Integer;
    begin
        XYZ := 3;
        Assert.AreEqual('P1', Format(Enum::XYZ.Probe.Kinds.NqPlainShapeKind::P1), 'Enum::Ns.Name::Value');
        Assert.AreEqual(3, XYZ, 'the variable');
    end;
}
