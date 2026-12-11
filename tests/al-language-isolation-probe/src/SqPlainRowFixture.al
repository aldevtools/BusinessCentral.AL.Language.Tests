namespace ALLanguage.IsolationProbe;

// singleinstance-shared-on-purpose: "LT SQP Log" (55818) is written by the cell codeunits 55830-55880 and read by "LT SQP Reader" (55899) in a later one; that is the measurement.

// Fixtures of the plain-row premise check (SqPlainRow.al, AL Runner issue 9473). Copies of SqMixedAccessFixture.al,
// SqTestPageFixture.al and SqCalledCommitFixture.al under new ids (55800..) and names ("LT SQP ...", "LT SQPC ..."),
// so the original cells stay as they are. Changes: "LT SQP Seq" writes a row of "LT SQP Plain", keyed by the sequence
// name, right after each NumberSequence.Insert and Restart it makes (MarkPlain), reads it back (Plain), and remembers each
// cell's sequence names in "LT SQP Log" for the later reading (Remember). Shapes only; no Microsoft code.
// local object: the tests commit, fail on purpose and read the tables in a later test of the same codeunit.

// A plain table row written next to each sequence insert, restart or delete: its fate is compared with the sequence's.
table 55817 "LT SQP Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Text[100]) { }
        field(2; Kind; Text[20]) { }
        field(3; Value; BigInteger) { }
        field(4; Data; Blob) { }
    }

    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}


// The log of the later reading. SingleInstance: its state is not part of any transaction, so no rollback of a test or a
// test codeunit erases it, and "LT SQP Reader" (55899 in SqPlainRow.al) finds the sequence names of every cell in a
// later test codeunit of the same session. Each cell's reading test remembers its names (Seq.Remember).
codeunit 55818 "LT SQP Log"
{
    SingleInstance = true;

    procedure Remember(Cell: Text; Name: Text; Name2: Text; WithPreview: Boolean)
    begin
        RememberSeq(Cell, Name, Name2, WithPreview, true);
    end;

    // WithPlain = false: the later reading touches no table for this cell (the controls PB3z, PB4z and PC13z).
    procedure RememberSeq(Cell: Text; Name: Text; Name2: Text; WithPreview: Boolean; WithPlain: Boolean)
    begin
        if not CellOrder.Contains(Cell) then
            CellOrder.Add(Cell);
        Names.Set(Cell, Name);
        Names2.Set(Cell, Name2);
        Previews.Set(Cell, WithPreview);
        Plains.Set(Cell, WithPlain);
    end;

    procedure Cells(): List of [Text]
    begin
        exit(CellOrder);
    end;

    procedure Name(Cell: Text): Text
    begin
        exit(Names.Get(Cell));
    end;

    procedure Name2(Cell: Text): Text
    begin
        exit(Names2.Get(Cell));
    end;

    procedure WithPreview(Cell: Text): Boolean
    begin
        exit(Previews.Get(Cell));
    end;

    procedure WithPlain(Cell: Text): Boolean
    begin
        exit(Plains.Get(Cell));
    end;

    procedure Put(Cell: Text; Reading: Text)
    begin
        Readings.Set(Cell, Reading);
    end;

    // The reading of the cell, or '<not remembered>' when its reading test never ran.
    procedure Get(Cell: Text): Text
    begin
        if Readings.ContainsKey(Cell) then
            exit(Readings.Get(Cell));
        exit('<not remembered>');
    end;

    var
        CellOrder: List of [Text];
        Names: Dictionary of [Text, Text];
        Names2: Dictionary of [Text, Text];
        Previews: Dictionary of [Text, Boolean];
        Plains: Dictionary of [Text, Boolean];
        Readings: Dictionary of [Text, Text];
}

// Fixtures of the number-sequence probe with mixed access kinds between two transaction ends (SqMixedAccess.al, AL Runner
// issue 8972). Extends SqFailedSeq.al and SqExistingRestart.al, whose stretches between commits hold one access kind.
// local object: the tests commit, fail on purpose and read the tables in a later test of the same codeunit.
// No SingleInstance codeunit: every cell codeunit asserts its own readings (AL Runner issue 8520).
table 55800 "LT SQP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Description; Text[50]) { }
        field(3; Data; Blob) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// An entry table keyed by Entry No.; "LT SQP Seq" hands out the numbers, as Sequence No. Mgt. does for a ledger entry table.
