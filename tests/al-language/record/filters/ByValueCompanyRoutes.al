// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ALT ChangeCompany Lib (codeunit 69972, TestRecordChangeCompanyRows.al, a second company);
//   own objects 89410..89416 (BYC Row, BYC Log, BYC IDescribe, BYC Callee, BYC Page, BYC Report, BYC Runner, BYC Company Route Tests).
// local object: the company, view and load state of a record of an own table handed by value is what is under test.
// Probe (al-runner issue 11257): the copy of a record whose caller did ChangeCompany to a second company, for the routes a
//   by-value parameter takes, for temporary records, for the caller's view and load fields, and for writes on the copy.
// Measured on: BC 27.5, 28.5 and 29.0 (standalone); the pull request CI proves the corpus form.
//   Every cell is written as S (the session company) or O (the other company).

table 89410 "BYC Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Amount; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "BYC Log";
    begin
        Log.Add('trigger rec=' + Log.Co(Rec.CurrentCompany()) + ' xrec=' + Log.Co(xRec.CurrentCompany()) + ' xname=' + xRec.Name + ' xamount=' + Format(xRec.Amount));
    end;

    procedure Describe(Copy: Record "BYC Row"): Text
    var
        Log: Codeunit "BYC Log";
    begin
        exit(Log.Describe(Copy));
    end;
}

codeunit 89411 "BYC Log"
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
        Lines += '[' + Line + ']';
    end;

    procedure Take(): Text
    begin
        exit(Lines);
    end;

    procedure Co(Name: Text): Text
    begin
        if Name = CompanyName() then
            exit('S');
        exit('O');
    end;

    // The company of the record and the name of row 1 it reads there.
    procedure Describe(var R: Record "BYC Row"): Text
    var
        Company: Text;
    begin
        Company := Co(R.CurrentCompany());
        R.Reset();
        if R.Get(1) then
            exit(Company + ' ' + R.Name);
        exit(Company + ' none');
    end;
}

interface "BYC IDescribe"
{
    procedure Describe(Copy: Record "BYC Row"): Text;
}

codeunit 89412 "BYC Callee" implements "BYC IDescribe"
{
    procedure Describe(Copy: Record "BYC Row"): Text
    var
        Log: Codeunit "BYC Log";
    begin
        exit(Log.Describe(Copy));
    end;
}

page 89413 "BYC Page"
{
    PageType = List;
    SourceTable = "BYC Row";

    procedure Describe(Copy: Record "BYC Row"): Text
    var
        Log: Codeunit "BYC Log";
    begin
        exit(Log.Describe(Copy));
    end;
}

report 89414 "BYC Report"
{
    ProcessingOnly = true;

    procedure Describe(Copy: Record "BYC Row"): Text
    var
        Log: Codeunit "BYC Log";
    begin
        exit(Log.Describe(Copy));
    end;
}

codeunit 89415 "BYC Runner"
{
    TableNo = "BYC Row";

    trigger OnRun()
    var
        Log: Codeunit "BYC Log";
    begin
        Log.Add(Log.Co(Rec.CurrentCompany()) + ' ' + Rec.Name);
    end;
}

