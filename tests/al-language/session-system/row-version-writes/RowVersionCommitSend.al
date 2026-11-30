// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76660 to 76665
// Probe: the SystemRowVersion that plain Inserts of an open transaction get when they are sent, when the test never reads an Insert
// buffer first (AL Runner issues 8993 and 9199). RowVersionReReadShapes.al pins one row sent by a read; RowVersionSendOrder.al pins
// absolute offsets. This file pins only relations (same, greater, less) and differences between row versions of one transaction:
// - OneRow: a plain Insert, another table's Insert and Modify, Commit(), then a re-read (Get, FindFirst, RecordRef FindFirst).
// - ThreeRows: three plain Inserts, each followed by a Modify of a committed counter row (a number series shape), then the send
//   (Commit() or the first Get), then a Get of each row, in insert order 1, 2, 3 or 3, 1, 2.
// - Filters: SetFilter on SystemRowVersion through a Record and through a RecordRef FieldRef after the ThreeRows shape: a range
//   (first - 1)..second read from Gets, and '>Mark' with Mark := LastUsedRowVersion() before the Inserts and no read of any row first.
// - Stamp: a table with a BigInteger SQLTimestamp field: its value after the send against SystemRowVersion and the other table's row.
// - Keyed: SetCurrentKey(SystemRowVersion) on a table with a key on it, rows inserted in the order 3, 1, 2.
// - TwoTables: rows of two tables pending when one Commit() sends them, inserted in either order or interleaved.
// Observation names: x/y is the relation of x to y; x-y is the difference of two row versions (a count of versions handed out between
// them; another session's write can only raise it). Each test runs its body up to four times and passes on the first attempt whose
// observations all match (the pattern of RowVersionSendOrder.al, corpus issue 1063).
// BC versions: 27+

table 76660 "RVC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76661 "RVC Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The committed row that each Insert of the ThreeRows shape modifies, as a number series line.
table 76662 "RVC Counter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Last; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76663 "RVC Stamp Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; BigInteger) { SQLTimestamp = true; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76664 "RVC Keyed Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RV; SystemRowVersion) { }
    }
}

table 76665 "RVC Second"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the Inserts that cell K runs through Codeunit.Run.
codeunit 76668 "RVC Insert Three"
{
    trigger OnRun()
    var
        Row: Record "RVC Row";
        Counter: Record "RVC Counter";
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Row.Init();
            Row.Id := I;
            Row.Insert();
            Counter.Get(1);
            Counter.Last += 1;
            Counter.Modify();
        end;
    end;
}

