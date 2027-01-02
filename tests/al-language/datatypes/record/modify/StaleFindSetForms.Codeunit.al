// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 82096 and 82097, codeunits 82096 and 82097
// local object: the tests must commit, and the row table needs an OnModify trigger that counts.
// Claim: FindSet(true) in any of these forms, beside a locking ReadIsolation read, does not decide a write through a stale record
//   buffer: without a write of another row of the table the write raises DB:RecordChanged, with one it goes through.
//   The forms are those corpus pull request 3018 does not have: FindSet(true, true), FindSet(true, false), FindSet(true) and Find('-') under
//   ReadIsolation UpdLock, a FindSet(true) of the table itself that finds no row, one on a temporary record, and one of an
//   earlier transaction.
// Method (as in 3018): a cell builds a buffer (its own Insert and Modify of row 6), another variable makes it stale before the
//   last Commit, the open transaction does the steps, and then the cell writes through the stale buffer.
// Steps, separated by blanks (n is the position of the step):
//   C    Commit                                                          rm   another variable: Modify(false) of row 6
//   om   Modify(false) of row 8
//   kn   ReadIsolation UpdLock, FindLast on the other table, then Modify of it
//   tt   FindSet(true, true) on the other table                          rtt  FindSet(true, true) on the row table, filtered to row 8
//   tf   FindSet(true, false) on the other table                         rtf  FindSet(true, false) on the row table, filtered to row 8
//   ds   UpdLock, FindSet(true) on the other table                       rds  UpdLock, FindSet(true) on the row table, filtered to row 8
//   dm   UpdLock, Find('-') on the other table                           rdm  UpdLock, Find('-') on the row table, filtered to row 8
//   re   FindSet(true) on the row table that finds no row                ra   FindSet(true) on the row table, read to the end
//   tp   FindSet(true) on a temporary record of the row table
//   ft   FindSet(true) on the other table, read to the end
//   gow  UpdLock, Get of row 6                                           got  UpdLock, Get of row 8
//   rgow RepeatableRead, Get of row 6                                    rgot RepeatableRead, Get of row 8
//   gs   UpdLock, Get on the other table                                 fl   UpdLock, FindLast on the other table
//   ff   UpdLock, FindFirst on the other table                           rff  RepeatableRead, FindFirst on the other table
//   feq  UpdLock, Find('=') on the other table                           fs8  UpdLock, FindSet on the row table, filtered to row 8
// BC versions: 27, 28, 29

table 82096 "REC StaleFsX Row"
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

