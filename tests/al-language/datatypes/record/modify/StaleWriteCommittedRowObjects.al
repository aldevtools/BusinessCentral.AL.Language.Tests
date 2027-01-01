// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); own tables 94120 - 94123, codeunits 94120 - 94124
// local object: the cells commit, and they need tables that nothing else writes or locks.
// Probe (AL Runner issue 12735). Measured on a BC 28.5 service tier with a standalone app; the other versions are checked by the corpus CI.
// BC versions: 27+
/// <summary>
/// A write through a record variable B that read a row which was COMMITTED before the read, after another variable A changed that row.
/// Every cell: rows A and B committed with N = 1. B reads row A. A does Get, N + 1, Modify. B writes N + 10. A cell names the one
/// step that differs. An accepted write is shown by 'DONE n=<stored N of row A>', raised after it inside asserterror.
///
/// How this fits the older files. TestRecordStaleBufferWrite.al, the Record_* tests, inserts the row in the SAME transaction before
/// the reads and pins that the stale write is then accepted. Here the row is committed before the reads, and the same stale write
/// raises DB:RecordChanged. State_RowInsertedBeforeReads and State_SameRowWrittenBeforeReads are the bridge to those tests, and
/// State_OtherRow* show that a write of another row of the same table before the reads has the same effect. The other stale write
/// files (SbStaleOwnModify.al, Y76StaleBuffers.al, Y89StaleFind.al, the recordref/locktable files) measure buffers made stale by a
/// Commit that closes the transaction in which their row was last written. State_CommitAfterOtherWrite repeats the NoLock GetBuffer
/// ModifyFalse cell of StaleWriteRecordRefLock.al as the control of this file. ModifyAll on a row that is left uncommitted or held
/// by its inserter is measured in the record/modifyall files (corpus pull request 3137).
///
/// OtherWrite_ModifyAll asserts the error code only. The text depends on whether ModifyAll runs as one statement or row by row, which
/// depends on the apps installed (corpus pull request 3137).
///
/// Not measured: Windows; a FindSet over more rows than one fetch; a write by another session; page variables; ReadIsolation set
/// on A; LockTimeout; Insert or Rename through a RecordRef by A; temporary tables; a TableType other than Normal.
/// </summary>
table 94120 "LT SW Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

table 94121 "LT SW Trig"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }

    trigger OnModify()
    begin
    end;
}

table 94122 "LT SW Sub"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

table 94123 "LT SW Other"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 94120 "LT SW Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"LT SW Sub", OnBeforeModifyEvent, '', false, false)]
    local procedure OnModify(var Rec: Record "LT SW Sub")
    begin
    end;
}

codeunit 94121 "LT SW Writer"
{
    TableNo = "LT SW Row";

    trigger OnRun()
    var
        A: Record "LT SW Row";
    begin
        A.Get('A');
        A.N += 1;
        A.Modify();
    end;
}

