// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner PR 11666, the login held across test codeunits), the cells HeldStateTests.al and HeldStateCellTests.al leave open:
//   WorkDate, what OnRun reads, state a test or OnRun sets, a trigger setup first asked by a later codeunit, rows OnRun writes.
// Harness: as HeldStateTests.al. BC 28+ legs run the codeunits that declare RequiredTestIsolation through the TestRunnerHub in one
//   session and the others through runner 130450 in one other session, each in object id order. The order matters: 87232 and 87233
//   must be the first codeunit of their session.
// Measured on BC 28.5 (standalone app on a local BC on Linux, 2026-12-25):
//   - Runner 130450 sets the language to 1033 and the WorkDate to the login's before every codeunit, not before every test.
//     The hub session keeps what a test set.
//   - A test starts with the application area '' under runner 130450, and with the login's in the hub session from the second test
//     of a codeunit on. An area that OnRun sets is read by the first test of that codeunit only.
//   - OnRun of the first codeunit reads the login's last error under runner 130450, and none in the hub session.
//   - The first answer of a table's trigger setup stays for the session, also when a codeunit asked and another changed the answer.
//   - Under runner 130450 the rows a test committed are gone in the next codeunit.
// Object ids 87232-87233, 89630-89649.
// BC versions: 27.5, 28.5, 29.0

#if BC28PLUS
table 89630 "HLSM Codeunit Asked"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 89631 "HLSM Function Asked"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 89632 "HLSM Run Asked"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 89633 "HLSM Switch"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 89634 "HLSM Global Row"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 89635 "HLSM Company Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 89636 "HLSM Auto Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: asks and trigger runs of one session, which every test codeunit of the session reads.
codeunit 89649 "HLSM Counts"
{
    SingleInstance = true;

    var
        Counts: Dictionary of [Text, Integer];

    procedure Add(Name: Text)
    begin
        if not Counts.ContainsKey(Name) then
            Counts.Add(Name, 0);
        Counts.Set(Name, Counts.Get(Name) + 1);
    end;

    procedure Get(Name: Text): Integer
    begin
        if Counts.ContainsKey(Name) then
            exit(Counts.Get(Name));
        exit(0);
    end;
}

// The insert trigger of each of the three tables is on only while the switch row of its route is there.
codeunit 89648 "HLSM Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Switch: Record "HLSM Switch";
        Counts: Codeunit "HLSM Counts";
    begin
        case TableId of
            Database::"HLSM Codeunit Asked", Database::"HLSM Function Asked":
                OnDatabaseInsert := Switch.Get('HUB');
            Database::"HLSM Run Asked":
                OnDatabaseInsert := Switch.Get('RUN');
            else
                exit;
        end;
        Counts.Add('ask' + Format(TableId, 0, 9));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure Inserted(RecRef: RecordRef)
    var
        Counts: Codeunit "HLSM Counts";
    begin
        if RecRef.Number() in [Database::"HLSM Codeunit Asked", Database::"HLSM Function Asked", Database::"HLSM Run Asked"] then
            Counts.Add('run' + Format(RecRef.Number(), 0, 9));
    end;
}

