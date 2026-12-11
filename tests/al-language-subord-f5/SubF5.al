// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app OA F5 of the subscriber order probe (al-runner issue 10149, review of al-runner PR 10138).
// Role: floor form: `application` and the log app only (no other declared dependency); app id starts with f8a1c0de.
// Read by tests/al-language-subord-app/SubscriberOrderTests.al. Published only by the CI job test-subscriber-order.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62857 "OA F5 Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", 'OnGetPerCompanyUpgradeTags', '', false, false)]
    local procedure OnTags(var PerCompanyUpgradeTags: List of [Code[250]])
    var
        Log: Codeunit "OA Log";
        Probe: Codeunit "OA Probe";
    begin
        Log.Add('F5(' + Probe.Flags(PerCompanyUpgradeTags) + ');');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OA Pub", 'OnPingI', '', false, false)]
    local procedure OnPingI(var Log: Text)
    begin
        Log += 'F5;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OA Pub", 'OnPingB', '', false, false)]
    local procedure OnPingB(var Log: Text)
    begin
        Log += 'F5;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Doc. Management", 'OnAfterTableSignFactor', '', false, false)]
    local procedure OnSign(TableNo: Integer; var Sign: Integer)
    var
        Log: Codeunit "OA Log";
    begin
        Log.Add('F5=' + Format(Sign) + ';');
    end;
}
