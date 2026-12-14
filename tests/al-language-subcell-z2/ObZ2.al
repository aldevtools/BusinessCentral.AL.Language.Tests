// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app OB Z2 of the subscriber order cells: empty dependency list, `platform` and `application` set; app id starts with 50; subscribes to the events TSP (T: Upgrade Tag.OnGetPerCompanyUpgradeTags, D: OnGetPerDatabaseUpgradeTags, S: Item Tracking Doc. Management.OnAfterTableSignFactor, M: Data Upgrade Mgt..OnIsUpgradeInProgress, P: User Settings.OnGetSettingsPageID).
// Probe: al-runner PR 10138 review round 4, finding HIGH 2 (the order of event subscribers across Microsoft apps and corpus apps for combined
//   sets of apps, for apps with an empty dependency list, and for manual subscribers). Written against BC 29.0, 28.5 and 27.5 as standalone
//   apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 64902 "OB Z2 Sub"
{
    SingleInstance = true;

    var
        SeenM: Text;

    procedure Seen(): Text
    begin
        exit(SeenM);
    end;

    procedure ClearSeen()
    begin
        SeenM := '';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", 'OnGetPerCompanyUpgradeTags', '', false, false)]
    local procedure OnT(var PerCompanyUpgradeTags: List of [Code[250]])
    begin
        PerCompanyUpgradeTags.Add('OBZ2');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Doc. Management", 'OnAfterTableSignFactor', '', false, false)]
    local procedure OnS(TableNo: Integer; var Sign: Integer)
    begin
        Sign := Sign * 10 + 3;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"User Settings", 'OnGetSettingsPageID', '', false, false)]
    local procedure OnP(var SettingsPageID: Integer)
    begin
        if SettingsPageID = Page::"User Settings" then
            SettingsPageID := 0;
        SettingsPageID := SettingsPageID * 10 + 3;
    end;
}