codeunit 89647 "HLSM Probe"
{
    procedure WorkDateText(): Text
    begin
        if WorkDate() = Today() then
            exit('today');
        exit(Format(WorkDate(), 0, 9));
    end;

    procedure ObserveState(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('language', Format(GlobalLanguage(), 0, 9));
        Observer.Observe('application area', ApplicationArea());
        Observer.Observe('work date', WorkDateText());
    end;

    procedure ObserveError(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('last error text', GetLastErrorText());
        Observer.Observe('last error code', GetLastErrorCode());
    end;

    procedure InsertRow(TableId: Integer; No: Integer)
    var
        CodeunitAsked: Record "HLSM Codeunit Asked";
        FunctionAsked: Record "HLSM Function Asked";
        RunAsked: Record "HLSM Run Asked";
    begin
        case TableId of
            Database::"HLSM Codeunit Asked":
                begin
                    CodeunitAsked."No." := No;
                    CodeunitAsked.Insert(true);
                end;
            Database::"HLSM Function Asked":
                begin
                    FunctionAsked."No." := No;
                    FunctionAsked.Insert(true);
                end;
            Database::"HLSM Run Asked":
                begin
                    RunAsked."No." := No;
                    RunAsked.Insert(true);
                end;
        end;
    end;

    procedure ObserveInsert(var Observer: Codeunit "Probe Observer"; Name: Text; TableId: Integer; No: Integer; SwitchCode: Code[10])
    var
        Switch: Record "HLSM Switch";
        Counts: Codeunit "HLSM Counts";
        Asks: Integer;
        Runs: Integer;
    begin
        Asks := Counts.Get('ask' + Format(TableId, 0, 9));
        Runs := Counts.Get('run' + Format(TableId, 0, 9));
        InsertRow(TableId, No);
        Observer.Observe(Name + ' switch row there', Format(Switch.Get(SwitchCode), 0, 9));
        Observer.Observe(Name + ' asks before the insert', Format(Asks, 0, 9));
        Observer.Observe(Name + ' asks added by the insert', Format(Counts.Get('ask' + Format(TableId, 0, 9)) - Asks, 0, 9));
        Observer.Observe(Name + ' trigger runs added by the insert', Format(Counts.Get('run' + Format(TableId, 0, 9)) - Runs, 0, 9));
    end;

    procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
    end;

    procedure ObserveRows(var Observer: Codeunit "Probe Observer")
    var
        GlobalRow: Record "HLSM Global Row";
        CompanyRow: Record "HLSM Company Row";
        AutoRow: Record "HLSM Auto Row";
    begin
        Observer.Observe('rows of the table with DataPerCompany off', Format(GlobalRow.Count(), 0, 9));
        CompanyRow.ChangeCompany(OtherCompany());
        Observer.Observe('rows in the other company', Format(CompanyRow.Count(), 0, 9));
        Observer.Observe('AutoIncrement rows', Format(AutoRow.Count(), 0, 9));
    end;
}

codeunit 87232 "HLSM Hub Anchor"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        OnRunRan: Boolean;
        OnRunLanguage: Integer;
        OnRunArea: Text;
        OnRunWorkDate: Text;
        OnRunError: Text;
        OnRunErrorCode: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        OnRunRan := true;
        OnRunLanguage := GlobalLanguage();
        OnRunArea := ApplicationArea();
        OnRunWorkDate := Probe.WorkDateText();
        OnRunError := GetLastErrorText();
        OnRunErrorCode := GetLastErrorCode();
    end;

    [Test]
    procedure HLSM_HubAnchor_First()
    begin
        Observer.Observe('OnRun ran', Format(OnRunRan, 0, 9));
        Observer.Observe('OnRun language', Format(OnRunLanguage, 0, 9));
        Observer.Observe('OnRun application area', OnRunArea);
        Observer.Observe('OnRun work date', OnRunWorkDate);
        Observer.Observe('OnRun last error text', OnRunError);
        Observer.Observe('OnRun last error code', OnRunErrorCode);
        Probe.ObserveState(Observer);
        Probe.ObserveError(Observer);
        Observer.Expect('OnRun ran', 'true');
        Observer.Expect('OnRun language', '1031');
        Observer.Expect('OnRun application area', '#Basic,#Suite');
        Observer.Expect('OnRun work date', '2030-03-15');
        Observer.Expect('OnRun last error text', '');
        Observer.Expect('OnRun last error code', '');
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2030-03-15');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_HubAnchor_Second()
    begin
        Probe.ObserveState(Observer);
        Probe.ObserveError(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2030-03-15');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Verify();
    end;
}

codeunit 87233 "HLSM Run Anchor"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        OnRunRan: Boolean;
        OnRunLanguage: Integer;
        OnRunArea: Text;
        OnRunWorkDate: Text;
        OnRunError: Text;
        OnRunErrorCode: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        OnRunRan := true;
        OnRunLanguage := GlobalLanguage();
        OnRunArea := ApplicationArea();
        OnRunWorkDate := Probe.WorkDateText();
        OnRunError := GetLastErrorText();
        OnRunErrorCode := GetLastErrorCode();
    end;

    [Test]
    procedure HLSM_RunAnchor_First()
    begin
        Observer.Observe('OnRun ran', Format(OnRunRan, 0, 9));
        Observer.Observe('OnRun language', Format(OnRunLanguage, 0, 9));
        Observer.Observe('OnRun application area', OnRunArea);
        Observer.Observe('OnRun work date', OnRunWorkDate);
        Observer.Observe('OnRun last error text', OnRunError);
        Observer.Observe('OnRun last error code', OnRunErrorCode);
        Probe.ObserveState(Observer);
        Probe.ObserveError(Observer);
        Observer.Expect('OnRun ran', 'true');
        Observer.Expect('OnRun language', '1033');
        Observer.Expect('OnRun application area', '#Basic,#Suite');
        Observer.Expect('OnRun work date', '2030-03-15');
        Observer.Expect('OnRun last error text', 'held login error');
        Observer.Expect('OnRun last error code', 'Dialog');
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('work date', '2030-03-15');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_RunAnchor_Second()
    begin
        Probe.ObserveState(Observer);
        Probe.ObserveError(Observer);
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('work date', '2030-03-15');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Verify();
    end;
}

codeunit 89630 "HLSM Ask Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_AskCodeunit_Insert()
    begin
        Probe.ObserveInsert(Observer, 'asked under Codeunit', Database::"HLSM Codeunit Asked", 1, 'HUB');
        Observer.Expect('asked under Codeunit switch row there', 'false');
        Observer.Expect('asked under Codeunit asks before the insert', '0');
        Observer.Expect('asked under Codeunit asks added by the insert', '1');
        Observer.Expect('asked under Codeunit trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89631 "HLSM Ask Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_AskFunction_Insert()
    begin
        Probe.ObserveInsert(Observer, 'asked under Function', Database::"HLSM Function Asked", 1, 'HUB');
        Observer.Expect('asked under Function switch row there', 'false');
        Observer.Expect('asked under Function asks before the insert', '0');
        Observer.Expect('asked under Function asks added by the insert', '1');
        Observer.Expect('asked under Function trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89632 "HLSM Switch On"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        Switch: Record "HLSM Switch";

    [Test]
    procedure HLSM_SwitchOn_Set()
    begin
        Switch.Code := 'HUB';
        Switch.Insert();
        Commit();
        Observer.Observe('switch row there', Format(Switch.Get('HUB'), 0, 9));
        Observer.Expect('switch row there', 'true');
        Observer.Verify();
    end;
}

codeunit 89633 "HLSM Ask Read Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_AskDisabled_Insert()
    begin
        Probe.ObserveInsert(Observer, 'asked under Codeunit', Database::"HLSM Codeunit Asked", 10, 'HUB');
        Probe.ObserveInsert(Observer, 'asked under Function', Database::"HLSM Function Asked", 10, 'HUB');
        Observer.Expect('asked under Codeunit switch row there', 'true');
        Observer.Expect('asked under Codeunit asks before the insert', '1');
        Observer.Expect('asked under Codeunit asks added by the insert', '0');
        Observer.Expect('asked under Codeunit trigger runs added by the insert', '0');
        Observer.Expect('asked under Function switch row there', 'true');
        Observer.Expect('asked under Function asks before the insert', '1');
        Observer.Expect('asked under Function asks added by the insert', '0');
        Observer.Expect('asked under Function trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89634 "HLSM Ask Read Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_AskReadCodeunit_Insert()
    begin
        Probe.ObserveInsert(Observer, 'asked under Codeunit', Database::"HLSM Codeunit Asked", 20, 'HUB');
        Probe.ObserveInsert(Observer, 'asked under Function', Database::"HLSM Function Asked", 20, 'HUB');
        Observer.Expect('asked under Codeunit switch row there', 'true');
        Observer.Expect('asked under Codeunit asks before the insert', '1');
        Observer.Expect('asked under Codeunit asks added by the insert', '0');
        Observer.Expect('asked under Codeunit trigger runs added by the insert', '0');
        Observer.Expect('asked under Function switch row there', 'true');
        Observer.Expect('asked under Function asks before the insert', '1');
        Observer.Expect('asked under Function asks added by the insert', '0');
        Observer.Expect('asked under Function trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89635 "HLSM Ask Read Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_AskReadFunction_Insert()
    begin
        Probe.ObserveInsert(Observer, 'asked under Codeunit', Database::"HLSM Codeunit Asked", 30, 'HUB');
        Probe.ObserveInsert(Observer, 'asked under Function', Database::"HLSM Function Asked", 30, 'HUB');
        Observer.Expect('asked under Codeunit switch row there', 'true');
        Observer.Expect('asked under Codeunit asks before the insert', '1');
        Observer.Expect('asked under Codeunit asks added by the insert', '0');
        Observer.Expect('asked under Codeunit trigger runs added by the insert', '0');
        Observer.Expect('asked under Function switch row there', 'true');
        Observer.Expect('asked under Function asks before the insert', '1');
        Observer.Expect('asked under Function asks added by the insert', '0');
        Observer.Expect('asked under Function trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89636 "HLSM Area OnRun"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Before := ApplicationArea();
        ApplicationArea('#Zzz');
        After := ApplicationArea();
    end;

    [Test]
    procedure HLSM_AreaOnRun_First()
    begin
        Observer.Observe('OnRun area before it set one', Before);
        Observer.Observe('OnRun area after it set one', After);
        Probe.ObserveState(Observer);
        Observer.Expect('OnRun area before it set one', '#Basic,#Suite');
        Observer.Expect('OnRun area after it set one', '#Zzz');
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Zzz');
        Observer.Expect('work date', '2030-03-15');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_AreaOnRun_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2030-03-15');
        Observer.Verify();
    end;
}

codeunit 89637 "HLSM Area Next"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        OnRunRan: Boolean;
        OnRunLanguage: Integer;
        OnRunArea: Text;
        OnRunWorkDate: Text;
        OnRunError: Text;
        OnRunErrorCode: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        OnRunRan := true;
        OnRunLanguage := GlobalLanguage();
        OnRunArea := ApplicationArea();
        OnRunWorkDate := Probe.WorkDateText();
        OnRunError := GetLastErrorText();
        OnRunErrorCode := GetLastErrorCode();
    end;

    [Test]
    procedure HLSM_AreaNext_First()
    begin
        Observer.Observe('OnRun ran', Format(OnRunRan, 0, 9));
        Observer.Observe('OnRun language', Format(OnRunLanguage, 0, 9));
        Observer.Observe('OnRun application area', OnRunArea);
        Observer.Observe('OnRun work date', OnRunWorkDate);
        Observer.Observe('OnRun last error text', OnRunError);
        Observer.Observe('OnRun last error code', OnRunErrorCode);
        Probe.ObserveState(Observer);
        Observer.Expect('OnRun ran', 'true');
        Observer.Expect('OnRun language', '1031');
        Observer.Expect('OnRun application area', '#Basic,#Suite');
        Observer.Expect('OnRun work date', '2030-03-15');
        Observer.Expect('OnRun last error text', '');
        Observer.Expect('OnRun last error code', '');
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2030-03-15');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_AreaNext_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2030-03-15');
        Observer.Verify();
    end;
}

codeunit 89638 "HLSM Hub Set"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_HubSet_Set()
    begin
        GlobalLanguage(1030);
        ApplicationArea('#Yyy');
        WorkDate(DMY2Date(1, 1, 2031));
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Yyy');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_HubSet_Next()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;
}

codeunit 89639 "HLSM Hub After Set"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        OnRunRan: Boolean;
        OnRunLanguage: Integer;
        OnRunArea: Text;
        OnRunWorkDate: Text;
        OnRunError: Text;
        OnRunErrorCode: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        OnRunRan := true;
        OnRunLanguage := GlobalLanguage();
        OnRunArea := ApplicationArea();
        OnRunWorkDate := Probe.WorkDateText();
        OnRunError := GetLastErrorText();
        OnRunErrorCode := GetLastErrorCode();
    end;

    [Test]
    procedure HLSM_HubAfterSet_First()
    begin
        Observer.Observe('OnRun ran', Format(OnRunRan, 0, 9));
        Observer.Observe('OnRun language', Format(OnRunLanguage, 0, 9));
        Observer.Observe('OnRun application area', OnRunArea);
        Observer.Observe('OnRun work date', OnRunWorkDate);
        Observer.Observe('OnRun last error text', OnRunError);
        Observer.Observe('OnRun last error code', OnRunErrorCode);
        Probe.ObserveState(Observer);
        Observer.Expect('OnRun ran', 'true');
        Observer.Expect('OnRun language', '1030');
        Observer.Expect('OnRun application area', '#Basic,#Suite');
        Observer.Expect('OnRun work date', '2031-01-01');
        Observer.Expect('OnRun last error text', '');
        Observer.Expect('OnRun last error code', '');
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_HubAfterSet_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;
}