table 82097 "REC StaleFsX Other"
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
codeunit 82096 "REC StaleFsX Ops"
{
    procedure Step(Token: Text; Seq: Integer)
    var
        Row: Record "REC StaleFsX Row";
        Other: Record "REC StaleFsX Other";
        TempRow: Record "REC StaleFsX Row" temporary;
    begin
        case Token of
            'rm':
                begin
                    Row.Get(6);
                    Row."Text Field" := 'o' + Format(Seq);
                    Row.Modify(false);
                end;
            'om':
                begin
                    Row.Get(8);
                    Row."Integer Field" := Seq;
                    Row.Modify(false);
                end;
            'kn':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.FindLast();
                    Other.Name := 'n' + Format(Seq);
                    Other.Modify();
                end;
            'tt':
                begin
                    Other.FindSet(true, true);
                    repeat
                    until Other.Next() = 0;
                end;
            'rtt':
                begin
                    Row.SetRange("Entry No.", 8);
                    Row.FindSet(true, true);
                end;
            'tf':
                begin
                    Other.FindSet(true, false);
                    repeat
                    until Other.Next() = 0;
                end;
            'rtf':
                begin
                    Row.SetRange("Entry No.", 8);
                    Row.FindSet(true, false);
                end;
            'ds':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.FindSet(true);
                end;
            'rds':
                begin
                    Row.ReadIsolation := IsolationLevel::UpdLock;
                    Row.SetRange("Entry No.", 8);
                    Row.FindSet(true);
                end;
            'dm':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.Find('-');
                end;
            'rdm':
                begin
                    Row.ReadIsolation := IsolationLevel::UpdLock;
                    Row.SetRange("Entry No.", 8);
                    Row.Find('-');
                end;
            're':
                begin
                    Row.SetRange("Entry No.", -1);
                    if Row.FindSet(true) then
                        Error('REC StaleFsX: a row was found');
                end;
            'ra':
                begin
                    Row.FindSet(true);
                    repeat
                    until Row.Next() = 0;
                end;
            'tp':
                begin
                    TempRow."Entry No." := 6;
                    TempRow.Insert();
                    TempRow.FindSet(true);
                end;
            'ft':
                begin
                    Other.FindSet(true);
                    repeat
                    until Other.Next() = 0;
                end;
            'gow':
                begin
                    Row.ReadIsolation := IsolationLevel::UpdLock;
                    Row.Get(6);
                end;
            'got':
                begin
                    Row.ReadIsolation := IsolationLevel::UpdLock;
                    Row.Get(8);
                end;
            'rgow':
                begin
                    Row.ReadIsolation := IsolationLevel::RepeatableRead;
                    Row.Get(6);
                end;
            'rgot':
                begin
                    Row.ReadIsolation := IsolationLevel::RepeatableRead;
                    Row.Get(8);
                end;
            'gs':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.Get(1);
                end;
            'ff':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.FindFirst();
                end;
            'rff':
                begin
                    Other.ReadIsolation := IsolationLevel::RepeatableRead;
                    Other.FindFirst();
                end;
            'fl':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.FindLast();
                end;
            'feq':
                begin
                    Other."Entry No." := 1;
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.Find('=');
                end;
            'fs8':
                begin
                    Row.SetRange("Entry No.", 8);
                    Row.ReadIsolation := IsolationLevel::UpdLock;
                    Row.FindSet();
                end;
            else
                Error('REC StaleFsX: unknown step %1', Token);
        end;
    end;
}

