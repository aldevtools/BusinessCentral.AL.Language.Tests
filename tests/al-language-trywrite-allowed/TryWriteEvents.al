// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 81736, codeunits 81736 (log), 81737 (seeding), 81738 (isolated event), 81739 (its
//   subscriber), report 81736, test codeunit 81740
// Probe (AL Runner issue 11124, AL Runner pull request 11148): with writes allowed inside a TryFunction
//   (DisableWriteInsideTryFunctions=false, the CI job "BC TryWrites"), does a used TryFunction still change what a write reached from it does
//   where no transaction is open: in a test with TransactionModel::None and in a request page handler?
// Every cell starts with row 1 'stored', committed.
// Readings: one value per cell: whether it raised, the TryFunction's result ("-" without one), the error code and text read right after,
//   and every row (Id:Tag).
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every 'reading'. W1 to W4 keep the row: the used
//   TryFunction changes nothing for the isolated subscriber's write. W5 writes nothing: the TryFunction returns false with DB:BWTMissing.
// PREDICTED, not measured yet: every 'after', the rows once the asserterror block has rolled back. W1 to W4 keep 1:stored,2:subscriber (the
//   isolated subscriber's own transaction is committed); W5 keeps 1:stored.
// BC versions: 27.5, 28.5, 29.0

// local object: the rows the cells write.
table 81736 "TW Event Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the cell's call and what was read after it; a single instance, so it outlives a rollback.
codeunit 81736 "TW Event Log"
{
    SingleInstance = true;

    var
        CallName: Text;
        Tried: Text;
        TriedCode: Text;
        TriedText: Text;

    procedure Set(NewCall: Text)
    begin
        CallName := NewCall;
        Tried := '-';
        TriedCode := '';
        TriedText := '';
    end;

    procedure Call(): Text
    begin
        exit(CallName);
    end;

    procedure SetResult(Value: Text)
    begin
        TriedCode := GetLastErrorCode();
        TriedText := GetLastErrorText();
        Tried := Value;
    end;

    procedure Reading(): Text
    begin
        exit('result=' + Tried + '; code=' + TriedCode + '; text=' + TriedText);
    end;
}

// local object: the row every cell starts with, committed through a used Codeunit.Run.
codeunit 81737 "TW Event Seeder"
{
    trigger OnRun()
    var
        Row: Record "TW Event Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;
}

// local object: the isolated event.
codeunit 81738 "TW Event Publisher"
{
    procedure Raise()
    begin
        OnRaised();
    end;

    [InternalEvent(false, true)]
    local procedure OnRaised()
    begin
    end;
}

// local object: the subscriber that writes.
codeunit 81739 "TW Event Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TW Event Publisher", 'OnRaised', '', false, false)]
    local procedure OnRaised()
    var
        Row: Record "TW Event Row";
    begin
        Row.Id := 2;
        Row.Tag := 'subscriber';
        Row.Insert();
    end;
}

// local object: a processing report with a request page.
report 81736 "TW Event Report"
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