table 55801 "LT SQP Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Cell; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// A second entry table with its own sequence: two helper calls on different tables in one stretch.
table 55802 "LT SQP Entry2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Cell; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 55803 "LT SQP Row Card"
{
    PageType = Card;
    SourceTable = "LT SQP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Key"; Rec."Key") { ApplicationArea = All; }
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

query 55804 "LT SQP Row Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "LT SQP Row")
        {
            column(RowKey; "Key") { }
        }
    }
}

report 55805 "LT SQP Row Report"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT SQP Row")
        {
            column(RowKey; "Key") { }
        }
    }
}

// The NumberSequence calls of Sequence No. Mgt. (Base Application codeunit 9500: GetNextSeqNo, ValidateSeqNo,
// GetCurrentSeqNo, CreateNewTableSequence, CreateSequence, GetLastEntryNoFromTable) in the same order, written for this
// probe: the sequence name and the table are passed in, there is no per-transaction cache and no preview mode.
// CreateNewTableSequence also restarts or makes 'Preview' + Name. The readers below only read, except NextRel / NextAbs,
// which call Next.
codeunit 55806 "LT SQP Seq"
{
    procedure GetNextSeqNo(Name: Text; TableNo: Integer): Integer
    var
        NewSeqNo: Integer;
    begin
        ValidateSeqNo(Name, TableNo);
        if TryGetNextNo(Name, NewSeqNo) then
            exit(NewSeqNo);
        ClearLastError();
        CreateNewTableSequence(Name, TableNo);
        TryGetNextNo(Name, NewSeqNo);
        exit(NewSeqNo);
    end;

    procedure PreviewName(Name: Text): Text
    begin
        exit('Preview' + Name);
    end;

    // The posting step as a test reaches it: take the next number and insert an entry of "LT SQP Entry" with it.
    procedure InsertEntry(Name: Text; CellCode: Code[10]): Integer
    var
        Entry: Record "LT SQP Entry";
    begin
        Entry."Entry No." := GetNextSeqNo(Name, Database::"LT SQP Entry");
        Entry.Cell := CellCode;
        Entry.Insert();
        exit(Entry."Entry No.");
    end;

    // The same for "LT SQP Entry2" and its own sequence.
    procedure InsertEntry2(Name: Text; CellCode: Code[10]): Integer
    var
        Entry2: Record "LT SQP Entry2";
    begin
        Entry2."Entry No." := GetNextSeqNo(Name, Database::"LT SQP Entry2");
        Entry2.Cell := CellCode;
        Entry2.Insert();
        exit(Entry2."Entry No.");
    end;

    // What the last GetNextSeqNo did to the sequences: 'none', 'restart' or 'insert'.
    procedure LastCreate(): Text
    begin
        if LastCreateKind = '' then
            exit('none');
        exit(LastCreateKind);
    end;

    // Called by a cell codeunit's OnRun: makes the sequence when it is missing. Returns 'found' or 'created'.
    procedure Prepare(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit('found');
        NumberSequence.Insert(Name, 1, 1, true);
        if NumberSequence.Next(Name) = 0 then;
        if NumberSequence.Next(Name) = 0 then;
        exit('created');
    end;

    // 'missing', or 'cur=<Current>'.
    procedure State(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit('cur=' + Format(NumberSequence.Current(Name)));
        exit('missing');
    end;

    // 'missing', or what Next returns.
    procedure NextAbs(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit(Format(NumberSequence.Next(Name)));
        exit('missing');
    end;

    procedure CurrentOrZero(Name: Text): BigInteger
    begin
        if NumberSequence.Exists(Name) then
            exit(NumberSequence.Current(Name));
        exit(0);
    end;

    // 'missing', or 'cur=' and the Current value relative to Base ('S', 'S+6', 'S-2').
    procedure Rel(Name: Text; Base: BigInteger): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit('cur=' + Offset(NumberSequence.Current(Name), Base));
    end;

    // 'missing', or what Next returns, relative to Base.
    procedure NextRel(Name: Text; Base: BigInteger): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit(Offset(NumberSequence.Next(Name), Base));
    end;

    procedure Offset(Value: BigInteger; Base: BigInteger): Text
    begin
        if Value = Base then
            exit('S');
        if Value > Base then
            exit('S+' + Format(Value - Base));
        exit('S-' + Format(Base - Value));
    end;

    // The Entry Nos. of "LT SQP Entry", comma-separated, or 'none'.
    procedure Entries(): Text
    var
        Entry: Record "LT SQP Entry";
        Result: Text;
    begin
        if Entry.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Format(Entry."Entry No.");
            until Entry.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    // The Entry Nos. of "LT SQP Entry" relative to Base.
    procedure EntriesRel(Base: BigInteger): Text
    var
        Entry: Record "LT SQP Entry";
        Result: Text;
    begin
        if Entry.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Offset(Entry."Entry No.", Base);
            until Entry.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    // The Entry Nos. of "LT SQP Entry2", comma-separated, or 'none'.
    procedure Entries2(): Text
    var
        Entry2: Record "LT SQP Entry2";
        Result: Text;
    begin
        if Entry2.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Format(Entry2."Entry No.");
            until Entry2.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    local procedure ValidateSeqNo(Name: Text; TableNo: Integer)
    var
        LastEntryNo: Integer;
    begin
        LastEntryNo := GetLastEntryNoFromTable(TableNo, false);
        if GetCurrentSeqNo(Name, TableNo) < LastEntryNo then
            CreateNewTableSequence(Name, TableNo);
    end;

    local procedure GetCurrentSeqNo(Name: Text; TableNo: Integer): Integer
    var
        CurrSeqNo: Integer;
    begin
        if TryGetCurrentNo(Name, CurrSeqNo) then
            exit(CurrSeqNo);
        ClearLastError();
        CreateNewTableSequence(Name, TableNo);
        TryGetCurrentNo(Name, CurrSeqNo);
        exit(CurrSeqNo);
    end;

    [TryFunction]
    local procedure TryGetNextNo(Name: Text; var NewSeqNo: Integer)
    begin
        NewSeqNo := NumberSequence.Next(Name);
    end;

    [TryFunction]
    local procedure TryGetCurrentNo(Name: Text; var CurrSeqNo: Integer)
    begin
        CurrSeqNo := NumberSequence.Current(Name);
    end;

    local procedure CreateNewTableSequence(Name: Text; TableNo: Integer)
    begin
        CreateSequence(Name, GetLastEntryNoFromTable(TableNo, true) + 1);
        CreateSequence(PreviewName(Name), -2000000000);
    end;

    local procedure CreateSequence(SequenceName: Text; StartSeqNo: BigInteger)
    begin
        if NumberSequence.Exists(SequenceName) then begin
            NumberSequence.Restart(SequenceName, StartSeqNo - 1);
            MarkPlain(SequenceName, 'restart', StartSeqNo - 1);
            LastCreateKind := 'restart';
        end else begin
            NumberSequence.Insert(SequenceName, StartSeqNo - 1, 1, true);
            MarkPlain(SequenceName, 'insert', StartSeqNo - 1);
            LastCreateKind := 'insert';
        end;
        if NumberSequence.Next(SequenceName) = 1 then;
    end;

    local procedure GetLastEntryNoFromTable(TableNo: Integer; WithLock: Boolean): BigInteger
    var
        [SecurityFiltering(SecurityFilter::Ignored)]
        RecRef: RecordRef;
        FldRef: FieldRef;
        KeyRef: KeyRef;
        LastEntryNo: BigInteger;
    begin
        RecRef.Open(TableNo);
        if WithLock then
            RecRef.ReadIsolation(IsolationLevel::UpdLock)
        else
            RecRef.ReadIsolation(IsolationLevel::ReadUncommitted);
        KeyRef := RecRef.KeyIndex(1);
        RecRef.SetLoadFields(KeyRef.FieldIndex(KeyRef.FieldCount).Number);
        if RecRef.FindLast() then begin
            FldRef := KeyRef.FieldIndex(KeyRef.FieldCount);
            LastEntryNo := FldRef.Value
        end else
            LastEntryNo := 0;
        exit(LastEntryNo);
    end;

    // Premise check (AL Runner issue 9473): a plain row keyed by the sequence name, written next to the sequence call.
    procedure MarkPlain(Name: Text; Kind: Text[20]; Value: BigInteger)
    var
        Plain: Record "LT SQP Plain";
    begin
        if Plain.Get(CopyStr(Name, 1, 100)) then begin
            Plain.Kind := Kind;
            Plain.Value := Value;
            Plain.Modify();
        end else begin
            Plain.Name := CopyStr(Name, 1, 100);
            Plain.Kind := Kind;
            Plain.Value := Value;
            Plain.Insert();
        end;
    end;

    procedure DeletePlain(Name: Text)
    var
        Plain: Record "LT SQP Plain";
    begin
        Plain.Get(CopyStr(Name, 1, 100));
        Plain.Delete();
    end;

    // The plain row of the sequence name: 'none' or Kind:Value.
    procedure Plain(Name: Text): Text
    var
        Plain: Record "LT SQP Plain";
    begin
        if not Plain.Get(CopyStr(Name, 1, 100)) then
            exit('none');
        exit(Plain.Kind + ':' + Format(Plain.Value));
    end;

    // Remembers the cell's sequence names in "LT SQP Log" for the later reading of "LT SQP Reader".
    procedure Remember(Cell: Text; Name: Text; Name2: Text; WithPreview: Boolean)
    var
        Log: Codeunit "LT SQP Log";
    begin
        Log.Remember(Cell, Name, Name2, WithPreview);
    end;

    // The same for a control cell: the later reading reads only its sequence, no table.
    procedure RememberSeqOnly(Cell: Text; Name: Text)
    var
        Log: Codeunit "LT SQP Log";
    begin
        Log.RememberSeq(Cell, Name, '', false, false);
    end;

    var
        LastCreateKind: Text;
}

// The access kinds of a Microsoft SCM test body besides Record calls on real tables. Values are thrown away; no cell
// asserts a session value.
codeunit 55807 "LT SQP Access"
{
    procedure InsertRow(RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
    begin
        Row."Key" := RowKey;
        Row.Insert();
    end;

    // An entry written without the sequence, as a ledger entry that the sequence has not handed out.
    procedure InsertDirectEntry(EntryNo: Integer; CellCode: Code[10])
    var
        Entry: Record "LT SQP Entry";
    begin
        Entry."Entry No." := EntryNo;
        Entry.Cell := CellCode;
        Entry.Insert();
    end;

    // The keys of "LT SQP Row" in key order, comma-separated, or 'none'.
    procedure Rows(): Text
    var
        Row: Record "LT SQP Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Row."Key";
            until Row.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    // A plain read of "LT SQP Row" (FindFirst), no write.
    procedure ReadRow()
    var
        Row: Record "LT SQP Row";
    begin
        if Row.FindFirst() then;
    end;

    // A locking read of "LT SQP Row" (LockTable, then FindFirst), no write.
    procedure ReadRowLocked()
    var
        Row: Record "LT SQP Row";
    begin
        Row.LockTable();
        if Row.FindFirst() then;
    end;

    // Calls of a temporary Record variable: Insert, FindSet, Modify, DeleteAll.
    procedure TempRecord()
    var
        TempRow: Record "LT SQP Row" temporary;
    begin
        TempRow."Key" := 'TEMP';
        TempRow.Insert();
        if TempRow.FindSet() then begin
            TempRow.Description := 'T';
            TempRow.Modify();
        end;
        TempRow.DeleteAll();
    end;

    // Session builtins.
    procedure Builtins()
    var
        Discard: Text;
    begin
        Discard := CompanyName() + UserId() + Format(GuiAllowed()) + Format(WorkDate()) + Format(CurrentDateTime());
        Discard += Format(GlobalLanguage()) + Format(CurrentClientType()) + Format(UserSecurityId()) + Format(SessionId());
        if Discard = '' then;
    end;

    // A Query open and read over "LT SQP Row".
    procedure QueryRead()
    var
        RowQuery: Query "LT SQP Row Query";
        Discard: Text;
    begin
        RowQuery.Open();
        while RowQuery.Read() do
            Discard += RowQuery.RowKey;
        RowQuery.Close();
        if Discard = '' then;
    end;

    // RecordRef calls the helper does not make (FieldCount, Field, SetRecFilter, GetFilters), no read.
    procedure RecordRefExtra()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Discard: Text;
    begin
        RecRef.Open(Database::"LT SQP Row");
        Discard := Format(RecRef.FieldCount());
        FldRef := RecRef.Field(1);
        FldRef.Value := 'INIT';
        RecRef.SetRecFilter();
        Discard += RecRef.GetFilters();
        RecRef.Close();
        if Discard = '' then;
    end;

    // Page.Run of the card on the INIT row; the test's PageHandler closes it.
    procedure RunPage()
    var
        Row: Record "LT SQP Row";
    begin
        Row."Key" := 'INIT';
        Row.SetRecFilter();
        Page.Run(Page::"LT SQP Row Card", Row);
    end;

    // Report.SaveAs in Xml format into the Blob of a temporary record (the report reads "LT SQP Row").
    procedure ReportXml()
    var
        TempRow: Record "LT SQP Row" temporary;
        OutS: OutStream;
    begin
        TempRow.Data.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT SQP Row Report", '', ReportFormat::Xml, OutS);
    end;

    // The posting preview shape: Codeunit.Run (with a return value) of a codeunit that posts and, by Mode, ends with
    // Error('') (0), ends normally (1) or ends with Error('preview engine error') (2). Returns 'Yes' or 'No' and the last
    // error text.
    procedure RunPreview(Name: Text; Mode: Integer): Text
    var
        Engine: Codeunit "LT SQP Preview";
        Ok: Boolean;
        Result: Text;
    begin
        Engine.SetName(Name);
        Engine.SetMode(Mode);
        Ok := Engine.Run();
        Result := Format(Ok) + ':''' + GetLastErrorText() + '''';
        ClearLastError();
        exit(Result);
    end;

    // The same posting in a plain call that ends with Error(''), for asserterror.
    procedure PreviewInline(Name: Text)
    var
        Seq: Codeunit "LT SQP Seq";
    begin
        InsertRow('PVA');
        if Name <> '' then
            Seq.InsertEntry(Name, 'PVA');
        Error('');
    end;

    procedure DeleteAllRows()
    var
        Row: Record "LT SQP Row";
        Entry: Record "LT SQP Entry";
        Entry2: Record "LT SQP Entry2";
    begin
        Row.DeleteAll();
        Entry.DeleteAll();
        Entry2.DeleteAll();
    end;
}

// The posting preview engine shape: writes a row, takes a number through the helper when a name is set, then by Mode
// Error('') (0, as Gen. Jnl.-Post Preview ends), nothing (1) or Error('preview engine error') (2).
codeunit 55808 "LT SQP Preview"
{
    trigger OnRun()
    var
        Access: Codeunit "LT SQP Access";
        Seq: Codeunit "LT SQP Seq";
    begin
        Access.InsertRow('PV');
        if SequenceName <> '' then
            Seq.InsertEntry(SequenceName, 'PV');
        case EngineMode of
            0:
                Error('');
            2:
                Error('preview engine error');
        end;
    end;

    procedure SetName(Name: Text)
    begin
        SequenceName := Name;
    end;

    procedure SetMode(Mode: Integer)
    begin
        EngineMode := Mode;
    end;

    var
        SequenceName: Text;
        EngineMode: Integer;
}

// Fixtures of the TestPage cells of SqTestPageAfterCommit.al (AL Runner issue 9473): a list page over "LT SQP Row"
// (the card page is "LT SQP Row Card" of SqMixedAccessFixture.al) and a reader of the row descriptions that the
// TestPages set. No SingleInstance codeunit: every cell codeunit asserts its own readings.
page 55809 "LT SQP Row List"
{
    PageType = List;
    SourceTable = "LT SQP Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Key"; Rec."Key") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 55810 "LT SQP TestPage Read"
{
    // The rows of "LT SQP Row" that have a description, as Key:Description in key order, or 'none'.
    procedure Descriptions(): Text
    var
        Row: Record "LT SQP Row";
        Result: Text;
    begin
        Row.SetFilter(Description, '<>%1', '');
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Row."Key" + ':' + Row.Description;
            until Row.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;
}

// Fixtures of the called-Commit cells of SqCalledCommit.al (AL Runner issue 9473): the Commit() that ends the insert's
// transaction runs in a procedure the test calls, not in the test body. Shapes only; no Microsoft code.
// - "LT SQPC Committer": a Commit() in a method of another codeunit, in a local procedure of that codeunit, and in its
//   OnRun (reached by an unguarded Codeunit.Run).
// - "LT SQPC Library": a library-like codeunit whose methods run the posting codeunit with an unguarded Codeunit.Run,
//   by id or through a codeunit variable.
// - "LT SQPC Poster": a posting-like codeunit (TableNo on "LT SQP Row"): Commit(), the helper takes a number and inserts
//   an entry, the row write, Commit() in a local procedure two calls below OnRun, a second row write.
// - "LT SQPC Releaser", "LT SQPC Doc Poster", "LT SQPC Receipt Poster": an insert inside a nested unguarded Run with the
//   Commit() in OnRun; a poster under a guarded Run inside an unguarded Run; a guarded Run with no Commit() inside.
// The record passed to the poster carries the sequence name in Description and the row key in Key; it is not inserted.
// No SingleInstance codeunit: every cell codeunit asserts its own readings.
codeunit 55811 "LT SQPC Committer"
{
    trigger OnRun()
    begin
        CommitInLocal();
    end;

    procedure CommitNow()
    begin
        Commit();
    end;

    // The helper takes a number and inserts an entry, Record insert RowKey, Commit().
    procedure InsertAndCommit(Name: Text; CellCode: Code[10]; RowKey: Code[30])
    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
    begin
        Seq.InsertEntry(Name, CellCode);
        Access.InsertRow(RowKey);
        CommitInLocal();
    end;

    local procedure CommitInLocal()
    begin
        Commit();
    end;
}

codeunit 55812 "LT SQPC Library"
{
    procedure PostById(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Codeunit.Run(Codeunit::"LT SQPC Poster", Row);
    end;

    procedure PostByVariable(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
        Poster: Codeunit "LT SQPC Poster";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Poster.Run(Row);
    end;

    procedure CommitById()
    begin
        Codeunit.Run(Codeunit::"LT SQPC Committer");
    end;

    // Commit(), then the poster with a guarded Codeunit.Run by id; the result is not read further.
    procedure PostGuarded(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Commit();
        if Codeunit.Run(Codeunit::"LT SQPC Poster", Row) then;
    end;

    // Commit(), then the releaser (insert and row write, no Commit()) with a guarded Codeunit.Run by id.
    procedure ReleaseGuarded(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Commit();
        if Codeunit.Run(Codeunit::"LT SQPC Releaser", Row) then;
    end;

    procedure PostDocument(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
        DocPoster: Codeunit "LT SQPC Doc Poster";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        DocPoster.Run(Row);
    end;

    procedure PostReceipt(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQP Row";
        ReceiptPoster: Codeunit "LT SQPC Receipt Poster";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        ReceiptPoster.Run(Row);
    end;
}

codeunit 55813 "LT SQPC Poster"
{
    TableNo = "LT SQP Row";

    trigger OnRun()
    begin
        Code(Rec);
    end;

    var
        SuppressCommit: Boolean;

    local procedure Code(Row: Record "LT SQP Row")
    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
    begin
        if not SuppressCommit then
            Commit();
        Seq.InsertEntry(Row.Description, CopyStr(Row.Description, 6, 2));
        Access.InsertRow(Row."Key");
        Finish();
        Access.InsertRow(CopyStr(Row."Key" + 'X', 1, 30));
    end;

    local procedure Finish()
    begin
        FinishPosting();
    end;

    local procedure FinishPosting()
    begin
        if not SuppressCommit then
            Commit();
    end;
}

// The helper takes a number and inserts an entry, Record insert Key; no Commit().
codeunit 55814 "LT SQPC Releaser"
{
    TableNo = "LT SQP Row";

    trigger OnRun()
    var
        Seq: Codeunit "LT SQP Seq";
        Access: Codeunit "LT SQP Access";
    begin
        Seq.InsertEntry(Rec.Description, CopyStr(Rec.Description, 6, 2));
        Access.InsertRow(Rec."Key");
    end;
}

// A document poster: the releaser with an unguarded Codeunit.Run by id, then Commit() in OnRun itself, row Key + 'X'.
codeunit 55815 "LT SQPC Doc Poster"
{
    TableNo = "LT SQP Row";

    trigger OnRun()
    var
        Access: Codeunit "LT SQP Access";
    begin
        Codeunit.Run(Codeunit::"LT SQPC Releaser", Rec);
        if not SuppressCommit then
            Commit();
        Access.InsertRow(CopyStr(Rec."Key" + 'X', 1, 30));
    end;

    var
        SuppressCommit: Boolean;
}

// A receipt poster: Commit(), "LT SQPC Poster" through a guarded Run of a codeunit variable, row Key + 'Y', Commit().
codeunit 55816 "LT SQPC Receipt Poster"
{
    TableNo = "LT SQP Row";

    trigger OnRun()
    begin
        Code(Rec);
    end;

    var
        SuppressCommit: Boolean;

    local procedure Code(Row: Record "LT SQP Row")
    var
        Poster: Codeunit "LT SQPC Poster";
        Access: Codeunit "LT SQP Access";
    begin
        if not SuppressCommit then
            Commit();
        if Poster.Run(Row) then;
        Access.InsertRow(CopyStr(Row."Key" + 'Y', 1, 30));
        if not SuppressCommit then
            Commit();
    end;
}
