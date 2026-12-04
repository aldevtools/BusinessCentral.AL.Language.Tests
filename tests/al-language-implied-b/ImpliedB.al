// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app B of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: System Application + A, no `application`.
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62755 "IA B Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPing', '', false, false)]
    local procedure OnPing(var Log: Text)
    begin
        Log += 'B;';
    end;
}

// Subscribers of al-runner issue 10149 (order of one event's subscribers against Base Application's own subscriber):
//   Item Tracking Doc. Management.OnAfterTableSignFactor (Base Application's Asm. Item Tracking Mgt. sets Sign
//   to -1 for Posted Assembly Line), the
//   OnAfterInsertEvent of table Warehouse Employee (Base Application's WhseEmplLocationBuffer clears its filter text), and
//   the event OnPong of fixture A. Each subscriber appends its key to the filter text of the SingleInstance codeunit
//   WhseEmplLocationBuffer (Base Application) or to the Log parameter, so the test reads the order.

codeunit 62758 "IA B Order Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPong', '', false, false)]
    local procedure OnPong(var Log: Text)
    begin
        Log += 'B;';
    end;
}
