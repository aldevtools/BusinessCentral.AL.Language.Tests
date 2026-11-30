// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A "LT CMFK Log" (96291), "LT CMFK Hub" (96292), "LT CMFK XA Install" (96293),
//   "LT CMFK XA Subs" (96294) in tests/al-language-xapp-a/CmFkInstallXa.al; XApp B "LT CMFK XB Install" (96298, CmFkInstallXb.al);
//   XApp D "LT CMFK XD Install" (96307, CmFkInstallXd.al).
// Probe: al-runner issue 6924. What the virtual tables "CodeUnit Metadata" (2000000137) and "Feature Key" (2000000211) show in an
//   install session, compared with the test session. The install code of A, B and D (per company and per database) and A's
//   OnCompanyOpen subscriber (only in install sessions) note what the hub reads; this codeunit runs the same reads in the test
//   session. B and D depend on A and have no dependency path to each other; C depends on A, B and D; N and T do not depend on A.
//   CI publishes and installs the apps one by one (A, D, B, C, N, T, ..., the main app Z last), so an app installed later is not
//   published yet during an earlier install. The order of B and D can differ per host, so the facts about B and D in each other's
//   install are asserted as relations to what NavApp.GetModuleInfo finds in the same session.
//   Environment values (row counts, app ids, feature key names) are never asserted; only relations to the test session.
// BC versions: 27 - 29
codeunit 75664 "LT CMFK Install Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Hub: Codeunit "LT CMFK Hub";
        TestWho: Label 'TEST', Locked = true;
        TestPhase: Label 't', Locked = true;

    local procedure Refresh()
    var
        Row: Record "LT CMFK Log";
    begin
        Row.SetRange(Who, TestWho);
        Row.DeleteAll();
        Hub.Probe(TestWho, TestPhase);
    end;

    local procedure Val(Who: Text; Phase: Text; Company: Text; Item: Text): Text
    var
        Row: Record "LT CMFK Log";
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetRange(Item, Item);
        if Row.FindFirst() then
            exit(Row.Value);
        exit('<none>');
    end;

    local procedure TestVal(Item: Text): Text
    begin
        exit(Val(TestWho, TestPhase, CompanyName(), Item));
    end;

    local procedure Companies(Who: Text; Phase: Text): List of [Text]
    var
        Row: Record "LT CMFK Log";
        Result: List of [Text];
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Item, 'start');
        if Row.FindSet() then
            repeat
                if not Result.Contains(Row.Company) then
                    Result.Add(Row.Company);
            until Row.Next() = 0;
        exit(Result);
    end;

    // The Who of A's subscriber probe in the install session of App: the found set with the fewest letters that contains App.
    local procedure SubscriberWho(App: Text): Text
    var
        Row: Record "LT CMFK Log";
        Best: Text;
    begin
        Best := '<none>';
        Row.SetRange(Phase, 'oco');
        Row.SetRange(Item, 'start');
        if Row.FindSet() then
            repeat
                if CopyStr(Row.Who, 3).Contains(App) then
                    if (Best = '<none>') or (StrLen(Row.Who) < StrLen(Best)) then
                        Best := Row.Who;
            until Row.Next() = 0;
        exit(Best);
    end;

    local procedure Found(Value: Text): Boolean
    begin
        exit(Value.StartsWith('Yes'));
    end;

    local procedure Add(var Agg: Text; Value: Text)
    begin
        if Agg = '' then
            Agg := Value
        else
            if not (' / ' + Agg + ' / ').Contains(' / ' + Value + ' / ') then
                Agg += ' / ' + Value;
    end;

    // Letters whose Get result disagrees with NavApp.GetModuleInfo in the same session ('all' when none).
    local procedure GetVsModule(Who: Text; Phase: Text; Company: Text): Text
    var
        Letter: Text;
        Bad: Text;
    begin
        foreach Letter in Hub.Letters() do
            if Found(Val(Who, Phase, Company, 'get:' + Letter)) <> (Val(Who, Phase, Company, 'mod:' + Letter) = 'Yes') then
                Bad += Letter;
        if Bad = '' then
            exit('all agree');
        exit('differ for ' + Bad);
    end;

    local procedure SetVsGet(Who: Text; Phase: Text; Company: Text): Text
    var
        Letter: Text;
        Bad: Text;
        Expected: Text;
    begin
        foreach Letter in Hub.Letters() do begin
            Expected := '0';
            if Found(Val(Who, Phase, Company, 'get:' + Letter)) then
                Expected := '1';
            if Val(Who, Phase, Company, 'set:' + Letter) <> Expected then
                Bad += Letter;
        end;
        if Bad = '' then
            exit('all agree');
        exit('differ for ' + Bad);
    end;

    local procedure ColumnsVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Letter: Text;
        Value: Text;
        Bad: Text;
    begin
        foreach Letter in Hub.Letters() do begin
            Value := Val(Who, Phase, Company, 'get:' + Letter);
            if Found(Value) and (Value <> TestVal('get:' + Letter)) then
                Bad += Letter;
        end;
        if Bad = '' then
            exit('all equal');
        exit('differ for ' + Bad);
    end;

    local procedure CountVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Mine: Integer;
        Theirs: Integer;
    begin
        if not Evaluate(Mine, Val(Who, Phase, Company, 'count')) then
            exit('no count: ' + Val(Who, Phase, Company, 'count'));
        Evaluate(Theirs, TestVal('count'));
        if Mine < Theirs then
            exit('fewer');
        if Mine = Theirs then
            exit('equal');
        exit('more');
    end;

    // The number of App IDs whose row count in the session differs from the test session's count.
    local procedure GroupsVsTest(Who: Text; Phase: Text; Company: Text): Integer
    var
        Row: Record "LT CMFK Log";
        Bad: Integer;
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetFilter(Item, 'cm:*');
        if Row.FindSet() then
            repeat
                if Row.Value <> TestVal(Row.Item) then
                    Bad += 1;
            until Row.Next() = 0;
        exit(Bad);
    end;

    local procedure IsNullApp(Item: Text): Boolean
    var
        Null: Guid;
    begin
        exit(Item.EndsWith(Format(Null)));
    end;

    // App IDs (not the empty one, not Skip) with CodeUnit Metadata rows in the session but no "NAV App Installed App" row.
    local procedure RowsNotInstalled(Who: Text; Phase: Text; Company: Text; Skip: Text): Integer
    var
        Row: Record "LT CMFK Log";
        AppText: Text;
        Bad: Integer;
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetFilter(Item, 'cm:*');
        if Row.FindSet() then
            repeat
                AppText := CopyStr(Row.Item, 4);
                if not IsNullApp(Row.Item) and (AppText <> Skip) then
                    if Val(Who, Phase, Company, 'inst:' + AppText) = '<none>' then
                        Bad += 1;
            until Row.Next() = 0;
        exit(Bad);
    end;

    // Installed apps that have CodeUnit Metadata rows in the test session but none in the session.
    local procedure InstalledWithoutRows(Who: Text; Phase: Text; Company: Text): Integer
    var
        Row: Record "LT CMFK Log";
        AppText: Text;
        Bad: Integer;
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetFilter(Item, 'inst:*');
        if Row.FindSet() then
            repeat
                AppText := CopyStr(Row.Item, 6);
                if (TestVal('cm:' + AppText) <> '<none>') and (Val(Who, Phase, Company, 'cm:' + AppText) = '<none>') then
                    Bad += 1;
            until Row.Next() = 0;
        exit(Bad);
    end;

    // The session's Count of SetRange(ID, 96290, 96309) against the test-session rows of that block whose app has rows in the session.
    local procedure RangeVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Meta: Record "CodeUnit Metadata";
        Expected: Integer;
    begin
        Meta.SetRange(ID, Hub.RangeLow(), Hub.RangeHigh());
        if Meta.FindSet() then
            repeat
                if Val(Who, Phase, Company, 'cm:' + Format(Meta."App ID")) <> '<none>' then
                    Expected += 1;
            until Meta.Next() = 0;
        if Val(Who, Phase, Company, 'range') = Format(Expected, 0, 9) then
            exit('matches');
        exit('differs');
    end;

    local procedure FeatureKeysVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Row: Record "LT CMFK Log";
        Bad: Integer;
    begin
        if Val(Who, Phase, Company, 'fk:error') <> '<none>' then
            exit('error');
        if Val(Who, Phase, Company, 'fkn') <> TestVal('fkn') then
            exit('other row count');
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetFilter(Item, 'fk:*');
        if Row.FindSet() then
            repeat
                if Row.Value <> TestVal(Row.Item) then
                    Bad += 1;
            until Row.Next() = 0;
        if Bad = 0 then
            exit('equal');
        exit(Format(Bad) + ' rows differ');
    end;

    local procedure Errors(Who: Text; Phase: Text; Company: Text): Integer
    var
        Row: Record "LT CMFK Log";
        Bad: Integer;
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        if Row.FindSet() then
            repeat
                if Row.Value.StartsWith('error') or Row.Item.EndsWith(':error') then
                    Bad += 1;
            until Row.Next() = 0;
        exit(Bad);
    end;

    // Observes the relations of every company's probe of one session kind; a value is the distinct values over the companies.
    local procedure ObserveRelations(var Observer: Codeunit "Probe Observer"; Label: Text; Who: Text; Phase: Text; Skip: Text)
    var
        Company: Text;
        A: array[11] of Text;
    begin
        foreach Company in Companies(Who, Phase) do begin
            Add(A[1], GetVsModule(Who, Phase, Company));
            Add(A[2], SetVsGet(Who, Phase, Company));
            Add(A[3], ColumnsVsTest(Who, Phase, Company));
            Add(A[4], CountVsTest(Who, Phase, Company));
            Add(A[5], Format(GroupsVsTest(Who, Phase, Company)));
            Add(A[6], Format(RowsNotInstalled(Who, Phase, Company, Skip)));
            Add(A[7], Format(InstalledWithoutRows(Who, Phase, Company)));
            Add(A[8], RangeVsTest(Who, Phase, Company));
            Add(A[9], FeatureKeysVsTest(Who, Phase, Company));
            Add(A[10], Format(Errors(Who, Phase, Company)));
            Add(A[11], Val(Who, Phase, Company, 'nf:get') + ' ' + Val(Who, Phase, Company, 'nf:set'));
        end;
        Observer.Observe(Label + ' get vs module info', A[1]);
        Observer.Observe(Label + ' findset vs get', A[2]);
        Observer.Observe(Label + ' columns vs test session', A[3]);
        Observer.Observe(Label + ' count vs test session', A[4]);
        Observer.Observe(Label + ' app groups differing from test session', A[5]);
        Observer.Observe(Label + ' apps with rows not installed', A[6]);
        Observer.Observe(Label + ' installed apps without rows', A[7]);
        Observer.Observe(Label + ' range count', A[8]);
        Observer.Observe(Label + ' feature keys vs test session', A[9]);
        Observer.Observe(Label + ' errors', A[10]);
        Observer.Observe(Label + ' no-codeunit get and findset rows', A[11]);
    end;

    // Raw, order-independent facts of the install code of App: its own codeunit, A's, C's (installed after A, B and D), Z's (last).
    local procedure ObserveOwn(var Observer: Codeunit "Probe Observer"; App: Text; Phase: Text)
    var
        Company: Text;
        Letter: Text;
        Letters: List of [Text];
        Value: Text;
        SelfInstalled: Text;
    begin
        Letters.Add(App);
        if App <> 'A' then
            Letters.Add('A');
        Letters.Add('C');
        Letters.Add('Z');
        foreach Letter in Letters do begin
            Value := '';
            foreach Company in Companies(App, Phase) do
                Add(Value, Format(Found(Val(App, Phase, Company, 'get:' + Letter))));
            Observer.Observe(App + ' ' + Phase + ' get ' + Letter, Value);
        end;
        foreach Company in Companies(App, Phase) do
            Add(SelfInstalled, Format(Val(App, Phase, Company, 'inst:' + Format(HubAppId(App))) <> '<none>'));
        Observer.Observe(App + ' ' + Phase + ' own app in NAV App Installed App', SelfInstalled);
    end;

    local procedure HubAppId(Letter: Text): Guid
    var
        Id: Guid;
    begin
        Evaluate(Id, Hub.AppIdText(Letter));
        exit(Id);
    end;

    local procedure InstallCase(App: Text; Phase: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Refresh();
        ObserveOwn(Observer, App, Phase);
        ObserveRelations(Observer, App + ' ' + Phase, App, Phase, Format(HubAppId(App)));
        Observer.Finish();
    end;

    local procedure SubscriberCase(App: Text)
    var
        Observer: Codeunit "Probe Observer";
        Who: Text;
    begin
        Refresh();
        Who := SubscriberWho(App);
        Observer.Observe('subscriber probed in the install of ' + App, Format(Who <> '<none>'));
        Observer.Observe('subscriber in the install of ' + App + ' finds C', Format(Who.Contains('C')));
        ObserveRelations(Observer, 'subscriber ' + App, Who, 'oco', '');
        Observer.Finish();
    end;

    [Test]
    procedure CmFk_InstallCode_AllRan()
    var
        Observer: Codeunit "Probe Observer";
        App: Text;
        Apps: List of [Text];
        Company: Text;
        Value: Text;
    begin
        Apps := 'A,B,D'.Split(',');
        foreach App in Apps do begin
            Observer.Observe('install ' + App + ' per company probed', Format(Companies(App, 'co').Count() > 0));
            Observer.Observe('install ' + App + ' per database probed', Format(Companies(App, 'db').Count() > 0));
            Value := '';
            foreach Company in Companies(App, 'db') do
                if Company = '' then
                    Add(Value, 'blank')
                else
                    Add(Value, 'not blank');
            Observer.Observe('install ' + App + ' per database company', Value);
        end;
        Observer.Finish();
    end;

    [Test]
    procedure CmFk_InstallA_PerCompany()
    begin
        InstallCase('A', 'co');
    end;

    [Test]
    procedure CmFk_InstallA_PerDatabase()
    begin
        InstallCase('A', 'db');
    end;

    [Test]
    procedure CmFk_InstallB_PerCompany()
    begin
        InstallCase('B', 'co');
    end;

    [Test]
    procedure CmFk_InstallB_PerDatabase()
    begin
        InstallCase('B', 'db');
    end;

    [Test]
    procedure CmFk_InstallD_PerCompany()
    begin
        InstallCase('D', 'co');
    end;

    [Test]
    procedure CmFk_InstallD_PerDatabase()
    begin
        InstallCase('D', 'db');
    end;

    [Test]
    procedure CmFk_SubscriberOfA_InInstallOfA()
    begin
        SubscriberCase('A');
    end;

    [Test]
    procedure CmFk_SubscriberOfA_InInstallOfB()
    begin
        SubscriberCase('B');
    end;

    [Test]
    procedure CmFk_SubscriberOfA_InInstallOfD()
    begin
        SubscriberCase('D');
    end;

    // Every install session A's subscriber probed (A's, B's, D's and those of the apps installed after them, the main app's included).
    [Test]
    procedure CmFk_Subscriber_EveryInstallSession()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT CMFK Log";
        Whos: List of [Text];
        Who: Text;
        Company: Text;
        Bad: Integer;
        FkBad: Integer;
    begin
        Refresh();
        Row.SetRange(Phase, 'oco');
        Row.SetRange(Item, 'start');
        if Row.FindSet() then
            repeat
                if not Whos.Contains(Row.Who) then
                    Whos.Add(Row.Who);
            until Row.Next() = 0;
        foreach Who in Whos do
            foreach Company in Companies(Who, 'oco') do begin
                if (GetVsModule(Who, 'oco', Company) <> 'all agree') or (SetVsGet(Who, 'oco', Company) <> 'all agree') or
                   (ColumnsVsTest(Who, 'oco', Company) <> 'all equal') or (GroupsVsTest(Who, 'oco', Company) <> 0) or
                   (InstalledWithoutRows(Who, 'oco', Company) <> 0) or (RangeVsTest(Who, 'oco', Company) <> 'matches') or
                   (Errors(Who, 'oco', Company) <> 0)
                then
                    Bad += 1;
                if FeatureKeysVsTest(Who, 'oco', Company) <> 'equal' then
                    FkBad += 1;
            end;
        Observer.Observe('sessions with at least 3 found sets', Format(Whos.Count() >= 3));
        Observer.Observe('subscriber probes whose CodeUnit Metadata reads break a relation', Format(Bad));
        Observer.Observe('subscriber probes whose Feature Key rows differ from the test session', Format(FkBad));
        Observer.Observe('main app found by a subscriber probe', Format(SubscriberWho('Z') <> '<none>'));
        Observer.Finish();
    end;

    // The columns the test session reads for the probe's own codeunits, and the id with no codeunit.
    [Test]
    procedure CmFk_TestSession_OwnColumns()
    var
        Observer: Codeunit "Probe Observer";
        Letter: Text;
        Own: List of [Text];
    begin
        Refresh();
        Own := 'A,B,D,Z'.Split(',');
        foreach Letter in Own do
            Observer.Observe('test session get ' + Letter, TestVal('get:' + Letter));
        foreach Letter in Hub.Letters() do
            Observer.Observe('test session findset rows ' + Letter, TestVal('set:' + Letter));
        Observer.Observe('test session no-codeunit get', TestVal('nf:get'));
        Observer.Observe('test session no-codeunit findset rows', TestVal('nf:set'));
        Observer.Observe('test session errors', Format(Errors(TestWho, TestPhase, CompanyName())));
        Observer.Finish();
    end;
}
