// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 82082 and 82083, codeunits 82082 and 82083
// local object: the tests must commit, and the row table needs an OnModify trigger that counts.
// Probe (al-runner issues 6924 and 12180): FindSet(true) in the open transaction, beside reads under a locking ReadIsolation, before a write
//   through a stale record buffer. Does the FindSet(true) change whether BC writes the row or raises DB:RecordChanged?
//   One partner test does this: it takes numbers from another table under UpdLock, does a FindSet(true), and writes another row of the table.
// Result: measured by the CI of corpus PR 3018 on 27.5, 28.5 and 29.0, the same on all three. Every value is the one predicted from the
//   rule that a locking read changes nothing (RECStaleMxOps.Codeunit.al, StaleMx_*).
// The way of measuring is the one of RECStaleMxOps.Codeunit.al: a cell builds a buffer (its own Insert and Modify of row 6), another variable
//   makes it stale before the last Commit, the open transaction does the steps, and then the cell writes through the stale buffer.
//   Observed: 'ok' or 'error' with text and code, and the stored row as Text|Integer|Decimal|Modify Count, then buf=<Modify Count of the buffer>.
// Steps, separated by blanks (n is the position of the step):
//   C    Commit                                                          rm   another variable: Modify(false) of row 6
//   oi   Insert of another row (100 + n)                                 om   Modify(false) of row 8
//   lk   LockTable on the row table                                      kl   LockTable on the other table
//   ki   Insert into the other table                                     km   Modify of row 1 of the other table
//   kg   ReadIsolation UpdLock, Get(1) on the other table                kn   ReadIsolation UpdLock, FindLast on the other table, then Modify of it
//   ft   FindSet(true) on the other table, read to the end               fw   the same, with a Modify of each row
//   fe   FindSet(true) on the other table that finds no row              ra   FindSet(true) on the row table, read to the end (row 6 too)
//   rt   FindSet(true) on the row table, filtered to row 8
// Not measured: FindSet(true) through a RecordRef or on a record that also has a ReadIsolation, Find('-') and FindFirst after LockTable.
// BC versions: 27, 28, 29

table 82082 "REC StaleFst Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Text Field"; Text[100]) { }
        field(3; "Integer Field"; Integer) { }
        field(4; "Decimal Field"; Decimal) { }
        field(5; "Modify Count"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnModify()
    begin
        "Modify Count" += 1;
    end;
}

// The other table of the steps.
table 82083 "REC StaleFst Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// One step of a cell through record variables of its own.
codeunit 82082 "REC StaleFst Ops"
{
    procedure Step(Token: Text; Seq: Integer)
    var
        Row: Record "REC StaleFst Row";
        Other: Record "REC StaleFst Other";
    begin
        case Token of
            'rm':
                begin
                    Row.Get(6);
                    Row."Text Field" := 'o' + Format(Seq);
                    Row.Modify(false);
                end;
            'oi':
                begin
                    Row.Init();
                    Row."Entry No." := 100 + Seq;
                    Row."Text Field" := 'new';
                    Row.Insert(false);
                end;
            'om':
                begin
                    Row.Get(8);
                    Row."Integer Field" := Seq;
                    Row.Modify(false);
                end;
            'ki':
                begin
                    Other.Init();
                    Other."Entry No." := 100 + Seq;
                    Other.Name := 'new';
                    Other.Insert();
                end;
            'km':
                begin
                    Other.Get(1);
                    Other.Name := 'm' + Format(Seq);
                    Other.Modify();
                end;
            'kl':
                Other.LockTable();
            'lk':
                Row.LockTable();
            'kg':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.Get(1);
                end;
            'kn':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.FindLast();
                    Other.Name := 'n' + Format(Seq);
                    Other.Modify();
                end;
            'ft':
                begin
                    Other.FindSet(true);
                    repeat
                    until Other.Next() = 0;
                end;
            'fw':
                begin
                    Other.FindSet(true);
                    repeat
                        Other.Name := 'f' + Format(Seq);
                        Other.Modify();
                    until Other.Next() = 0;
                end;
            'fe':
                begin
                    Other.SetRange("Entry No.", -1);
                    if Other.FindSet(true) then
                        Error('REC StaleFst: a row was found');
                end;
            'ra':
                begin
                    Row.FindSet(true);
                    repeat
                    until Row.Next() = 0;
                end;
            'rt':
                begin
                    Row.SetRange("Entry No.", 8);
                    Row.FindSet(true);
                end;
            else
                Error('REC StaleFst: unknown step %1', Token);
        end;
    end;
}