codeunit 89640 "HLSM Hub After Set CU"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        OnRunRan: Boolean;
        OnRunLanguage: Integer;
        OnRunArea: Text;
        OnRunWorkDate: Text;
        OnRunError: Text;
        OnRunErrorCode: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        OnRunRan := true;
        OnRunLanguage := GlobalLanguage();
        OnRunArea := ApplicationArea();
        OnRunWorkDate := Probe.WorkDateText();
        OnRunError := GetLastErrorText();
        OnRunErrorCode := GetLastErrorCode();
    end;

    [Test]
    procedure HLSM_HubAfterSetCodeunit_First()
    begin
        Observer.Observe('OnRun ran', Format(OnRunRan, 0, 9));
        Observer.Observe('OnRun language', Format(OnRunLanguage, 0, 9));
        Observer.Observe('OnRun application area', OnRunArea);
        Observer.Observe('OnRun work date', OnRunWorkDate);
        Observer.Observe('OnRun last error text', OnRunError);
        Observer.Observe('OnRun last error code', OnRunErrorCode);
        Probe.ObserveState(Observer);
        Observer.Expect('OnRun ran', 'true');
        Observer.Expect('OnRun language', '1030');
        Observer.Expect('OnRun application area', '#Basic,#Suite');
        Observer.Expect('OnRun work date', '2031-01-01');
        Observer.Expect('OnRun last error text', '');
        Observer.Expect('OnRun last error code', '');
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_HubAfterSetCodeunit_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;
}

