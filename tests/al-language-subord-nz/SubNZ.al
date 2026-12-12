// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app OA Name Z of the subscriber order probe (al-runner issue 10149, review of al-runner PR 10138).
// Role: form E: `application` floor, System Application and the log app; app id starts with 51a1c0de.
// Read by tests/al-language-subord-app/SubscriberOrderTests.al. Published only by the CI job test-subscriber-order.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62864 "OA NZ Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", 'OnGetPerCompanyUpgradeTags', '', false, false)]
    local procedure OnTags(var PerCompanyUpgradeTags: List of [Code[250]])
    var
        Log: Codeunit "OA Log";
        Probe: Codeunit "OA Probe";
    begin
        Log.Add('NZ(' + Probe.Flags(PerCompanyUpgradeTags) + ');');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OA Pub", 'OnPingI', '', false, false)]
    local procedure OnPingI(var Log: Text)
    begin
        Log += 'NZ;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OA Pub", 'OnPingB', '', false, false)]
    local procedure OnPingB(var Log: Text)
    begin
        Log += 'NZ;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Doc. Management", 'OnAfterTableSignFactor', '', false, false)]
    local procedure OnSign(TableNo: Integer; var Sign: Integer)
    var
        Log: Codeunit "OA Log";
    begin
        Log.Add('NZ=' + Format(Sign) + ';');
    end;
}
