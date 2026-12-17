// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-overview
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 61132 "LT SN Table Maker" and table 61132 "LT SN Shared Table" (namespace
//   LT.SN.Alpha, AL Language XApp A) and its twin table 61112 "LT SN Shared Table" (namespace LT.SN.Beta, AL Language XApp B).
// Lead: the return type of a procedure names a table by its plain name; a caller in another namespace that declares a table of that
// name reads the member of the returned record.
//
// This file is in namespace LT.SN.Beta, whose own "LT SN Shared Table" has no field "Alpha Note" and no procedure AlphaText. It calls
// Make of codeunit LT.SN.Alpha."LT SN Table Maker", declared `Make() Result: Record "LT SN Shared Table"` in namespace LT.SN.Alpha,
// and reads a member of the result that only the Alpha twin has: the return type is resolved in the namespace of the declaring object.
// Measured on a local BC 29.1.57326.59053 service tier; BC 27.5, 28.5 and 29.0 by the corpus CI matrix.
namespace LT.SN.Beta;

codeunit 77101 "LT NS Return Type Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReturnType_FieldOfResult()
    var
        Observer: Codeunit "Probe Observer";
        Maker: Codeunit LT.SN.Alpha."LT SN Table Maker";
    begin
        Initialize();
        Observer.Observe('field', Maker.Make()."Alpha Note");
        Observer.Expect('field', 'made in alpha');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnType_MethodOfResult()
    var
        Observer: Codeunit "Probe Observer";
        Maker: Codeunit LT.SN.Alpha."LT SN Table Maker";
    begin
        Initialize();
        Observer.Observe('method', Maker.Make().AlphaText());
        Observer.Expect('method', 'alpha:made in alpha');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Alpha: Record LT.SN.Alpha."LT SN Shared Table";
        Beta: Record "LT SN Shared Table";
    begin
        Alpha.DeleteAll();
        Beta.DeleteAll();
    end;
}
