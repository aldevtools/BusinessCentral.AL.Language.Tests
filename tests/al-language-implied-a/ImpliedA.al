// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app A of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: declares System Application only, no `application`: publishes the event OnPing every other app subscribes to.
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62752 "IA A Pub"
{
    procedure Ping(): Text
    var
        Log: Text;
    begin
        OnPing(Log);
        exit(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing(var Log: Text)
    begin
    end;

    // al-runner issue 10149: a second event of a corpus app, subscribed by B (no `application`), E2a and E (form E) and H4
    // (declares Base Application).
    procedure Pong(): Text
    var
        Log: Text;
    begin
        OnPong(Log);
        exit(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPong(var Log: Text)
    begin
    end;
}