codeunit 82083 "REC StaleFst Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        LastText: Text;
        LastCode: Text;

    local procedure Reset()
    var
        Rows: Record "REC StaleFst Row";
        Others: Record "REC StaleFst Other";
    begin
        Rows.DeleteAll();
        Others.DeleteAll();
        Commit();
    end;

    // Rows 8 and 9 of the row table and rows 1 and 2 of the other table, through other variables.
    local procedure Seed()
    var
        Rows: Record "REC StaleFst Row";
        Others: Record "REC StaleFst Other";
        EntryNo: Integer;
    begin
        for EntryNo := 8 to 9 do begin
            Rows.Init();
            Rows."Entry No." := EntryNo;
            Rows."Text Field" := 'another';
            Rows.Insert(false);
        end;
        for EntryNo := 1 to 2 do begin
            Others.Init();
            Others."Entry No." := EntryNo;
            Others.Name := 'seed';
            Others.Insert();
        end;
    end;

    local procedure MakeBuffer(var Row: Record "REC StaleFst Row"; Buffer: Text)
    begin
        case Buffer of
            'insert', 'insert_modify':
                begin
                    Seed();
                    Row.Init();
                    Row."Entry No." := 6;
                    Row."Text Field" := 'start';
                    Row.Insert(true);
                end;
            else
                Error('REC StaleFst: unknown buffer %1', Buffer);
        end;
        if Buffer = 'insert_modify' then begin
            Row."Decimal Field" := 1;
            Row.Modify(true);
        end;
    end;

    local procedure Steps(Spec: Text)
    var
        Ops: Codeunit "REC StaleFst Ops";
        Token: Text;
        Seq: Integer;
    begin
        foreach Token in Spec.Split(' ') do begin
            Seq += 1;
            if Token = 'C' then
                Commit()
            else
                Ops.Step(Token, Seq);
        end;
    end;

    local procedure FinalWrite(var Row: Record "REC StaleFst Row"; Final: Text)
    begin
        case Final of
            'modify_true':
                begin
                    Row."Integer Field" := 5;
                    Row.Modify(true);
                end;
            'modify_false':
                begin
                    Row."Integer Field" := 5;
                    Row.Modify(false);
                end;
            'delete_false':
                Row.Delete(false);
            else
                Error('REC StaleFst: unknown final write %1', Final);
        end;
    end;

    // A TryFunction may not write to the database, so the write runs in an asserterror statement that raises a marker error after the write.
    // True: the write went through (and is rolled back with the open transaction). False: LastText and LastCode hold the error of the write.
    local procedure TryWrite(var Row: Record "REC StaleFst Row"; Final: Text): Boolean
    begin
        ClearLastError();
        asserterror
        begin
            FinalWrite(Row, Final);
            Error('REC_STALEFST_WRITE_DONE');
        end;
        if GetLastErrorText() = 'REC_STALEFST_WRITE_DONE' then begin
            ClearLastError();
            exit(true);
        end;
        LastText := GetLastErrorText();
        LastCode := GetLastErrorCode();
        ClearLastError();
        exit(false);
    end;

    local procedure StoredText(): Text
    var
        Stored: Record "REC StaleFst Row";
    begin
        if not Stored.Get(6) then
            exit('none');
        exit(Stored."Text Field" + '|' + Format(Stored."Integer Field") + '|' + Format(Stored."Decimal Field") + '|' + Format(Stored."Modify Count"));
    end;

    local procedure RunOnce(Buffer: Text; Spec: Text; Final: Text; Plain: Boolean; var Stored: Text) Ok: Boolean
    var
        Row: Record "REC StaleFst Row";
    begin
        Reset();
        MakeBuffer(Row, Buffer);
        Steps(Spec);
        if Plain then begin
            FinalWrite(Row, Final);
            Ok := true;
        end else
            Ok := TryWrite(Row, Final);
        Stored := StoredText() + ' buf=' + Format(Row."Modify Count");
        Reset();
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Buffer: Text; Spec: Text; Final: Text)
    var
        Stored: Text;
    begin
        if RunOnce(Buffer, Spec, Final, false, Stored) then begin
            RunOnce(Buffer, Spec, Final, true, Stored);
            Observer.Observe(Name, 'ok');
        end else begin
            Observer.Observe(Name, 'error');
            Observer.Observe(Name + '|text', LastText);
            Observer.Observe(Name + '|code', LastCode);
        end;
        Observer.Observe(Name + '|stored', Stored);
    end;

    [Test]
    procedure StaleFst_OtherTable_OtherRowWritten_1C_Written()
    // CLAIM: after one Commit, a write of another row of the table lets the stale Modify through, also beside a FindSet(true) of another table, with and without a read under UpdLock.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'om_ft', 'insert_modify', 'rm C om ft', 'modify_true');
        Cell(Observer, 'ft_om', 'insert_modify', 'rm C ft om', 'modify_true');
        Cell(Observer, 'om_ft_kn', 'insert_modify', 'rm C om ft kn', 'modify_true');
        Cell(Observer, 'kn_ft_om', 'insert_modify', 'rm C kn ft om', 'modify_true');
        Cell(Observer, 'kn_fw_oi_om_kn', 'insert_modify', 'rm C kn fw oi om kn', 'modify_true');
        Cell(Observer, 'om_fe_kn', 'insert_modify', 'rm C om fe kn', 'modify_true');
        Observer.Expect('om_ft', 'ok');
        Observer.Expect('om_ft|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ft_om', 'ok');
        Observer.Expect('ft_om|stored', 'start|5|1|2 buf=2');
        Observer.Expect('om_ft_kn', 'ok');
        Observer.Expect('om_ft_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_ft_om', 'ok');
        Observer.Expect('kn_ft_om|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_fw_oi_om_kn', 'ok');
        Observer.Expect('kn_fw_oi_om_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('om_fe_kn', 'ok');
        Observer.Expect('om_fe_kn|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OtherTable_1C_Refused()
    // CLAIM: after one Commit, a FindSet(true) of another table, with and without a read under UpdLock, does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ft', 'insert_modify', 'rm C ft', 'modify_true');
        Cell(Observer, 'fw', 'insert_modify', 'rm C fw', 'modify_true');
        Cell(Observer, 'ft_kn', 'insert_modify', 'rm C ft kn', 'modify_true');
        Cell(Observer, 'kn_ft', 'insert_modify', 'rm C kn ft', 'modify_true');
        Cell(Observer, 'kg_ft', 'insert_modify', 'rm C kg ft', 'modify_true');
        Cell(Observer, 'fe_kn', 'insert_modify', 'rm C fe kn', 'modify_true');
        Observer.Expect('ft', 'error');
        Observer.Expect('ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ft|code', 'DB:RecordChanged');
        Observer.Expect('ft|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('fw', 'error');
        Observer.Expect('fw|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('fw|code', 'DB:RecordChanged');
        Observer.Expect('fw|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('ft_kn', 'error');
        Observer.Expect('ft_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ft_kn|code', 'DB:RecordChanged');
        Observer.Expect('ft_kn|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('kn_ft', 'error');
        Observer.Expect('kn_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ft|code', 'DB:RecordChanged');
        Observer.Expect('kn_ft|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('kg_ft', 'error');
        Observer.Expect('kg_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kg_ft|code', 'DB:RecordChanged');
        Observer.Expect('kg_ft|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('fe_kn', 'error');
        Observer.Expect('fe_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('fe_kn|code', 'DB:RecordChanged');
        Observer.Expect('fe_kn|stored', 'o1|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OwnTable_OtherRowWritten_1C_Written()
    // CLAIM: after one Commit, a write of another row of the table lets the stale Modify through, also beside a FindSet(true) of the same table.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'om_ra', 'insert_modify', 'rm C om ra', 'modify_true');
        Cell(Observer, 'ra_om_kn', 'insert_modify', 'rm C ra om kn', 'modify_true');
        Cell(Observer, 'kn_rt_om', 'insert_modify', 'rm C kn rt om', 'modify_true');
        Observer.Expect('om_ra', 'ok');
        Observer.Expect('om_ra|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ra_om_kn', 'ok');
        Observer.Expect('ra_om_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_rt_om', 'ok');
        Observer.Expect('kn_rt_om|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OwnTable_1C_Refused()
    // CLAIM: after one Commit, a FindSet(true) of the table, over the row itself or another row, does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ra', 'insert_modify', 'rm C ra', 'modify_true');
        Cell(Observer, 'rt', 'insert_modify', 'rm C rt', 'modify_true');
        Cell(Observer, 'ra_kn', 'insert_modify', 'rm C ra kn', 'modify_true');
        Cell(Observer, 'kn_rt', 'insert_modify', 'rm C kn rt', 'modify_true');
        Observer.Expect('ra', 'error');
        Observer.Expect('ra|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra|code', 'DB:RecordChanged');
        Observer.Expect('ra|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('rt', 'error');
        Observer.Expect('rt|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('rt|code', 'DB:RecordChanged');
        Observer.Expect('rt|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('ra_kn', 'error');
        Observer.Expect('ra_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra_kn|code', 'DB:RecordChanged');
        Observer.Expect('ra_kn|stored', 'o1|0|1|1 buf=2');
        Observer.Expect('kn_rt', 'error');
        Observer.Expect('kn_rt|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_rt|code', 'DB:RecordChanged');
        Observer.Expect('kn_rt|stored', 'o1|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OtherTable_OtherRowWritten_2C_Written()
    // CLAIM: after two Commits, a write of another row of the table lets the stale Modify through, also beside a FindSet(true) of another table, with and without a read under UpdLock.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'om_ft', 'insert_modify', 'C rm C om ft', 'modify_true');
        Cell(Observer, 'ft_om', 'insert_modify', 'C rm C ft om', 'modify_true');
        Cell(Observer, 'om_ft_kn', 'insert_modify', 'C rm C om ft kn', 'modify_true');
        Cell(Observer, 'kn_ft_om', 'insert_modify', 'C rm C kn ft om', 'modify_true');
        Cell(Observer, 'kn_fw_oi_om_kn', 'insert_modify', 'C rm C kn fw oi om kn', 'modify_true');
        Cell(Observer, 'om_fe_kn', 'insert_modify', 'C rm C om fe kn', 'modify_true');
        Observer.Expect('om_ft', 'ok');
        Observer.Expect('om_ft|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ft_om', 'ok');
        Observer.Expect('ft_om|stored', 'start|5|1|2 buf=2');
        Observer.Expect('om_ft_kn', 'ok');
        Observer.Expect('om_ft_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_ft_om', 'ok');
        Observer.Expect('kn_ft_om|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_fw_oi_om_kn', 'ok');
        Observer.Expect('kn_fw_oi_om_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('om_fe_kn', 'ok');
        Observer.Expect('om_fe_kn|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OtherTable_2C_Refused()
    // CLAIM: after two Commits, a FindSet(true) of another table, with and without a read under UpdLock, does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ft', 'insert_modify', 'C rm C ft', 'modify_true');
        Cell(Observer, 'fw', 'insert_modify', 'C rm C fw', 'modify_true');
        Cell(Observer, 'ft_kn', 'insert_modify', 'C rm C ft kn', 'modify_true');
        Cell(Observer, 'kn_ft', 'insert_modify', 'C rm C kn ft', 'modify_true');
        Cell(Observer, 'kg_ft', 'insert_modify', 'C rm C kg ft', 'modify_true');
        Cell(Observer, 'fe_kn', 'insert_modify', 'C rm C fe kn', 'modify_true');
        Observer.Expect('ft', 'error');
        Observer.Expect('ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ft|code', 'DB:RecordChanged');
        Observer.Expect('ft|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('fw', 'error');
        Observer.Expect('fw|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('fw|code', 'DB:RecordChanged');
        Observer.Expect('fw|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('ft_kn', 'error');
        Observer.Expect('ft_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ft_kn|code', 'DB:RecordChanged');
        Observer.Expect('ft_kn|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('kn_ft', 'error');
        Observer.Expect('kn_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ft|code', 'DB:RecordChanged');
        Observer.Expect('kn_ft|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('kg_ft', 'error');
        Observer.Expect('kg_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kg_ft|code', 'DB:RecordChanged');
        Observer.Expect('kg_ft|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('fe_kn', 'error');
        Observer.Expect('fe_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('fe_kn|code', 'DB:RecordChanged');
        Observer.Expect('fe_kn|stored', 'o2|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OwnTable_OtherRowWritten_2C_Written()
    // CLAIM: after two Commits, a write of another row of the table lets the stale Modify through, also beside a FindSet(true) of the same table.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'om_ra', 'insert_modify', 'C rm C om ra', 'modify_true');
        Cell(Observer, 'ra_om_kn', 'insert_modify', 'C rm C ra om kn', 'modify_true');
        Cell(Observer, 'kn_rt_om', 'insert_modify', 'C rm C kn rt om', 'modify_true');
        Observer.Expect('om_ra', 'ok');
        Observer.Expect('om_ra|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ra_om_kn', 'ok');
        Observer.Expect('ra_om_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_rt_om', 'ok');
        Observer.Expect('kn_rt_om|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OwnTable_2C_Refused()
    // CLAIM: after two Commits, a FindSet(true) of the table, over the row itself or another row, does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ra', 'insert_modify', 'C rm C ra', 'modify_true');
        Cell(Observer, 'rt', 'insert_modify', 'C rm C rt', 'modify_true');
        Cell(Observer, 'ra_kn', 'insert_modify', 'C rm C ra kn', 'modify_true');
        Cell(Observer, 'kn_rt', 'insert_modify', 'C rm C kn rt', 'modify_true');
        Observer.Expect('ra', 'error');
        Observer.Expect('ra|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra|code', 'DB:RecordChanged');
        Observer.Expect('ra|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('rt', 'error');
        Observer.Expect('rt|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('rt|code', 'DB:RecordChanged');
        Observer.Expect('rt|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('ra_kn', 'error');
        Observer.Expect('ra_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra_kn|code', 'DB:RecordChanged');
        Observer.Expect('ra_kn|stored', 'o2|0|1|1 buf=2');
        Observer.Expect('kn_rt', 'error');
        Observer.Expect('kn_rt|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_rt|code', 'DB:RecordChanged');
        Observer.Expect('kn_rt|stored', 'o2|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OtherTable_OtherRowWritten_4C_Written()
    // CLAIM: after four Commits, a write of another row of the table lets the stale Modify through, also beside a FindSet(true) of another table, with and without a read under UpdLock.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'om_ft', 'insert_modify', 'C ki C ki C rm C om ft', 'modify_true');
        Cell(Observer, 'ft_om', 'insert_modify', 'C ki C ki C rm C ft om', 'modify_true');
        Cell(Observer, 'om_ft_kn', 'insert_modify', 'C ki C ki C rm C om ft kn', 'modify_true');
        Cell(Observer, 'kn_ft_om', 'insert_modify', 'C ki C ki C rm C kn ft om', 'modify_true');
        Cell(Observer, 'kn_fw_oi_om_kn', 'insert_modify', 'C ki C ki C rm C kn fw oi om kn', 'modify_true');
        Cell(Observer, 'om_fe_kn', 'insert_modify', 'C ki C ki C rm C om fe kn', 'modify_true');
        Observer.Expect('om_ft', 'ok');
        Observer.Expect('om_ft|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ft_om', 'ok');
        Observer.Expect('ft_om|stored', 'start|5|1|2 buf=2');
        Observer.Expect('om_ft_kn', 'ok');
        Observer.Expect('om_ft_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_ft_om', 'ok');
        Observer.Expect('kn_ft_om|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_fw_oi_om_kn', 'ok');
        Observer.Expect('kn_fw_oi_om_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('om_fe_kn', 'ok');
        Observer.Expect('om_fe_kn|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OtherTable_4C_Refused()
    // CLAIM: after four Commits, a FindSet(true) of another table, with and without a read under UpdLock, does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ft', 'insert_modify', 'C ki C ki C rm C ft', 'modify_true');
        Cell(Observer, 'fw', 'insert_modify', 'C ki C ki C rm C fw', 'modify_true');
        Cell(Observer, 'ft_kn', 'insert_modify', 'C ki C ki C rm C ft kn', 'modify_true');
        Cell(Observer, 'kn_ft', 'insert_modify', 'C ki C ki C rm C kn ft', 'modify_true');
        Cell(Observer, 'kg_ft', 'insert_modify', 'C ki C ki C rm C kg ft', 'modify_true');
        Cell(Observer, 'fe_kn', 'insert_modify', 'C ki C ki C rm C fe kn', 'modify_true');
        Observer.Expect('ft', 'error');
        Observer.Expect('ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ft|code', 'DB:RecordChanged');
        Observer.Expect('ft|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('fw', 'error');
        Observer.Expect('fw|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('fw|code', 'DB:RecordChanged');
        Observer.Expect('fw|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('ft_kn', 'error');
        Observer.Expect('ft_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ft_kn|code', 'DB:RecordChanged');
        Observer.Expect('ft_kn|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('kn_ft', 'error');
        Observer.Expect('kn_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ft|code', 'DB:RecordChanged');
        Observer.Expect('kn_ft|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('kg_ft', 'error');
        Observer.Expect('kg_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kg_ft|code', 'DB:RecordChanged');
        Observer.Expect('kg_ft|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('fe_kn', 'error');
        Observer.Expect('fe_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('fe_kn|code', 'DB:RecordChanged');
        Observer.Expect('fe_kn|stored', 'o6|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OwnTable_OtherRowWritten_4C_Written()
    // CLAIM: after four Commits, a write of another row of the table lets the stale Modify through, also beside a FindSet(true) of the same table.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'om_ra', 'insert_modify', 'C ki C ki C rm C om ra', 'modify_true');
        Cell(Observer, 'ra_om_kn', 'insert_modify', 'C ki C ki C rm C ra om kn', 'modify_true');
        Cell(Observer, 'kn_rt_om', 'insert_modify', 'C ki C ki C rm C kn rt om', 'modify_true');
        Observer.Expect('om_ra', 'ok');
        Observer.Expect('om_ra|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ra_om_kn', 'ok');
        Observer.Expect('ra_om_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_rt_om', 'ok');
        Observer.Expect('kn_rt_om|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_OwnTable_4C_Refused()
    // CLAIM: after four Commits, a FindSet(true) of the table, over the row itself or another row, does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ra', 'insert_modify', 'C ki C ki C rm C ra', 'modify_true');
        Cell(Observer, 'rt', 'insert_modify', 'C ki C ki C rm C rt', 'modify_true');
        Cell(Observer, 'ra_kn', 'insert_modify', 'C ki C ki C rm C ra kn', 'modify_true');
        Cell(Observer, 'kn_rt', 'insert_modify', 'C ki C ki C rm C kn rt', 'modify_true');
        Observer.Expect('ra', 'error');
        Observer.Expect('ra|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra|code', 'DB:RecordChanged');
        Observer.Expect('ra|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('rt', 'error');
        Observer.Expect('rt|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('rt|code', 'DB:RecordChanged');
        Observer.Expect('rt|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('ra_kn', 'error');
        Observer.Expect('ra_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra_kn|code', 'DB:RecordChanged');
        Observer.Expect('ra_kn|stored', 'o6|0|1|1 buf=2');
        Observer.Expect('kn_rt', 'error');
        Observer.Expect('kn_rt|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_rt|code', 'DB:RecordChanged');
        Observer.Expect('kn_rt|stored', 'o6|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_LockTable_2C_Written()
    // CLAIM: after two Commits, a LockTable of the table lets the stale Modify through, also beside a FindSet(true) of another table and a read under UpdLock.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'lk_ft', 'insert_modify', 'C rm C lk ft', 'modify_true');
        Cell(Observer, 'ft_kn_lk', 'insert_modify', 'C rm C ft kn lk', 'modify_true');
        Observer.Expect('lk_ft', 'ok');
        Observer.Expect('lk_ft|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ft_kn_lk', 'ok');
        Observer.Expect('ft_kn_lk|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_RowModified_2C_Written()
    // CLAIM: after two Commits, a Modify of the row in the open transaction lets the stale Modify through, also beside a FindSet(true).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'rm_ft_kn', 'insert_modify', 'C rm C rm ft kn', 'modify_true');
        Cell(Observer, 'ra_rm', 'insert_modify', 'C rm C ra rm', 'modify_true');
        Cell(Observer, 'kn_ra_rm', 'insert_modify', 'C rm C kn ra rm', 'modify_true');
        Observer.Expect('rm_ft_kn', 'ok');
        Observer.Expect('rm_ft_kn|stored', 'start|5|1|2 buf=2');
        Observer.Expect('ra_rm', 'ok');
        Observer.Expect('ra_rm|stored', 'start|5|1|2 buf=2');
        Observer.Expect('kn_ra_rm', 'ok');
        Observer.Expect('kn_ra_rm|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_InsertBuffer_2C_OnlyOtherRowWrites()
    // CLAIM: the same for a buffer that only inserted its row: written beside a write of another row of the table, refused without it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'kn_ft_om', 'insert', 'C rm C kn ft om', 'modify_true');
        Cell(Observer, 'om_ra', 'insert', 'C rm C om ra', 'modify_true');
        Cell(Observer, 'kn_ft', 'insert', 'C rm C kn ft', 'modify_true');
        Cell(Observer, 'ra', 'insert', 'C rm C ra', 'modify_true');
        Observer.Expect('kn_ft_om', 'ok');
        Observer.Expect('kn_ft_om|stored', 'start|5|0|1 buf=1');
        Observer.Expect('om_ra', 'ok');
        Observer.Expect('om_ra|stored', 'start|5|0|1 buf=1');
        Observer.Expect('kn_ft', 'error');
        Observer.Expect('kn_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ft|code', 'DB:RecordChanged');
        Observer.Expect('kn_ft|stored', 'o2|0|0|0 buf=1');
        Observer.Expect('ra', 'error');
        Observer.Expect('ra|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra|code', 'DB:RecordChanged');
        Observer.Expect('ra|stored', 'o2|0|0|0 buf=1');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_ModifyFalse_2C_OnlyOtherRowWrites()
    // CLAIM: the same for Modify(false) as the stale write: written beside a write of another row of the table, refused without it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'kn_ft_om', 'insert_modify', 'C rm C kn ft om', 'modify_false');
        Cell(Observer, 'om_ra', 'insert_modify', 'C rm C om ra', 'modify_false');
        Cell(Observer, 'kn_ft', 'insert_modify', 'C rm C kn ft', 'modify_false');
        Cell(Observer, 'ra', 'insert_modify', 'C rm C ra', 'modify_false');
        Observer.Expect('kn_ft_om', 'ok');
        Observer.Expect('kn_ft_om|stored', 'start|5|1|1 buf=1');
        Observer.Expect('om_ra', 'ok');
        Observer.Expect('om_ra|stored', 'start|5|1|1 buf=1');
        Observer.Expect('kn_ft', 'error');
        Observer.Expect('kn_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ft|code', 'DB:RecordChanged');
        Observer.Expect('kn_ft|stored', 'o2|0|1|1 buf=1');
        Observer.Expect('ra', 'error');
        Observer.Expect('ra|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra|code', 'DB:RecordChanged');
        Observer.Expect('ra|stored', 'o2|0|1|1 buf=1');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_DeleteFalse_2C_OnlyOtherRowWrites()
    // CLAIM: the same for Delete(false) as the stale write: written beside a write of another row of the table, refused without it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'kn_ft_om', 'insert_modify', 'C rm C kn ft om', 'delete_false');
        Cell(Observer, 'om_ra', 'insert_modify', 'C rm C om ra', 'delete_false');
        Cell(Observer, 'kn_ft', 'insert_modify', 'C rm C kn ft', 'delete_false');
        Cell(Observer, 'ra', 'insert_modify', 'C rm C ra', 'delete_false');
        Observer.Expect('kn_ft_om', 'ok');
        Observer.Expect('kn_ft_om|stored', 'none buf=1');
        Observer.Expect('om_ra', 'ok');
        Observer.Expect('om_ra|stored', 'none buf=1');
        Observer.Expect('kn_ft', 'error');
        Observer.Expect('kn_ft|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ft|code', 'DB:RecordChanged');
        Observer.Expect('kn_ft|stored', 'o2|0|1|1 buf=1');
        Observer.Expect('ra', 'error');
        Observer.Expect('ra|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('ra|code', 'DB:RecordChanged');
        Observer.Expect('ra|stored', 'o2|0|1|1 buf=1');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_PartnerSequence_4C_Written()
    // CLAIM: the sequence of the partner test: four Commits, then numbers taken from another table under UpdLock, a FindSet(true), writes and a LockTable of that table, and a write of another row of the table: the stale Modify is written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'kn_ki_ft_km_oi_om_kn_kl_fw_kn', 'insert_modify', 'rm ki C ki C ki C ki C kn ki ft km oi om kn kl fw kn', 'modify_true');
        Observer.Expect('kn_ki_ft_km_oi_om_kn_kl_fw_kn', 'ok');
        Observer.Expect('kn_ki_ft_km_oi_om_kn_kl_fw_kn|stored', 'start|5|1|2 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFst_PartnerSequence_4C_Refused()
    // CLAIM: the same sequence without the writes of another row of the table: the stale Modify is refused.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'kn_ki_ft_km_kn_kl_fw_kn', 'insert_modify', 'rm ki C ki C ki C ki C kn ki ft km kn kl fw kn', 'modify_true');
        Observer.Expect('kn_ki_ft_km_kn_kl_fw_kn', 'error');
        Observer.Expect('kn_ki_ft_km_kn_kl_fw_kn|text', 'The changes to the REC StaleFst Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''');
        Observer.Expect('kn_ki_ft_km_kn_kl_fw_kn|code', 'DB:RecordChanged');
        Observer.Expect('kn_ki_ft_km_kn_kl_fw_kn|stored', 'o1|0|1|1 buf=2');
        Observer.Verify();
    end;
}
