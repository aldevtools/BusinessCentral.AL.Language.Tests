// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ALT ChangeCompany Lib (codeunit 69972, TestRecordChangeCompanyRows.al, a second company);
//   the BYS objects of ByValueCompanyState.al. Own object: codeunit 89535.
// local object: the state of a record of an own table handed by value is what is under test.
// Probe (al-runner issue 11257): the same cells as ByValueCompanyState.al with a caller that did no ChangeCompany.
// Measured on: BC 28.5 (standalone); the pull request CI proves the corpus form on every version.
//   O is the other company, S the session company. Session rows are named S1..S5, the other company's O1..O6.

codeunit 89535 "BYS Session Caller View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Tools: Codeunit "BYS Tools";
        Callee: Codeunit "BYS Callee";
        Log: Codeunit "BYS Log";
        Lib: Codeunit "ALT ChangeCompany Lib";

    local procedure OtherCompany(): Text[30]
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    local procedure Start()
    begin
        Lib.DeleteCompany();
        Lib.InsertCompany();
    end;

    local procedure Finish(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Line: Record "BYS Line";
        Shared: Record "BYS Shared";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Shared.DeleteAll();
        Row.ChangeCompany(OtherCompany());
        Line.ChangeCompany(OtherCompany());
        Row.DeleteAll();
        Line.DeleteAll();
        Lib.DeleteCompany();
        Observer.Verify();
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
    end;

    local procedure Seed()
    var
        Shared: Record "BYS Shared";
        i: Integer;
    begin
        Log.Reset();
        SeedCompany(CompanyName(), 'S', 5, 1);
        SeedCompany(OtherCompany(), 'O', 6, 1000);
        Shared.DeleteAll();
        for i := 1 to 5 do begin
            Shared.Init();
            Shared.Id := i;
            Shared.Name := 'G' + Format(i);
            Shared.Amount := i;
            Shared.Insert();
        end;
        Commit();
    end;

    local procedure SeedCompany(Company: Text[30]; Letter: Text[1]; Rows: Integer; Factor: Integer)
    var
        Row: Record "BYS Row";
        Line: Record "BYS Line";
        i: Integer;
    begin
        Row.ChangeCompany(Company);
        Line.ChangeCompany(Company);
        Row.DeleteAll();
        Line.DeleteAll();
        for i := 1 to Rows do begin
            Row.Init();
            Row.Id := i;
            Row.Name := Letter + Format(i);
            if i in [2, 3, 5] then
                Row.Status := Row.Status::Posted
            else
                Row.Status := Row.Status::Open;
            Row.Amount := i * 10 * Factor;
            Row.Doc := 'D' + Format(i);
            Row.Insert();
            Line.Init();
            Line."Row Id" := i;
            Line."Line No." := 1;
            Line.Amount := i * Factor;
            Line.Insert();
            Line."Line No." := 2;
            Line.Amount := 100 * Factor;
            Line.Insert();
        end;
    end;

    local procedure SeedTemp(var Row: Record "BYS Row" temporary)
    var
        i: Integer;
    begin
        for i := 1 to 4 do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'T' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure AfterAuto(var Row: Record "BYS Row"): Text
    var
        Text: Text;
    begin
        Text := Tools.Light(Row);
        if Row.Find('-') then
            Text += ' found=' + Row.Name + ' auto=' + Format(Row.Total);
        exit(Text);
    end;

    local procedure Kept(How: Text; var Row: Record "BYS Row"): Text
    var
        Keeper: Codeunit "BYS Keep";
    begin
        case How of
            'assign':
                begin
                    Keeper.Assign(Row);
                    exit(Keeper.ReadKept());
                end;
            'copy':
                begin
                    Keeper.CopyIt(Row);
                    exit(Keeper.ReadKept());
                end;
            'value':
                begin
                    Keeper.AsValue(Row);
                    exit(Keeper.ReadValue());
                end;
        end;
    end;

    local procedure Handed(Route: Text; var Row: Record "BYS Row"): Text
    begin
        case Route of
            'RepView':
                Callee.RepView(Row);
            'RepRun':
                Callee.RepRun(Row);
            'RepRunModal':
                Callee.RepRunModal(Row);
            'XmlExport':
                Callee.XmlExport(Row);
            'PageRun':
                Callee.PageRun(Row);
            'PageView':
                Callee.PageView(Row);
        end;
        exit(Log.Take());
    end;

    [ModalPageHandler]
    procedure ListHandler(var List: TestPage "BYS List")
    begin
        Log.Add('f={' + List.Filter.GetFilter(Id) + '} asc=' + Format(List.Filter.Ascending()) + ' rows=');
        if List.First() then
            repeat
                Log.Add(List.Name.Value());
            until not List.Next();
    end;

    [Test]
    procedure ByValueCopy_CallerInSessionCompany_HasNoFiltersOfOtherGroupsKeyOrIsolation()
    // CLAIM: from a codeunit to a codeunit procedure, a by-value copy of a caller in the session company has no filters of groups 0, 2 and 10, stands in group 0, on the primary key, with isolation level Default and without SetAutoCalcFields, also on a second hop.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoGroup2(Observer);
        DoGroup10(Observer);
        DoStandingG10(Observer);
        DoUpdLock(Observer);
        DoReadUncommitted(Observer);
        DoAutoCalc(Observer);
        DoSecondaryKey(Observer);
        DoSecondaryKeyFiltered(Observer);
        DoStoredMarks(Observer);
        DoChain(Observer);
        DoChainUnread(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_SessionCompanyKeptOrTemporary_HasAFreshView()
    // CLAIM: a by-value copy of a caller in the session company kept in a SingleInstance codeunit, and the stored copy of a temporary record, have no filters and no marks.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoKeepAssign(Observer);
        DoKeepCopy(Observer);
        DoKeepVariant(Observer);
        DoTempToTemp(Observer);
        DoTempToStored(Observer);
        Finish(Observer);
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure ByValueCopy_SessionCompanyHandedOn_ShowsAllRows()
    // CLAIM: with filters, descending order and marks in a caller in the session company, a by-value copy handed to a report, XmlPort, page, FilterPageBuilder or GetUrl gives all rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoReportSetTableView(Observer);
        DoReportRun(Observer);
        DoReportRunModal(Observer);
        DoXmlPortExport(Observer);
        DoPageRunModal(Observer);
        DoPageSetTableView(Observer);
        DoFilterPageBuilder(Observer);
        DoGetUrlCompany(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_SessionCompanySharedTable_HasAFreshView()
    // CLAIM: on a table with DataPerCompany = false, the by-value copy of a caller in the session company has a fresh view.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoSharedView(Observer);
        DoSharedUpdLock(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_SessionCompanyFilterInGroup1_StaysOnTheCopy()
    // CLAIM: a filter in filter group 1 stays on the by-value copy, the group 0 filter does not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoGroup1(Observer);
        Finish(Observer);
    end;

    local procedure DoGroup2(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2, 4);
        Row.FilterGroup(0);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Cell(Observer, 'Group2 before', Before, 'co=S iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={} g2={Id: 2..4} g10={}');
        Cell(Observer, 'Group2 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 g0={} g1={} g2={} g10={}');
        Cell(Observer, 'Group2 after', After, 'co=S iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={} g2={Id: 2..4} g10={}');
    end;

    local procedure DoGroup10(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(10);
        Row.SetRange(Id, 2, 4);
        Row.FilterGroup(0);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Cell(Observer, 'Group10 before', Before, 'co=S iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
        Cell(Observer, 'Group10 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 g0={} g1={} g2={} g10={}');
        Cell(Observer, 'Group10 after', After, 'co=S iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
    end;

    local procedure DoStandingG10(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(10);
        Row.SetRange(Id, 2, 4);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Cell(Observer, 'StandingG10 before', Before, 'co=S iso=Default f={Id: 2..4} grp=10 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
        Cell(Observer, 'StandingG10 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 g0={} g1={} g2={} g10={}');
        Cell(Observer, 'StandingG10 after', After, 'co=S iso=Default f={Id: 2..4} grp=10 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
    end;

    local procedure DoUpdLock(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Before := Tools.State(Row);
        Copy := Callee.Read(Row);
        After := Tools.State(Row);
        Cell(Observer, 'UpdLock before', Before, 'co=S iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'UpdLock copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'UpdLock after', After, 'co=S iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoReadUncommitted(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Before := Tools.State(Row);
        Copy := Callee.Read(Row);
        After := Tools.State(Row);
        Cell(Observer, 'ReadUncommitted before', Before, 'co=S iso=ReadUncommitted f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'ReadUncommitted copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'ReadUncommitted after', After, 'co=S iso=ReadUncommitted f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoAutoCalc(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetAutoCalcFields(Total);
        Before := Tools.State(Row);
        Copy := Callee.ReadAuto(Row);
        After := AfterAuto(Row);
        Cell(Observer, 'AutoCalc before', Before, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'AutoCalc copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes found=S1 auto=0 total now=101 n=5');
        Cell(Observer, 'AutoCalc after', After, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes found=S1 auto=101');
    end;

    local procedure DoSecondaryKey(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetCurrentKey(Status, Name);
        Before := Tools.State(Row);
        Copy := Callee.Read(Row);
        After := Tools.State(Row);
        Cell(Observer, 'SecondaryKey before', Before, 'co=S iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'SecondaryKey copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'SecondaryKey after', After, 'co=S iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
    end;

    local procedure DoSecondaryKeyFiltered(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetCurrentKey(Status, Name);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Status, false);
        Before := Tools.State(Row);
        Copy := Callee.Read(Row);
        After := Tools.State(Row);
        Cell(Observer, 'SecondaryKey_Filtered before', Before, 'co=S iso=Default f={Id: 2..4} grp=0 key=Status,Name asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'SecondaryKey_Filtered copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'SecondaryKey_Filtered after', After, 'co=S iso=Default f={Id: 2..4} grp=0 key=Status,Name asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoStoredMarks(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Callee.ReadStored(Row);
        After := Tools.State(Row);
        Cell(Observer, 'Stored_Marks before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Stored_Marks copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=4 total now=104 n=5 markedOnly=No rows=S1;S2;S3;S4;S5;');
        Cell(Observer, 'Stored_Marks after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoChain(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Before := Tools.State(Row);
        Copy := Callee.Chain(Row);
        After := Tools.State(Row);
        Cell(Observer, 'Chain before', Before, 'co=S iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'Chain copy', Copy, 'first co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 second co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'Chain after', After, 'co=S iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoChainUnread(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Callee.ChainOnly(Row);
        After := Tools.State(Row);
        Cell(Observer, 'Chain_Unread before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Chain_Unread copy', Copy, 'second co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=4 total now=104 n=5');
        Cell(Observer, 'Chain_Unread after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoKeepAssign(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Before := Tools.State(Row);
        Copy := Kept('assign', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Keep_Assign before', Before, 'co=S iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'Keep_Assign copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'Keep_Assign after', After, 'co=S iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoKeepCopy(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Before := Tools.State(Row);
        Copy := Kept('copy', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Keep_Copy before', Before, 'co=S iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'Keep_Copy copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'Keep_Copy after', After, 'co=S iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoKeepVariant(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Before := Tools.State(Row);
        Copy := Kept('value', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Keep_Variant before', Before, 'co=S iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
        Cell(Observer, 'Keep_Variant copy', Copy, 'co=S iso=Default f={} grp=0 key=Id name=S1 n=5');
        Cell(Observer, 'Keep_Variant after', After, 'co=S iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3');
    end;

    local procedure DoTempToTemp(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row" temporary;
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        SeedTemp(Row);
        Row.SetRange(Id, 2, 3);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Before := Tools.State(Row);
        Copy := Callee.ReadTemp(Row);
        After := Tools.State(Row);
        Cell(Observer, 'Temp_ToTemp before', Before, 'co=S iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102 n=1');
        Cell(Observer, 'Temp_ToTemp copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=0 markedOnly=No rows=');
        Cell(Observer, 'Temp_ToTemp after', After, 'co=S iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102 n=1');
    end;

    local procedure DoTempToStored(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row" temporary;
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        SeedTemp(Row);
        Row.SetRange(Id, 2, 3);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Before := Tools.State(Row);
        Copy := Callee.ReadStored(Row);
        After := Tools.State(Row);
        Cell(Observer, 'Temp_ToStored before', Before, 'co=S iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102 n=1');
        Cell(Observer, 'Temp_ToStored copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 markedOnly=No rows=S1;S2;S3;S4;S5;');
        Cell(Observer, 'Temp_ToStored after', After, 'co=S iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102 n=1');
    end;

    local procedure DoReportSetTableView(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Handed('RepView', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Report_SetTableView before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Report_SetTableView copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'Report_SetTableView after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoReportRun(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Handed('RepRun', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Report_Run before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Report_Run copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'Report_Run after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoReportRunModal(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Handed('RepRunModal', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Report_RunModal before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Report_RunModal copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'Report_RunModal after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoXmlPortExport(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Handed('XmlExport', Row);
        After := Tools.State(Row);
        Cell(Observer, 'XmlPort_Export before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'XmlPort_Export copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'XmlPort_Export after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoPageRunModal(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Handed('PageRun', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Page_RunModal before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Page_RunModal copy', Copy, 'f={} asc=Yes rows= S1 S2 S3 S4 S5  ');
        Cell(Observer, 'Page_RunModal after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoPageSetTableView(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Handed('PageView', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Page_SetTableView before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'Page_SetTableView copy', Copy, 'f={} asc=Yes rows= S1 S2 S3 S4 S5  ');
        Cell(Observer, 'Page_SetTableView after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoFilterPageBuilder(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Callee.FilterPage(Row);
        After := Tools.State(Row);
        Cell(Observer, 'FilterPageBuilder before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'FilterPageBuilder copy', Copy, 'view=VERSION(1) SORTING(Field1)');
        Cell(Observer, 'FilterPageBuilder after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoGetUrlCompany(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Before := Tools.State(Row);
        Copy := Callee.UrlCompany(Row);
        After := Tools.State(Row);
        Cell(Observer, 'GetUrl_Company before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
        Cell(Observer, 'GetUrl_Company copy', Copy, 'company=S page=.. ');
        Cell(Observer, 'GetUrl_Company after', After, 'co=S iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104 n=2');
    end;

    local procedure DoSharedView(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Shared";
        Row2: Record "BYS Shared";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(4);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Row2.Copy(Row);
        Before := Tools.SharedState(Row2);
        Copy := Callee.ReadShared(Row);
        After := 'co=' + Tools.Co(Row.CurrentCompany()) + ' f={' + Row.GetFilters() + '} markedOnly=' + Format(Row.MarkedOnly()) + ' iso=' + Format(Row.ReadIsolation());
        Cell(Observer, 'Shared_View before', Before, 'co=S iso=Default f={Marked: Yes, Id: 2..4} asc=No markedOnly=Yes amount loaded=Yes id=4 n=2 rows=G4;G2;');
        Cell(Observer, 'Shared_View copy', Copy, 'co=S iso=Default f={} asc=Yes markedOnly=No amount loaded=Yes id=4 n=5 rows=G1;G2;G3;G4;G5;');
        Cell(Observer, 'Shared_View after', After, 'co=S f={Marked: Yes, Id: 2..4} markedOnly=Yes iso=Default');
    end;

    local procedure DoSharedUpdLock(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Shared";
        Row2: Record "BYS Shared";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row2.Copy(Row);
        Before := Tools.SharedState(Row2);
        Copy := Callee.ReadShared(Row);
        After := 'co=' + Tools.Co(Row.CurrentCompany()) + ' f={' + Row.GetFilters() + '} markedOnly=' + Format(Row.MarkedOnly()) + ' iso=' + Format(Row.ReadIsolation());
        Cell(Observer, 'Shared_UpdLock before', Before, 'co=S iso=UpdLock f={Id: 2..4} asc=Yes markedOnly=No amount loaded=Yes id=1 n=3 rows=G2;G3;G4;');
        Cell(Observer, 'Shared_UpdLock copy', Copy, 'co=S iso=Default f={} asc=Yes markedOnly=No amount loaded=Yes id=1 n=5 rows=G1;G2;G3;G4;G5;');
        Cell(Observer, 'Shared_UpdLock after', After, 'co=S f={Id: 2..4} markedOnly=No iso=UpdLock');
    end;

    local procedure DoGroup1(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(1);
        Row.SetRange(Id, 2, 4);
        Row.FilterGroup(0);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Row.FilterGroup(1);
        Row.SetRange(Id);
        Row.FilterGroup(0);
        Cell(Observer, 'Group1 before', Before, 'co=S iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={Id: 2..4} g2={} g10={}');
        Cell(Observer, 'Group1 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3 g0={} g1={Id: 2..4} g2={} g10={}');
        Cell(Observer, 'Group1 after', After, 'co=S iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=2 g0={Status: Posted} g1={Id: 2..4} g2={} g10={}');
    end;
}
