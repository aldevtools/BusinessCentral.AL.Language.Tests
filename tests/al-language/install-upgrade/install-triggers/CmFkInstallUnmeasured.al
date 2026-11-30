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
// Measured: see the procedures; facts in plain words are in the pull request.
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
        Observer.Finish();
    end;

    [Test]
    procedure CmFkU_InstallA_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'A', 'db');
        Observer.Finish();
    end;

    [Test]
    procedure CmFkU_InstallB_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'B', 'co');
        Observer.Finish();
    end;

    [Test]
    procedure CmFkU_InstallB_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'B', 'db');
        Observer.Finish();
    end;

    [Test]
    procedure CmFkU_InstallD_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'D', 'co');
        Observer.Finish();
    end;

    [Test]
    procedure CmFkU_InstallD_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InstallCase(Observer, 'D', 'db');
        Observer.Finish();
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
        Observer.Observe('exactly one of B and D found the other', Format(
            (Val('B', 'co', Companies('B', 'co').Get(1), 'mod:D') = Format(true)) <>
            (Val('D', 'co', Companies('D', 'co').Get(1), 'mod:B') = Format(true))));
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