codeunit 89641 "HLSM Run Ask"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        Switch: Record "HLSM Switch";

    [Test]
    procedure HLSM_RunAsk_Insert()
    begin
        Probe.ObserveInsert(Observer, 'before the switch', Database::"HLSM Run Asked", 1, 'RUN');
        Observer.Expect('before the switch switch row there', 'false');
        Observer.Expect('before the switch asks before the insert', '0');
        Observer.Expect('before the switch asks added by the insert', '1');
        Observer.Expect('before the switch trigger runs added by the insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_RunAsk_SwitchOn()
    begin
        Switch.Code := 'RUN';
        Switch.Insert();
        Commit();
        Probe.ObserveInsert(Observer, 'after the switch', Database::"HLSM Run Asked", 2, 'RUN');
        Observer.Expect('after the switch switch row there', 'true');
        Observer.Expect('after the switch asks before the insert', '1');
        Observer.Expect('after the switch asks added by the insert', '0');
        Observer.Expect('after the switch trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89642 "HLSM Run Ask Next"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        Switch: Record "HLSM Switch";

    [Test]
    procedure HLSM_RunAskNext_Insert()
    begin
        Probe.ObserveInsert(Observer, 'next codeunit', Database::"HLSM Run Asked", 3, 'RUN');
        Observer.Expect('next codeunit switch row there', 'false');
        Observer.Expect('next codeunit asks before the insert', '1');
        Observer.Expect('next codeunit asks added by the insert', '0');
        Observer.Expect('next codeunit trigger runs added by the insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_RunAskNext_SwitchOn()
    begin
        Switch.Code := 'RUN';
        Switch.Insert();
        Commit();
        Probe.ObserveInsert(Observer, 'next codeunit, switch set again', Database::"HLSM Run Asked", 4, 'RUN');
        Observer.Expect('next codeunit, switch set again switch row there', 'true');
        Observer.Expect('next codeunit, switch set again asks before the insert', '1');
        Observer.Expect('next codeunit, switch set again asks added by the insert', '0');
        Observer.Expect('next codeunit, switch set again trigger runs added by the insert', '0');
        Observer.Verify();
    end;
}

codeunit 89643 "HLSM Run Set"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    [Test]
    procedure HLSM_RunSet_Set()
    begin
        GlobalLanguage(1030);
        ApplicationArea('#Yyy');
        WorkDate(DMY2Date(1, 1, 2031));
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '#Yyy');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_RunSet_Next()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1030');
        Observer.Expect('application area', '');
        Observer.Expect('work date', '2031-01-01');
        Observer.Verify();
    end;
}

