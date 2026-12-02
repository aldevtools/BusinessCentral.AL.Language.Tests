// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A "LT PMI Log" (54303), "LT PMI Field Setup" (54306), "LT PMI Hub" (54307),
//   "LT PMI XA Install" (54308), table 54304 and API page 54305 in tests/al-language-xapp-a/PmInstallXa.al; XApp B table 54317,
//   API page 54318 and "LT PMI XB Install" (54319) in tests/al-language-xapp-b/PmInstallXb.al; XApp D table 54320, API page 54321
//   and "LT PMI XD Install" (54322) in tests/al-language-xapp-d/PmInstallXd.al.
// Probe (al-runner issue 9977, probe B): what the virtual table "Page Metadata" shows during an app's install code, next to AllObj
//   and a Validate into a field with TableRelation = AllObj."Object ID" where("Object Type" = const(Table)) (the reporter's install
//   code: it loops over the API pages of a group in Page Metadata and validates each source table into that field). The install
//   code of A, B and D (per database and per company) notes what the hub reads; the last test runs the same reads in the test
//   session. B and D depend on A and have no dependency path to each other. CI publishes and installs the apps one by one (A
//   first), so an app installed later is not published yet during an earlier install. The order of B and D can differ per host,
//   so the facts about B and D in each other's install are asserted as relations to what NavApp.GetModuleInfo finds in the same
//   session ('... matches module').
//   Company names and the number of companies are never asserted; the per-company runs are compared with each other.
// BC result: see the Expect lines; summary in the pull request and in the runner's probe hand-over.
// Not measured: an app that is published but not installed (CI publishes and installs one app at a time), a reinstall or an
//   upgrade of an app, an app with no dependency on A (XApp N, T), Page Metadata columns other than SourceTable, PageType,
//   APIPublisher, APIGroup and Name, page extensions, and the reporter's Insert after the Validate.
// BC versions: 27 - 29
codeunit 54329 "LT PMI Install Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Hub: Codeunit "LT PMI Hub";

    local procedure Val(Who: Text; Phase: Text; Company: Text; Item: Text): Text
    var
        Row: Record "LT PMI Log";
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

    local procedure Companies(Who: Text; Phase: Text): List of [Text]
    var
        Row: Record "LT PMI Log";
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

    local procedure Items(): List of [Text]
    var
        Result: List of [Text];
        Letter: Text;
    begin
        foreach Letter in Hub.Letters() do begin
            Result.Add('mod:' + Letter);
            Result.Add('pm:' + Letter);
            Result.Add('aot:' + Letter);
            Result.Add('aop:' + Letter);
            Result.Add('val:' + Letter);
        end;
        Result.Add('pmset');
        Result.Add('pmcount');
        Result.Add('repro');
        exit(Result);
    end;

    // Yes when every company's run of the per-company install code noted the same values.
    local procedure CompaniesAgree(Who: Text): Text
    var
        Names: List of [Text];
        Item: Text;
        I: Integer;
    begin
        Names := Companies(Who, 'co');
        for I := 2 to Names.Count() do
            foreach Item in Items() do
                if Val(Who, 'co', Names.Get(I), Item) <> Val(Who, 'co', Names.Get(1), Item) then
                    exit('No: ' + Item);
        exit('Yes');
    end;

    // The company of the first per-company run ('' for the per-database run).
    local procedure FirstCompany(Who: Text; Phase: Text): Text
    var
        Names: List of [Text];
    begin
        Names := Companies(Who, Phase);
        if Names.Count() = 0 then
            exit('<no run>');
        exit(Names.Get(1));
    end;

    // The facts of one letter in one session, as absolute values (A in every session, the installing app itself).
    local procedure ObserveLetter(var Observer: Codeunit "Probe Observer"; Who: Text; Phase: Text; Letter: Text)
    var
        Company: Text;
    begin
        Company := FirstCompany(Who, Phase);
        Observer.Observe(Phase + ' ' + Letter + ' module', Val(Who, Phase, Company, 'mod:' + Letter));
        Observer.Observe(Phase + ' ' + Letter + ' page metadata', Val(Who, Phase, Company, 'pm:' + Letter));
        Observer.Observe(Phase + ' ' + Letter + ' allobj table', Val(Who, Phase, Company, 'aot:' + Letter));
        Observer.Observe(Phase + ' ' + Letter + ' allobj page', Val(Who, Phase, Company, 'aop:' + Letter));
        Observer.Observe(Phase + ' ' + Letter + ' validate', Val(Who, Phase, Company, 'val:' + Letter));
    end;

    // The facts of a letter whose install order relative to Who differs per host, as relations to NavApp.GetModuleInfo in the same
    // session: found by Page Metadata and AllObj exactly when the module is found, the same Page Metadata text as the test session,
    // and the validate error of A's install when not found.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Who: Text; Phase: Text; Letter: Text)
    var
        Company: Text;
        Found: Boolean;
    begin
        Company := FirstCompany(Who, Phase);
        Found := Val(Who, Phase, Company, 'mod:' + Letter) = 'Yes';
        if Found then begin
            Observer.Observe(Phase + ' ' + Letter + ' page metadata matches module', Format(Val(Who, Phase, Company, 'pm:' + Letter) = Hub.PmGet(Hub.PageId(Letter))));
            Observer.Observe(Phase + ' ' + Letter + ' allobj table matches module', Format(Val(Who, Phase, Company, 'aot:' + Letter) = 'Yes'));
            Observer.Observe(Phase + ' ' + Letter + ' allobj page matches module', Format(Val(Who, Phase, Company, 'aop:' + Letter) = 'Yes'));
            Observer.Observe(Phase + ' ' + Letter + ' validate matches module', Format(Val(Who, Phase, Company, 'val:' + Letter) = 'ok'));
        end else begin
            Observer.Observe(Phase + ' ' + Letter + ' page metadata matches module', Format(Val(Who, Phase, Company, 'pm:' + Letter) = 'No'));
            Observer.Observe(Phase + ' ' + Letter + ' allobj table matches module', Format(Val(Who, Phase, Company, 'aot:' + Letter) = 'No'));
            Observer.Observe(Phase + ' ' + Letter + ' allobj page matches module', Format(Val(Who, Phase, Company, 'aop:' + Letter) = 'No'));
            Observer.Observe(Phase + ' ' + Letter + ' validate matches module',
                Format(Val(Who, Phase, Company, 'val:' + Letter) = Val('A', 'db', '', 'val:' + Letter)));
        end;
    end;

    // pmset, pmcount and repro as relations: exactly the pages of the apps whose module the session finds, in page id order.
    local procedure ObserveGroup(var Observer: Codeunit "Probe Observer"; Who: Text; Phase: Text)
    var
        Company: Text;
        Letter: Text;
        PmSet: Text;
        Repro: Text;
        Found: Integer;
    begin
        Company := FirstCompany(Who, Phase);
        foreach Letter in Hub.Letters() do
            if Val(Who, Phase, Company, 'mod:' + Letter) = 'Yes' then begin
                Found += 1;
                if PmSet <> '' then begin
                    PmSet += ',';
                    Repro += ' / ';
                end;
                PmSet += Format(Hub.PageId(Letter)) + ':' + Format(Hub.TableId(Letter));
                Repro += Format(Hub.PageId(Letter)) + '=ok';
            end;
        Observer.Observe(Phase + ' api pages match modules', Format(Val(Who, Phase, Company, 'pmset') = PmSet));
        Observer.Observe(Phase + ' api page count matches modules', Format(Val(Who, Phase, Company, 'pmcount') = Format(Found)));
        Observer.Observe(Phase + ' install loop matches modules', Format(Val(Who, Phase, Company, 'repro') = Repro));
    end;

    local procedure ObserveRuns(var Observer: Codeunit "Probe Observer"; Who: Text)
    begin
        Observer.Observe('db runs', Format(Companies(Who, 'db').Count()));
        Observer.Observe('co ran', Format(Companies(Who, 'co').Count() > 0));
        Observer.Observe('co companies agree', CompaniesAgree(Who));
    end;

    [Test]
    procedure PMI_01_AInstall_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
        Letter: Text;
    begin
        ObserveRuns(Observer, 'A');
        foreach Letter in Hub.Letters() do
            ObserveLetter(Observer, 'A', 'db', Letter);
        Observer.Observe('db api pages', Val('A', 'db', '', 'pmset'));
        Observer.Observe('db api page count', Val('A', 'db', '', 'pmcount'));
        Observer.Observe('db install loop', Val('A', 'db', '', 'repro'));
        Observer.Finish();
    end;

    [Test]
    procedure PMI_02_AInstall_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
        Company: Text;
        Letter: Text;
    begin
        foreach Letter in Hub.Letters() do
            ObserveLetter(Observer, 'A', 'co', Letter);
        Company := FirstCompany('A', 'co');
        Observer.Observe('co api pages', Val('A', 'co', Company, 'pmset'));
        Observer.Observe('co api page count', Val('A', 'co', Company, 'pmcount'));
        Observer.Observe('co install loop', Val('A', 'co', Company, 'repro'));
        Observer.Finish();
    end;

    [Test]
    procedure PMI_03_BInstall()
    var
        Observer: Codeunit "Probe Observer";
        Phase: Text;
    begin
        ObserveRuns(Observer, 'B');
        foreach Phase in 'db,co'.Split(',') do begin
            ObserveLetter(Observer, 'B', Phase, 'A');
            ObserveLetter(Observer, 'B', Phase, 'B');
        end;
        Observer.Finish();
    end;

    [Test]
    procedure PMI_04_BInstall_OtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Phase: Text;
    begin
        foreach Phase in 'db,co'.Split(',') do begin
            ObserveRelation(Observer, 'B', Phase, 'D');
            ObserveGroup(Observer, 'B', Phase);
        end;
        Observer.Finish();
    end;

    [Test]
    procedure PMI_05_DInstall()
    var
        Observer: Codeunit "Probe Observer";
        Phase: Text;
    begin
        ObserveRuns(Observer, 'D');
        foreach Phase in 'db,co'.Split(',') do begin
            ObserveLetter(Observer, 'D', Phase, 'A');
            ObserveLetter(Observer, 'D', Phase, 'D');
        end;
        Observer.Finish();
    end;

    [Test]
    procedure PMI_06_DInstall_OtherApp()
    var
        Observer: Codeunit "Probe Observer";
        Phase: Text;
    begin
        foreach Phase in 'db,co'.Split(',') do begin
            ObserveRelation(Observer, 'D', Phase, 'B');
            ObserveGroup(Observer, 'D', Phase);
        end;
        Observer.Finish();
    end;

    [Test]
    procedure PMI_07_TestSession()
    var
        Observer: Codeunit "Probe Observer";
        Letter: Text;
    begin
        foreach Letter in Hub.Letters() do begin
            Observer.Observe(Letter + ' module', Hub.ModuleText(Letter));
            Observer.Observe(Letter + ' page metadata', Hub.PmGet(Hub.PageId(Letter)));
            Observer.Observe(Letter + ' allobj table', Hub.AllObjGet(0, Hub.TableId(Letter)));
            Observer.Observe(Letter + ' allobj page', Hub.AllObjGet(1, Hub.PageId(Letter)));
            Observer.Observe(Letter + ' validate', Hub.ValidateText(Hub.PageId(Letter), Hub.TableId(Letter)));
        end;
        Observer.Observe('api pages', Hub.PmSet());
        Observer.Observe('api page count', Hub.PmCount());
        Observer.Observe('install loop', Hub.Repro());
        Observer.Finish();
    end;
}