// local object: the shared steps of the commit send tests.
codeunit 76666 "RVC Steps"
{
    var
        Mark: BigInteger;

    procedure Rel(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    local procedure Diff(Value: BigInteger; Other: BigInteger): Text
    begin
        exit(Format(Value - Other, 0, 9));
    end;

    // Empties every table, inserts the committed counter row, commits, and keeps Mark := LastUsedRowVersion().
    procedure Clean()
    var
        Row: Record "RVC Row";
        Other: Record "RVC Other";
        Counter: Record "RVC Counter";
        StampRow: Record "RVC Stamp Row";
        Keyed: Record "RVC Keyed Row";
        Second: Record "RVC Second";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Counter.DeleteAll();
        StampRow.DeleteAll();
        Keyed.DeleteAll();
        Second.DeleteAll();
        Counter.Id := 1;
        Counter.Insert();
        Commit();
        Mark := LastUsedRowVersion();
    end;

    local procedure NextCode()
    var
        Counter: Record "RVC Counter";
    begin
        Counter.Get(1);
        Counter.Last += 1;
        Counter.Modify();
    end;

    local procedure CounterVersion(): BigInteger
    var
        Counter: Record "RVC Counter";
    begin
        Counter.Get(1);
        exit(Counter.SystemRowVersion);
    end;

    local procedure ReRead(Read: Text): BigInteger
    var
        Rd: Record "RVC Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        case Read of
            'get':
                Rd.Get(1);
            'findfirst':
                Rd.FindFirst();
            'recref':
                begin
                    RecRef.Open(Database::"RVC Row");
                    RecRef.FindFirst();
                    FldRef := RecRef.Field(Rd.FieldNo(SystemRowVersion));
                    exit(FldRef.Value());
                end;
        end;
        exit(Rd.SystemRowVersion);
    end;

    // Cell A: Row 1 inserted, Other 1 inserted and modified, Commit(), re-read of row 1. LastUsedRowVersion() is read right after the
    // Commit; the other row and a later row 2 of "RVC Row" are read after the re-read.
    procedure OneRow(var Observer: Codeunit "Probe Observer"; Read: Text)
    var
        Row: Record "RVC Row";
        Later: Record "RVC Row";
        Other: Record "RVC Other";
        Other2: Record "RVC Other";
        AfterCommit: BigInteger;
        Value: BigInteger;
    begin
        Clean();
        Row.Id := 1;
        Row.Insert();
        Other.Id := 1;
        Other.Insert();
        Other.Name := 'changed';
        Other.Modify();
        Commit();
        AfterCommit := LastUsedRowVersion();
        Value := ReRead(Read);
        Other2.Get(1);
        Later.Id := 2;
        Later.Insert();
        Later.Get(2);
        Observer.Observe('read/0', Rel(Value, 0));
        Observer.Observe('read/mark', Rel(Value, Mark));
        Observer.Observe('read/other', Rel(Value, Other2.SystemRowVersion));
        Observer.Observe('read-other', Diff(Value, Other2.SystemRowVersion));
        Observer.Observe('read/later', Rel(Value, Later.SystemRowVersion));
        Observer.Observe('later-read', Diff(Later.SystemRowVersion, Value));
        Observer.Observe('aftercommit/read', Rel(AfterCommit, Value));
        Observer.Observe('aftercommit-read', Diff(AfterCommit, Value));
    end;

    local procedure InsertRow(var Row: Record "RVC Row"; Id: Integer)
    begin
        Row.Init();
        Row.Id := Id;
        Row.Insert();
        NextCode();
    end;

    local procedure IdAt(Order: Text; Position: Integer): Integer
    var
        Id: Integer;
    begin
        Evaluate(Id, CopyStr(Order, Position, 1));
        exit(Id);
    end;

    // Cells B and C: three plain Inserts in Order (ids, for example '123' or '312'), each followed by a Modify of the counter row; the
    // send is Commit() (DoCommit) or the first Get. first, second and third are the rows in insert order, read by Gets in that order.
    procedure ThreeRows(var Observer: Codeunit "Probe Observer"; DoCommit: Boolean; Order: Text)
    var
        I1: Record "RVC Row";
        I2: Record "RVC Row";
        I3: Record "RVC Row";
        G: Record "RVC Row";
        NextRow: Record "RVC Row";
        First: BigInteger;
        Second: BigInteger;
        Third: BigInteger;
        CounterRv: BigInteger;
        BeforeGets: BigInteger;
        AfterGets: BigInteger;
    begin
        Clean();
        InsertRow(I1, IdAt(Order, 1));
        InsertRow(I2, IdAt(Order, 2));
        InsertRow(I3, IdAt(Order, 3));
        if DoCommit then
            Commit();
        BeforeGets := LastUsedRowVersion();
        G.Get(IdAt(Order, 1));
        First := G.SystemRowVersion;
        G.Get(IdAt(Order, 2));
        Second := G.SystemRowVersion;
        G.Get(IdAt(Order, 3));
        Third := G.SystemRowVersion;
        AfterGets := LastUsedRowVersion();
        CounterRv := CounterVersion();
        NextRow.Id := 9;
        NextRow.Insert();
        NextRow.Get(9);
        Observer.Observe('first/mark', Rel(First, Mark));
        Observer.Observe('first/counter', Rel(First, CounterRv));
        Observer.Observe('first-counter', Diff(First, CounterRv));
        Observer.Observe('second/first', Rel(Second, First));
        Observer.Observe('second-first', Diff(Second, First));
        Observer.Observe('third/second', Rel(Third, Second));
        Observer.Observe('third-second', Diff(Third, Second));
        Observer.Observe('beforegets/third', Rel(BeforeGets, Third));
        Observer.Observe('beforegets-third', Diff(BeforeGets, Third));
        Observer.Observe('aftergets/third', Rel(AfterGets, Third));
        Observer.Observe('aftergets-third', Diff(AfterGets, Third));
        Observer.Observe('next/third', Rel(NextRow.SystemRowVersion, Third));
        Observer.Observe('next-third', Diff(NextRow.SystemRowVersion, Third));
        // The Insert buffers, read last (a buffer read can hand out a row version).
        Observer.Observe('buffer1/first', Rel(I1.SystemRowVersion, First));
        Observer.Observe('buffer2/second', Rel(I2.SystemRowVersion, Second));
        Observer.Observe('buffer3/third', Rel(I3.SystemRowVersion, Third));
        Observer.Observe('buffer1/third', Rel(I1.SystemRowVersion, Third));
        Observer.Observe('buffer2/third', Rel(I2.SystemRowVersion, Third));
    end;

    local procedure IdsOf(var Row: Record "RVC Row"): Text
    var
        Ids: Text;
    begin
        if Row.FindSet() then
            repeat
                Ids += Format(Row.Id) + ',';
            until Row.Next() = 0;
        exit(Ids);
    end;

    local procedure IdsOfRef(var RecRef: RecordRef): Text
    var
        Ids: Text;
    begin
        if RecRef.FindSet() then
            repeat
                Ids += Format(RecRef.Field(1).Value()) + ',';
            until RecRef.Next() = 0;
        exit(Ids);
    end;

    // Cell D: the ThreeRows shape in order 1, 2, 3, sent by Commit() (DoCommit) or not sent before the filter. With Gets, rows 1 and 2
    // are read by Get and the range filter (first - 1)..second is applied; then the filter '>Mark' (Mark taken before the Inserts).
    // Without Gets no row is read before the filter. Via 'record' or 'recref' (FieldRef.SetFilter on SystemRowVersion).
    procedure Filters(var Observer: Codeunit "Probe Observer"; DoCommit: Boolean; Gets: Boolean; Via: Text)
    var
        I1: Record "RVC Row";
        I2: Record "RVC Row";
        I3: Record "RVC Row";
        G: Record "RVC Row";
        F: Record "RVC Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        First: BigInteger;
        Second: BigInteger;
    begin
        Clean();
        InsertRow(I1, 1);
        InsertRow(I2, 2);
        InsertRow(I3, 3);
        if DoCommit then
            Commit();
        if Gets then begin
            G.Get(1);
            First := G.SystemRowVersion;
            G.Get(2);
            Second := G.SystemRowVersion;
        end;
        if Via = 'record' then begin
            if Gets then begin
                F.SetFilter(SystemRowVersion, '%1..%2', First - 1, Second);
                Observer.Observe('range/isempty', Format(F.IsEmpty()));
                Observer.Observe('range/count', Format(F.Count()));
                Observer.Observe('range/ids', IdsOf(F));
            end;
            F.SetFilter(SystemRowVersion, '>%1', Mark);
            Observer.Observe('mark/isempty', Format(F.IsEmpty()));
            Observer.Observe('mark/count', Format(F.Count()));
            Observer.Observe('mark/ids', IdsOf(F));
        end else begin
            RecRef.Open(Database::"RVC Row");
            FldRef := RecRef.Field(F.FieldNo(SystemRowVersion));
            if Gets then begin
                FldRef.SetFilter('%1..%2', First - 1, Second);
                Observer.Observe('range/isempty', Format(RecRef.IsEmpty()));
                Observer.Observe('range/count', Format(RecRef.Count()));
                Observer.Observe('range/ids', IdsOfRef(RecRef));
            end;
            FldRef.SetFilter('>%1', Mark);
            Observer.Observe('mark/isempty', Format(RecRef.IsEmpty()));
            Observer.Observe('mark/count', Format(RecRef.Count()));
            Observer.Observe('mark/ids', IdsOfRef(RecRef));
            RecRef.Close();
        end;
    end;

    // Cell E: Rows rows of "RVC Stamp Row" (a counter Modify after each), Other 1 inserted and modified, the send (Send 'commit': Commit();
    // 'modifyown': a Modify of the last inserted row through its Insert buffer; 'read': the re-read itself), then a re-read of each row through Get or RecordRef.
    procedure Stamp(var Observer: Codeunit "Probe Observer"; Send: Text; Rows: Integer; Read: Text)
    var
        S: Record "RVC Stamp Row";
        Other: Record "RVC Other";
        Other2: Record "RVC Other";
        RecRef: RecordRef;
        I: Integer;
        Stamps: array[2] of BigInteger;
        Versions: array[2] of BigInteger;
    begin
        Clean();
        for I := 1 to Rows do begin
            S.Init();
            S.Id := I;
            S.Insert();
            NextCode();
        end;
        Other.Id := 1;
        Other.Insert();
        Other.Name := 'changed';
        Other.Modify();
        case Send of
            'commit':
                Commit();
            'modifyown':
                begin
                    S.Name := 'changed';
                    S.Modify();
                end;
        end;
        for I := 1 to Rows do
            if Read = 'get' then begin
                S.Get(I);
                Stamps[I] := S.Stamp;
                Versions[I] := S.SystemRowVersion;
            end else begin
                RecRef.Open(Database::"RVC Stamp Row");
                RecRef.Field(1).SetRange(I);
                RecRef.FindFirst();
                Stamps[I] := RecRef.Field(S.FieldNo(Stamp)).Value();
                Versions[I] := RecRef.Field(S.FieldNo(SystemRowVersion)).Value();
                RecRef.Close();
            end;
        Other2.Get(1);
        Observer.Observe('stamp1/0', Rel(Stamps[1], 0));
        Observer.Observe('stamp1/rowversion1', Rel(Stamps[1], Versions[1]));
        Observer.Observe('stamp1/other', Rel(Stamps[1], Other2.SystemRowVersion));
        Observer.Observe('stamp1-other', Diff(Stamps[1], Other2.SystemRowVersion));
        if Rows > 1 then begin
            Observer.Observe('stamp2/rowversion2', Rel(Stamps[2], Versions[2]));
            Observer.Observe('stamp2/stamp1', Rel(Stamps[2], Stamps[1]));
            Observer.Observe('stamp2-stamp1', Diff(Stamps[2], Stamps[1]));
        end;
    end;

    // Cell F: rows 3, 1, 2 of "RVC Keyed Row" inserted in that order (a counter Modify after each), the send (Commit() or nothing),
    // optional Gets of each row, then SetCurrentKey(SystemRowVersion) FindFirst, FindLast and the FindSet order.
    procedure Keyed(var Observer: Codeunit "Probe Observer"; DoCommit: Boolean; Gets: Boolean)
    var
        K: Record "RVC Keyed Row";
        G: Record "RVC Keyed Row";
        Ids: Text;
        I: Integer;
    begin
        Clean();
        for I := 1 to 3 do begin
            K.Init();
            case I of
                1:
                    K.Id := 3;
                2:
                    K.Id := 1;
                3:
                    K.Id := 2;
            end;
            K.Insert();
            NextCode();
        end;
        if DoCommit then
            Commit();
        if Gets then begin
            G.Get(1);
            G.Get(2);
            G.Get(3);
        end;
        Clear(K);
        K.SetCurrentKey(SystemRowVersion);
        K.FindFirst();
        Observer.Observe('findfirst/id', Format(K.Id));
        K.FindLast();
        Observer.Observe('findlast/id', Format(K.Id));
        if K.FindSet() then
            repeat
                Ids += Format(K.Id) + ',';
            until K.Next() = 0;
        Observer.Observe('order', Ids);
    end;

    // Cell G: rows of "RVC Row" and "RVC Second" pending together, a counter Modify, Commit(), then Gets in ReadOrder.
    // Shape 'rowfirst': Row 1, Second 1. 'secondfirst': Second 1, Row 1. 'interleaved': Row 1, Second 1, Row 2.
    procedure TwoTables(var Observer: Codeunit "Probe Observer"; Shape: Text; ReadRowFirst: Boolean)
    var
        Row: Record "RVC Row";
        Second: Record "RVC Second";
        R1: BigInteger;
        R2: BigInteger;
        S1: BigInteger;
        CounterRv: BigInteger;
    begin
        Clean();
        if Shape = 'secondfirst' then begin
            Second.Id := 1;
            Second.Insert();
            Row.Id := 1;
            Row.Insert();
        end else begin
            Row.Id := 1;
            Row.Insert();
            Second.Id := 1;
            Second.Insert();
            if Shape = 'interleaved' then begin
                Row.Id := 2;
                Row.Insert();
            end;
        end;
        NextCode();
        Commit();
        Clear(Row);
        Clear(Second);
        if ReadRowFirst then begin
            Row.Get(1);
            R1 := Row.SystemRowVersion;
            Second.Get(1);
            S1 := Second.SystemRowVersion;
        end else begin
            Second.Get(1);
            S1 := Second.SystemRowVersion;
            Row.Get(1);
            R1 := Row.SystemRowVersion;
        end;
        CounterRv := CounterVersion();
        Observer.Observe('row1/second1', Rel(R1, S1));
        Observer.Observe('row1-second1', Diff(R1, S1));
        Observer.Observe('row1/counter', Rel(R1, CounterRv));
        Observer.Observe('second1/counter', Rel(S1, CounterRv));
        if Shape = 'interleaved' then begin
            Row.Get(2);
            R2 := Row.SystemRowVersion;
            Observer.Observe('row2/row1', Rel(R2, R1));
            Observer.Observe('row2-row1', Diff(R2, R1));
            Observer.Observe('row2/second1', Rel(R2, S1));
            Observer.Observe('row2-second1', Diff(R2, S1));
        end;
    end;

    // Cells H to J (send shapes of AL Runner issue 8993's remaining tests): rows 1, 2, 3 inserted in that order, a counter Modify after
    // each; then Pre (an unmeasured read of the table before the send: 'none', 'count', 'isempty', 'findset' without reading
    // SystemRowVersion, 'findsetrv' reading it for each row), then one more counter Modify (the marker), then Send ('commit': Commit();
    // 'modifyown': a Modify of row 1 through its Insert buffer; 'modifycommitted': a Modify of committed row 50 of the same table, read
    // before the Inserts), then a Get of each row. counter is the marker's version.
    procedure SendShape(var Observer: Codeunit "Probe Observer"; Pre: Text; Send: Text)
    var
        I1: Record "RVC Row";
        I2: Record "RVC Row";
        I3: Record "RVC Row";
        Seed: Record "RVC Row";
        G: Record "RVC Row";
        F: Record "RVC Row";
        R: array[3] of BigInteger;
        FromFindSet: array[3] of BigInteger;
        CounterRv: BigInteger;
        AfterSend: BigInteger;
        I: Integer;
    begin
        Clean();
        Seed.Id := 50;
        Seed.Insert();
        Commit();
        Seed.Get(50);
        InsertRow(I1, 1);
        InsertRow(I2, 2);
        InsertRow(I3, 3);
        F.SetRange(Id, 1, 3);
        case Pre of
            'count':
                Observer.Observe('pre/count', Format(F.Count()));
            'isempty':
                Observer.Observe('pre/isempty', Format(F.IsEmpty()));
            'findset':
                begin
                    F.FindSet();
                    repeat
                        I += 1;
                    until F.Next() = 0;
                    Observer.Observe('pre/rows', Format(I));
                end;
            'findsetrv':
                begin
                    F.FindSet();
                    repeat
                        FromFindSet[F.Id] := F.SystemRowVersion;
                    until F.Next() = 0;
                end;
        end;
        NextCode();
        case Send of
            'commit':
                Commit();
            'modifyown':
                begin
                    I1.Name := 'changed';
                    I1.Modify();
                end;
            'modifycommitted':
                begin
                    Seed.Name := 'changed';
                    Seed.Modify();
                end;
        end;
        AfterSend := LastUsedRowVersion();
        for I := 1 to 3 do begin
            G.Get(I);
            R[I] := G.SystemRowVersion;
        end;
        CounterRv := CounterVersion();
        Observer.Observe('row1/counter', Rel(R[1], CounterRv));
        Observer.Observe('row1-counter', Diff(R[1], CounterRv));
        Observer.Observe('row2/counter', Rel(R[2], CounterRv));
        Observer.Observe('row2-counter', Diff(R[2], CounterRv));
        Observer.Observe('row3/counter', Rel(R[3], CounterRv));
        Observer.Observe('row3-counter', Diff(R[3], CounterRv));
        Observer.Observe('row2/row1', Rel(R[2], R[1]));
        Observer.Observe('row2-row1', Diff(R[2], R[1]));
        Observer.Observe('row3/row2', Rel(R[3], R[2]));
        Observer.Observe('row3-row2', Diff(R[3], R[2]));
        Observer.Observe('aftersend/row3', Rel(AfterSend, R[3]));
        Observer.Observe('aftersend-row3', Diff(AfterSend, R[3]));
        if Send = 'modifycommitted' then begin
            G.Get(50);
            Observer.Observe('seed/row3', Rel(G.SystemRowVersion, R[3]));
            Observer.Observe('seed-row3', Diff(G.SystemRowVersion, R[3]));
        end;
        if Pre = 'findsetrv' then
            for I := 1 to 3 do begin
                Observer.Observe(StrSubstNo('findset%1/0', I), Rel(FromFindSet[I], 0));
                Observer.Observe(StrSubstNo('findset%1/row%1', I), Rel(FromFindSet[I], R[I]));
                Observer.Observe(StrSubstNo('findset%1/counter', I), Rel(FromFindSet[I], CounterRv));
            end;
    end;

    // Cell K: the Inserts of "RVC Insert Three" (rows 1, 2, 3, a counter Modify after each) run by Codeunit.Run; Checked: the return
    // value is used (the run commits at its end), else a plain Codeunit.Run. Then one more counter Modify (the marker), then a Get of
    // each row. counter is the marker's version.
    procedure RunShape(var Observer: Codeunit "Probe Observer"; Checked: Boolean)
    var
        G: Record "RVC Row";
        R: array[3] of BigInteger;
        CounterRv: BigInteger;
        AfterRun: BigInteger;
        I: Integer;
    begin
        Clean();
        if Checked then
            Observer.Observe('run', Format(Codeunit.Run(Codeunit::"RVC Insert Three")))
        else
            Codeunit.Run(Codeunit::"RVC Insert Three");
        AfterRun := LastUsedRowVersion();
        NextCode();
        for I := 1 to 3 do begin
            G.Get(I);
            R[I] := G.SystemRowVersion;
        end;
        CounterRv := CounterVersion();
        Observer.Observe('row1/counter', Rel(R[1], CounterRv));
        Observer.Observe('row1-counter', Diff(R[1], CounterRv));
        Observer.Observe('row2-row1', Diff(R[2], R[1]));
        Observer.Observe('row3-row2', Diff(R[3], R[2]));
        Observer.Observe('afterrun/row3', Rel(AfterRun, R[3]));
        Observer.Observe('afterrun-row3', Diff(AfterRun, R[3]));
    end;

    // The first test of "RVC Test Boundary": rows 1, 2, 3 (a counter Modify after each), then one more counter Modify (the marker).
    // No read of "RVC Row" and no Commit(): the end of the test is the send.
    procedure InsertThreeThenMarker()
    var
        I1: Record "RVC Row";
        I2: Record "RVC Row";
        I3: Record "RVC Row";
    begin
        Clean();
        InsertRow(I1, 1);
        InsertRow(I2, 2);
        InsertRow(I3, 3);
        NextCode();
    end;

    // The second test of "RVC Test Boundary": reads what the first test left.
    procedure ReadAfterTestBoundary(var Observer: Codeunit "Probe Observer")
    var
        G: Record "RVC Row";
        R: array[3] of BigInteger;
        CounterRv: BigInteger;
        I: Integer;
        Found: Text;
    begin
        for I := 1 to 3 do
            if G.Get(I) then begin
                R[I] := G.SystemRowVersion;
                Found += Format(I) + ',';
            end;
        Observer.Observe('found', Found);
        CounterRv := CounterVersion();
        Observer.Observe('row1/counter', Rel(R[1], CounterRv));
        Observer.Observe('row2/row1', Rel(R[2], R[1]));
        Observer.Observe('row3/row2', Rel(R[3], R[2]));
        Clean();
    end;
}

codeunit 76667 "RVC Commit Send"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_OneRow_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.OneRow(Observer, 'get');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_OneRow_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.OneRow(Observer, 'findfirst');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_OneRow_RecRefFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.OneRow(Observer, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure GetSend_ThreeRows_InOrder()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.ThreeRows(Observer, false, '123');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure GetSend_ThreeRows_Shuffled()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.ThreeRows(Observer, false, '312');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_InOrder()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.ThreeRows(Observer, true, '123');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_Shuffled()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.ThreeRows(Observer, true, '312');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Filter_RecordRangeAfterGets()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Filters(Observer, true, true, 'record');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Filter_RecRefRangeAfterGets()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Filters(Observer, true, true, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Filter_RecordMarkNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Filters(Observer, true, false, 'record');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Filter_RecRefMarkNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Filters(Observer, true, false, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure NoSend_Filter_RecordMarkNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Filters(Observer, false, false, 'record');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure NoSend_Filter_RecRefMarkNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Filters(Observer, false, false, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Stamp_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'commit', 1, 'get');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Stamp_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'commit', 1, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure GetSend_Stamp_Get()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'read', 1, 'get');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Stamp_TwoRowsGet()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'commit', 2, 'get');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Stamp_TwoRowsRecRef()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'commit', 2, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure GetSend_Keyed_RowVersionOrder()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Keyed(Observer, false, true);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Keyed_RowVersionOrderNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Keyed(Observer, true, false);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_Keyed_RowVersionOrderAfterGets()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Keyed(Observer, true, true);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure NoSend_Keyed_RowVersionOrderNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Keyed(Observer, false, false);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_TwoTables_RowFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.TwoTables(Observer, 'rowfirst', true);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_TwoTables_RowFirstReadSecondFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.TwoTables(Observer, 'rowfirst', false);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_TwoTables_SecondFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.TwoTables(Observer, 'secondfirst', true);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_TwoTables_Interleaved()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.TwoTables(Observer, 'interleaved', true);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ModifyOwnSend_Stamp_TwoRowsGet()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'modifyown', 2, 'get');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ModifyOwnSend_Stamp_TwoRowsRecRef()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.Stamp(Observer, 'modifyown', 2, 'recref');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ModifyOwnSend_ThreeRows_NoPreRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'none', 'modifyown');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ModifyCommittedSend_ThreeRows_NoPreRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'none', 'modifycommitted');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_NoPreRead()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'none', 'commit');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_CountFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'count', 'commit');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_IsEmptyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'isempty', 'commit');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_FindSetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'findset', 'commit');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CommitSend_ThreeRows_FindSetRowVersionFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'findsetrv', 'commit');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ModifyOwnSend_ThreeRows_CountFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'count', 'modifyown');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ModifyOwnSend_ThreeRows_FindSetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.SendShape(Observer, 'findset', 'modifyown');
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRunSend_ThreeRows_Checked()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.RunShape(Observer, true);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRunSend_ThreeRows_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.RunShape(Observer, false);
            Observer.Finish();
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;
}

// Cell L: the end of a test as the send. The test runner commits each test's writes at its end (rows persist between the tests of
// one codeunit), so the first test leaves rows 1, 2, 3 unsent and uncommitted until it ends, and the second test reads them. The
// tests run in declaration order. Relations only, no retry: the values come from the first test.
codeunit 76669 "RVC Test Boundary"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TestBoundarySend_1_InsertThree()
    var
        Steps: Codeunit "RVC Steps";
    begin
        Steps.InsertThreeThenMarker();
    end;

    [Test]
    procedure TestBoundarySend_2_ReadThree()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
    begin
        Steps.ReadAfterTestBoundary(Observer);
        Observer.Finish();
    end;
}
