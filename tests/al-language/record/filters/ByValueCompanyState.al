// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ALT ChangeCompany Lib (codeunit 69972, TestRecordChangeCompanyRows.al, a second company);
//   own objects 89530..89534 (BYS tables, codeunits, report, XmlPort, page).
// local object: the state of a record of an own table handed by value is what is under test.
// Probe (al-runner issue 11257): what the by-value copy of a record keeps after the caller did ChangeCompany.
// Measured on: BC 28.5 (standalone); the pull request CI proves the corpus form on every version.
//   O is the other company, S the session company. Session rows are named S1..S5, the other company's O1..O6.
// The ByValueCopy_*SessionCompany* tests are the same cells with a caller that did no ChangeCompany.

table 89530 "BYS Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Integer) { }
        field(5; Doc; Code[10]) { }
        field(6; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("BYS Line".Amount where("Row Id" = field(Id)));
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(SK; Status, Name) { }
    }
}

table 89531 "BYS Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Integer) { }
    }
    keys { key(PK; "Row Id", "Line No.") { Clustered = true; } }
}

table 89532 "BYS Shared"
{
    DataClassification = CustomerContent;
    DataPerCompany = false;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Amount; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 89533 "BYS Out"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 89530 "BYS Log"
{
    SingleInstance = true;
    var
        Lines: Text;

    procedure Reset()
    begin
        Lines := '';
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ' ';
    end;

    procedure Take(): Text
    begin
        exit(Lines);
    end;
}

codeunit 89531 "BYS Tools"
{
    procedure Co(Name: Text): Text
    var
        Lib: Codeunit "ALT ChangeCompany Lib";
    begin
        if Name = CompanyName() then
            exit('S');
        if Name = Lib.CompanyNameUnderTest() then
            exit('O');
        exit('?' + Name);
    end;

    procedure Light(var Row: Record "BYS Row"): Text
    begin
        exit('co=' + Co(Row.CurrentCompany()) + ' iso=' + Format(Row.ReadIsolation()) + ' f={' + Row.GetFilters() + '} grp=' + Format(Row.FilterGroup())
            + ' key=' + Row.CurrentKey() + ' asc=' + Format(Row.Ascending()) + ' doc loaded=' + Format(Row.AreFieldsLoaded(Row.Doc))
            + ' amount loaded=' + Format(Row.AreFieldsLoaded(Row.Amount)));
    end;

    procedure State(var Row: Record "BYS Row"): Text
    var
        Text: Text;
    begin
        Text := Light(Row);
        Text += ' id=' + Format(Row.Id);
        Row.CalcFields(Total);
        exit(Text + ' total now=' + Format(Row.Total) + ' n=' + Format(Row.Count()));
    end;

    procedure Groups(var Row: Record "BYS Row"): Text
    var
        Was: Integer;
        Text: Text;
    begin
        Was := Row.FilterGroup();
        Row.FilterGroup(0);
        Text := ' g0={' + Row.GetFilters() + '}';
        Row.FilterGroup(1);
        Text += ' g1={' + Row.GetFilters() + '}';
        Row.FilterGroup(2);
        Text += ' g2={' + Row.GetFilters() + '}';
        Row.FilterGroup(10);
        Text += ' g10={' + Row.GetFilters() + '}';
        Row.FilterGroup(Was);
        exit(Text);
    end;

    procedure SharedState(var Row: Record "BYS Shared"): Text
    var
        Text: Text;
    begin
        Text := 'co=' + Co(Row.CurrentCompany()) + ' iso=' + Format(Row.ReadIsolation()) + ' f={' + Row.GetFilters() + '} asc=' + Format(Row.Ascending())
            + ' markedOnly=' + Format(Row.MarkedOnly()) + ' amount loaded=' + Format(Row.AreFieldsLoaded(Row.Amount)) + ' id=' + Format(Row.Id);
        Text += ' n=' + Format(Row.Count()) + ' rows=';
        if Row.FindSet() then
            repeat
                Text += Row.Name + ';';
            until Row.Next() = 0;
        exit(Text);
    end;

    procedure Param(Url: Text): Text
    var
        Parts: List of [Text];
        Part: Text;
        Result: Text;
        Value: Text;
    begin
        if StrPos(Url, '?') = 0 then
            exit('no query');
        Parts := CopyStr(Url, StrPos(Url, '?') + 1).Split('&');
        foreach Part in Parts do
            case true of
                Part.StartsWith('company='):
                    begin
                        Value := CopyStr(Part, 9).Replace('%20', ' ').Replace('+', ' ');
                        Result += 'company=' + Co(Value) + ' ';
                    end;
                Part.StartsWith('page='):
                    Result += 'page=.. ';
                Part.StartsWith('filter='):
                    Result += Part + ' ';
                else
                    Result += CopyStr(Part, 1, StrPos(Part, '=')) + '.. ';
            end;
        exit(Result);
    end;

    // What a copy with no filter holds. The rows are read after the loaded fields.
    procedure NoFilter(var Row: Record "BYS Row"): Text
    var
        Text: Text;
        Order: Text;
        i: Integer;
    begin
        Text := 'co=' + Co(Row.CurrentCompany()) + ' iso=' + Format(Row.ReadIsolation()) + ' grp=' + Format(Row.FilterGroup())
            + ' f={' + Row.GetFilters() + '} key=' + Row.CurrentKey() + ' asc=' + Format(Row.Ascending())
            + ' doc loaded=' + Format(Row.AreFieldsLoaded(Row.Doc)) + ' amount loaded=' + Format(Row.AreFieldsLoaded(Row.Amount));
        if StrPos(Row.CurrentKey(), 'Status') > 0 then
            Order := ' getasc Status=' + Format(Row.GetAscending(Status)) + ' Name=' + Format(Row.GetAscending(Name))
        else
            Order := ' getasc Id=' + Format(Row.GetAscending(Id));
        Text += Order + ' rows=';
        if Row.FindSet() then
            repeat
                i += 1;
                Text += Row.Name + '(' + Format(Row.Total) + ');';
            until (i = 3) or (Row.Next() = 0);
        exit(Text + ' n=' + Format(Row.Count()));
    end;
}

codeunit 89532 "BYS Callee"
{
    var
        Tools: Codeunit "BYS Tools";

    procedure Read(Row: Record "BYS Row"): Text
    begin
        exit(Tools.State(Row));
    end;

    procedure ReadGroups(Row: Record "BYS Row"): Text
    begin
        exit(Tools.State(Row) + Tools.Groups(Row));
    end;

    procedure ReadAuto(Row: Record "BYS Row"): Text
    var
        Text: Text;
    begin
        Text := Tools.Light(Row);
        if Row.Find('-') then
            Text += ' found=' + Row.Name + ' auto=' + Format(Row.Total);
        Row.CalcFields(Total);
        exit(Text + ' total now=' + Format(Row.Total) + ' n=' + Format(Row.Count()));
    end;

    procedure ReadThenGet(Row: Record "BYS Row"): Text
    var
        Text: Text;
    begin
        Text := Tools.Light(Row);
        Row.Get(2);
        Text += ' got ' + Tools.Light(Row);
        exit(Text + ' name=' + Row.Name + ' amount=' + Format(Row.Amount) + ' doc=' + Row.Doc);
    end;

    procedure Chain(Row: Record "BYS Row"): Text
    var
        Second: Codeunit "BYS Callee";
    begin
        exit('first ' + Tools.State(Row) + ' second ' + Second.Read(Row));
    end;

    procedure ChainOnly(Row: Record "BYS Row"): Text
    var
        Second: Codeunit "BYS Callee";
    begin
        exit('second ' + Second.Read(Row));
    end;

    procedure ReadShared(Row: Record "BYS Shared"): Text
    begin
        exit(Tools.SharedState(Row));
    end;

    procedure ReadTemp(Row: Record "BYS Row" temporary): Text
    var
        Text: Text;
    begin
        Text := Tools.State(Row) + ' markedOnly=' + Format(Row.MarkedOnly()) + ' rows=';
        if Row.FindSet() then
            repeat
                Text += Row.Name + ';';
            until Row.Next() = 0;
        exit(Text);
    end;

    procedure ReadStored(Row: Record "BYS Row"): Text
    var
        Text: Text;
    begin
        Text := Tools.State(Row) + ' markedOnly=' + Format(Row.MarkedOnly()) + ' rows=';
        if Row.FindSet() then
            repeat
                Text += Row.Name + ';';
            until Row.Next() = 0;
        exit(Text);
    end;

    // The hand-offs: the copy goes on without another read of it here.
    procedure RepView(Row: Record "BYS Row")
    var
        Rep: Report "BYS Rep";
    begin
        Rep.SetTableView(Row);
        Rep.Run();
    end;

    procedure RepRun(Row: Record "BYS Row")
    begin
        Report.Run(Report::"BYS Rep", false, false, Row);
    end;

    procedure RepRunModal(Row: Record "BYS Row")
    begin
        Report.RunModal(Report::"BYS Rep", false, false, Row);
    end;

    procedure XmlExport(Row: Record "BYS Row")
    var
        Out: Record "BYS Out";
        Port: XmlPort "BYS Port";
        Stream: OutStream;
    begin
        Out.Data.CreateOutStream(Stream);
        Port.SetTableView(Row);
        Port.SetDestination(Stream);
        Port.Export();
    end;

    procedure FilterPage(Row: Record "BYS Row"): Text
    var
        Builder: FilterPageBuilder;
    begin
        Builder.AddRecord('Row', Row);
        exit('view=' + Builder.GetView('Row', false));
    end;

    procedure PageRun(Row: Record "BYS Row")
    begin
        Page.RunModal(Page::"BYS List", Row);
    end;

    procedure PageView(Row: Record "BYS Row")
    var
        List: Page "BYS List";
    begin
        List.SetTableView(Row);
        List.RunModal();
    end;

    procedure UrlNoCompany(Row: Record "BYS Row"): Text
    begin
        exit(Tools.Param(GetUrl(ClientType::Web, '', ObjectType::Page, Page::"BYS List", Row, true)));
    end;

    procedure UrlCompany(Row: Record "BYS Row"): Text
    begin
        exit(Tools.Param(GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"BYS List", Row, true)));
    end;

    procedure ReadNoFilter(Row: Record "BYS Row"): Text
    var
        Probe: Codeunit "BYS Tools";
    begin
        exit(Probe.NoFilter(Row));
    end;
}

