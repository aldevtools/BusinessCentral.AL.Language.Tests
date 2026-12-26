// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A "LT CMFK Log" (96291), "LT CMFK Hub" (96292, procedure Unmeasured), "LT CMFK XA Install"
//   (96293), "LT CMFK XA Subs" (96294) in tests/al-language-xapp-a/CmFkInstallXa.al; XApp B "LT CMFK XB Install" (96298) and
//   "LT CMFK XB Tests" (96296, CmFkUnmeasuredXb.al); XApp D "LT CMFK XD Install" (96307) and "LT CMFK XD Tests" (96306,
//   CmFkUnmeasuredXd.al).
// Probe: al-runner issue 6924, second probe after CmFkInstallTests.al. The install code of A, B and D (per company and per database)
//   and A's OnCompanyOpen subscriber (in install sessions) run the hub's reads; this codeunit runs them in the test session and
//   compares. The reads the first probe does not make: the CodeUnit Metadata columns SingleInstance, InherentPermissions,
//   InherentEntitlements, TestType, RequiredTestIsolation and "AL Namespace" (read by field number, and as filters), the shapes of
//   "Test Suite Mgt." SelectTestMethodsByRange (filter on ID and SubType Test, with and without TestType and RequiredTestIsolation)
//   and SelectTestMethodsByExtension (filter on App ID and SubType Test), the rows of the platform's System app (blank App ID), and
//   the Feature Key columns Description, Learn More Link, Mandatory By, Can Try, Is One Way, Data Update Required, Mandatory By
//   Version and Description In English (read, and as filters). B and D have no dependency path: each install reads the other's
//   test codeunit. CI installs D before B, but the facts are asserted as relations to what NavApp.GetModuleInfo finds in the same
//   session, so they hold in either order.
//   Environment values (row counts, ids of the System app, feature key texts) are never asserted; only relations to the test session.
// Measured on BC 27.5, 28.5 and 29.0 (the CI legs of this pull request; the test session and the install sessions of A, B and D), 2026-11-30.
//   The main app installs after A, B and D, so in their install sessions it has no CodeUnit Metadata row yet ("... of the main app has a row" = No).
//   - In the install code of A, B and D, per company and per database, and in A's OnCompanyOpen subscriber in the install sessions
//     of A, B and D: a target codeunit has a CodeUnit Metadata row exactly when NavApp.GetModuleInfo finds its app (the rule of
//     CmFkInstallTests.al), and a row that is there has the test session's SingleInstance, InherentPermissions,
//     InherentEntitlements, TestType, RequiredTestIsolation and "AL Namespace". Filters on those columns, and the shapes of
//     SelectTestMethodsByRange and SelectTestMethodsByExtension, keep the test session's rows of the apps that have rows.
//   - B and D (no dependency path): each install sees its own test codeunit with the test session's columns; it sees the other's
//     test codeunit exactly when the other app was installed before it, and exactly one of the two sees the other.
//   - The rows of the platform's System app (blank App ID): the same count and ids as in the test session in every install
//     session, and a Get finds each of them.
//   - Feature Key: the same rows with the same Description, Learn More Link, Mandatory By, Can Try, Is One Way, Data Update
//     Required, Mandatory By Version and Description In English as in the test session, and the same counts under a filter on each.
//   - No read raised.
// BC versions: 27 - 29
codeunit 75665 "LT CMFK Unmeasured Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Hub: Codeunit "LT CMFK Hub";
        TestWho: Label 'TESTU', Locked = true;
        TestPhase: Label 'u', Locked = true;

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

    local procedure Add(var Agg: Text; Value: Text)
    begin
        if Agg = '' then
            Agg := Value
        else
            if not (' / ' + Agg + ' / ').Contains(' / ' + Value + ' / ') then
                Agg += ' / ' + Value;
    end;

    // Whether the owner app of a target codeunit is found by NavApp.GetModuleInfo in the session (Z: the main app).
    local procedure OwnerFound(Who: Text; Phase: Text; Company: Text; Id: Integer): Boolean
    begin
        exit(Val(Who, Phase, Company, 'mod:' + Hub.UOwner(Id)) = Format(true));
    end;

    local procedure RowsVsModule(Who: Text; Phase: Text; Company: Text): Text
    var
        Id: Integer;
        Bad: Text;
    begin
        foreach Id in Hub.UTargets() do
            if (Val(Who, Phase, Company, 'ucol:' + Format(Id)) <> 'no row') <> OwnerFound(Who, Phase, Company, Id) then
                Bad += ' ' + Format(Id);
        if Bad = '' then
            exit('all agree');
        exit('differ for' + Bad);
    end;

    local procedure ColumnsVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Id: Integer;
        Value: Text;
        Bad: Text;
    begin
        foreach Id in Hub.UTargets() do begin
            Value := Val(Who, Phase, Company, 'ucol:' + Format(Id));
            if (Value <> 'no row') and (Value <> TestVal('ucol:' + Format(Id))) then
                Bad += ' ' + Format(Id);
        end;
        if Bad = '' then
            exit('all equal');
        exit('differ for' + Bad);
    end;

    // The test session's id list of a filter, without the ids whose owner app the session does not find.
    local procedure ExpectedIds(Who: Text; Phase: Text; Company: Text; Item: Text): Text
    var
        IdText: Text;
        Id: Integer;
        Result: Text;
    begin
        if TestVal(Item) = '' then
            exit('');
        foreach IdText in TestVal(Item).Split(',') do begin
            Evaluate(Id, IdText);
            if OwnerFound(Who, Phase, Company, Id) then begin
                if Result <> '' then
                    Result += ',';
                Result += IdText;
            end;
        end;
        exit(Result);
    end;

    local procedure FiltersVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        I: Integer;
        Bad: Text;
    begin
        for I := 1 to Hub.UFilterCount() do
            if Val(Who, Phase, Company, 'uflt:' + Format(I)) <> ExpectedIds(Who, Phase, Company, 'uflt:' + Format(I)) then
                Bad += ' ' + Format(I);
        if Bad = '' then
            exit('all match');
        exit('differ for' + Bad);
    end;

    local procedure ByAppVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Letter: Text;
        Expected: Text;
        Bad: Text;
    begin
        foreach Letter in 'A,B,D'.Split(',') do begin
            Expected := '0';
            if Val(Who, Phase, Company, 'mod:' + Letter) = Format(true) then
                Expected := TestVal('uext:' + Letter);
            if Val(Who, Phase, Company, 'uext:' + Letter) <> Expected then
                Bad += Letter;
        end;
        if Bad = '' then
            exit('all match');
        exit('differ for ' + Bad);
    end;

    local procedure Same(Value: Text; Test: Text): Text
    begin
        if Value = Test then
            exit('equal');
        exit('differs');
    end;

    // The number of Feature Key rows whose unmeasured columns differ from the test session's, and the row counts.
    local procedure FeatureColumnsVsTest(Who: Text; Phase: Text; Company: Text): Text
    var
        Row: Record "LT CMFK Log";
        Rows: Integer;
        TestRows: Integer;
        Bad: Integer;
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetFilter(Item, 'uxk:*');
        if Row.FindSet() then
            repeat
                Rows += 1;
                if Row.Value <> TestVal(Row.Item) then
                    Bad += 1;
            until Row.Next() = 0;
        Row.SetRange(Who, TestWho);
        Row.SetRange(Phase, TestPhase);
        Row.SetRange(Company, CompanyName());
        TestRows := Row.Count();
        exit(Format(Bad) + ' differ, rows ' + Same(Format(Rows), Format(TestRows)));
    end;

    local procedure Raised(Who: Text; Phase: Text; Company: Text): Integer
    var
        Row: Record "LT CMFK Log";
        Bad: Integer;
    begin
        Row.SetCurrentKey(Who, Phase, Company, Item);
        Row.SetRange(Who, Who);
        Row.SetRange(Phase, Phase);
        Row.SetRange(Company, Company);
        Row.SetFilter(Item, 'u*');
        if Row.FindSet() then
            repeat
                if Row.Value.StartsWith('raised') then
                    Bad += 1;
            until Row.Next() = 0;
        exit(Bad);
    end;

    // Observes the relations of every company's probe of one session kind; a value is the distinct values over the companies.
    local procedure ObserveRelations(var Observer: Codeunit "Probe Observer"; Label: Text; Who: Text; Phase: Text)
    var
        Company: Text;
        A: array[8] of Text;
    begin
        foreach Company in Companies(Who, Phase) do begin
            Add(A[1], RowsVsModule(Who, Phase, Company));
            Add(A[2], ColumnsVsTest(Who, Phase, Company));
            Add(A[3], FiltersVsTest(Who, Phase, Company));
            Add(A[4], ByAppVsTest(Who, Phase, Company));
            Add(A[5], Same(Val(Who, Phase, Company, 'usys'), TestVal('usys')));
            Add(A[6], FeatureColumnsVsTest(Who, Phase, Company));
            Add(A[7], Same(Val(Who, Phase, Company, 'uxf'), TestVal('uxf')));
            Add(A[8], Format(Raised(Who, Phase, Company)));
        end;
        Observer.Observe(Label + ' target rows vs module info', A[1]);
        Observer.Observe(Label + ' unmeasured columns vs test session', A[2]);
        Observer.Observe(Label + ' filters vs test session', A[3]);
        Observer.Observe(Label + ' test codeunits per app vs test session', A[4]);
        Observer.Observe(Label + ' system app rows vs test session', A[5]);
        Observer.Observe(Label + ' feature key columns vs test session', A[6]);
        Observer.Observe(Label + ' feature key filters vs test session', A[7]);
        Observer.Observe(Label + ' raised', A[8]);
    end;

    // Raw, order-independent facts of the install code of App: whether it reads its own test codeunit (B, D) and the hub's row.
    local procedure ObserveOwn(var Observer: Codeunit "Probe Observer"; App: Text; Phase: Text)
    var
        Company: Text;
        Own: Text;
        HubRow: Text;
        OtherFound: Text;
    begin
        foreach Company in Companies(App, Phase) do begin
            case App of
                'B':
                    Add(Own, Format(Val(App, Phase, Company, 'ucol:96296') <> 'no row'));
                'D':
                    Add(Own, Format(Val(App, Phase, Company, 'ucol:96306') <> 'no row'));
            end;
            Add(HubRow, Format(Val(App, Phase, Company, 'ucol:96292') <> 'no row'));
            Add(OtherFound, Format(Val(App, Phase, Company, 'ucol:75664') <> 'no row'));
        end;
        if App <> 'A' then
            Observer.Observe(App + ' ' + Phase + ' own test codeunit has a row', Own);
        Observer.Observe(App + ' ' + Phase + ' hub of A has a row', HubRow);
        Observer.Observe(App + ' ' + Phase + ' test codeunit of the main app has a row', OtherFound);
    end;

    local procedure InstallCase(var Observer: Codeunit "Probe Observer"; App: Text; Phase: Text)
    begin
        Refresh();
        Observer.Observe(App + ' ' + Phase + ' probed', Format(Companies(App, Phase).Count() > 0));
        ObserveOwn(Observer, App, Phase);
        ObserveRelations(Observer, App + ' ' + Phase, App, Phase);
    end;

    [Test]
    procedure CmFkU_InstallA_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'A', 'co');
        Observer.Expect('A co probed', 'Yes');
        Observer.Expect('A co hub of A has a row', 'Yes');
        Observer.Expect('A co test codeunit of the main app has a row', 'No');
        Observer.Expect('A co target rows vs module info', 'all agree');
        Observer.Expect('A co unmeasured columns vs test session', 'all equal');
        Observer.Expect('A co filters vs test session', 'all match');
        Observer.Expect('A co test codeunits per app vs test session', 'all match');
        Observer.Expect('A co system app rows vs test session', 'equal');
        Observer.Expect('A co feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('A co feature key filters vs test session', 'equal');
        Observer.Expect('A co raised', '0');
        Observer.Verify();
    end;

    [Test]
    procedure CmFkU_InstallA_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'A', 'db');
        Observer.Expect('A db probed', 'Yes');
        Observer.Expect('A db hub of A has a row', 'Yes');
        Observer.Expect('A db test codeunit of the main app has a row', 'No');
        Observer.Expect('A db target rows vs module info', 'all agree');
        Observer.Expect('A db unmeasured columns vs test session', 'all equal');
        Observer.Expect('A db filters vs test session', 'all match');
        Observer.Expect('A db test codeunits per app vs test session', 'all match');
        Observer.Expect('A db system app rows vs test session', 'equal');
        Observer.Expect('A db feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('A db feature key filters vs test session', 'equal');
        Observer.Expect('A db raised', '0');
        Observer.Verify();
    end;

    [Test]
    procedure CmFkU_InstallB_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'B', 'co');
        Observer.Expect('B co probed', 'Yes');
        Observer.Expect('B co own test codeunit has a row', 'Yes');
        Observer.Expect('B co hub of A has a row', 'Yes');
        Observer.Expect('B co test codeunit of the main app has a row', 'No');
        Observer.Expect('B co target rows vs module info', 'all agree');
        Observer.Expect('B co unmeasured columns vs test session', 'all equal');
        Observer.Expect('B co filters vs test session', 'all match');
        Observer.Expect('B co test codeunits per app vs test session', 'all match');
        Observer.Expect('B co system app rows vs test session', 'equal');
        Observer.Expect('B co feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('B co feature key filters vs test session', 'equal');
        Observer.Expect('B co raised', '0');
        Observer.Verify();
    end;

    [Test]
    procedure CmFkU_InstallB_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'B', 'db');
        Observer.Expect('B db probed', 'Yes');
        Observer.Expect('B db own test codeunit has a row', 'Yes');
        Observer.Expect('B db hub of A has a row', 'Yes');
        Observer.Expect('B db test codeunit of the main app has a row', 'No');
        Observer.Expect('B db target rows vs module info', 'all agree');
        Observer.Expect('B db unmeasured columns vs test session', 'all equal');
        Observer.Expect('B db filters vs test session', 'all match');
        Observer.Expect('B db test codeunits per app vs test session', 'all match');
        Observer.Expect('B db system app rows vs test session', 'equal');
        Observer.Expect('B db feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('B db feature key filters vs test session', 'equal');
        Observer.Expect('B db raised', '0');
        Observer.Verify();
    end;

    [Test]
    procedure CmFkU_InstallD_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'D', 'co');
        Observer.Expect('D co probed', 'Yes');
        Observer.Expect('D co own test codeunit has a row', 'Yes');
        Observer.Expect('D co hub of A has a row', 'Yes');
        Observer.Expect('D co test codeunit of the main app has a row', 'No');
        Observer.Expect('D co target rows vs module info', 'all agree');
        Observer.Expect('D co unmeasured columns vs test session', 'all equal');
        Observer.Expect('D co filters vs test session', 'all match');
        Observer.Expect('D co test codeunits per app vs test session', 'all match');
        Observer.Expect('D co system app rows vs test session', 'equal');
        Observer.Expect('D co feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('D co feature key filters vs test session', 'equal');
        Observer.Expect('D co raised', '0');
        Observer.Verify();
    end;

    [Test]
    procedure CmFkU_InstallD_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'D', 'db');
        Observer.Expect('D db probed', 'Yes');
        Observer.Expect('D db own test codeunit has a row', 'Yes');
        Observer.Expect('D db hub of A has a row', 'Yes');
        Observer.Expect('D db test codeunit of the main app has a row', 'No');
        Observer.Expect('D db target rows vs module info', 'all agree');
        Observer.Expect('D db unmeasured columns vs test session', 'all equal');
        Observer.Expect('D db filters vs test session', 'all match');
        Observer.Expect('D db test codeunits per app vs test session', 'all match');
        Observer.Expect('D db system app rows vs test session', 'equal');
        Observer.Expect('D db feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('D db feature key filters vs test session', 'equal');
        Observer.Expect('D db raised', '0');
        Observer.Verify();
    end;

    // B and D in each other's install: whether each sees the other's test codeunit agrees with NavApp.GetModuleInfo (either order).
    [Test]
    procedure CmFkU_TieBD_OtherTestCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Company: Text;
        Phase: Text;
        BSeesD: Text;
        DSeesB: Text;
    begin
        Refresh();
        foreach Phase in 'co,db'.Split(',') do begin
            foreach Company in Companies('B', Phase) do
                Add(BSeesD, Format((Val('B', Phase, Company, 'ucol:96306') <> 'no row') = (Val('B', Phase, Company, 'mod:D') = Format(true))));
            foreach Company in Companies('D', Phase) do
                Add(DSeesB, Format((Val('D', Phase, Company, 'ucol:96296') <> 'no row') = (Val('D', Phase, Company, 'mod:B') = Format(true))));
        end;
        Observer.Observe('B install: row of D test codeunit agrees with module info', BSeesD);
        Observer.Observe('D install: row of B test codeunit agrees with module info', DSeesB);
        // Get(1) needs at least one company with an install run for B and for D; the 'B co probed' notes of the other tests
        // observe that count first, so a run with no company fails there before this line.
        Observer.Observe('exactly one of B and D found the other', Format(
            (Val('B', 'co', Companies('B', 'co').Get(1), 'mod:D') = Format(true)) <>
            (Val('D', 'co', Companies('D', 'co').Get(1), 'mod:B') = Format(true))));
        Observer.Expect('B install: row of D test codeunit agrees with module info', 'Yes');
        Observer.Expect('D install: row of B test codeunit agrees with module info', 'Yes');
        Observer.Expect('exactly one of B and D found the other', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CmFkU_SubscriberOfA_InInstallSessions()
    var
        Observer: Codeunit "Probe Observer";
        App: Text;
    begin
        Refresh();
        foreach App in 'A,B,D'.Split(',') do begin
            Observer.Observe('subscriber probed in the install of ' + App, Format(SubscriberWho(App) <> '<none>'));
            ObserveRelations(Observer, 'subscriber ' + App, SubscriberWho(App), 'oco');
        end;
        Observer.Expect('subscriber probed in the install of A', 'Yes');
        Observer.Expect('subscriber A target rows vs module info', 'all agree');
        Observer.Expect('subscriber A unmeasured columns vs test session', 'all equal');
        Observer.Expect('subscriber A filters vs test session', 'all match');
        Observer.Expect('subscriber A test codeunits per app vs test session', 'all match');
        Observer.Expect('subscriber A system app rows vs test session', 'equal');
        Observer.Expect('subscriber A feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('subscriber A feature key filters vs test session', 'equal');
        Observer.Expect('subscriber A raised', '0');
        Observer.Expect('subscriber probed in the install of B', 'Yes');
        Observer.Expect('subscriber B target rows vs module info', 'all agree');
        Observer.Expect('subscriber B unmeasured columns vs test session', 'all equal');
        Observer.Expect('subscriber B filters vs test session', 'all match');
        Observer.Expect('subscriber B test codeunits per app vs test session', 'all match');
        Observer.Expect('subscriber B system app rows vs test session', 'equal');
        Observer.Expect('subscriber B feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('subscriber B feature key filters vs test session', 'equal');
        Observer.Expect('subscriber B raised', '0');
        Observer.Expect('subscriber probed in the install of D', 'Yes');
        Observer.Expect('subscriber D target rows vs module info', 'all agree');
        Observer.Expect('subscriber D unmeasured columns vs test session', 'all equal');
        Observer.Expect('subscriber D filters vs test session', 'all match');
        Observer.Expect('subscriber D test codeunits per app vs test session', 'all match');
        Observer.Expect('subscriber D system app rows vs test session', 'equal');
        Observer.Expect('subscriber D feature key columns vs test session', '0 differ, rows equal');
        Observer.Expect('subscriber D feature key filters vs test session', 'equal');
        Observer.Expect('subscriber D raised', '0');
        Observer.Verify();
    end;

    // The values in the test session of the codeunits the fixtures declare (the property values are the fixtures' own).
    [Test]
    procedure CmFkU_TestSession_Values()
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
        I: Integer;
    begin
        Refresh();
        foreach Id in Hub.UTargets() do
            Observer.Observe('columns ' + Format(Id), TestVal('ucol:' + Format(Id)));
        for I := 1 to Hub.UFilterCount() do
            Observer.Observe('filter ' + Format(I), TestVal('uflt:' + Format(I)));
        Observer.Observe('test codeunits of A', TestVal('uext:A'));
        Observer.Observe('test codeunits of B', TestVal('uext:B'));
        Observer.Observe('test codeunits of D', TestVal('uext:D'));
        Observer.Observe('system app rows: every one found by Get', Format(SystemGetsAll(TestVal('usys'))));
        Observer.Observe('raised', Format(Raised(TestWho, TestPhase, CompanyName())));
        Observer.Expect('columns 96292', 'No|||None|None||');
        Observer.Expect('columns 96296', 'No|X|X|IntegrationTest|Function||');
        Observer.Expect('columns 96298', 'No|||None|None||');
        Observer.Expect('columns 96306', 'Yes|||UnitTest|Codeunit|ALLanguage.Coverage.CmFkUnmeasured|');
        Observer.Expect('columns 96307', 'No|||None|None||');
        Observer.Expect('columns 75664', 'No|||UnitTest|None||');
        Observer.Expect('filter 1', '75664,96296,96306');
        Observer.Expect('filter 2', '96296');
        Observer.Expect('filter 3', '75664,96306');
        Observer.Expect('filter 4', '96306');
        Observer.Expect('filter 5', '96306');
        Observer.Expect('filter 6', '96306');
        Observer.Expect('filter 7', '96296');
        Observer.Expect('filter 8', '96296');
        Observer.Expect('filter 9', '96292,96298,96307');
        Observer.Expect('test codeunits of A', '0');
        Observer.Expect('test codeunits of B', '1');
        Observer.Expect('test codeunits of D', '1');
        Observer.Expect('system app rows: every one found by Get', 'Yes');
        Observer.Expect('raised', '0');
        Observer.Verify();
    end;

    local procedure SystemGetsAll(Value: Text): Boolean
    var
        Parts: List of [Text];
    begin
        Parts := Value.Split('|');
        if Parts.Count() < 3 then
            exit(false);
        exit(Parts.Get(1) = Parts.Get(3));
    end;
}
