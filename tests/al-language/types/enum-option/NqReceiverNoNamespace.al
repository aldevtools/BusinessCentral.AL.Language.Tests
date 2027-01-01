// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-overview
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021 "Assert"); enum 70021 "NQ Probe Kind" in namespace XYZ.Probe.Kinds (NqEnumDefs.al)
// Probe: al-runner issue 10633. A file with no namespace and no `using` reaches a namespaced enum by its plain name; the
//   qualified receiver XYZ.Probe.Kinds."NQ Probe Kind" does not compile there (must-not-compile case).
// BC versions: 27, 28, 29

codeunit 94805 "NQ Receiver No Namespace"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure PlainName_WithoutUsing_Resolves()
    var
        K: Enum "NQ Probe Kind";
    begin
        Assert.AreEqual('One', Format("NQ Probe Kind".FromInteger(1)), 'receiver');
        Assert.AreEqual('One', Format("NQ Probe Kind"::One), '::');
        Assert.AreEqual('Two', Format(Enum::"NQ Probe Kind".FromInteger(2)), 'Enum:: receiver');
        K := K::Three;
        Assert.AreEqual('Three', Format(K), 'variable type');
    end;

    [Test]
    procedure EnumKeyword_QualifiedName_Resolves()
    var
        K: Enum XYZ.Probe.Kinds."NQ Probe Kind";
    begin
        K := Enum::XYZ.Probe.Kinds."NQ Probe Kind"::Two;
        Assert.AreEqual('Two', Format(K), 'Enum::Ns.Name::Value');
    end;
}