codeunit 89533 "BYS Keep"
{
    SingleInstance = true;
    var
        Kept: Record "BYS Row";
        KeptValue: Variant;
        Tools: Codeunit "BYS Tools";

    procedure Assign(Row: Record "BYS Row")
    begin
        Clear(Kept);
        Kept := Row;
    end;

    procedure CopyIt(Row: Record "BYS Row")
    begin
        Clear(Kept);
        Kept.Copy(Row);
    end;

    procedure AsValue(Row: Record "BYS Row")
    begin
        KeptValue := Row;
    end;

    procedure ReadKept(): Text
    begin
        exit(Tools.State(Kept));
    end;

    procedure ReadValue(): Text
    var
        Ref: RecordRef;
    begin
        Ref.GetTable(KeptValue);
        exit('co=' + Tools.Co(Ref.CurrentCompany()) + ' iso=' + Format(Ref.ReadIsolation()) + ' f={' + Ref.GetFilters() + '} grp=' + Format(Ref.FilterGroup())
            + ' key=' + Ref.CurrentKey() + ' name=' + Format(Ref.Field(2).Value) + ' n=' + Format(Ref.Count()));
    end;
}

report 89530 "BYS Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(R; "BYS Row")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "BYS Log";
                Tools: Codeunit "BYS Tools";
            begin
                Log.Add('pre co=' + Tools.Co(R.CurrentCompany()) + ' f={' + R.GetFilters() + '} rows=');
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BYS Log";
            begin
                Log.Add(R.Name);
            end;
        }
    }
}

