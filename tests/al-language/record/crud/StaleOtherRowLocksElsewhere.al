// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-tri-state-locking
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), CRT Row (76710) and CRT Side (76717) of CodeunitRunTableNoWrites.al, LT Y Line (75530); own test codeunit 83937
// Probe (al-runner issue 6924): codeunit 76716 in CodeunitRunTableNoWrites.al measures a buffer made stale by a partial record's write to its row, where
//   the open transaction then inserts and modifies ANOTHER row of the table and has ONE read under ReadIsolation. Here the locks are on other tables and
//   there are more of them, and one or four Commits lie between the buffer's own write and its last Modify(true).
//   Expected: the facts of that codeunit. With the other row written in the open transaction the Modify(true) is written, whatever is read or locked in
//   other tables; without it, it raises DB:RecordChanged. The PR checks this on every BC version.
// BC versions: 27.5, 28.5, 29.0

codeunit 83937 "CRT Stale Lock Elsewhere Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure GetByKey_OneCommit_OtherRow_Written()
    // CLAIM: one Get by key of another table under UpdLock; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('GetByKey', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GetByKey_OneCommit_NoOtherRow_Raises()
    // CLAIM: one Get by key of another table under UpdLock; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('GetByKey', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure GetByKey_FourCommits_OtherRow_Written()
    // CLAIM: one Get by key of another table under UpdLock; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('GetByKey', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GetByKey_FourCommits_NoOtherRow_Raises()
    // CLAIM: one Get by key of another table under UpdLock; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('GetByKey', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure FilteredFind_OneCommit_OtherRow_Written()
    // CLAIM: one filtered FindFirst on another table under UpdLock; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('FilteredFind', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure FilteredFind_OneCommit_NoOtherRow_Raises()
    // CLAIM: one filtered FindFirst on another table under UpdLock; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('FilteredFind', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure FilteredFind_FourCommits_OtherRow_Written()
    // CLAIM: one filtered FindFirst on another table under UpdLock; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('FilteredFind', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure FilteredFind_FourCommits_NoOtherRow_Raises()
    // CLAIM: one filtered FindFirst on another table under UpdLock; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('FilteredFind', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure TwoTables_OneCommit_OtherRow_Written()
    // CLAIM: reads under UpdLock of two other tables, twice each; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('TwoTables', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TwoTables_OneCommit_NoOtherRow_Raises()
    // CLAIM: reads under UpdLock of two other tables, twice each; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('TwoTables', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure TwoTables_FourCommits_OtherRow_Written()
    // CLAIM: reads under UpdLock of two other tables, twice each; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('TwoTables', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TwoTables_FourCommits_NoOtherRow_Raises()
    // CLAIM: reads under UpdLock of two other tables, twice each; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('TwoTables', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeAndAfter_OneCommit_OtherRow_Written()
    // CLAIM: a read under UpdLock of another table before and after the write of the other row; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('BeforeAndAfter', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeAndAfter_OneCommit_NoOtherRow_Raises()
    // CLAIM: a read under UpdLock of another table before and after the write of the other row; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('BeforeAndAfter', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeAndAfter_FourCommits_OtherRow_Written()
    // CLAIM: a read under UpdLock of another table before and after the write of the other row; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('BeforeAndAfter', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeAndAfter_FourCommits_NoOtherRow_Raises()
    // CLAIM: a read under UpdLock of another table before and after the write of the other row; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('BeforeAndAfter', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_OneCommit_OtherRow_Written()
    // CLAIM: LockTable and a read of another table; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('LockTable', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_OneCommit_NoOtherRow_Raises()
    // CLAIM: LockTable and a read of another table; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('LockTable', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_FourCommits_OtherRow_Written()
    // CLAIM: LockTable and a read of another table; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('LockTable', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_FourCommits_NoOtherRow_Raises()
    // CLAIM: LockTable and a read of another table; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('LockTable', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableAndUpdLock_OneCommit_OtherRow_Written()
    // CLAIM: LockTable on one other table and a read under UpdLock of another; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('LockTableAndUpdLock', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableAndUpdLock_OneCommit_NoOtherRow_Raises()
    // CLAIM: LockTable on one other table and a read under UpdLock of another; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('LockTableAndUpdLock', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableAndUpdLock_FourCommits_OtherRow_Written()
    // CLAIM: LockTable on one other table and a read under UpdLock of another; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('LockTableAndUpdLock', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableAndUpdLock_FourCommits_NoOtherRow_Raises()
    // CLAIM: LockTable on one other table and a read under UpdLock of another; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('LockTableAndUpdLock', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsAndUpdLock_OneCommit_OtherRow_Written()
    // CLAIM: plain reads of the row, the table and another table, and a read under UpdLock of another table; one Commit; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('ReadsAndUpdLock', 1, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsAndUpdLock_OneCommit_NoOtherRow_Raises()
    // CLAIM: plain reads of the row, the table and another table, and a read under UpdLock of another table; one Commit; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('ReadsAndUpdLock', 1, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsAndUpdLock_FourCommits_OtherRow_Written()
    // CLAIM: plain reads of the row, the table and another table, and a read under UpdLock of another table; four Commits; with the other row of the table written in the open transaction: the stale Modify(true) is written.
    begin
        Cell('ReadsAndUpdLock', 4, true);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('stored after modify', 'New/2');
        Observer.Expect('modify|text', 'CRT_NO_ERROR');
        Observer.Expect('modify|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsAndUpdLock_FourCommits_NoOtherRow_Raises()
    // CLAIM: plain reads of the row, the table and another table, and a read under UpdLock of another table; four Commits; without the other row of the table written in the open transaction: the stale Modify(true) raises DB:RecordChanged.
    begin
        Cell('ReadsAndUpdLock', 4, false);
        Observer.Expect('buffer before', 'New/1');
        Observer.Expect('modify|text', 'The changes to the CRT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\No.=''A''');
        Observer.Expect('modify|code', 'DB:RecordChanged');
        Observer.Verify();
    end;

    local procedure Cell(ReadMode: Text; Commits: Integer; WithOtherRow: Boolean)
    var
        A: Record "CRT Row";
        B: Record "CRT Row";
        C: Record "CRT Row";
        Check: Record "CRT Row";
        Side: Record "CRT Side";
        i: Integer;
    begin
        Clear(Observer);
        Seed();
        A.Init();
        A."No." := 'A';
        A.Insert(true);
        A.Attempts := 1;
        A.Modify(true);
        B.SetLoadFields(Status);
        B.Get('A');
        B.Status := B.Status::Failed;
        B.Modify();
        Commit();
        for i := 2 to Commits do begin
            Side."No." := 'S' + Format(i);
            Side.Insert();
            Commit();
        end;
        if ReadMode = 'BeforeAndAfter' then
            LockSide('S');
        if WithOtherRow then begin
            C.Init();
            C."No." := 'C';
            C.Insert(true);
            C.Attempts := 9;
            C.Modify(true);
        end;
        Reads(ReadMode);
        Observer.Observe('buffer before', Format(A.Status) + '/' + Format(A.Attempts));
        asserterror begin
            A.Attempts := 2;
            A.Modify(true);
            Check.Get('A');
            Observer.Observe('stored after modify', Format(Check.Status) + '/' + Format(Check.Attempts));
            Error('CRT_NO_ERROR');
        end;
        Observer.ObserveError('modify');
        CleanUp();
    end;

    local procedure Reads(ReadMode: Text)
    var
        Row: Record "CRT Row";
        Side: Record "CRT Side";
    begin
        case ReadMode of
            'GetByKey', 'BeforeAndAfter':
                LockSide('S');
            'FilteredFind':
                begin
                    Side.ReadIsolation := IsolationLevel::UpdLock;
                    Side.SetRange("No.", 'S');
                    Side.FindFirst();
                end;
            'TwoTables':
                begin
                    LockSide('S');
                    LockLine();
                    LockSide('S');
                    LockLine();
                end;
            'LockTable':
                begin
                    Side.LockTable();
                    Side.Get('S');
                end;
            'LockTableAndUpdLock':
                begin
                    Side.LockTable();
                    Side.Get('S');
                    LockLine();
                end;
            'ReadsAndUpdLock':
                begin
                    Row.Get('A');
                    Row.FindLast();
                    Side.Get('S');
                    LockLine();
                end;
        end;
    end;

    local procedure LockSide(No: Code[20])
    var
        Side: Record "CRT Side";
    begin
        Side.ReadIsolation := IsolationLevel::UpdLock;
        Side.Get(No);
    end;

    local procedure LockLine()
    var
        Line: Record "LT Y Line";
    begin
        Line.ReadIsolation := IsolationLevel::UpdLock;
        Line.SetRange(DocNo, 'L');
        Line.FindFirst();
    end;

    local procedure Seed()
    var
        Row: Record "CRT Row";
        Side: Record "CRT Side";
        Line: Record "LT Y Line";
    begin
        CleanUp();
        Row."No." := 'B';
        Row.Insert();
        Side."No." := 'S';
        Side.Insert();
        Line.DocNo := 'L';
        Line.Insert();
        Commit();
    end;

    local procedure CleanUp()
    var
        Row: Record "CRT Row";
        Side: Record "CRT Side";
        Line: Record "LT Y Line";
    begin
        Row.DeleteAll();
        Side.DeleteAll();
        Line.DeleteAll();
        Commit();
    end;
}
