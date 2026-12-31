// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert. Writes: the company 'LT OC REMADE' (made and deleted by each test that uses it) and rows of table
//   "LT OC Session Log" (emptied before and after each session).
// Probe: al-runner 12177, second round. What StartSession into another company leaves in the per-company tables of the
//   platform and the Microsoft apps, what such a session reads, and what SessionSettings.Company() answers there.
// Which tables the sweep reads: every table of "Table Metadata" with DataPerCompany = true, TableType = Normal and ObsoleteState
//   not Removed, with an id in 1..49999, 100000..196855 or 12586757..2147483647 (no id of an app.json of this repository).
// Measured on 28.5 with a standalone app on the CI setup, database restored before the run:
//   - 'My Company': the same tables and row counts before any session, inside a session started there, after it ended, inside a
//     second session and after that one. The tests assert that equality, not the counts.
//   - A company that AL code deleted and inserted again under the same name holds no row in any swept table, and a session
//     started there adds none.
//   - SessionSettings.Company() after Init answers the test's company inside a session started in another company, also in a
//     session that such a session started. CompanyName() answers the other company.
// Not measured: an interactive (client) login; a localization other than W1 (a DE database has rows in 197 swept tables of
//   'My Company', W1 in 22, and the same equality holds there); where SessionSettings.Company() takes its value from (the
//   test session and the user's default company are the same here); StartSession with a record or a timeout into a remade
//   company; a company deleted and inserted again without a Commit between them; tables with DataPerCompany = false.
// BC versions: 27 - 29
table 74550 "LT OC Session Log"
{
    DataPerCompany = false;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; "Company Name"; Text[30]) { }
        field(3; "Settings Company"; Text[30]) { }
        field(4; "Settings Company No Init"; Text[30]) { }
        field(5; Rows; Blob) { }
    }

    keys
    {
        key(PK; PK) { }
    }
}

codeunit 74550 "LT OC Session Sweep"
{
    procedure TablesWithRows(Company: Text): Text
    var
        Meta: Record "Table Metadata";
        Found: TextBuilder;
    begin
        SelectLatestVersion();
        Meta.SetRange(ID, 1, 49999);
        Append(Meta, Company, Found);
        Meta.SetRange(ID, 100000, 196855);
        Append(Meta, Company, Found);
        Meta.SetRange(ID, 12586757, 2147483647);
        Append(Meta, Company, Found);
        exit(Found.ToText());
    end;

    local procedure Append(var Meta: Record "Table Metadata"; Company: Text; var Found: TextBuilder)
    var
        RecRef: RecordRef;
    begin
        Meta.SetRange(DataPerCompany, true);
        Meta.SetRange(TableType, Meta.TableType::Normal);
        Meta.SetFilter(ObsoleteState, '<>%1', Meta.ObsoleteState::Removed);
        Meta.FindSet();
        repeat
            if Company = '' then
                RecRef.Open(Meta.ID)
            else
                RecRef.Open(Meta.ID, false, Company);
            if not RecRef.IsEmpty() then
                Found.Append(Format(Meta.ID, 0, 9) + ':' + Format(RecRef.Count(), 0, 9) + ' ');
            RecRef.Close();
        until Meta.Next() = 0;
    end;
}

// Writes down what it sees in the company it was started in.
codeunit 74551 "LT OC Session Worker"
{
    trigger OnRun()
    var
        Log: Record "LT OC Session Log";
        Sweep: Codeunit "LT OC Session Sweep";
        Inited: SessionSettings;
        Plain: SessionSettings;
        Stream: OutStream;
    begin
        Inited.Init();
        Log.PK := 'IN';
        Log."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Log."Company Name"));
        Log."Settings Company" := CopyStr(Inited.Company(), 1, MaxStrLen(Log."Settings Company"));
        Log."Settings Company No Init" := CopyStr(Plain.Company(), 1, MaxStrLen(Log."Settings Company No Init"));
        Log.Rows.CreateOutStream(Stream);
        Stream.WriteText(Sweep.TablesWithRows(''));
        Log.Insert();
    end;
}