codeunit 89644 "HLSM Run After Set"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        OnRunRan: Boolean;
        OnRunLanguage: Integer;
        OnRunArea: Text;
        OnRunWorkDate: Text;
        OnRunError: Text;
        OnRunErrorCode: Text;

    trigger OnRun()
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        OnRunRan := true;
        OnRunLanguage := GlobalLanguage();
        OnRunArea := ApplicationArea();
        OnRunWorkDate := Probe.WorkDateText();
        OnRunError := GetLastErrorText();
        OnRunErrorCode := GetLastErrorCode();
    end;

    [Test]
    procedure HLSM_RunAfterSet_First()
    begin
        Observer.Observe('OnRun ran', Format(OnRunRan, 0, 9));
        Observer.Observe('OnRun language', Format(OnRunLanguage, 0, 9));
        Observer.Observe('OnRun application area', OnRunArea);
        Observer.Observe('OnRun work date', OnRunWorkDate);
        Observer.Observe('OnRun last error text', OnRunError);
        Observer.Observe('OnRun last error code', OnRunErrorCode);
        Probe.ObserveState(Observer);
        Observer.Expect('OnRun ran', 'true');
        Observer.Expect('OnRun language', '1033');
        Observer.Expect('OnRun application area', '');
        Observer.Expect('OnRun work date', '2030-03-15');
        Observer.Expect('OnRun last error text', '');
        Observer.Expect('OnRun last error code', '');
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('work date', '2030-03-15');
        Observer.Verify();
    end;

    [Test]
    procedure HLSM_RunAfterSet_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('work date', '2030-03-15');
        Observer.Verify();
    end;
}

