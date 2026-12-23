// Probe: the kind of write around a Commit in a failing isolated event subscriber (AL Runner issue 10987, pull request 10992)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: table 69622 "TxB Row" (events/isolated-events/IsolatedCommitBoundaries.al); codeunits 69635 (publisher), 69636
//   (subscriber), 69639 (tests); Probe Observer (69160)
//
// events/isolated-events/IsolatedCommitBoundaries.al measures an isolated subscriber that commits and then raises, with Insert, and with a
// Modify and a Delete before the Commit. These cells vary the kind of write: ModifyAll of a field, DeleteAll with a filter on two rows,
// Rename of row 2 to 22, a RecordRef Insert and a RecordRef Modify.
//   a: the kind, Commit, insert row 20, Error.
//   b: insert row 10, Commit, the kind, Error.
// The control (K0) does a ModifyAll and a Commit and raises nothing.
// Every cell starts with rows 1, 2 and 3 committed by the caller (Source 'caller') and no pending write at the raise. "rows" lists the
// rows the cell can leave (1, 2, 3, 10, 20, 22, 30) that exist, each with its Source.
// MEASURED by the CI run of corpus PR 2450, the same on BC 27.5, 28.5 and 29.0: all 11 cells as written here, and the rule holds: an error undoes the
// writes since the failing transaction's last Commit(). So in the a cells the kind's effect stays and row 20 is gone; in the b cells row 10
// stays and the kind's effect is undone. The run measured the file before it moved here from codeunits/ and before its setup was named
// Initialize; nothing observed changed.
// BC versions: 27.5, 28.5, 29.0

// local object: the isolated event.
codeunit 69635 "TxB Kind Publisher"
{
    procedure Raise(Scenario: Code[10])
    begin
        OnKind(Scenario);
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnKind(Scenario: Code[10])
    begin
    end;
}

// local object: the subscriber under test. The scenario names the kind (MA, DA, RN, RI, RM) and the order (A, B); K0 is the control.
codeunit 69636 "TxB Kind Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Kind Publisher", 'OnKind', '', false, false)]
    local procedure OnKind(Scenario: Code[10])
    begin
        case Scenario of
            'K0':
                begin
                    DoModifyAll();
                    Commit();
                end;
            'MA-A':
                begin
                    DoModifyAll();
                    CommitThenFail();
                end;
            'MA-B':
                begin
                    InsertThenCommit();
                    DoModifyAll();
                    Fail();
                end;
            'DA-A':
                begin
                    DoDeleteAll();
                    CommitThenFail();
                end;
            'DA-B':
                begin
                    InsertThenCommit();
                    DoDeleteAll();
                    Fail();
                end;
            'RN-A':
                begin
                    DoRename();
                    CommitThenFail();
                end;
            'RN-B':
                begin
                    InsertThenCommit();
                    DoRename();
                    Fail();
                end;
            'RI-A':
                begin
                    DoRecordRefInsert();
                    CommitThenFail();
                end;
            'RI-B':
                begin
                    InsertThenCommit();
                    DoRecordRefInsert();
                    Fail();
                end;
            'RM-A':
                begin
                    DoRecordRefModify();
                    CommitThenFail();
                end;
            'RM-B':
                begin
                    InsertThenCommit();
                    DoRecordRefModify();
                    Fail();
                end;
            else
                Error('unknown scenario %1', Scenario);
        end;
    end;

    local procedure CommitThenFail()
    begin
        Commit();
        Ins(20);
        Fail();
    end;

    local procedure InsertThenCommit()
    begin
        Ins(10);
        Commit();
    end;

    local procedure Fail()
    begin
        Error('txb kind subscriber fails');
    end;

    local procedure Ins(EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := EntryNo;
        Row.Source := 'subscriber';
        Row.Insert();
    end;

    local procedure DoModifyAll()
    var
        Row: Record "TxB Row";
    begin
        Row.ModifyAll(Source, 'modified');
    end;

    local procedure DoDeleteAll()
    var
        Row: Record "TxB Row";
    begin
        Row.SetRange("Entry No.", 1, 2);
        Row.DeleteAll();
    end;

    local procedure DoRename()
    var
        Row: Record "TxB Row";
    begin
        Row.Get(2);
        Row.Rename(22);
    end;

    local procedure DoRecordRefInsert()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"TxB Row");
        RecRef.Field(1).Value := 30;
        RecRef.Field(2).Value := 'recref';
        RecRef.Insert();
    end;

    local procedure DoRecordRefModify()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"TxB Row");
        RecRef.Field(1).SetRange(2);
        RecRef.FindFirst();
        RecRef.Field(2).Value := 'recref';
        RecRef.Modify();
    end;
}