codeunit 82097 "REC StaleFsX Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        StaleTextTok: Label 'The changes to the REC StaleFsX Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Entry No.=''6''', Locked = true;
        LastText: Text;
        LastCode: Text;
        WithoutTrigger: Boolean;

    local procedure Reset()
    var
        Rows: Record "REC StaleFsX Row";
        Others: Record "REC StaleFsX Other";
    begin
        Rows.DeleteAll();
        Others.DeleteAll();
        Commit();
    end;

    local procedure MakeBuffer(var Row: Record "REC StaleFsX Row")
    var
        Rows: Record "REC StaleFsX Row";
        Others: Record "REC StaleFsX Other";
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
        Row.Init();
        Row."Entry No." := 6;
        Row."Text Field" := 'start';
        Row.Insert(true);
        Row."Decimal Field" := 1;
        Row.Modify(true);
    end;

    local procedure Steps(Spec: Text)
    var
        Ops: Codeunit "REC StaleFsX Ops";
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

    // A TryFunction may not write to the database, so the write runs in an asserterror statement that raises a marker error after the write.
    local procedure TryWrite(var Row: Record "REC StaleFsX Row"): Boolean
    begin
        ClearLastError();
        asserterror
        begin
            Row."Integer Field" := 5;
            Row.Modify(not WithoutTrigger);
            Error('REC_STALEFSX_WRITE_DONE');
        end;
        if GetLastErrorText() = 'REC_STALEFSX_WRITE_DONE' then begin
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
        Stored: Record "REC StaleFsX Row";
    begin
        if not Stored.Get(6) then
            exit('none');
        exit(Stored."Text Field" + '|' + Format(Stored."Integer Field") + '|' + Format(Stored."Decimal Field") + '|' + Format(Stored."Modify Count"));
    end;

    local procedure RunOnce(Spec: Text; Plain: Boolean; var Stored: Text) Ok: Boolean
    var
        Row: Record "REC StaleFsX Row";
    begin
        Reset();
        MakeBuffer(Row);
        Steps(Spec);
        if Plain then begin
            Row."Integer Field" := 5;
            Row.Modify(not WithoutTrigger);
            Ok := true;
        end else
            Ok := TryWrite(Row);
        Stored := StoredText() + ' buf=' + Format(Row."Modify Count");
        Reset();
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Spec: Text)
    var
        Stored: Text;
    begin
        if RunOnce(Spec, false, Stored) then begin
            RunOnce(Spec, true, Stored);
            Observer.Observe(Name, 'ok');
        end else begin
            Observer.Observe(Name, 'error');
            Observer.Observe(Name + '|text', LastText);
            Observer.Observe(Name + '|code', LastCode);
        end;
        Observer.Observe(Name + '|stored', Stored);
    end;

    local procedure Refused(var Observer: Codeunit "Probe Observer"; Name: Text; Stored: Text)
    begin
        Observer.Expect(Name, 'error');
        Observer.Expect(Name + '|text', StaleTextTok);
        Observer.Expect(Name + '|code', 'DB:RecordChanged');
        Observer.Expect(Name + '|stored', Stored);
    end;

    local procedure Written(var Observer: Codeunit "Probe Observer"; Name: Text)
    begin
        Observer.Expect(Name, 'ok');
        Observer.Expect(Name + '|stored', 'start|5|1|2 buf=2');
    end;

    [Test]
    procedure StaleFsX_WaitForm_1C()
    // CLAIM: FindSet(true, true) of either table does not let the stale Modify through; a write of another row does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tt', 'rm C tt');
        Cell(Observer, 'kn_tt', 'rm C kn tt');
        Cell(Observer, 'rtt', 'rm C rtt');
        Cell(Observer, 'kn_rtt', 'rm C kn rtt');
        Cell(Observer, 'kn_tt_om', 'rm C kn tt om');
        Refused(Observer, 'tt', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_tt', 'o1|0|1|1 buf=2');
        Refused(Observer, 'rtt', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_rtt', 'o1|0|1|1 buf=2');
        Written(Observer, 'kn_tt_om');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_NoKeyForm_1C()
    // CLAIM: FindSet(true, false) of either table does not let the stale Modify through; a write of another row does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tf', 'rm C tf');
        Cell(Observer, 'kn_tf', 'rm C kn tf');
        Cell(Observer, 'rtf', 'rm C rtf');
        Cell(Observer, 'kn_rtf', 'rm C kn rtf');
        Cell(Observer, 'kn_tf_om', 'rm C kn tf om');
        Refused(Observer, 'tf', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_tf', 'o1|0|1|1 buf=2');
        Refused(Observer, 'rtf', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_rtf', 'o1|0|1|1 buf=2');
        Written(Observer, 'kn_tf_om');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_UpdLockFindSet_1C()
    // CLAIM: FindSet(true) under ReadIsolation UpdLock of either table does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'ds', 'rm C ds');
        Cell(Observer, 'kn_ds', 'rm C kn ds');
        Cell(Observer, 'rds', 'rm C rds');
        Cell(Observer, 'kn_rds', 'rm C kn rds');
        Cell(Observer, 'kn_rds_om', 'rm C kn rds om');
        Refused(Observer, 'ds', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_ds', 'o1|0|1|1 buf=2');
        Refused(Observer, 'rds', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_rds', 'o1|0|1|1 buf=2');
        Written(Observer, 'kn_rds_om');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_UpdLockFindDash_1C()
    // CLAIM: Find('-') under ReadIsolation UpdLock of either table does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'dm', 'rm C dm');
        Cell(Observer, 'kn_dm', 'rm C kn dm');
        Cell(Observer, 'rdm', 'rm C rdm');
        Cell(Observer, 'kn_rdm', 'rm C kn rdm');
        Cell(Observer, 'kn_dm_om', 'rm C kn dm om');
        Refused(Observer, 'dm', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_dm', 'o1|0|1|1 buf=2');
        Refused(Observer, 'rdm', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_rdm', 'o1|0|1|1 buf=2');
        Written(Observer, 'kn_dm_om');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_NoRowAndTemporary_1C()
    // CLAIM: a FindSet(true) that finds no row, one on a temporary record and one before the last Commit change nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 're', 'rm C re');
        Cell(Observer, 'kn_re', 'rm C kn re');
        Cell(Observer, 'tp', 'rm C tp');
        Cell(Observer, 'kn_tp', 'rm C kn tp');
        Cell(Observer, 'ra_C_kn', 'rm ra C kn');
        Cell(Observer, 'C_ra_C_kn', 'rm C ra C kn');
        Refused(Observer, 're', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_re', 'o1|0|1|1 buf=2');
        Refused(Observer, 'tp', 'o1|0|1|1 buf=2');
        Refused(Observer, 'kn_tp', 'o1|0|1|1 buf=2');
        Refused(Observer, 'ra_C_kn', 'o1|0|1|1 buf=2');
        Refused(Observer, 'C_ra_C_kn', 'o1|0|1|1 buf=2');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_2C()
    // CLAIM: the same after two Commits.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'kn_tt', 'C rm C kn tt');
        Cell(Observer, 'kn_rtt', 'C rm C kn rtt');
        Cell(Observer, 'kn_ds', 'C rm C kn ds');
        Cell(Observer, 'kn_rds', 'C rm C kn rds');
        Cell(Observer, 'kn_dm', 'C rm C kn dm');
        Cell(Observer, 'kn_rdm', 'C rm C kn rdm');
        Cell(Observer, 'kn_re', 'C rm C kn re');
        Cell(Observer, 'kn_tp', 'C rm C kn tp');
        Cell(Observer, 'kn_tf', 'C rm C kn tf');
        Cell(Observer, 'kn_rtf', 'C rm C kn rtf');
        Refused(Observer, 'kn_tt', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_rtt', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_ds', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_rds', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_dm', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_rdm', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_re', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_tp', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_tf', 'o2|0|1|1 buf=2');
        Refused(Observer, 'kn_rtf', 'o2|0|1|1 buf=2');
        Observer.Verify();
    end;

    // One read in both orders with a FindSet(true) of the row table (ra) and of the other table (ft): after one Commit a
    // Modify(true) through the buffer, after two Commits a Modify(false). Every cell raises DB:RecordChanged.
    local procedure BesideFindSet(var Observer: Codeunit "Probe Observer"; Read: Text)
    var
        Fst: Text;
    begin
        foreach Fst in 'ra,ft'.Split(',') do begin
            Cell(Observer, '1:' + Read + '_' + Fst, 'rm C ' + Read + ' ' + Fst);
            Cell(Observer, '1:' + Fst + '_' + Read, 'rm C ' + Fst + ' ' + Read);
            Refused(Observer, '1:' + Read + '_' + Fst, 'o1|0|1|1 buf=2');
            Refused(Observer, '1:' + Fst + '_' + Read, 'o1|0|1|1 buf=2');
            WithoutTrigger := true;
            Cell(Observer, '2:' + Read + '_' + Fst, 'C rm C ' + Read + ' ' + Fst);
            Cell(Observer, '2:' + Fst + '_' + Read, 'C rm C ' + Fst + ' ' + Read);
            WithoutTrigger := false;
            Refused(Observer, '2:' + Read + '_' + Fst, 'o2|0|1|1 buf=1');
            Refused(Observer, '2:' + Fst + '_' + Read, 'o2|0|1|1 buf=1');
        end;
    end;

    [Test]
    procedure StaleFsX_GetOfRowTableBesideFindSet()
    // CLAIM: a Get of the row or of another row under UpdLock or RepeatableRead, beside a FindSet(true), does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        BesideFindSet(Observer, 'gow');
        BesideFindSet(Observer, 'got');
        BesideFindSet(Observer, 'rgow');
        BesideFindSet(Observer, 'rgot');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_OtherTableReadBesideFindSet()
    // CLAIM: a Get, FindFirst or FindLast of the other table under a locking ReadIsolation, beside a FindSet(true), does not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        BesideFindSet(Observer, 'gs');
        BesideFindSet(Observer, 'ff');
        BesideFindSet(Observer, 'rff');
        BesideFindSet(Observer, 'fl');
        Observer.Verify();
    end;

    [Test]
    procedure StaleFsX_FindFormBesideFindSet()
    // CLAIM: Find('='), Find('-') and a FindSet filtered to another row under UpdLock, beside a FindSet(true), do not let the stale Modify through.
    var
        Observer: Codeunit "Probe Observer";
    begin
        BesideFindSet(Observer, 'feq');
        BesideFindSet(Observer, 'dm');
        BesideFindSet(Observer, 'fs8');
        BesideFindSet(Observer, 'rdm');
        Observer.Verify();
    end;
}
