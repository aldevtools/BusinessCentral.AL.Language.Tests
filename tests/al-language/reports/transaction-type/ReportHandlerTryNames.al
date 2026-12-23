// Probe: the name in the TryFunctionWrite text when a procedure uses a writing TryFunction, and writes by further handler kinds that a
//   [RequestPageHandler] of a report a test runs reaches (AL Runner issue 11124)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67971, codeunits 67971 (log), 67972 (seeding), 67973 (events), 67974 (subscribers),
//   67975 (procedures and OnRun), reports 67971 and 67972, test codeunit 67976
// Every cell starts with row 1 'stored', committed. A request page handler makes the call and closes with OK. "Uses it" means the
//   `if TryWrite() then` stands in that procedure; TryWrite is a TryFunction of the same object that inserts row 2.
// Readings: one value per cell: whether the run or the call raised, the error code and text (in S5, which does not raise, the last error
//   after the call), and every row (Id:Tag).
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every cell. S1 to S9 refuse the Insert, and the name in
//   the text is the caller of the procedure that uses the TryFunction (a field trigger reads as 'Tag - OnValidate'); S5 swallows the error
//   through the isolation. H1, H3 and H4 raise DB:BWTMissing and write nothing. An HttpClientHandler (H2) is not here: its scope is OnPrem and
//   this app targets Cloud.
// BC versions: 27, 28, 29 by CI

// local object: the rows the cells write; OnValidate of Tag calls the procedure of S9.
table 67971 "RPT HTN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Text[30])
        {
            trigger OnValidate()
            begin
                LevelOne();
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure LevelOne()
    begin
        if TryWrite() then;
    end;

    [TryFunction]
    local procedure TryWrite()
    var
        Row: Record "RPT HTN Row";
    begin
        Row.Id := 2;
        Row.Tag := 'try';
        Row.Insert();
    end;
}

// local object: the cell's call; a single instance, so the subscribers and handlers see it.
codeunit 67971 "RPT HTN Log"
{
    SingleInstance = true;

    var
        CallName: Text;

    procedure Set(NewCall: Text)
    begin
        CallName := NewCall;
    end;

    procedure Call(): Text
    begin
        exit(CallName);
    end;
}

// local object: the row every cell starts with, committed through a used Codeunit.Run.
codeunit 67972 "RPT HTN Seeder"
{
    trigger OnRun()
    var
        Row: Record "RPT HTN Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;
}

// local object: the plain and the isolated event of S4 and S5.
codeunit 67973 "RPT HTN Publisher"
{
    procedure RaisePlain()
    begin
        OnPlain();
    end;

    procedure RaiseIsolated()
    begin
        OnIsolated();
    end;

    [InternalEvent(false)]
    local procedure OnPlain()
    begin
    end;

    [InternalEvent(false, true)]
    local procedure OnIsolated()
    begin
    end;
}

// local object: the subscribers that use the TryFunction themselves.
codeunit 67974 "RPT HTN Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RPT HTN Publisher", 'OnPlain', '', false, false)]
    local procedure OnPlain()
    begin
        if TryWrite() then;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RPT HTN Publisher", 'OnIsolated', '', false, false)]
    local procedure OnIsolated()
    begin
        if TryWrite() then;
    end;

    [TryFunction]
    local procedure TryWrite()
    var
        Row: Record "RPT HTN Row";
    begin
        Row.Id := 2;
        Row.Tag := 'try';
        Row.Insert();
    end;
}

// local object: the two procedures of S3, and the OnRun of S8.
codeunit 67975 "RPT HTN Worker"
{
    trigger OnRun()
    begin
        LevelTwo();
    end;

    procedure LevelOne()
    begin
        LevelTwo();
    end;

    local procedure LevelTwo()
    begin
        if TryWrite() then;
    end;

    [TryFunction]
    local procedure TryWrite()
    var
        Row: Record "RPT HTN Row";
    begin
        Row.Id := 2;
        Row.Tag := 'try';
        Row.Insert();
    end;
}

// local object: a processing report with a request page.
report 67971 "RPT HTN Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
        }
    }
}

// local object: the second report of H4.
report 67972 "RPT HTN Second"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }
}

