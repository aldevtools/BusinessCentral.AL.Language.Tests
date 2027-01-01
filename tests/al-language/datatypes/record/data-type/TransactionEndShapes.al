// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
// Scope: in-scope
// Fixtures used: self-contained tables 69290, 69294, codeunits 69291 (publisher), 69292 (subscriber); Probe Observer (69160)
// Note: transaction-end shapes for AL Runner pull request #10982 (issue #10894): what a rollback leaves.
// 1. An isolated event runs each subscriber in its own transaction ("Test Isolated Event Sub Error", 67103, measures a
//    subscriber that writes and raises: its write is rolled back). Two cells measure a subscriber that writes, commits,
//    writes again and then raises: which of its rows are there after the event, and whether the error reaches the
//    caller; the control does the same without the error. Measured as predicted on BC 27.5, 28.5 and 29.0 (the run is
//    cited in the pull request): the row the subscriber committed stays, the row after its Commit is rolled back, and the
//    error does not reach the caller.
// 2. A ModifyAll and a DeleteAll with RunTrigger that write row 1 and raise in the OnModify or OnDelete trigger of row 2,
//    under asserterror: is row 1 back as it was (its old value; the deleted row) after the asserterror? No corpus test
//    measures a bulk write that raises part way (DbtEvents.al and ErTTriggerErrors.al raise at the first row). The cells
//    assert what BC 27.5, 28.5 and 29.0 gave, the same on all three: row 1 is back as it was (ModifyAll: its old value;
//    DeleteAll: the row), and the error is the trigger's Dialog error.
// BC versions: 27+

table 69290 "IsoCommit Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Source; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// Its OnModify and OnDelete triggers refuse the row with Entry No. 2.
table 69294 "TxShape Bulk Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnModify()
    begin
        if "Entry No." = 2 then
            Error('txshape modify refused at 2');
    end;

    trigger OnDelete()
    begin
        if "Entry No." = 2 then
            Error('txshape delete refused at 2');
    end;
}

codeunit 69291 "IsoCommit Publisher"
{
    procedure Raise(Fail: Boolean)
    begin
        OnIsolatedWork(Fail);
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnIsolatedWork(Fail: Boolean)
    begin
    end;
}

codeunit 69292 "IsoCommit Subscriber"
{
    // Writes row 1, commits, writes row 2, then raises when Fail is true.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IsoCommit Publisher", 'OnIsolatedWork', '', false, false)]
    local procedure WriteCommitWrite(Fail: Boolean)
    var
        Row: Record "IsoCommit Row";
    begin
        Row."Entry No." := 1;
        Row.Source := 'before-commit';
        Row.Insert();
        Commit();
        Row."Entry No." := 2;
        Row.Source := 'after-commit';
        Row.Insert();
        if Fail then
            Error('isocommit subscriber fails');
    end;
}

codeunit 69293 "TxShape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "IsoCommit Row";
    begin
        Row.DeleteAll();
        // The event is isolated only when nothing is pending in the caller's transaction.
        Commit();
        ClearLastError();
    end;

    [Test]
    procedure CommitThenError_RowsAfterTheEvent()
    var
        Publisher: Codeunit "IsoCommit Publisher";
        Row: Record "IsoCommit Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Publisher.Raise(true);

        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Format(Row.Get(1)));
        Observer.Observe('row 2', Format(Row.Get(2)));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'isocommit subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 2', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure CommitNoError_RowsAfterTheEvent()
    var
        Publisher: Codeunit "IsoCommit Publisher";
        Row: Record "IsoCommit Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Publisher.Raise(false);

        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Format(Row.Get(1)));
        Observer.Observe('row 2', Format(Row.Get(2)));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', '');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 2', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    // Rows 1 and 2 with Note 'old', committed.
    local procedure InitializeBulk()
    var
        Row: Record "TxShape Bulk Row";
    begin
        Row.DeleteAll();
        Row."Entry No." := 1;
        Row.Note := 'old';
        Row.Insert();
        Row."Entry No." := 2;
        Row.Note := 'old';
        Row.Insert();
        Commit();
        ClearLastError();
    end;

    [Test]
    procedure ModifyAll_RaisesAtTheSecondRow_UnderAsserterror()
    var
        Row: Record "TxShape Bulk Row";
        Observer: Codeunit "Probe Observer";
    begin
        InitializeBulk();

        asserterror Row.ModifyAll(Note, 'new', true);
        Observer.ObserveError('modifyall');

        Row.Get(1);
        Observer.Observe('row 1 note', Row.Note);
        Row.Get(2);
        Observer.Observe('row 2 note', Row.Note);
        Observer.Expect('modifyall|text', 'txshape modify refused at 2');
        Observer.Expect('modifyall|code', 'Dialog');
        Observer.Expect('row 1 note', 'old');
        Observer.Expect('row 2 note', 'old');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_RaisesAtTheSecondRow_UnderAsserterror()
    var
        Row: Record "TxShape Bulk Row";
        Observer: Codeunit "Probe Observer";
    begin
        InitializeBulk();

        asserterror Row.DeleteAll(true);
        Observer.ObserveError('deleteall');

        Observer.Observe('row 1', Format(Row.Get(1)));
        Observer.Observe('row 2', Format(Row.Get(2)));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('deleteall|text', 'txshape delete refused at 2');
        Observer.Expect('deleteall|code', 'Dialog');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 2', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;
}
