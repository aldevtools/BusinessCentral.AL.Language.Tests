// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-overview
// Scope: in-scope
// Fixtures used: none; the unquoted-name enum of the receiver shape probe (NqReceiverShapes.al).
// local object: the enum's namespace and its unquoted name are under test.
// BC versions: 27, 28, 29
namespace XYZ.Probe.Kinds;

enum 94800 NqPlainShapeKind
{
    value(0; P0) { }
    value(3; P1) { }
    value(4; P2) { }
}