codeunit 69639 "TxB Write Kind Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IsolatedEvent_Commit_AfterModifyAllThenError_WriteStays()
    // CLAIM: (MA-A) a ModifyAll of Source, Commit, insert row 20, Error: the three rows stay modified and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('MA-A', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=modified,2=modified,3=modified');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_BeforeModifyAllThenError_WriteRolledBack()
    // CLAIM: (MA-B) Insert row 10, Commit, a ModifyAll of Source, Error: row 10 stays and the ModifyAll is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('MA-B', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_AfterDeleteAllThenError_WriteStays()
    // CLAIM: (DA-A) a DeleteAll of rows 1 and 2, Commit, insert row 20, Error: rows 1 and 2 stay deleted and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('DA-A', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_BeforeDeleteAllThenError_WriteRolledBack()
    // CLAIM: (DA-B) Insert row 10, Commit, a DeleteAll of rows 1 and 2, Error: row 10 stays and rows 1 and 2 are still there.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('DA-B', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_AfterRenameThenError_WriteStays()
    // CLAIM: (RN-A) a Rename of row 2 to 22, Commit, insert row 20, Error: the row stays renamed and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RN-A', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,3=caller,22=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_BeforeRenameThenError_WriteRolledBack()
    // CLAIM: (RN-B) Insert row 10, Commit, a Rename of row 2 to 22, Error: row 10 stays and the row keeps number 2.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RN-B', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_AfterRecordRefInsertThenError_WriteStays()
    // CLAIM: (RI-A) a RecordRef Insert of row 30, Commit, insert row 20, Error: row 30 stays and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RI-A', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=recref');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_BeforeRecordRefInsertThenError_WriteRolledBack()
    // CLAIM: (RI-B) Insert row 10, Commit, a RecordRef Insert of row 30, Error: row 10 stays and row 30 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RI-B', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_AfterRecordRefModifyThenError_WriteStays()
    // CLAIM: (RM-A) a RecordRef Modify of row 2, Commit, insert row 20, Error: row 2 stays modified and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RM-A', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=recref,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_BeforeRecordRefModifyThenError_WriteRolledBack()
    // CLAIM: (RM-B) Insert row 10, Commit, a RecordRef Modify of row 2, Error: row 10 stays and row 2 keeps its Source.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RM-B', Observer);
        Observer.Expect('last error', 'txb kind subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_AfterModifyAllWithoutError_AllRowsStayModified()
    // CLAIM: (K0) The control: a ModifyAll and a Commit, no error: the three rows stay modified and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('K0', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=modified,2=modified,3=modified');
        Observer.Verify();
    end;

    // The raise; observes the last error and the rows.
    local procedure RaiseAndObserve(Scenario: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Kind Publisher";
    begin
        Publisher.Raise(Scenario);
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('rows', Rows());
    end;

    // Every test starts here: rows 1, 2 and 3, committed, and no last error.
    local procedure Initialize()
    var
        Row: Record "TxB Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row."Entry No." := i;
            Row.Source := 'caller';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    local procedure Rows(): Text
    var
        Listed: Text;
    begin
        AddRow(Listed, 1);
        AddRow(Listed, 2);
        AddRow(Listed, 3);
        AddRow(Listed, 10);
        AddRow(Listed, 20);
        AddRow(Listed, 22);
        AddRow(Listed, 30);
        exit(Listed);
    end;

    local procedure AddRow(var Listed: Text; EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        if not Row.Get(EntryNo) then
            exit;
        if Listed <> '' then
            Listed += ',';
        Listed += Format(EntryNo) + '=' + Row.Source;
    end;
}
