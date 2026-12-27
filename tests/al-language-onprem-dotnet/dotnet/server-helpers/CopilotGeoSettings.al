// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Assert; self-contained codeunit 99482
// Probe: ALCopilotFunctions.IsWithinGeo and IsWithinEUDB, which the System Application reads in "Copilot Capability Impl".
// Facts: both are settings of the server. The server the corpus runs on answers false, on repeated calls and in a second test.
// Expected values: the same calls in a standalone app on local containers of BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29
dotnet
{
    assembly("Microsoft.Dynamics.Nav.Service.CopilotApi")
    {
        type("Microsoft.Dynamics.Nav.Service.CopilotApi.AL.ALCopilotFunctions"; LtCgCopilotFunctions) { }
    }
}

codeunit 99482 "LT CG Copilot Geo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        CopilotFunctions: DotNet LtCgCopilotFunctions;

    [Test]
    procedure CG_WithinGeo_IsFalse_OnEveryCall()
    begin
        Assert.IsFalse(CopilotFunctions.IsWithinGeo(), 'first call');
        Assert.IsFalse(CopilotFunctions.IsWithinGeo(), 'second call');
    end;

    [Test]
    procedure CG_WithinEUDB_IsFalse_OnEveryCall()
    begin
        Assert.IsFalse(CopilotFunctions.IsWithinEUDB(), 'first call');
        Assert.IsFalse(CopilotFunctions.IsWithinEUDB(), 'second call');
    end;

    [Test]
    procedure CG_BothSettings_InASecondTest_StayFalse()
    var
        Values: Dictionary of [Text, Text];
    begin
        Values.Add('geo', Format(CopilotFunctions.IsWithinGeo()));
        Values.Add('eudb', Format(CopilotFunctions.IsWithinEUDB()));

        Assert.AreEqual('No', Values.Get('geo'), 'IsWithinGeo');
        Assert.AreEqual('No', Values.Get('eudb'), 'IsWithinEUDB');
    end;
}
