// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet)
// Fixtures used: Probe Observer (69160); the DnRef codeunits and interfaces in this folder (ids 99140..99149, 99151..99158)
// Probe: what the caller's variable holds when a callee assigns a DotNet parameter that is declared WITHOUT var, for
//   System.Text.StringBuilder, System.Collections.Generic.List`1 and the server class MockGraphQuery (al-runner pull request 11047).
//   Each value starts with the tag of the object: 'A' is the object the caller held, 'B' the one the callee made, 'C' the second one.
// Facts: a by-value DotNet parameter behaves like var in every shape here: plain calls and chains of calls, event publishers and
//   subscribers, interface implementers, TryFunction, array elements. The caller sees the new object while the callee still runs,
//   and keeps it when the callee then raises. Clear in the callee leaves the caller null. A member call on an empty parameter
//   raises DotNetVariableNotCreated. Same for all three classes.
// Expected values: measured on BC on Linux, BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29
dotnet
{
    assembly(mscorlib)
    {
        type("System.Text.StringBuilder"; DnRefStringBuilder) { }
        type("System.Collections.Generic.List`1"; DnRefList) { }
    }
    assembly("Microsoft.Dynamics.Nav.AzureADGraphClient")
    {
        type("Microsoft.Dynamics.Nav.AzureADGraphClient.MockGraphQuery"; DnRefMockGraph) { }
    }
    assembly("Microsoft.Dynamics.Nav.LicensingService.Model")
    {
        type("Microsoft.Dynamics.Nav.LicensingService.Model.UserInfo"; DnRefUserInfo) { }
    }
}
