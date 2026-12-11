// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Log and publisher app of the subscriber order probe (al-runner issue 10149, review of al-runner PR 10138).
// Role: holds the SingleInstance log "OA Log", the publisher "OA Pub" (events OnPingI integration, OnPingB business, and RaiseTags which calls Upgrade Tag.SetAllUpgradeTags, the publisher of OnGetPerCompanyUpgradeTags in System Application) and "OA Probe"; declares System Application only.
// Read by tests/al-language-subord-app/SubscriberOrderTests.al. Published only by the CI job test-subscriber-order.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62840 "OA Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        FirstCount: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry;
    end;

    procedure SameCount(Count: Integer): Boolean
    begin
        if FirstCount < 0 then
            FirstCount := Count;
        exit(Count = FirstCount);
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        FirstCount := -1;
        exit(Result);
    end;
}

codeunit 62841 "OA Pub"
{
    procedure RaiseTags(): Text
    var
        Log: Codeunit "OA Log";
        UpgradeTag: Codeunit "Upgrade Tag";
    begin
        Log.Take();
        UpgradeTag.SetAllUpgradeTags();
        exit(Log.Take());
    end;

    procedure PingI(): Text
    var
        Log: Text;
    begin
        OnPingI(Log);
        exit(Log);
    end;

    procedure PingB(): Text
    var
        Log: Text;
    begin
        OnPingB(Log);
        exit(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPingI(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnPingB(var Log: Text)
    begin
    end;
}

codeunit 62842 "OA Probe"
{
    procedure Join(Tags: List of [Code[250]]): Text
    var
        Tag: Code[250];
        Result: Text;
    begin
        foreach Tag in Tags do
            Result += Tag + '|';
        exit(Result);
    end;

    procedure Flags(Tags: List of [Code[250]]): Text
    begin

        exit(Flags2(Tags));
    end;

    procedure Flags2(Tags: List of [Code[250]]): Text
    var
        Log: Codeunit "OA Log";
        Result: Text;
    begin
        Result += Mark(Tags, 'a', 'MS-345417-UPGRADETAGSINITIALZIED-20200303');
        Result += Mark(Tags, 'b', 'MS-427843-MOVEUSERLOGIN-03032022');
        Result += Mark(Tags, 'f', 'MS-471519-ADDIMPLEMENTATIONEXTENSIBILITY-20231206');
        Result += Mark(Tags, 'x', '284963-TIMEREGISTRATIONAPI-READONLY-20181010');
        Result += Mark(Tags, 'y', 'MS-311677-STANDARDSALESCODE-20190517');
        if Log.SameCount(Tags.Count()) then
            Result += 'c';
        exit(Result);
    end;

    procedure Mark(Tags: List of [Code[250]]; Letter: Text; Tag: Code[250]): Text
    begin
        if Tags.Contains(Tag) then
            exit(Letter + ',');
        exit('');
    end;
}