codeunit 89416 "BYC Company Route Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "ALT ChangeCompany Lib";
        Log: Codeunit "BYC Log";
        CompanyReady: Boolean;

    local procedure OtherCompany(): Text[30]
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    // One other company for the whole codeunit: creating and deleting a company takes most of the run time.
    // Each test seeds its rows again. The last test deletes the company; when it does not run, the company stays,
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
        Row: Record "BYC Row";
    begin
        Row.DeleteAll();
        Row.ChangeCompany(OtherCompany());
        Row.DeleteAll();
        Commit();
        Observer.Verify();
    end;

    // Session company: 1 S1 10, 2 S2 20. Other company: 1 O1 100, 2 O2 200, 3 O3 300.
    local procedure Seed()
    var
        Row: Record "BYC Row";
    begin
        Row.DeleteAll();
        AddRow(Row, 1, 'S1', 10);
        AddRow(Row, 2, 'S2', 20);
        Clear(Row);
        Row.ChangeCompany(OtherCompany());
        Row.DeleteAll();
        AddRow(Row, 1, 'O1', 100);
        AddRow(Row, 2, 'O2', 200);
        AddRow(Row, 3, 'O3', 300);
        Commit();
        Log.Reset();
    end;

    local procedure AddRow(var Row: Record "BYC Row"; Id: Integer; Name: Text[20]; Amount: Integer)
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Amount := Amount;
        Row.Insert();
    end;

    // A caller in the other company, standing on row 1 there.
    local procedure Caller(var Row: Record "BYC Row")
    begin
        Seed();
        Clear(Row);
        Row.ChangeCompany(OtherCompany());
        Row.Get(1);
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
    end;

    local procedure Rows(): Text
    begin
        exit('S{' + RowsOf(CompanyName()) + '} O{' + RowsOf(OtherCompany()) + '}');
    end;

    local procedure RowsOf(Company: Text): Text
    var
        Row: Record "BYC Row";
        Result: Text;
    begin
        Row.ChangeCompany(Company);
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Amount) + ' ';
            until Row.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure ByValueCopy_CallerInOtherCompany_StandsInSessionCompanyOnEveryCallRoute()
    // CLAIM: after ChangeCompany in the caller, a record handed by value to a local, codeunit, interface, table, page, report or TryFunction procedure, or as an array, has CurrentCompany() of the session company and reads its rows; a Variant parameter's record does too; a var parameter keeps the caller's company, a RecordRef parameter keeps it, and Codeunit.Run keeps it.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BYC Row";
        Rows2: array[2] of Record "BYC Row";
        Callee: Codeunit "BYC Callee";
        I: Interface "BYC IDescribe";
        P: Page "BYC Page";
        R: Report "BYC Report";
        Result: Text;
    begin
        Start();

        Caller(Row);
        Cell(Observer, 'local procedure', LocalCopy(Row), 'S S1');
        Caller(Row);
        Cell(Observer, 'codeunit procedure', Callee.Describe(Row), 'S S1');
        Caller(Row);
        I := Callee;
        Cell(Observer, 'interface method', I.Describe(Row), 'S S1');
        Caller(Row);
        Cell(Observer, 'table procedure', Row.Describe(Row), 'S S1');
        Caller(Row);
        Cell(Observer, 'page procedure', P.Describe(Row), 'S S1');
        Caller(Row);
        Cell(Observer, 'report procedure', R.Describe(Row), 'S S1');
        Caller(Row);
        if not TryDescribe(Row, Result) then
            Result := 'error ' + GetLastErrorText();
        Cell(Observer, 'try function', Result, 'S S1');
        Caller(Rows2[1]);
        Cell(Observer, 'array parameter', FromArray(Rows2), 'S S1');
        Caller(Row);
        Cell(Observer, 'variant parameter', FromVariant(Row), 'ref=S rec=S S1');

        Caller(Row);
        Cell(Observer, 'var parameter', ByVar(Row), 'O O1');
        Caller(Row);
        Cell(Observer, 'recordref parameter', FromRef(Row), 'O');
        Caller(Row);
        Codeunit.Run(Codeunit::"BYC Runner", Row);
        Cell(Observer, 'codeunit run', Log.Take() + ' after=' + Log.Co(Row.CurrentCompany()), '[O O1] after=O');

        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_TemporaryRecords_CopyStandsInSessionCompany()
    // CLAIM: after ChangeCompany in the caller, the copy of a stored or temporary record handed by value to a temporary parameter, and of a temporary record handed to a stored parameter, has CurrentCompany() of the session company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BYC Row";
        TempRow: Record "BYC Row" temporary;
    begin
        Start();

        Caller(Row);
        Cell(Observer, 'stored to temporary parameter', TempParam(Row), 'S 1 O1');

        Seed();
        TempRow.ChangeCompany(OtherCompany());
        TempRow.Id := 9;
        TempRow.Name := 'T9';
        TempRow.Insert();
        Cell(Observer, 'temporary to temporary parameter', TempParam(TempRow), 'S 1 T9');
        Cell(Observer, 'temporary to stored parameter', LocalCopy(TempRow), 'S S1');

        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_CallerInOtherCompany_HasNoFiltersMarksOrLoadFields()
    // CLAIM: after ChangeCompany in the caller, a by-value copy has no filters, ascending order and no marks or MarkedOnly; a field that the caller did not load reads as the type default and counts as loaded.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BYC Row";
        SessionMarks: Record "BYC Row";
        LoadInteger: Record "BYC Row";
        LoadText: Record "BYC Row";
        LoadSession: Record "BYC Row";
    begin
        Start();

        Caller(Row);
        Row.SetRange(Id, 1, 3);
        Cell(Observer, 'filter', CountOf(Row), 'S n=2 last=S2');

        Caller(Row);
        Row.SetRange(Id, 2, 3);
        Row.Ascending(false);
        Cell(Observer, 'filter and descending', ViewOf(Row), 'S filters= n=2 asc=Yes');

        Caller(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Cell(Observer, 'marked only count', CountOf(Row), 'S n=2 last=S2');
        Cell(Observer, 'marks', MarksOf(Row), 'S markedOnly=No marked2=No after=Yes,Yes');

        Seed();
        SessionMarks.Get(2);
        SessionMarks.Mark(true);
        SessionMarks.MarkedOnly(true);
        Cell(Observer, 'marks, session caller', MarksOf(SessionMarks), 'S markedOnly=No marked2=No after=Yes,Yes');

        Seed();
        LoadInteger.ChangeCompany(OtherCompany());
        LoadInteger.SetLoadFields(Name);
        LoadInteger.Get(1);
        Cell(Observer, 'load fields, integer not loaded', Loaded(LoadInteger), 'S name=O1 loaded=Yes amount=0 name=O1');

        Seed();
        LoadText.ChangeCompany(OtherCompany());
        LoadText.SetLoadFields(Amount);
        LoadText.Get(1);
        Cell(Observer, 'load fields, text not loaded', LoadedName(LoadText) + ' caller=' + Format(LoadText.AreFieldsLoaded(Name)), 'S loaded=Yes name= amount=100 caller=No');

        Seed();
        LoadSession.SetLoadFields(Name);
        LoadSession.Get(1);
        Cell(Observer, 'load fields, session caller', Loaded(LoadSession), 'S name=S1 loaded=No amount=10 name=S1');

        Finish(Observer);
    end;

    [Test]
    procedure ByValueCopy_CallerInOtherCompany_WritesChangeSessionCompanyRows()
    // CLAIM: after ChangeCompany in the caller, Modify (with or without Get), Delete, Insert and ModifyAll on a by-value copy change the rows of the session company and leave the other company's rows.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BYC Row";
    begin
        Start();

        Caller(Row);
        GetThenModify(Row);
        Cell(Observer, 'get then modify', Log.Take() + ' ' + Rows(), '[trigger rec=S xrec=S xname=S1 xamount=11] S{1:11 2:20 } O{1:100 2:200 3:300 }');

        Caller(Row);
        ModifyOnly(Row);
        Cell(Observer, 'modify without get', Log.Take() + ' ' + Rows(), '[trigger rec=S xrec=S xname=O1 xamount=101] S{1:101 2:20 } O{1:100 2:200 3:300 }');

        Caller(Row);
        DeleteOnly(Row);
        Cell(Observer, 'delete without get', Rows(), 'S{2:20 } O{1:100 2:200 3:300 }');

        Caller(Row);
        InsertNine(Row);
        Cell(Observer, 'insert', Rows(), 'S{1:10 2:20 9:100 } O{1:100 2:200 3:300 }');

        Caller(Row);
        SetAll(Row);
        Cell(Observer, 'modify all', Rows(), 'S{1:7 2:7 } O{1:100 2:200 3:300 }');

        Seed();
        Clear(Row);
        Row.ChangeCompany(CompanyName());
        Row.Get(1);
        ModifyOnly(Row);
        Cell(Observer, 'modify, session caller', Log.Take() + ' ' + Rows(), '[trigger rec=S xrec=S xname=S1 xamount=11] S{1:11 2:20 } O{1:100 2:200 3:300 }');

        Finish(Observer);
        Lib.DeleteCompany(); // the last test of the codeunit
    end;

    local procedure MarksOf(Copy: Record "BYC Row"): Text
    var
        Result: Text;
    begin
        Result := Log.Co(Copy.CurrentCompany()) + ' markedOnly=' + Format(Copy.MarkedOnly());
        Copy.Get(2);
        Result += ' marked2=' + Format(Copy.Mark());
        Copy.Mark(true);
        Copy.MarkedOnly(true);
        exit(Result + ' after=' + Format(Copy.Mark()) + ',' + Format(Copy.Count() = 1));
    end;

    local procedure ViewOf(Copy: Record "BYC Row"): Text
    begin
        exit(Log.Co(Copy.CurrentCompany()) + ' filters=' + Copy.GetFilters() + ' n=' + Format(Copy.Count()) + ' asc=' + Format(Copy.Ascending()));
    end;

    local procedure LoadedName(Copy: Record "BYC Row"): Text
    var
        Result: Text;
    begin
        Result := Log.Co(Copy.CurrentCompany()) + ' loaded=' + Format(Copy.AreFieldsLoaded(Name));
        exit(Result + ' name=' + Copy.Name + ' amount=' + Format(Copy.Amount));
    end;

    local procedure LocalCopy(Copy: Record "BYC Row"): Text
    begin
        exit(Log.Describe(Copy));
    end;

    local procedure ByVar(var Copy: Record "BYC Row"): Text
    begin
        exit(Log.Describe(Copy));
    end;

    local procedure FromRef(RecRef: RecordRef): Text
    begin
        exit(Log.Co(RecRef.CurrentCompany()));
    end;

    [TryFunction]
    local procedure TryDescribe(Copy: Record "BYC Row"; var Result: Text)
    begin
        Result := Log.Describe(Copy);
    end;

    local procedure FromArray(Copy: array[2] of Record "BYC Row"): Text
    begin
        exit(Log.Describe(Copy[1]));
    end;

    local procedure FromVariant(V: Variant): Text
    var
        RecRef: RecordRef;
        Back: Record "BYC Row";
    begin
        RecRef.GetTable(V);
        Back := V;
        exit('ref=' + Log.Co(RecRef.CurrentCompany()) + ' rec=' + Log.Describe(Back));
    end;

    local procedure TempParam(Copy: Record "BYC Row" temporary): Text
    var
        Company: Text;
    begin
        Company := Log.Co(Copy.CurrentCompany());
        if Copy.IsEmpty() then
            Copy.Insert();
        exit(Company + ' ' + Format(Copy.Count()) + ' ' + Copy.Name);
    end;

    local procedure CountOf(Copy: Record "BYC Row"): Text
    var
        Result: Text;
    begin
        Result := Log.Co(Copy.CurrentCompany()) + ' n=' + Format(Copy.Count());
        if Copy.FindLast() then
            Result += ' last=' + Copy.Name;
        exit(Result);
    end;

    local procedure Loaded(Copy: Record "BYC Row"): Text
    var
        Result: Text;
    begin
        Result := Log.Co(Copy.CurrentCompany()) + ' name=' + Copy.Name + ' loaded=' + Format(Copy.AreFieldsLoaded(Amount));
        Result += ' amount=' + Format(Copy.Amount);
        exit(Result + ' name=' + Copy.Name);
    end;

    local procedure GetThenModify(Copy: Record "BYC Row")
    begin
        Copy.Get(Copy.Id);
        Copy.Amount += 1;
        Copy.Modify(true);
    end;

    local procedure ModifyOnly(Copy: Record "BYC Row")
    begin
        Copy.Amount += 1;
        Copy.Modify(true);
    end;

    local procedure DeleteOnly(Copy: Record "BYC Row")
    begin
        Copy.Delete(true);
    end;

    local procedure InsertNine(Copy: Record "BYC Row")
    begin
        Copy.Id := 9;
        Copy.Insert(true);
    end;

    local procedure SetAll(Copy: Record "BYC Row")
    begin
        Copy.Reset();
        Copy.ModifyAll(Amount, 7);
    end;
}
