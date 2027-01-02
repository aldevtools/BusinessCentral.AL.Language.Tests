// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-enqueuebackgroundtask-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// In a page background task Commit runs, and so does Codeunit.Run with and without its return value, statically or on a
// codeunit variable, which keeps its state; errors reach the task as they do in any session.
// Related in W2BackgroundTasks.al (codeunit 68703 "W2 Bg Tests"): Worker_Commit pins that a RunPageBackgroundTask worker can Commit,
// Worker_UnguardedRunSucceeds and Worker_UnguardedRunFails an unguarded static Codeunit.Run without a record that succeeds or fails.
// BC versions: 27.5+

// local object: the page needs a source table whose committed row the worker reads.
table 68974 "PAG BgTx Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the Run target with a counter that shows whether the caller's variable ran it.
codeunit 68974 "PAG BgTx Target"
{
    var
        Counter: Integer;
        Mode: Text;

    trigger OnRun()
    begin
        Counter += 1;
        case Mode of
            'fail':
                Error('target failed');
            'commit':
                Commit();
        end;
    end;

    procedure Setup(NewCounter: Integer; NewMode: Text)
    begin
        Counter := NewCounter;
        Mode := NewMode;
    end;

    procedure GetCounter(): Integer
    begin
        exit(Counter);
    end;
}

// local object: a TableNo target, so that the record handed to Codeunit.Run comes back changed.
codeunit 68873 "PAG BgTx Rec Target"
{
    TableNo = "PAG BgTx Row";

    trigger OnRun()
    begin
        Rec.Note := 'changed by target';
        Commit();
    end;
}

// local object: the background task worker; the parameter "route" selects what it does.
codeunit 68874 "PAG BgTx Worker"
{
    trigger OnRun()
    var
        Results: Dictionary of [Text, Text];
    begin
        Results.Add('r', Execute(Page.GetBackgroundParameters().Get('route')));
        Page.SetBackgroundTaskResult(Results);
    end;

    local procedure Execute(Route: Text): Text
    var
        Row: Record "PAG BgTx Row";
        Target: Codeunit "PAG BgTx Target";
        Answer: Text;
        Ok: Boolean;
    begin
        case Route of
            'commit':
                begin
                    Row.Get('1');
                    Commit();
                    Row.Get('1');
                    exit('after commit note=' + Row.Note);
                end;
            'run_variable':
                begin
                    Target.Setup(10, '');
                    Target.Run();
                    Answer := Format(Target.GetCounter(), 0, 9);
                    Target.Run();
                    exit(Answer + ',' + Format(Target.GetCounter(), 0, 9));
                end;
            'run_static':
                begin
                    Row.Get('1');
                    Codeunit.Run(Codeunit::"PAG BgTx Rec Target", Row);
                    exit(Row.Note);
                end;
            'run_asserterror':
                begin
                    Target.Setup(10, 'fail');
                    asserterror Target.Run();
                    exit(Format(Target.GetCounter(), 0, 9) + ' ' + GetLastErrorText());
                end;
            'run_guarded_commit':
                begin
                    Target.Setup(10, 'commit');
                    Ok := Target.Run();
                    exit(Format(Ok, 0, 9) + ' ' + Format(Target.GetCounter(), 0, 9));
                end;
            'run_fails':
                begin
                    Target.Setup(10, 'fail');
                    Target.Run();
                    exit('not reached');
                end;
            'commit_then_error':
                begin
                    Commit();
                    Error('after the commit');
                end;
            'commit_ignored':
                begin
                    CommitWhileIgnored();
                    exit('returned');
                end;
            'commit_prohibited':
                begin
                    CommitWhileProhibited();
                    exit('not reached');
                end;
            else
                exit('unknown route ' + Route);
        end;
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure CommitWhileIgnored()
    begin
        Commit();
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure CommitWhileProhibited()
    begin
        Commit();
    end;
}