codeunit 81740 "LT TW Event Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure NoTransaction_UsedTryIsolatedInsert_KeepsRow()
    // CLAIM: (W1) TransactionModel::None, a used TryFunction raises an isolated event whose subscriber inserts: the TryFunction returns
    //   true and no error is left (reading); the row is still there after the rollback (after).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Try');
        Run('Direct', Observer);
        Observer.Expect('reading', 'raised=No; result=Yes; code=; text=; rows=1:stored,2:subscriber');
        Observer.Expect('after', 'rows=1:stored,2:subscriber');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EventHandler')]
    procedure Handler_UsedTryIsolatedInsert_KeepsRow()
    // CLAIM: (W2) The same in a request page handler of a report the test runs: the row is read (reading) and still there after the
    //   rollback (after).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Try');
        Run('Report', Observer);
        Observer.Expect('reading', 'raised=No; result=Yes; code=; text=; rows=1:stored,2:subscriber');
        Observer.Expect('after', 'rows=1:stored,2:subscriber');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure NoTransaction_IsolatedInsertWithoutTry_KeepsRow()
    // CLAIM: (W3) Control: W1 without the TryFunction: the row is read (reading) and still there after the rollback (after).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Plain');
        Run('Direct', Observer);
        Observer.Expect('reading', 'raised=No; result=-; code=; text=; rows=1:stored,2:subscriber');
        Observer.Expect('after', 'rows=1:stored,2:subscriber');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EventHandler')]
    procedure Handler_IsolatedInsertWithoutTry_KeepsRow()
    // CLAIM: (W4) Control: W2 without the TryFunction: the row is read (reading) and still there after the rollback (after).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Plain');
        Run('Report', Observer);
        Observer.Expect('reading', 'raised=No; result=-; code=; text=; rows=1:stored,2:subscriber');
        Observer.Expect('after', 'rows=1:stored,2:subscriber');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EventHandler')]
    procedure Handler_UsedTryOwnInsert_WritesNothing()
    // CLAIM: (W5) A request page handler inserts in a used TryFunction of its own, no event: the TryFunction returns false with
    //   DB:BWTMissing (reading); only the stored row is there after the rollback (after).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('OwnTry');
        Run('Report', Observer);
        Observer.Expect('reading', 'raised=No; result=No; code=DB:BWTMissing; text=A transaction must be started before changes can be made to the database.; rows=1:stored');
        Observer.Expect('after', 'rows=1:stored');
        Observer.Verify();
    end;

    var
        Log: Codeunit "TW Event Log";

    // Every test starts here: the call of the cell, and row 1 'stored', committed.
    local procedure Initialize(Call: Text)
    begin
        Log.Set(Call);
        if not Codeunit.Run(Codeunit::"TW Event Seeder") then
            Error(GetLastErrorText());
        ClearLastError();
    end;

    // The call inside asserterror, ended by an Error when it returns, so that both ways are read the same. 'after' reads the rows again
    // once that block has rolled back: only committed rows are left.
    local procedure Run(Mode: Text; var Observer: Codeunit "Probe Observer")
    var
        Returned: Text;
    begin
        asserterror begin
            if Mode = 'Report' then
                Report.Run(Report::"TW Event Report")
            else
                Call();
            Returned := 'raised=No; ' + Log.Reading() + '; rows=' + Listed();
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then
            Returned := 'raised=Yes; result=-; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText() + '; rows=' + Listed();
        Observer.Observe('reading', Returned);
        Observer.Observe('after', 'rows=' + Listed());
    end;

    // What the cell does: raise the isolated event, through a used TryFunction or directly, or insert in a used TryFunction.
    local procedure Call()
    var
        Publisher: Codeunit "TW Event Publisher";
    begin
        ClearLastError();
        case Log.Call() of
            'Try':
                if TryRaise() then
                    Log.SetResult('Yes')
                else
                    Log.SetResult('No');
            'Plain':
                begin
                    Publisher.Raise();
                    Log.SetResult('-');
                end;
            'OwnTry':
                if TryInsert() then
                    Log.SetResult('Yes')
                else
                    Log.SetResult('No');
        end;
    end;

    [TryFunction]
    local procedure TryRaise()
    var
        Publisher: Codeunit "TW Event Publisher";
    begin
        Publisher.Raise();
    end;

    [TryFunction]
    local procedure TryInsert()
    var
        Row: Record "TW Event Row";
    begin
        Row.Id := 2;
        Row.Tag := 'try';
        Row.Insert();
    end;

    local procedure Listed(): Text
    var
        Row: Record "TW Event Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Format(Row.Id) + ':' + Row.Tag;
            until Row.Next() = 0;
        exit(Result);
    end;

    [RequestPageHandler]
    procedure EventHandler(var RequestPage: TestRequestPage "TW Event Report")
    begin
        Call();
        RequestPage.OK().Invoke();
    end;
}