codeunit 67976 "RPT HTN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerTryTwoProceduresDeep_NamesLevelOne()
    // CLAIM: (S1) The request page handler calls LevelOne, which calls LevelTwo, which uses the result of a TryFunction that inserts: the
    //   run raises TryFunctionWrite naming LevelOne; nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S1');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''LevelOne'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerTryThreeProceduresDeep_NamesLevelTwo()
    // CLAIM: (S2) As S1 with one more procedure, LevelThree using the TryFunction: the text names LevelTwo.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S2');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''LevelTwo'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerTryInOtherCodeunit_NamesLevelOne()
    // CLAIM: (S3) As S1 with both procedures in another codeunit: the text names LevelOne.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S3');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''LevelOne'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerEventSubscriberUsesTry_NamesPublisher()
    // CLAIM: (S4) The handler raises an event and the subscriber uses the TryFunction itself: the run raises, naming the publisher
    //   procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S4');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''OnPlain'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Report_Run_HandlerIsolatedSubscriberUsesTry_KeepsSwallowedError()
    // CLAIM: (S5) The same with an isolated event: the run does not raise, the swallowed TryFunctionWrite stays readable and names the
    //   publisher procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S5');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=No; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''OnIsolated'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,MessageUsesTry')]
    procedure Report_Run_MessageHandlerUsesTry_NamesRequestPageHandler()
    // CLAIM: (S6) The handler calls Message and the MessageHandler uses the TryFunction itself: the text names PlainHandler.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S6');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Test_TryTwoProceduresDeep_NamesLevelOne()
    // CLAIM: (S7) No report: the test calls LevelOne, which calls LevelTwo, which uses the TryFunction: the text names LevelOne.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S7');
        Run('Procedures', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''LevelOne'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Test_CodeunitRunTryInProcedure_NamesOnRun()
    // CLAIM: (S8) No report: the test calls Codeunit.Run and OnRun calls a procedure (LevelTwo) that uses the TryFunction: the text names
    //   OnRun.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S8');
        Run('CodeunitRun', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''OnRun'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Test_TableTriggerTryInProcedure_NamesFieldAndTrigger()
    // CLAIM: (S9) No report: the test validates a field whose OnValidate calls LevelOne, which uses the TryFunction: the text names
    //   OnValidate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('S9');
        Run('Validate', Observer);
        Observer.Expect('reading', 'raised=Yes; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''Tag - OnValidate'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,FilterWrites')]
    procedure Report_Run_HandlerRunsFilterPage_RaisesNoTransaction()
    // CLAIM: (H1) The handler runs a FilterPageBuilder and the FilterPageHandler inserts: raises that no transaction is started; nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H1');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,SessionWrites')]
    procedure Report_Run_HandlerRequestsSessionUpdate_RaisesNoTransaction()
    // CLAIM: (H3) The handler requests a session update and the SessionSettingsHandler inserts: raises that no transaction is started;
    //   nothing is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H3');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,SecondWrites')]
    procedure Report_Run_HandlerRunsReport_RaisesNoTransaction()
    // CLAIM: (H4) The handler runs a second report and the ReportHandler inserts: raises that no transaction is started; nothing is
    //   written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('H4');
        Run('Run', Observer);
        Observer.Expect('reading', 'raised=Yes; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Verify();
    end;

    var
        Log: Codeunit "RPT HTN Log";

    // Every test starts here: the call of the cell, and row 1 'stored', committed.
    local procedure Initialize(Call: Text)
    begin
        Log.Set(Call);
        if not Codeunit.Run(Codeunit::"RPT HTN Seeder") then
            Error(GetLastErrorText());
    end;

    // The call inside asserterror, ended by an Error when it returns, so that both ways are read the same.
    local procedure Run(Mode: Text; var Observer: Codeunit "Probe Observer")
    var
        Reading: Text;
        Returned: Text;
    begin
        ClearLastError();
        asserterror begin
            Start(Mode);
            Returned := 'raised=No; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText() + '; rows=' + Rows();
            Error('cell done');
        end;
        if GetLastErrorText() = 'cell done' then
            Reading := Returned
        else
            Reading := 'raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText() + '; rows=' + Rows();
        Observer.Observe('reading', Reading);
    end;

    local procedure Start(Mode: Text)
    var
        Row: Record "RPT HTN Row";
    begin
        case Mode of
            'Run':
                Report.Run(Report::"RPT HTN Report");
            'Procedures':
                LevelOne(false);
            'CodeunitRun':
                Codeunit.Run(Codeunit::"RPT HTN Worker");
            'Validate':
                begin
                    Row.Get(1);
                    Row.Validate(Tag, 'validated');
                end;
        end;
    end;

    local procedure LevelOne(Deeper: Boolean)
    begin
        LevelTwo(Deeper);
    end;

    // Uses the TryFunction itself unless one more procedure is asked for.
    local procedure LevelTwo(Deeper: Boolean)
    begin
        if Deeper then
            LevelThree()
        else
            if TryWrite() then;
    end;

    local procedure LevelThree()
    begin
        if TryWrite() then;
    end;

    [TryFunction]
    local procedure TryWrite()
    begin
        InsertRow('try');
    end;

    local procedure Rows(): Text
    var
        Row: Record "RPT HTN Row";
        Listed: Text;
    begin
        if Row.FindSet() then
            repeat
                if Listed <> '' then
                    Listed += ',';
                Listed += Format(Row.Id) + ':' + Row.Tag;
            until Row.Next() = 0;
        exit(Listed);
    end;

    local procedure InsertRow(Tag: Text[30])
    var
        Row: Record "RPT HTN Row";
    begin
        Row.Id := 2;
        Row.Tag := Tag;
        Row.Insert();
    end;

    [RequestPageHandler]
    procedure PlainHandler(var RequestPage: TestRequestPage "RPT HTN Report")
    var
        Publisher: Codeunit "RPT HTN Publisher";
        Worker: Codeunit "RPT HTN Worker";
        Builder: FilterPageBuilder;
        Settings: SessionSettings;
    begin
        case Log.Call() of
            'S1':
                LevelOne(false);
            'S2':
                LevelOne(true);
            'S3':
                Worker.LevelOne();
            'S4':
                Publisher.RaisePlain();
            'S5':
                Publisher.RaiseIsolated();
            'S6':
                Message('htn');
            'H1':
                begin
                    Builder.AddTable('Row', Database::"RPT HTN Row");
                    Builder.RunModal();
                end;
            'H3':
                Settings.RequestSessionUpdate(false);
            'H4':
                Report.Run(Report::"RPT HTN Second");
        end;
        RequestPage.OK().Invoke();
    end;

    [MessageHandler]
    procedure MessageUsesTry(Text: Text[1024])
    begin
        if TryWrite() then;
    end;

    [FilterPageHandler]
    procedure FilterWrites(var Filtered: RecordRef): Boolean
    begin
        InsertRow('filterpage');
        exit(true);
    end;

    [SessionSettingsHandler]
    procedure SessionWrites(var Settings: SessionSettings): Boolean
    begin
        InsertRow('session');
        exit(false);
    end;

    [ReportHandler]
    procedure SecondWrites(var Second: Report "RPT HTN Second")
    begin
        InsertRow('report');
    end;
}