// Every cell: rows A and B committed (N = 1). B holds row A, then A := Get('A'), N += 1, Modify, then B writes N += 10.
// A cell names the one step that differs. 'DONE n=<stored N of row A>' means that B's write was accepted.
codeunit 94123 "LT SW Cells"
{
    procedure Seed()
    var
        Row: Record "LT SW Row";
        Trg: Record "LT SW Trig";
        Sb: Record "LT SW Sub";
        Oth: Record "LT SW Other";
    begin
        Row.DeleteAll();
        Trg.DeleteAll();
        Sb.DeleteAll();
        Oth.DeleteAll();
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
        Row.PK := 'B';
        Row.Insert();
        Trg.PK := 'A';
        Trg.N := 1;
        Trg.Insert();
        Sb.PK := 'A';
        Sb.N := 1;
        Sb.Insert();
        Oth.PK := 'A';
        Oth.N := 1;
        Oth.Insert();
        Commit();
    end;

    local procedure AWrite()
    var
        A: Record "LT SW Row";
    begin
        A.Get('A');
        A.N += 1;
        A.Modify();
    end;

    local procedure BWrite(var B: Record "LT SW Row")
    begin
        B.N += 10;
        B.Modify();
    end;

    local procedure ByValue(B: Record "LT SW Row")
    begin
        BWrite(B);
    end;

    local procedure Stored(): Text
    var
        Rd: Record "LT SW Row";
    begin
        if Rd.Get('A') then
            exit(Format(Rd.N));
        exit('gone');
    end;

    local procedure RefWrite(var Ref: RecordRef)
    var
        F: FieldRef;
        V: Integer;
    begin
        F := Ref.Field(2);
        V := F.Value();
        F.Value := V + 10;
        Ref.Modify();
    end;

    // Source: how B got its buffer
    procedure Source(How: Text)
    var
        B: Record "LT SW Row";
        Seen: Record "LT SW Row";
        Ref: RecordRef;
        Id: Guid;
    begin
        case How of
            'get':
                B.Get('A');
            'findfirst':
                B.FindFirst();
            'findlast':
                begin
                    B.SetRange(PK, 'A');
                    B.FindLast();
                end;
            'findminus':
                B.Find('-');
            'findeq':
                begin
                    B.PK := 'A';
                    B.Find('=');
                end;
            'findset':
                B.FindSet();
            'findsetupd':
                B.FindSet(true);
            'findfiltered':
                begin
                    B.SetRange(N, 1);
                    B.FindFirst();
                end;
            'systemid':
                begin
                    Seen.Get('A');
                    Id := Seen.SystemId;
                    B.GetBySystemId(Id);
                end;
            'refget':
                begin
                    Seen.Get('A');
                    Ref.Open(Database::"LT SW Row");
                    Ref.Get(Seen.RecordId);
                    AWrite();
                    RefWrite(Ref);
                    Error('DONE n=%1', Stored());
                end;
            'reffindfirst':
                begin
                    Ref.Open(Database::"LT SW Row");
                    Ref.FindFirst();
                    AWrite();
                    RefWrite(Ref);
                    Error('DONE n=%1', Stored());
                end;
            'neverread':
                B.PK := 'A';
        end;
        AWrite();
        BWrite(B);
        Error('DONE n=%1', Stored());
    end;

    // Source: B reaches row A by Next
    procedure NextSource(WriteBetween: Boolean; Down: Boolean)
    var
        B: Record "LT SW Row";
    begin
        if Down then begin
            B.Ascending(false);
            B.FindSet();
            if WriteBetween then
                AWrite();
            B.Next();
        end else begin
            B.SetRange(PK, 'A', 'B');
            B.Find('+');
            if WriteBetween then
                AWrite();
            B.Next(-1);
        end;
        if not WriteBetween then
            AWrite();
        BWrite(B);
        Error('DONE n=%1', Stored());
    end;

    // Transfer: B read by Get, moved, then written after A's write
    procedure Transfer(How: Text)
    var
        B: Record "LT SW Row";
        C: Record "LT SW Row";
        T: Record "LT SW Row" temporary;
        Ref: RecordRef;
    begin
        B.Get('A');
        case How of
            'assign':
                C := B;
            'copy':
                C.Copy(B);
            'transferfields':
                C.TransferFields(B);
            'temp':
                begin
                    T := B;
                    T.Insert();
                    T.Get('A');
                    C := T;
                end;
            'gettable':
                Ref.GetTable(B);
            'settable':
                begin
                    Ref.Open(Database::"LT SW Row");
                    Ref.GetTable(B);
                    Ref.SetTable(C);
                end;
            'duplicate':
                begin
                    Ref.GetTable(B);
                    Ref := Ref.Duplicate();
                end;
        end;
        AWrite();
        case How of
            'byvalue':
                ByValue(B);
            'byvar':
                BWrite(B);
            'gettable', 'duplicate':
                RefWrite(Ref);
            else
                BWrite(C);
        end;
        Error('DONE n=%1', Stored());
    end;

    // Boundary: the kind of B's write
    procedure Boundary(How: Text)
    var
        B: Record "LT SW Row";
        Ref: RecordRef;
    begin
        B.Get('A');
        Ref.GetTable(B);
        AWrite();
        case How of
            'modifytrue':
                begin
                    B.N += 10;
                    B.Modify(true);
                end;
            'validatemodify':
                begin
                    B.Validate(N, B.N + 10);
                    B.Modify();
                end;
            'modifynochange':
                B.Modify();
            'delete':
                B.Delete();
            'deletetrue':
                B.Delete(true);
            'rename':
                B.Rename('Z');
            'refmodify':
                RefWrite(Ref);
            'refdelete':
                Ref.Delete();
            'refrename':
                Ref.Rename('Z');
        end;
        Error('DONE n=%1', Stored());
    end;

    // The kind of the other write (A)
    procedure OtherWrite(How: Text)
    var
        A: Record "LT SW Row";
        B: Record "LT SW Row";
        Ref: RecordRef;
        F: FieldRef;
    begin
        B.Get('A');
        A.Get('A');
        case How of
            'modifytrue':
                begin
                    A.N += 1;
                    A.Modify(true);
                end;
            'samevalue':
                A.Modify();
            'ref':
                begin
                    Ref.GetTable(A);
                    F := Ref.Field(2);
                    F.Value := 2;
                    Ref.Modify();
                end;
            'modifyall':
                A.ModifyAll(N, 2);
            'deleteinsert':
                begin
                    A.Delete();
                    A.N := 2;
                    A.Insert();
                end;
            'delete':
                A.Delete();
            'rename':
                A.Rename('Z');
            'renameback':
                begin
                    A.Rename('Z');
                    A.Rename('A');
                end;
            'codeunit':
                Codeunit.Run(Codeunit::"LT SW Writer");
            'otherrow':
                begin
                    A.Get('B');
                    A.N += 1;
                    A.Modify();
                end;
            'none':
                ;
        end;
        BWrite(B);
        Error('DONE n=%1', Stored());
    end;

    // State: locks, isolation, earlier writes
    procedure State(How: Text)
    var
        B: Record "LT SW Row";
        C: Record "LT SW Row";
        Oth: Record "LT SW Other";
    begin
        case How of
            'lockbefore':
                C.LockTable();
            'locksameb':
                B.LockTable();
            'otherrowmodified':
                begin
                    C.Get('B');
                    C.N += 1;
                    C.Modify();
                end;
            'otherrowinserted':
                begin
                    C.PK := 'C';
                    C.Insert();
                end;
            'otherrowdeleted':
                begin
                    C.Get('B');
                    C.Delete();
                end;
            'othertable':
                begin
                    Oth.Get('A');
                    Oth.N += 1;
                    Oth.Modify();
                end;
            'samerowwritten':
                begin
                    C.Get('A');
                    C.N += 1;
                    C.Modify();
                end;
            'insertedintx':
                begin
                    C.Get('A');
                    C.Delete();
                    Commit();
                    C.N := 1;
                    C.Insert();
                end;
            'findsetupdother':
                C.FindSet(true);
            'isouncommitted':
                B.ReadIsolation := IsolationLevel::ReadUncommitted;
            'isocommitted':
                B.ReadIsolation := IsolationLevel::ReadCommitted;
            'isorepeatable':
                B.ReadIsolation := IsolationLevel::RepeatableRead;
            'isoupdlock':
                B.ReadIsolation := IsolationLevel::UpdLock;
            'isoupdlockother':
                begin
                    C.ReadIsolation := IsolationLevel::UpdLock;
                    C.Get('A');
                end;
        end;
        B.Get('A');
        case How of
            'lockafterreads':
                C.LockTable();
            'commitafterreads':
                Commit();
        end;
        AWrite();
        if How = 'commitafterwrite' then
            Commit();
        BWrite(B);
        Error('DONE n=%1', Stored());
    end;

    procedure Hooked(How: Text)
    var
        A: Record "LT SW Trig";
        B: Record "LT SW Trig";
        SA: Record "LT SW Sub";
        SB: Record "LT SW Sub";
    begin
        case How of
            'trigger', 'triggertrue':
                begin
                    B.Get('A');
                    A.Get('A');
                    A.N += 1;
                    A.Modify();
                    B.N += 10;
                    B.Modify(How = 'triggertrue');
                    A.Get('A');
                    Error('DONE n=%1', A.N);
                end;
            'subscriber', 'subscribertrue':
                begin
                    SB.Get('A');
                    SA.Get('A');
                    SA.N += 1;
                    SA.Modify();
                    SB.N += 10;
                    SB.Modify(How = 'subscribertrue');
                    SA.Get('A');
                    Error('DONE n=%1', SA.N);
                end;
        end;
    end;
}