codeunit 74552 "LT OC Session Sweep Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure RunSession(Company: Text; var Log: Record "LT OC Session Log")
    var
        Id: Integer;
        Waited: Integer;
        Started: Boolean;
    begin
        Log.DeleteAll();
        Commit();
        Started := StartSession(Id, Codeunit::"LT OC Session Worker", Company);
        Assert.IsTrue(Started, 'StartSession');
        while IsSessionActive(Id) and (Waited < 1500) do begin
            Sleep(200);
            Waited += 1;
        end;
        Sleep(1000);
        SelectLatestVersion();
        Log.Get('IN');
    end;

    local procedure Rows(var Log: Record "LT OC Session Log") Found: Text
    var
        Stream: InStream;
    begin
        Log.CalcFields(Rows);
        Log.Rows.CreateInStream(Stream);
        Stream.ReadText(Found);
    end;

    local procedure Cleanup()
    var
        Log: Record "LT OC Session Log";
    begin
        Log.DeleteAll();
        Commit();
    end;

    [Test]
    procedure StartSession_MyCompany_AddsNoRowInASweptTable()
    var
        Log: Record "LT OC Session Log";
        Sweep: Codeunit "LT OC Session Sweep";
        Before: Text;
    begin
        Before := Sweep.TablesWithRows('My Company');
        RunSession('My Company', Log);
        Assert.AreEqual('My Company', Log."Company Name", 'CompanyName() inside the session');
        Assert.AreEqual(Before, Rows(Log), 'tables with rows, read inside the session');
        Assert.AreEqual(Before, Sweep.TablesWithRows('My Company'), 'tables with rows, read after the session');
        Cleanup();
    end;

    [Test]
    procedure StartSession_OtherCompany_SessionSettingsNamesTheTestCompany()
    var
        Log: Record "LT OC Session Log";
    begin
        RunSession('My Company', Log);
        Assert.AreEqual('My Company', Log."Company Name", 'CompanyName()');
        Assert.AreEqual(CompanyName(), Log."Settings Company", 'SessionSettings.Company() after Init');
        Assert.AreEqual('', Log."Settings Company No Init", 'SessionSettings.Company() without Init');
        Cleanup();
    end;
}

codeunit 74553 "LT OC Remade Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure MakeCompany()
    var
        Company: Record Company;
    begin
        Company.Init();
        Company.Name := 'LT OC REMADE';
        Company.Insert(true);
        Commit();
    end;

    local procedure DeleteCompany()
    var
        Company: Record Company;
    begin
        if Company.Get('LT OC REMADE') then
            Company.Delete(true);
        Commit();
    end;

    [Test]
    procedure DeletedCompany_StartSessionAndChangeCompanyFail()
    var
        Setup: Record "General Ledger Setup";
        RecRef: RecordRef;
        Id: Integer;
        Started: Boolean;
    begin
        DeleteCompany();
        MakeCompany();
        DeleteCompany();
        ClearLastError();
        Started := StartSession(Id, Codeunit::"LT OC Session Worker", 'LT OC REMADE');
        Assert.IsFalse(Started, 'StartSession with a return value');
        Assert.AreEqual('', GetLastErrorText(), 'error text after StartSession with a return value');
        asserterror StartSession(Id, Codeunit::"LT OC Session Worker", 'LT OC REMADE');
        Assert.AreEqual('', GetLastErrorText(), 'error text of the StartSession statement');
        asserterror Setup.ChangeCompany('LT OC REMADE');
        Assert.AreEqual('The company "LT OC REMADE" does not exist.', GetLastErrorText(), 'Record.ChangeCompany');
        asserterror RecRef.Open(Database::"General Ledger Setup", false, 'LT OC REMADE');
        Assert.AreEqual('The company "LT OC REMADE" does not exist.', GetLastErrorText(), 'RecordRef.Open');
    end;

    [Test]
    procedure RemadeCompany_IsEmptyAndTakesASession()
    var
        Log: Record "LT OC Session Log";
        Setup: Record "General Ledger Setup";
        Sweep: Codeunit "LT OC Session Sweep";
        Stream: InStream;
        Inside: Text;
        Id: Integer;
        Waited: Integer;
        Started: Boolean;
        Changed: Boolean;
    begin
        DeleteCompany();
        MakeCompany();
        DeleteCompany();
        MakeCompany();

        Changed := Setup.ChangeCompany('LT OC REMADE');
        Assert.IsTrue(Changed, 'ChangeCompany');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
        Assert.AreEqual('', Sweep.TablesWithRows('LT OC REMADE'), 'tables with rows before the session');

        Log.DeleteAll();
        Commit();
        Started := StartSession(Id, Codeunit::"LT OC Session Worker", 'LT OC REMADE');
        Assert.IsTrue(Started, 'StartSession');
        while IsSessionActive(Id) and (Waited < 1500) do begin
            Sleep(200);
            Waited += 1;
        end;
        Sleep(1000);
        SelectLatestVersion();
        Log.Get('IN');
        Log.CalcFields(Rows);
        Log.Rows.CreateInStream(Stream);
        Stream.ReadText(Inside);
        Assert.AreEqual('LT OC REMADE', Log."Company Name", 'CompanyName() inside the session');
        Assert.AreEqual('', Inside, 'tables with rows, read inside the session');
        Assert.AreEqual('', Sweep.TablesWithRows('LT OC REMADE'), 'tables with rows after the session');

        Log.DeleteAll();
        DeleteCompany();
    end;
}