xmlport 89530 "BYS Port"
{
    Direction = Export;
    schema
    {
        textelement(root)
        {
            tableelement(R; "BYS Row")
            {
                fieldelement(Id; R.Id) { }

                trigger OnPreXmlItem()
                var
                    Log: Codeunit "BYS Log";
                    Tools: Codeunit "BYS Tools";
                begin
                    Log.Add('pre co=' + Tools.Co(R.CurrentCompany()) + ' f={' + R.GetFilters() + '} rows=');
                end;

                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "BYS Log";
                begin
                    Log.Add(R.Name);
                end;
            }
        }
    }
}

page 89530 "BYS List"
{
    PageType = List;
    SourceTable = "BYS Row";
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 89534 "BYS Company State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Tools: Codeunit "BYS Tools";
        Callee: Codeunit "BYS Callee";
        Log: Codeunit "BYS Log";
        Lib: Codeunit "ALT ChangeCompany Lib";
        CompanyReady: Boolean;

    local procedure OtherCompany(): Text[30]
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    // One other company for the whole codeunit: creating and deleting a company takes most of the run time.
    // Each cell seeds its rows again. The last test deletes the company; when it does not run, the company stays,
    // and every user of "ALT ChangeCompany Lib" deletes it before its own use.
    local procedure Start()
    begin
        if CompanyReady then
            exit;
        Lib.DeleteCompany();
        Lib.InsertCompany();
        CompanyReady := true;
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
        Commit();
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
    procedure ByValueCopy_CallerInOtherCompany_HasNoFiltersOfOtherGroupsKeyOrIsolation()
    // CLAIM: after ChangeCompany in the caller, a by-value copy has no filters of groups 0, 2 and 10, stands in group 0, on the primary key, with isolation level Default and without SetAutoCalcFields; a copy of the copy is the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoGroup2(Observer);
        DoGroup10(Observer);
        DoStandingG10(Observer);
        DoUpdLock(Observer);
        DoAutoCalc(Observer);
        DoSecondaryKey(Observer);
        DoChain(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_KeptOrTemporary_StandsInSessionCompanyWithAFreshView()
    // CLAIM: after ChangeCompany in the caller, a by-value copy kept in a SingleInstance codeunit, and the copy of a temporary record, stand in the session company with no filters or marks.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoKeepAssign(Observer);
        DoKeepVariant(Observer);
        DoTempToTemp(Observer);
        DoTempToStored(Observer);
        Finish(Observer);
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure ByValueCopy_HandedToReportXmlPortPageFilterBuilderGetUrl_ShowsSessionCompanyRows()
    // CLAIM: after ChangeCompany, filters, descending order and marks in the caller, a by-value copy handed to a report, XmlPort, page, FilterPageBuilder or GetUrl gives all rows of the session company, ascending, with no filter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoReportSetTableView(Observer);
        DoReportRun(Observer);
        DoXmlPortExport(Observer);
        DoPageRunModal(Observer);
        DoPageSetTableView(Observer);
        DoFilterPageBuilder(Observer);
        DoGetUrlCompany(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_LoadFieldsAndSharedTable()
    // CLAIM: after ChangeCompany, the copy of a record with SetLoadFields and no read loads all fields on Get; on a table with DataPerCompany = false the copy stands in the session company with a fresh view and keeps the fields not loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoLoadNoRead(Observer);
        DoSharedUpdLock(Observer);
        DoSharedLoadRead(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_FilterInGroup1_StaysOnTheCopy()
    // CLAIM: a filter in filter group 1 applies to the table in the session: the by-value copy has it too.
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
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2, 4);
        Row.FilterGroup(0);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Cell(Observer, 'Group2 before', Before, 'co=O iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={} g2={Id: 2..4} g10={}');
        Cell(Observer, 'Group2 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 g0={} g1={} g2={} g10={}');
        Cell(Observer, 'Group2 after', After, 'co=O iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={} g2={Id: 2..4} g10={}');
    end;

    local procedure DoGroup10(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(10);
        Row.SetRange(Id, 2, 4);
        Row.FilterGroup(0);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Cell(Observer, 'Group10 before', Before, 'co=O iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
        Cell(Observer, 'Group10 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 g0={} g1={} g2={} g10={}');
        Cell(Observer, 'Group10 after', After, 'co=O iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
    end;

    local procedure DoStandingG10(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(10);
        Row.SetRange(Id, 2, 4);
        Before := Tools.State(Row) + Tools.Groups(Row);
        Copy := Callee.ReadGroups(Row);
        After := Tools.State(Row) + Tools.Groups(Row);
        Cell(Observer, 'StandingG10 before', Before, 'co=O iso=Default f={Id: 2..4} grp=10 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
        Cell(Observer, 'StandingG10 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 g0={} g1={} g2={} g10={}');
        Cell(Observer, 'StandingG10 after', After, 'co=O iso=Default f={Id: 2..4} grp=10 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={} g2={} g10={Id: 2..4}');
    end;

    local procedure DoUpdLock(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Before := Tools.State(Row);
        Copy := Callee.Read(Row);
        After := Tools.State(Row);
        Cell(Observer, 'UpdLock before', Before, 'co=O iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
        Cell(Observer, 'UpdLock copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'UpdLock after', After, 'co=O iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
    end;

    local procedure DoAutoCalc(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetAutoCalcFields(Total);
        Before := Tools.State(Row);
        Copy := Callee.ReadAuto(Row);
        After := AfterAuto(Row);
        Cell(Observer, 'AutoCalc before', Before, 'co=O iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=6');
        Cell(Observer, 'AutoCalc copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes found=S1 auto=0 total now=101 n=5');
        Cell(Observer, 'AutoCalc after', After, 'co=O iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes found=O1 auto=101000');
    end;

    local procedure DoSecondaryKey(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetCurrentKey(Status, Name);
        Before := Tools.State(Row);
        Copy := Callee.Read(Row);
        After := Tools.State(Row);
        Cell(Observer, 'SecondaryKey before', Before, 'co=O iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=6');
        Cell(Observer, 'SecondaryKey copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'SecondaryKey after', After, 'co=O iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=6');
    end;

    local procedure DoChain(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Before := Tools.State(Row);
        Copy := Callee.Chain(Row);
        After := Tools.State(Row);
        Cell(Observer, 'Chain before', Before, 'co=O iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
        Cell(Observer, 'Chain copy', Copy, 'first co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 second co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'Chain after', After, 'co=O iso=UpdLock f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
    end;

    local procedure DoKeepAssign(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Before := Tools.State(Row);
        Copy := Kept('assign', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Keep_Assign before', Before, 'co=O iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
        Cell(Observer, 'Keep_Assign copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5');
        Cell(Observer, 'Keep_Assign after', After, 'co=O iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
    end;

    local procedure DoKeepVariant(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.SetAscending(Id, false);
        Before := Tools.State(Row);
        Copy := Kept('value', Row);
        After := Tools.State(Row);
        Cell(Observer, 'Keep_Variant before', Before, 'co=O iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
        Cell(Observer, 'Keep_Variant copy', Copy, 'co=S iso=Default f={} grp=0 key=Id name=O1 n=5');
        Cell(Observer, 'Keep_Variant after', After, 'co=O iso=Default f={Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=3');
    end;

    local procedure DoTempToTemp(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row" temporary;
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Temp_ToTemp before', Before, 'co=O iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102000 n=1');
        Cell(Observer, 'Temp_ToTemp copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=0 markedOnly=No rows=');
        Cell(Observer, 'Temp_ToTemp after', After, 'co=O iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102000 n=1');
    end;

    local procedure DoTempToStored(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row" temporary;
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Temp_ToStored before', Before, 'co=O iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102000 n=1');
        Cell(Observer, 'Temp_ToStored copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 markedOnly=No rows=S1;S2;S3;S4;S5;');
        Cell(Observer, 'Temp_ToStored after', After, 'co=O iso=UpdLock f={Marked: Yes, Id: 2..3} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=2 total now=102000 n=1');
    end;

    local procedure DoReportSetTableView(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Report_SetTableView before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'Report_SetTableView copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'Report_SetTableView after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoReportRun(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Report_Run before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'Report_Run copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'Report_Run after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoXmlPortExport(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'XmlPort_Export before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'XmlPort_Export copy', Copy, 'pre co=S f={} rows= S1 S2 S3 S4 S5 ');
        Cell(Observer, 'XmlPort_Export after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoPageRunModal(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Page_RunModal before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'Page_RunModal copy', Copy, 'f={} asc=Yes rows= S1 S2 S3 S4 S5  ');
        Cell(Observer, 'Page_RunModal after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoPageSetTableView(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Page_SetTableView before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'Page_SetTableView copy', Copy, 'f={} asc=Yes rows= S1 S2 S3 S4 S5  ');
        Cell(Observer, 'Page_SetTableView after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoFilterPageBuilder(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'FilterPageBuilder before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'FilterPageBuilder copy', Copy, 'view=VERSION(1) SORTING(Field1)');
        Cell(Observer, 'FilterPageBuilder after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoGetUrlCompany(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'GetUrl_Company before', Before, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
        Cell(Observer, 'GetUrl_Company copy', Copy, 'company=S page=.. ');
        Cell(Observer, 'GetUrl_Company after', After, 'co=O iso=Default f={Marked: Yes, Id: 2..4} grp=0 key=Id asc=No doc loaded=Yes amount loaded=Yes id=4 total now=104000 n=2');
    end;

    local procedure DoLoadNoRead(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.SetLoadFields(Name);
        Before := Tools.Light(Row);
        Copy := Callee.ReadThenGet(Row);
        After := Tools.Light(Row);
        Cell(Observer, 'LoadNoRead before', Before, 'co=O iso=Default f={} grp=0 key=Id asc=Yes doc loaded=No amount loaded=No');
        Cell(Observer, 'LoadNoRead copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=No amount loaded=No got co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes name=S2 amount=20 doc=D2');
        Cell(Observer, 'LoadNoRead after', After, 'co=O iso=Default f={} grp=0 key=Id asc=Yes doc loaded=No amount loaded=No');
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
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
        Row.SetRange(Id, 2, 4);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row2.Copy(Row);
        Before := Tools.SharedState(Row2);
        Copy := Callee.ReadShared(Row);
        After := 'co=' + Tools.Co(Row.CurrentCompany()) + ' f={' + Row.GetFilters() + '} markedOnly=' + Format(Row.MarkedOnly()) + ' iso=' + Format(Row.ReadIsolation());
        Cell(Observer, 'Shared_UpdLock before', Before, 'co=S iso=UpdLock f={Id: 2..4} asc=Yes markedOnly=No amount loaded=Yes id=1 n=3 rows=G2;G3;G4;');
        Cell(Observer, 'Shared_UpdLock copy', Copy, 'co=S iso=Default f={} asc=Yes markedOnly=No amount loaded=Yes id=1 n=5 rows=G1;G2;G3;G4;G5;');
        Cell(Observer, 'Shared_UpdLock after', After, 'co=O f={Id: 2..4} markedOnly=No iso=UpdLock');
    end;

    local procedure DoSharedLoadRead(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Shared";
        Row2: Record "BYS Shared";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
        Row.SetLoadFields(Name);
        Row.Get(1);
        Row2.Copy(Row);
        Before := Tools.SharedState(Row2);
        Copy := Callee.ReadShared(Row);
        After := 'co=' + Tools.Co(Row.CurrentCompany()) + ' f={' + Row.GetFilters() + '} markedOnly=' + Format(Row.MarkedOnly()) + ' iso=' + Format(Row.ReadIsolation());
        Cell(Observer, 'Shared_LoadRead before', Before, 'co=S iso=Default f={} asc=Yes markedOnly=No amount loaded=No id=1 n=5 rows=G1;G2;G3;G4;G5;');
        Cell(Observer, 'Shared_LoadRead copy', Copy, 'co=S iso=Default f={} asc=Yes markedOnly=No amount loaded=No id=1 n=5 rows=G1;G2;G3;G4;G5;');
        Cell(Observer, 'Shared_LoadRead after', After, 'co=O f={} markedOnly=No iso=Default');
    end;

    local procedure DoGroup1(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BYS Row";
        Before: Text;
        Copy: Text;
        After: Text;
    begin
        Seed();
        Row.ChangeCompany(OtherCompany());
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
        Cell(Observer, 'Group1 before', Before, 'co=O iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={Id: 2..4} g2={} g10={}');
        Cell(Observer, 'Group1 copy', Copy, 'co=S iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=3 g0={} g1={Id: 2..4} g2={} g10={}');
        Cell(Observer, 'Group1 after', After, 'co=O iso=Default f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101000 n=2 g0={Status: Posted} g1={Id: 2..4} g2={} g10={}');
    end;

    [Test]
    procedure ByValueCopy_CallerInSessionCompany_HasNoFiltersOfOtherGroupsKeyOrIsolation()
    // CLAIM: from a codeunit to a codeunit procedure, a by-value copy of a caller in the session company has no filters of groups 0, 2 and 10, stands in group 0, on the primary key, with isolation level Default and without SetAutoCalcFields, also on a second hop.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoSGroup2(Observer);
        DoSGroup10(Observer);
        DoSStandingG10(Observer);
        DoSUpdLock(Observer);
        DoSReadUncommitted(Observer);
        DoSAutoCalc(Observer);
        DoSSecondaryKey(Observer);
        DoSSecondaryKeyFiltered(Observer);
        DoSStoredMarks(Observer);
        DoSChain(Observer);
        DoSChainUnread(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_SessionCompanyKeptOrTemporary_HasAFreshView()
    // CLAIM: a by-value copy of a caller in the session company kept in a SingleInstance codeunit, and the stored copy of a temporary record, have no filters and no marks.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoSKeepAssign(Observer);
        DoSKeepCopy(Observer);
        DoSKeepVariant(Observer);
        DoSTempToTemp(Observer);
        DoSTempToStored(Observer);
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
        DoSReportSetTableView(Observer);
        DoSReportRun(Observer);
        DoSReportRunModal(Observer);
        DoSXmlPortExport(Observer);
        DoSPageRunModal(Observer);
        DoSPageSetTableView(Observer);
        DoSFilterPageBuilder(Observer);
        DoSGetUrlCompany(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_SessionCompanySharedTable_HasAFreshView()
    // CLAIM: on a table with DataPerCompany = false, the by-value copy of a caller in the session company has a fresh view.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoSSharedView(Observer);
        DoSSharedUpdLock(Observer);
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_SessionCompanyFilterInGroup1_StaysOnTheCopy()
    // CLAIM: a filter in filter group 1 stays on the by-value copy, the group 0 filter does not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        DoSGroup1(Observer);
        Finish(Observer);
    end;

    local procedure DoSGroup2(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSGroup10(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSStandingG10(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSUpdLock(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSReadUncommitted(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSAutoCalc(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSSecondaryKey(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSSecondaryKeyFiltered(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSStoredMarks(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSChain(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSChainUnread(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSKeepAssign(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSKeepCopy(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSKeepVariant(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSTempToTemp(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSTempToStored(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSReportSetTableView(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSReportRun(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSReportRunModal(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSXmlPortExport(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSPageRunModal(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSPageSetTableView(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSFilterPageBuilder(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSGetUrlCompany(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSSharedView(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSSharedUpdLock(var Observer: Codeunit "Probe Observer")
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

    local procedure DoSGroup1(var Observer: Codeunit "Probe Observer")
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

    [Test]
    procedure ByValueCopy_SessionCompanyNoFilter_HasAFreshView()
    // CLAIM: a by-value copy of a session-company record with no filter is on the primary key ascending, at ReadIsolation Default, in filter group 0.
    var
        Observer: Codeunit "Probe Observer";
        Full: Text;
        NotLoaded: Text;
    begin
        Start();
        Full := 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5';
        NotLoaded := 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=No amount loaded=No getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5';
        NoFilterCells(Observer, 'IsoReadUncommitted', false, Full, 'co=S iso=ReadUncommitted grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'IsoReadCommitted', false, Full, 'co=S iso=ReadCommitted grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'IsoRepeatableRead', false, Full, 'co=S iso=RepeatableRead grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'IsoUpdLock', false, Full, 'co=S iso=UpdLock grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'Key', false, Full, 'co=S iso=Default grp=0 f={} key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes getasc Status=Yes Name=Yes rows=S1(0);S4(0);S2(0); n=5');
        NoFilterCells(Observer, 'KeyLevel', false, Full, 'co=S iso=UpdLock grp=0 f={} key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes getasc Status=Yes Name=Yes rows=S1(0);S4(0);S2(0); n=5');
        NoFilterCells(Observer, 'Desc', false, Full, 'co=S iso=Default grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=S5(0);S4(0);S3(0); n=5');
        NoFilterCells(Observer, 'DescLevel', false, Full, 'co=S iso=UpdLock grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=S5(0);S4(0);S3(0); n=5');
        NoFilterCells(Observer, 'KeyDesc', false, Full, 'co=S iso=Default grp=0 f={} key=Status,Name asc=No doc loaded=Yes amount loaded=Yes getasc Status=No Name=Yes rows=S2(0);S3(0);S5(0); n=5');
        NoFilterCells(Observer, 'KeyLevelDesc', false, Full, 'co=S iso=UpdLock grp=0 f={} key=Status,Name asc=No doc loaded=Yes amount loaded=Yes getasc Status=No Name=Yes rows=S2(0);S3(0);S5(0); n=5');
        NoFilterCells(Observer, 'Asc', false, Full, 'co=S iso=Default grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=S5(0);S4(0);S3(0); n=5');
        NoFilterCells(Observer, 'AscLevel', false, Full, 'co=S iso=UpdLock grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=S5(0);S4(0);S3(0); n=5');
        NoFilterCells(Observer, 'KeyAsc', false, Full, 'co=S iso=Default grp=0 f={} key=Status,Name asc=No doc loaded=Yes amount loaded=Yes getasc Status=No Name=No rows=S5(0);S3(0);S2(0); n=5');
        NoFilterCells(Observer, 'AutoCalc', false, Full, 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(101);S2(102);S3(103); n=5');
        NoFilterCells(Observer, 'LoadNoRead', false, NotLoaded, 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=No amount loaded=No getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'LoadRead', false, NotLoaded, 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=No amount loaded=No getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'Group2', false, Full, 'co=S iso=Default grp=2 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'Group10', false, Full, 'co=S iso=Default grp=10 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5');
        NoFilterCells(Observer, 'Marks', false, Full, 'co=S iso=UpdLock grp=0 f={Marked: Yes} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=S3(0);S2(0); n=2');
        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_CallerInOtherCompanyNoFilter_HasAFreshView()
    // CLAIM: after ChangeCompany the copy stands in the session company with the same view as without ChangeCompany,
    // except in LoadRead: there the copy has its fields loaded, while without ChangeCompany it has not.
    var
        Observer: Codeunit "Probe Observer";
        Full: Text;
        NotLoaded: Text;
    begin
        Start();
        Full := 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5';
        NotLoaded := 'co=S iso=Default grp=0 f={} key=Id asc=Yes doc loaded=No amount loaded=No getasc Id=Yes rows=S1(0);S2(0);S3(0); n=5';
        NoFilterCells(Observer, 'IsoReadUncommitted', true, Full, 'co=O iso=ReadUncommitted grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'IsoReadCommitted', true, Full, 'co=O iso=ReadCommitted grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'IsoRepeatableRead', true, Full, 'co=O iso=RepeatableRead grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'IsoUpdLock', true, Full, 'co=O iso=UpdLock grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'Key', true, Full, 'co=O iso=Default grp=0 f={} key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes getasc Status=Yes Name=Yes rows=O1(0);O4(0);O6(0); n=6');
        NoFilterCells(Observer, 'KeyLevel', true, Full, 'co=O iso=UpdLock grp=0 f={} key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes getasc Status=Yes Name=Yes rows=O1(0);O4(0);O6(0); n=6');
        NoFilterCells(Observer, 'Desc', true, Full, 'co=O iso=Default grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=O6(0);O5(0);O4(0); n=6');
        NoFilterCells(Observer, 'DescLevel', true, Full, 'co=O iso=UpdLock grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=O6(0);O5(0);O4(0); n=6');
        NoFilterCells(Observer, 'KeyDesc', true, Full, 'co=O iso=Default grp=0 f={} key=Status,Name asc=No doc loaded=Yes amount loaded=Yes getasc Status=No Name=Yes rows=O2(0);O3(0);O5(0); n=6');
        NoFilterCells(Observer, 'KeyLevelDesc', true, Full, 'co=O iso=UpdLock grp=0 f={} key=Status,Name asc=No doc loaded=Yes amount loaded=Yes getasc Status=No Name=Yes rows=O2(0);O3(0);O5(0); n=6');
        NoFilterCells(Observer, 'Asc', true, Full, 'co=O iso=Default grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=O6(0);O5(0);O4(0); n=6');
        NoFilterCells(Observer, 'AscLevel', true, Full, 'co=O iso=UpdLock grp=0 f={} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=O6(0);O5(0);O4(0); n=6');
        NoFilterCells(Observer, 'KeyAsc', true, Full, 'co=O iso=Default grp=0 f={} key=Status,Name asc=No doc loaded=Yes amount loaded=Yes getasc Status=No Name=No rows=O5(0);O3(0);O2(0); n=6');
        NoFilterCells(Observer, 'AutoCalc', true, Full, 'co=O iso=Default grp=0 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(101000);O2(102000);O3(103000); n=6');
        NoFilterCells(Observer, 'LoadNoRead', true, NotLoaded, 'co=O iso=Default grp=0 f={} key=Id asc=Yes doc loaded=No amount loaded=No getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'LoadRead', true, Full, 'co=O iso=Default grp=0 f={} key=Id asc=Yes doc loaded=No amount loaded=No getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'Group2', true, Full, 'co=O iso=Default grp=2 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'Group10', true, Full, 'co=O iso=Default grp=10 f={} key=Id asc=Yes doc loaded=Yes amount loaded=Yes getasc Id=Yes rows=O1(0);O2(0);O3(0); n=6');
        NoFilterCells(Observer, 'Marks', true, Full, 'co=O iso=UpdLock grp=0 f={Marked: Yes} key=Id asc=No doc loaded=Yes amount loaded=Yes getasc Id=No rows=O3(0);O2(0); n=2');
        Finish(Observer);
        Lib.DeleteCompany(); // the last test of the codeunit
    end;

    local procedure NoFilterCells(var Observer: Codeunit "Probe Observer"; State: Text; Other: Boolean; Copy: Text; After: Text)
    var
        Row: Record "BYS Row";
        Probe: Codeunit "BYS Tools";
        Name: Text;
    begin
        Seed();
        Name := State;
        if Other then begin
            Row.ChangeCompany(OtherCompany());
            Name += ' other company';
        end;
        if not (State in ['LoadNoRead', 'LoadRead']) then
            Row.Get(1);
        case State of
            'IsoReadUncommitted':
                begin
                    Row.ReadIsolation(IsolationLevel::ReadUncommitted);
                end;
            'IsoReadCommitted':
                begin
                    Row.ReadIsolation(IsolationLevel::ReadCommitted);
                end;
            'IsoRepeatableRead':
                begin
                    Row.ReadIsolation(IsolationLevel::RepeatableRead);
                end;
            'IsoUpdLock':
                begin
                    Row.ReadIsolation(IsolationLevel::UpdLock);
                end;
            'Key':
                begin
                    Row.SetCurrentKey(Status, Name);
                end;
            'KeyLevel':
                begin
                    Row.SetCurrentKey(Status, Name);
                    Row.ReadIsolation(IsolationLevel::UpdLock);
                end;
            'Desc':
                begin
                    Row.SetAscending(Id, false);
                end;
            'DescLevel':
                begin
                    Row.SetAscending(Id, false);
                    Row.ReadIsolation(IsolationLevel::UpdLock);
                end;
            'KeyDesc':
                begin
                    Row.SetCurrentKey(Status, Name);
                    Row.SetAscending(Status, false);
                end;
            'KeyLevelDesc':
                begin
                    Row.SetCurrentKey(Status, Name);
                    Row.SetAscending(Status, false);
                    Row.ReadIsolation(IsolationLevel::UpdLock);
                end;
            'Asc':
                begin
                    Row.Ascending(false);
                end;
            'AscLevel':
                begin
                    Row.Ascending(false);
                    Row.ReadIsolation(IsolationLevel::UpdLock);
                end;
            'KeyAsc':
                begin
                    Row.SetCurrentKey(Status, Name);
                    Row.Ascending(false);
                end;
            'AutoCalc':
                begin
                    Row.SetAutoCalcFields(Total);
                end;
            'LoadNoRead':
                begin
                    Row.SetLoadFields(Name);
                end;
            'LoadRead':
                begin
                    Row.SetLoadFields(Name);
                    Row.Get(1);
                end;
            'Group2':
                begin
                    Row.FilterGroup(2);
                end;
            'Group10':
                begin
                    Row.FilterGroup(10);
                end;
            'Marks':
                begin
                    Row.Get(2);
                    Row.Mark(true);
                    Row.Get(3);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                    Row.SetAscending(Id, false);
                    Row.ReadIsolation(IsolationLevel::UpdLock);
                end;
        end;
        Cell(Observer, Name + ' codeunit', Callee.ReadNoFilter(Row), Copy);
        Cell(Observer, Name + ' own procedure', OwnNoFilter(Row), Copy);
        Cell(Observer, Name + ' caller after', Probe.NoFilter(Row), After);
    end;

    local procedure OwnNoFilter(Row: Record "BYS Row"): Text
    var
        Probe: Codeunit "BYS Tools";
    begin
        exit(Probe.NoFilter(Row));
    end;
}
