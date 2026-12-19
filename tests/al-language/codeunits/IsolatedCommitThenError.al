// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
// Scope: in-scope
// Fixtures used: self-contained table 69290, codeunits 69291 (publisher), 69292 (subscriber); Probe Observer (69160)
// Note: an isolated event runs each subscriber in its own transaction ("Test Isolated Event Sub Error", 67103, measures a
// subscriber that writes and raises: its write is rolled back). These cells measure a subscriber that writes, commits,
// writes again and then raises: which of its rows are there after the event, and whether the error reaches the caller.
// The control does the same without the error. AL Runner issue #10894 (review of AL Runner pull request #10982).
// Not measured yet: the expected values below are predictions; the CI of this pull request reads them.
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

codeunit 69293 "IsoCommit Tests"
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
}