codeunit 89645 "HLSM Run Write"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";

    trigger OnRun()
    var
        GlobalRow: Record "HLSM Global Row";
        CompanyRow: Record "HLSM Company Row";
        AutoRow: Record "HLSM Auto Row";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        GlobalRow."No." := 1;
        GlobalRow.Insert();
        CompanyRow.ChangeCompany(Probe.OtherCompany());
        CompanyRow."No." := 1;
        CompanyRow.Insert();
        AutoRow.Insert();
        Clear(AutoRow);
        AutoRow.Insert();
    end;

    [Test]
    procedure HLSM_RunWrite_Rows()
    begin
        Observer.Observe('there is another company', Format(Probe.OtherCompany() <> '', 0, 9));
        Probe.ObserveRows(Observer);
        Observer.Expect('there is another company', 'true');
        Observer.Expect('rows of the table with DataPerCompany off', '1');
        Observer.Expect('rows in the other company', '1');
        Observer.Expect('AutoIncrement rows', '2');
        Observer.Verify();
    end;
}

codeunit 89646 "HLSM Run Write Next"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSM Probe";
        AutoRow: Record "HLSM Auto Row";

    [Test]
    procedure HLSM_RunWriteNext_Rows()
    begin
        Probe.ObserveRows(Observer);
        AutoRow.Insert();
        Observer.Observe('next AutoIncrement value', Format(AutoRow."No.", 0, 9));
        Observer.Expect('rows of the table with DataPerCompany off', '0');
        Observer.Expect('rows in the other company', '0');
        Observer.Expect('AutoIncrement rows', '0');
        Observer.Expect('next AutoIncrement value', '3');
        Observer.Verify();
    end;
}
#endif