// local object: the page that runs the worker.
page 68872 "PAG BgTx Card"
{
    PageType = Card;
    SourceTable = "PAG BgTx Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(ResultCtl; ResultText) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(EnqueueCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Arguments: Dictionary of [Text, Text];
                    TaskId: Integer;
                begin
                    Arguments.Add('route', 'commit');
                    CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"PAG BgTx Worker", Arguments);
                end;
            }
        }
    }

    var
        ResultText: Text;

    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        ResultText := Results.Get('r');
    end;
}

codeunit 68875 "PAG BgTx Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TaskResult: Text;

    [Test]
    procedure EnqueueBackgroundTask_WorkerCommits_CompletionGetsResult()
    // CLAIM: a worker enqueued by CurrPage.EnqueueBackgroundTask can Commit and read on, and the completion trigger gets its result.
    var
        Card: TestPage "PAG BgTx Card";
    begin
        Initialize();
        Card.OpenView();

        Card.EnqueueCommit.Invoke();

        Assert.AreEqual('after commit note=seeded', Card.ResultCtl.Value(), 'result of the worker');
    end;

    [Test]
    procedure CodeunitRun_VariableInBackgroundTask_KeepsItsState()
    // CLAIM: Run of a codeunit variable, without using the return value, runs that instance: a counter set to 10 reads 11 and then 12.
    begin
        Initialize();

        Assert.AreEqual('11,12', RunTask('run_variable'), 'counter of the variable');
    end;

    [Test]
    procedure CodeunitRun_RecordInBackgroundTask_ReturnsTheChangedRecord()
    // CLAIM: Codeunit.Run with a record, on a target that changes it and commits, returns the changed record to the worker.
    begin
        Initialize();

        Assert.AreEqual('changed by target', RunTask('run_static'), 'record after the run');
    end;

    [Test]
    procedure CodeunitRun_FailingVariableUnderAssertError_KeepsItsState()
    // CLAIM: under asserterror, a failing Run of a codeunit variable leaves the error text and the instance's counter.
    begin
        Initialize();

        Assert.AreEqual('11 target failed', RunTask('run_asserterror'), 'counter and error');
    end;

    [Test]
    procedure CodeunitRun_GuardedTargetCommits_ReturnsTrue()
    // CLAIM: a guarded Run of a codeunit variable whose OnRun commits returns true.
    begin
        Initialize();

        Assert.AreEqual('true 11', RunTask('run_guarded_commit'), 'result and counter');
    end;

    [Test]
    procedure CodeunitRun_FailingWithoutReturnValue_FailsTheTask()
    // CLAIM: a Run that fails and whose return value is not used fails the background task with that error.
    begin
        Initialize();

        asserterror RunTask('run_fails');

        Assert.ExpectedError('target failed');
    end;

    [Test]
    procedure Commit_ThenError_FailsTheTask()
    // CLAIM: an error raised after a Commit in the worker fails the background task with that error.
    begin
        Initialize();

        asserterror RunTask('commit_then_error');

        Assert.ExpectedError('after the commit');
    end;

    [Test]
    procedure Commit_UnderCommitBehaviorIgnore_Returns()
    // CLAIM: a Commit under CommitBehavior::Ignore raises nothing in a background task (the result does not show whether it was skipped).
    begin
        Initialize();

        Assert.AreEqual('returned', RunTask('commit_ignored'), 'result of the worker');
    end;

    [Test]
    procedure Commit_UnderCommitBehaviorError_FailsTheTask()
    // CLAIM: a Commit under CommitBehavior::Error fails the background task with the platform's prohibition error.
    begin
        Initialize();

        asserterror RunTask('commit_prohibited');

        Assert.ExpectedError('Commit is prohibited in the current scope');
    end;

    local procedure Initialize()
    var
        Row: Record "PAG BgTx Row";
    begin
        Row.DeleteAll();
        Row."No." := '1';
        Row.Note := 'seeded';
        Row.Insert();
        Commit();
        Clear(TaskResult);
    end;

    local procedure RunTask(Route: Text): Text
    var
        Card: TestPage "PAG BgTx Card";
        Arguments: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        Arguments.Add('route', Route);
        Card.OpenView();
        Results := Card.RunPageBackgroundTask(Codeunit::"PAG BgTx Worker", Arguments, false);
        Card.Close();
        exit(Results.Get('r'));
    end;
}
