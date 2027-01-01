// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 55411-55417
// local object: the narrow table, a second table, and tables whose OnInsert or insert subscriber writes need their own objects; ids and
//   names were free on master (check-object-ids.py).
// Probe: written against local BC 28.5 (standalone app), two runs. AL Runner pull request 10945. Extends RowVersionInsertBuffer.al
//   (buffer sizes and senders, one variable): which SystemRowVersion the waiting rows get, and what every variable reads afterwards.
// Every value is an offset from Database.LastUsedRowVersion() at the start of the test ('zero' = SystemRowVersion 0, the row waits);
//   the maximum 9223372036854775807 in the KeyAssigned_Waiting_* tests is the raw value.
//   lur* = Database.LastUsedRowVersion(); v* / own* = SystemRowVersion read from the inserting variable; g* = from a fresh Get.
// Facts:
// - Each table has one waiting queue. Every Insert adds to it in statement order: all Record variables and RecordRefs, rows written by an
//   OnInsert body (before the triggering row) and by an OnAfterInsert subscriber (after it).
// - A send gives the queued rows consecutive versions in queue order. The queue is sent when it is full (5 rows on this table), on a read
//   of the table, on Commit, and on a read of SystemRowVersion (also RecordRef Field(0)) of a row that still waits.
// - After a send every variable and RecordRef of a row in that batch reads the batch's last version (for a key assigned while the
//   row waited, see KeyAssigned_* below). A fresh Get reads the row's own one.
// - Another table's queue is not touched. Committed rows keep their version.
// - KeyAssigned_* (narrow table, two or five rows): assigning the key field of a variable whose row waits sends nothing. After a later send by
//   another variable's read, a Get or a full buffer, that variable reads 9223372036854775807 (BigInteger maximum). Assigned after the send,
//   it keeps the batch's last version. A version read of the assigned
//   variable itself, while the rows still wait, sends them and reads the maximum as well. The other
//   variable and Get read the same as without the assignment.
// Left out: four waiting rows behind a Modify of a committed row of the same table, then a read of the inserting variable. The four rows
//   took five versions and the place of the extra one differed between the two runs.
// Version differences: none measured (27 and 29 are proven by the CI of the pull request).
// BC versions: 27+

table 55415 "RowVer Buffer Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 55411 "RowVer Buffer Other Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 55412 "RowVer OnInsert Other Writer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Other: Record "RowVer Buffer Other Row";
    begin
        Other.Init();
        Other.Id := Id + 100;
        Other.Insert();
    end;
}

table 55413 "RowVer OnInsert Self Writer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Self: Record "RowVer OnInsert Self Writer";
    begin
        Self.Init();
        Self.Id := Id + 100;
        Self.Insert();
    end;
}

table 55414 "RowVer Subscribed Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 55416 "RowVer Buffer Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"RowVer Subscribed Row", OnAfterInsertEvent, '', false, false)]
    local procedure Inserted(var Rec: Record "RowVer Subscribed Row"; RunTrigger: Boolean)
    var
        Other: Record "RowVer Buffer Other Row";
    begin
        if Rec.IsTemporary() then
            exit;
        Other.Init();
        Other.Id := Rec.Id + 200;
        Other.Insert();
    end;
}

codeunit 55415 "RowVer Buffer Steps"
{
    var
        Mark0: BigInteger;

    procedure Clean()
    var
        N: Record "RowVer Buffer Row";
        O: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
    begin
        N.DeleteAll();
        O.DeleteAll();
        TrO.DeleteAll();
        TrS.DeleteAll();
        Sb.DeleteAll();
        Commit();
    end;

    procedure Start()
    begin
        Mark0 := Database.LastUsedRowVersion();
    end;

    procedure Off(V: BigInteger): Text
    begin
        if V = 0 then
            exit('zero');
        exit(Format(V - Mark0));
    end;

    procedure Lur(): Text
    begin
        exit(Off(Database.LastUsedRowVersion()));
    end;

    procedure RefOff(var Ref: RecordRef): Text
    var
        V: BigInteger;
    begin
        V := Ref.Field(0).Value();
        exit(Off(V));
    end;

    procedure RefInsert(var Ref: RecordRef; Id: Integer)
    begin
        Clear(Ref);
        Ref.Open(Database::"RowVer Buffer Row");
        Ref.Init();
        Ref.Field(1).Value := Id;
        Ref.Insert();
    end;
}

codeunit 55417 "RowVer Buffer Waiting Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure FiveInserts_NothingAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_NothingAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_NothingAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_NothingAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g5', '5');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own_again', '5');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_NothingAhead_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_NothingAhead_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_NothingAhead_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_NothingAhead_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('own', '4');
        Observer.Expect('lur_own', '4');
        Observer.Expect('g1', '1');
        Observer.Expect('g4', '4');
        Observer.Expect('lur_get', '4');
        Observer.Expect('own_again', '4');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_NothingAhead_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_NothingAhead_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_NothingAhead_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_NothingAhead_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('g1', '1');
        Observer.Expect('lur_get', '4');
        Observer.Expect('own', '4');
        Observer.Expect('g4', '4');
        Observer.Expect('lur_own', '4');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_OtherTableSentAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_OtherTableSentAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_OtherTableSentAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_OtherTableSentAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        O2.Get(1);
        Observer.Observe('other', S.Off(O2.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('lur5', '6');
        Observer.Expect('own', '6');
        Observer.Expect('lur_own', '6');
        Observer.Expect('g1', '2');
        Observer.Expect('g5', '6');
        Observer.Expect('lur_get', '6');
        Observer.Expect('own_again', '6');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableSentAhead_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableSentAhead_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableSentAhead_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableSentAhead_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        O2.Get(1);
        Observer.Observe('other', S.Off(O2.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '2');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own_again', '5');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableSentAhead_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableSentAhead_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableSentAhead_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableSentAhead_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        O2.Get(1);
        Observer.Observe('other', S.Off(O2.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('g1', '2');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own', '5');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_OtherTableReadByInserterAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_OtherTableReadByInserterAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_OtherTableReadByInserterAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_OtherTableReadByInserterAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('other', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('lur5', '6');
        Observer.Expect('own', '6');
        Observer.Expect('lur_own', '6');
        Observer.Expect('g1', '2');
        Observer.Expect('g5', '6');
        Observer.Expect('lur_get', '6');
        Observer.Expect('own_again', '6');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableReadByInserterAhead_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableReadByInserterAhead_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableReadByInserterAhead_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableReadByInserterAhead_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('other', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '2');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own_again', '5');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableReadByInserterAhead_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableReadByInserterAhead_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableReadByInserterAhead_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableReadByInserterAhead_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('other', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('g1', '2');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own', '5');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_OtherTableWaitingAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_OtherTableWaitingAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_OtherTableWaitingAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_OtherTableWaitingAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('other_own', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_get', S.Off(GO.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1_after', S.Off(G.SystemRowVersion));
        Observer.Expect('lur_other', '0');
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g5', '5');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own_again', '5');
        Observer.Expect('other_own', '6');
        Observer.Expect('lur_other_own', '6');
        Observer.Expect('other_get', '6');
        Observer.Expect('g1_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableWaitingAhead_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableWaitingAhead_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableWaitingAhead_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableWaitingAhead_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('other_own', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_get', S.Off(GO.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1_after', S.Off(G.SystemRowVersion));
        Observer.Expect('lur_other', '0');
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('own', '4');
        Observer.Expect('lur_own', '4');
        Observer.Expect('g1', '1');
        Observer.Expect('g4', '4');
        Observer.Expect('lur_get', '4');
        Observer.Expect('own_again', '4');
        Observer.Expect('other_own', '5');
        Observer.Expect('lur_other_own', '5');
        Observer.Expect('other_get', '5');
        Observer.Expect('g1_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableWaitingAhead_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableWaitingAhead_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableWaitingAhead_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableWaitingAhead_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        Observer.Observe('other_own', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_get', S.Off(GO.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1_after', S.Off(G.SystemRowVersion));
        Observer.Expect('lur_other', '0');
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('g1', '1');
        Observer.Expect('lur_get', '4');
        Observer.Expect('own', '4');
        Observer.Expect('g4', '4');
        Observer.Expect('lur_own', '4');
        Observer.Expect('other_own', '5');
        Observer.Expect('lur_other_own', '5');
        Observer.Expect('other_get', '5');
        Observer.Expect('g1_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_OtherTableModifiedAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_OtherTableModifiedAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_OtherTableModifiedAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_OtherTableModifiedAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Commit();
        S.Start();
        O2.Get(1);
        O2.Info := 'm';
        O2.Modify();
        Observer.Observe('other', S.Off(O2.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('lur5', '6');
        Observer.Expect('own', '6');
        Observer.Expect('lur_own', '6');
        Observer.Expect('g1', '2');
        Observer.Expect('g5', '6');
        Observer.Expect('lur_get', '6');
        Observer.Expect('own_again', '6');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableModifiedAhead_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableModifiedAhead_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableModifiedAhead_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableModifiedAhead_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Commit();
        S.Start();
        O2.Get(1);
        O2.Info := 'm';
        O2.Modify();
        Observer.Observe('other', S.Off(O2.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '2');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own_again', '5');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_OtherTableModifiedAhead_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_OtherTableModifiedAhead_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_OtherTableModifiedAhead_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_OtherTableModifiedAhead_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Commit();
        S.Start();
        O2.Get(1);
        O2.Info := 'm';
        O2.Modify();
        Observer.Observe('other', S.Off(O2.SystemRowVersion));
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_after', S.Off(GO.SystemRowVersion));
        Observer.Expect('other', '1');
        Observer.Expect('lur_other', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('g1', '2');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own', '5');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('other_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_SameTableModifiedAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_SameTableModifiedAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_SameTableModifiedAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_SameTableModifiedAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        Held.Init();
        Held.Id := 9;
        Held.Insert();
        Commit();
        S.Start();
        Held.Get(9);
        Held.Info := 'm';
        Held.Modify();
        Observer.Observe('held', S.Off(Held.SystemRowVersion));
        Observer.Observe('lur_held', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        G.Get(9);
        Observer.Observe('held_after', S.Off(G.SystemRowVersion));
        Observer.Expect('held', '1');
        Observer.Expect('lur_held', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('lur5', '6');
        Observer.Expect('own', '6');
        Observer.Expect('lur_own', '6');
        Observer.Expect('g1', '2');
        Observer.Expect('g5', '6');
        Observer.Expect('lur_get', '6');
        Observer.Expect('own_again', '6');
        Observer.Expect('held_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FourInserts_SameTableModifiedAhead_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourInserts_SameTableModifiedAhead_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourInserts_SameTableModifiedAhead_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourInserts_SameTableModifiedAhead_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        Held.Init();
        Held.Id := 9;
        Held.Insert();
        Commit();
        S.Start();
        Held.Get(9);
        Held.Info := 'm';
        Held.Modify();
        Observer.Observe('held', S.Off(Held.SystemRowVersion));
        Observer.Observe('lur_held', S.Lur());
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(9);
        Observer.Observe('held_after', S.Off(G.SystemRowVersion));
        Observer.Expect('held', '1');
        Observer.Expect('lur_held', '1');
        Observer.Expect('lur1', '1');
        Observer.Expect('lur2', '1');
        Observer.Expect('lur3', '1');
        Observer.Expect('lur4', '1');
        Observer.Expect('g1', '2');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own', '5');
        Observer.Expect('g4', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('held_after', '1');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_OtherTableWaitingBetween()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_OtherTableWaitingBetween_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_OtherTableWaitingBetween_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_OtherTableWaitingBetween_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('lur_other', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('other_own', S.Off(O1.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_get', S.Off(GO.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1_after', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur_other', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g5', '5');
        Observer.Expect('lur_get', '5');
        Observer.Expect('own_again', '5');
        Observer.Expect('other_own', '6');
        Observer.Expect('other_get', '6');
        Observer.Expect('g1_after', '1');
        S.Clean();
    end;

    [Test]
    procedure SixInserts_NothingAhead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SixInserts_NothingAhead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        SixInserts_NothingAhead_Body(Observer);
        Observer.Verify();
    end;

    local procedure SixInserts_NothingAhead_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        N1.Init();
        N1.Id := 6;
        N1.Insert();
        Observer.Observe('lur6', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(6);
        Observer.Observe('g6', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('lur6', '5');
        Observer.Expect('own', '6');
        Observer.Expect('lur_own', '6');
        Observer.Expect('g1', '1');
        Observer.Expect('g6', '6');
        Observer.Expect('lur_get', '6');
        Observer.Expect('own_again', '6');
        Observer.Expect('g5', '5');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_ThenOtherTableCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_ThenOtherTableCommittedRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_ThenOtherTableCommittedRow_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_ThenOtherTableCommittedRow_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Commit();
        S.Start();
        O2.Get(1);
        Observer.Observe('other_before', S.Off(O2.SystemRowVersion));
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('other_held', S.Off(O2.SystemRowVersion));
        GO.Get(1);
        Observer.Observe('other_get', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('other_before', '0');
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('other_held', '0');
        Observer.Expect('other_get', '0');
        Observer.Expect('lur_end', '5');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_ThenSameTableCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_ThenSameTableCommittedRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_ThenSameTableCommittedRow_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_ThenSameTableCommittedRow_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        Held.Init();
        Held.Id := 9;
        Held.Insert();
        Commit();
        S.Start();
        Held.Get(9);
        Observer.Observe('held_before', S.Off(Held.SystemRowVersion));
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('held_after', S.Off(Held.SystemRowVersion));
        G.Get(9);
        Observer.Observe('g9', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('held_before', '0');
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('held_after', '0');
        Observer.Expect('g9', '0');
        Observer.Expect('lur_end', '5');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_ThenOtherTableWaitingRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_ThenOtherTableWaitingRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_ThenOtherTableWaitingRow_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_ThenOtherTableWaitingRow_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        O1.Init();
        O1.Id := 1;
        O1.Insert();
        Observer.Observe('lur_other', S.Lur());
        Observer.Observe('other_own', S.Off(O1.SystemRowVersion));
        Observer.Observe('lur_other_own', S.Lur());
        GO.Get(1);
        Observer.Observe('other_get', S.Off(GO.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('lur_other', '5');
        Observer.Expect('other_own', '6');
        Observer.Expect('lur_other_own', '6');
        Observer.Expect('other_get', '6');
        Observer.Expect('g1', '1');
        Observer.Expect('g5', '5');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_ThenSameTableWaitingRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_ThenSameTableWaitingRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_ThenSameTableWaitingRow_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_ThenSameTableWaitingRow_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur2', S.Lur());
        N1.Init();
        N1.Id := 3;
        N1.Insert();
        Observer.Observe('lur3', S.Lur());
        N1.Init();
        N1.Id := 4;
        N1.Insert();
        Observer.Observe('lur4', S.Lur());
        N1.Init();
        N1.Id := 5;
        N1.Insert();
        Observer.Observe('lur5', S.Lur());
        N2.Init();
        N2.Id := 6;
        N2.Insert();
        Observer.Observe('lur6', S.Lur());
        Observer.Observe('v6', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v6', S.Lur());
        Observer.Observe('v5', S.Off(N1.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        G.Get(6);
        Observer.Observe('g6', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('lur6', '5');
        Observer.Expect('v6', '6');
        Observer.Expect('lur_v6', '6');
        Observer.Expect('v5', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g5', '5');
        Observer.Expect('g6', '6');
        S.Clean();
    end;

    [Test]
    procedure TwoVariables_ReadSecondThenFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TwoVariables_ReadSecondThenFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        TwoVariables_ReadSecondThenFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure TwoVariables_ReadSecondThenFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v2', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_v1', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('v2_again', S.Off(N2.SystemRowVersion));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v2', '2');
        Observer.Expect('v1', '2');
        Observer.Expect('lur_v1', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('v2_again', '2');
        Observer.Expect('v1_again', '2');
        S.Clean();
    end;

    [Test]
    procedure TwoVariables_ReadFirstThenSecond()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TwoVariables_ReadFirstThenSecond_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        TwoVariables_ReadFirstThenSecond_Body(Observer);
        Observer.Verify();
    end;

    local procedure TwoVariables_ReadFirstThenSecond_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_v1', S.Lur());
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v2', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2_again', S.Off(N2.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('v1', '2');
        Observer.Expect('lur_v1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v2', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('v1_again', '2');
        Observer.Expect('v2_again', '2');
        S.Clean();
    end;

    [Test]
    procedure TwoVariables_GetThenReadBoth()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TwoVariables_GetThenReadBoth_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        TwoVariables_GetThenReadBoth_Body(Observer);
        Observer.Verify();
    end;

    local procedure TwoVariables_GetThenReadBoth_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_g1', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('g1', '1');
        Observer.Expect('lur_g1', '2');
        Observer.Expect('v1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('g2', '2');
        S.Clean();
    end;

    [Test]
    procedure OneVariable_TwoInserts()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OneVariable_TwoInserts_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OneVariable_TwoInserts_Body(Observer);
        Observer.Verify();
    end;

    local procedure OneVariable_TwoInserts_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N1.Init();
        N1.Id := 2;
        N1.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('own_again', S.Off(N1.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '2');
        Observer.Expect('lur_own', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('own_again', '2');
        S.Clean();
    end;

    [Test]
    procedure FiveVariables_ReadFirstToLast()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveVariables_ReadFirstToLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveVariables_ReadFirstToLast_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveVariables_ReadFirstToLast_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur2', S.Lur());
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        Observer.Observe('lur3', S.Lur());
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur4', S.Lur());
        N5.Init();
        N5.Id := 5;
        N5.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('v3', S.Off(N3.SystemRowVersion));
        Observer.Observe('v4', S.Off(N4.SystemRowVersion));
        Observer.Observe('v5', S.Off(N5.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        G.Get(3);
        Observer.Observe('g3', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('v5_again', S.Off(N5.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('v1', '5');
        Observer.Expect('v2', '5');
        Observer.Expect('v3', '5');
        Observer.Expect('v4', '5');
        Observer.Expect('v5', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('g3', '3');
        Observer.Expect('g4', '4');
        Observer.Expect('g5', '5');
        Observer.Expect('v1_again', '5');
        Observer.Expect('v5_again', '5');
        S.Clean();
    end;

    [Test]
    procedure FiveVariables_ReadLastToFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveVariables_ReadLastToFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveVariables_ReadLastToFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveVariables_ReadLastToFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur2', S.Lur());
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        Observer.Observe('lur3', S.Lur());
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur4', S.Lur());
        N5.Init();
        N5.Id := 5;
        N5.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('v5', S.Off(N5.SystemRowVersion));
        Observer.Observe('v4', S.Off(N4.SystemRowVersion));
        Observer.Observe('v3', S.Off(N3.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        G.Get(3);
        Observer.Observe('g3', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('v5', '5');
        Observer.Expect('v4', '5');
        Observer.Expect('v3', '5');
        Observer.Expect('v2', '5');
        Observer.Expect('v1', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('g3', '3');
        Observer.Expect('g4', '4');
        Observer.Expect('g5', '5');
        S.Clean();
    end;

    [Test]
    procedure FourVariables_ReadFirstFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourVariables_ReadFirstFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourVariables_ReadFirstFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourVariables_ReadFirstFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur2', S.Lur());
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        Observer.Observe('lur3', S.Lur());
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_v1', S.Lur());
        Observer.Observe('v4', S.Off(N4.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('v3', S.Off(N3.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        G.Get(3);
        Observer.Observe('g3', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('v1', '4');
        Observer.Expect('lur_v1', '4');
        Observer.Expect('v4', '4');
        Observer.Expect('v2', '4');
        Observer.Expect('v3', '4');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('g3', '3');
        Observer.Expect('g4', '4');
        Observer.Expect('v1_again', '4');
        S.Clean();
    end;

    [Test]
    procedure FourVariables_ReadLastFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourVariables_ReadLastFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourVariables_ReadLastFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourVariables_ReadLastFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur2', S.Lur());
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        Observer.Observe('lur3', S.Lur());
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('v4', S.Off(N4.SystemRowVersion));
        Observer.Observe('lur_v4', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('v3', S.Off(N3.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        G.Get(3);
        Observer.Observe('g3', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Observe('v4_again', S.Off(N4.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('v4', '4');
        Observer.Expect('lur_v4', '4');
        Observer.Expect('v1', '4');
        Observer.Expect('v2', '4');
        Observer.Expect('v3', '4');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('g3', '3');
        Observer.Expect('g4', '4');
        Observer.Expect('v4_again', '4');
        S.Clean();
    end;

    [Test]
    procedure FourVariables_ReadSecondFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FourVariables_ReadSecondFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FourVariables_ReadSecondFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure FourVariables_ReadSecondFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur2', S.Lur());
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        Observer.Observe('lur3', S.Lur());
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur4', S.Lur());
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v2', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v3', S.Off(N3.SystemRowVersion));
        Observer.Observe('v4', S.Off(N4.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        G.Get(3);
        Observer.Observe('g3', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('v2', '4');
        Observer.Expect('lur_v2', '4');
        Observer.Expect('v1', '4');
        Observer.Expect('v3', '4');
        Observer.Expect('v4', '4');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('g3', '3');
        Observer.Expect('g4', '4');
        S.Clean();
    end;

    [Test]
    procedure RecordRefAndRecord_ReadRecordFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RecordRefAndRecord_ReadRecordFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RecordRefAndRecord_ReadRecordFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure RecordRefAndRecord_ReadRecordFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        S.RefInsert(Ref1, 1);
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v2', S.Lur());
        Observer.Observe('r1', S.RefOff(Ref1));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('r1_again', S.RefOff(Ref1));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v2', '2');
        Observer.Expect('r1', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('r1_again', '2');
        S.Clean();
    end;

    [Test]
    procedure RecordRefAndRecord_ReadRecordRefFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RecordRefAndRecord_ReadRecordRefFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RecordRefAndRecord_ReadRecordRefFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure RecordRefAndRecord_ReadRecordRefFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        S.RefInsert(Ref1, 1);
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('r1', S.RefOff(Ref1));
        Observer.Observe('lur_r1', S.Lur());
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('v2_again', S.Off(N2.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('r1', '2');
        Observer.Expect('lur_r1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('v2_again', '2');
        S.Clean();
    end;

    [Test]
    procedure TwoRecordRefs_ReadSecondThenFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TwoRecordRefs_ReadSecondThenFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        TwoRecordRefs_ReadSecondThenFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure TwoRecordRefs_ReadSecondThenFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        S.RefInsert(Ref1, 1);
        S.RefInsert(Ref2, 2);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('r2', S.RefOff(Ref2));
        Observer.Observe('lur_r2', S.Lur());
        Observer.Observe('r1', S.RefOff(Ref1));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('r2', '2');
        Observer.Expect('lur_r2', '2');
        Observer.Expect('r1', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        S.Clean();
    end;

    [Test]
    procedure OneRecordRef_ReadItself()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OneRecordRef_ReadItself_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OneRecordRef_ReadItself_Body(Observer);
        Observer.Verify();
    end;

    local procedure OneRecordRef_ReadItself_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        S.RefInsert(Ref1, 1);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('r1', S.RefOff(Ref1));
        Observer.Observe('lur_r1', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        Observer.Observe('r1_again', S.RefOff(Ref1));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('r1', '1');
        Observer.Expect('lur_r1', '1');
        Observer.Expect('g1', '1');
        Observer.Expect('r1_again', '1');
        S.Clean();
    end;

    [Test]
    procedure FiveInserts_RecordsAndRecordRefs()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FiveInserts_RecordsAndRecordRefs_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        FiveInserts_RecordsAndRecordRefs_Body(Observer);
        Observer.Verify();
    end;

    local procedure FiveInserts_RecordsAndRecordRefs_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        Observer.Observe('lur1', S.Lur());
        S.RefInsert(Ref1, 2);
        Observer.Observe('lur2', S.Lur());
        N2.Init();
        N2.Id := 3;
        N2.Insert();
        Observer.Observe('lur3', S.Lur());
        S.RefInsert(Ref2, 4);
        Observer.Observe('lur4', S.Lur());
        N3.Init();
        N3.Id := 5;
        N3.Insert();
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('r2', S.RefOff(Ref1));
        Observer.Observe('v3', S.Off(N2.SystemRowVersion));
        Observer.Observe('r4', S.RefOff(Ref2));
        Observer.Observe('v5', S.Off(N3.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        G.Get(3);
        Observer.Observe('g3', S.Off(G.SystemRowVersion));
        G.Get(4);
        Observer.Observe('g4', S.Off(G.SystemRowVersion));
        G.Get(5);
        Observer.Observe('g5', S.Off(G.SystemRowVersion));
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '5');
        Observer.Expect('v1', '5');
        Observer.Expect('r2', '5');
        Observer.Expect('v3', '5');
        Observer.Expect('r4', '5');
        Observer.Expect('v5', '5');
        Observer.Expect('lur_own', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('g3', '3');
        Observer.Expect('g4', '4');
        Observer.Expect('g5', '5');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesOtherTable_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesOtherTable_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesOtherTable_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesOtherTable_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrO.Init();
        TrO.Id := 1;
        TrO.Insert(true);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(TrO.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GTrO.Get(1);
        Observer.Observe('g1', S.Off(GTrO.SystemRowVersion));
        GO.Get(101);
        Observer.Observe('written', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(TrO.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '1');
        Observer.Expect('lur_own', '1');
        Observer.Expect('g1', '1');
        Observer.Expect('written', '2');
        Observer.Expect('lur_get', '2');
        Observer.Expect('own_again', '1');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesOtherTable_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesOtherTable_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesOtherTable_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesOtherTable_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrO.Init();
        TrO.Id := 1;
        TrO.Insert(true);
        Observer.Observe('lur_ins', S.Lur());
        GTrO.Get(1);
        Observer.Observe('g1', S.Off(GTrO.SystemRowVersion));
        Observer.Observe('lur_g1', S.Lur());
        Observer.Observe('own', S.Off(TrO.SystemRowVersion));
        GO.Get(101);
        Observer.Observe('written', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('g1', '1');
        Observer.Expect('lur_g1', '1');
        Observer.Expect('own', '1');
        Observer.Expect('written', '2');
        Observer.Expect('lur_get', '2');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesOtherTable_FiveInserts()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesOtherTable_FiveInserts_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesOtherTable_FiveInserts_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesOtherTable_FiveInserts_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrO.Init();
        TrO.Id := 1;
        TrO.Insert(true);
        Observer.Observe('lur1', S.Lur());
        TrO.Init();
        TrO.Id := 2;
        TrO.Insert(true);
        Observer.Observe('lur2', S.Lur());
        TrO.Init();
        TrO.Id := 3;
        TrO.Insert(true);
        Observer.Observe('lur3', S.Lur());
        TrO.Init();
        TrO.Id := 4;
        TrO.Insert(true);
        Observer.Observe('lur4', S.Lur());
        TrO.Init();
        TrO.Id := 5;
        TrO.Insert(true);
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(TrO.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GTrO.Get(1);
        Observer.Observe('g1', S.Off(GTrO.SystemRowVersion));
        GTrO.Get(5);
        Observer.Observe('g5', S.Off(GTrO.SystemRowVersion));
        GO.Get(101);
        Observer.Observe('written1', S.Off(GO.SystemRowVersion));
        GO.Get(105);
        Observer.Observe('written5', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '10');
        Observer.Expect('own', '10');
        Observer.Expect('lur_own', '10');
        Observer.Expect('g1', '6');
        Observer.Expect('g5', '10');
        Observer.Expect('written1', '1');
        Observer.Expect('written5', '5');
        Observer.Expect('lur_get', '10');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesOtherTable_InsertWithoutTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesOtherTable_InsertWithoutTrigger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesOtherTable_InsertWithoutTrigger_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesOtherTable_InsertWithoutTrigger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrO.Init();
        TrO.Id := 1;
        TrO.Insert(false);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(TrO.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GTrO.Get(1);
        Observer.Observe('g1', S.Off(GTrO.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '1');
        Observer.Expect('lur_own', '1');
        Observer.Expect('g1', '1');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesSameTable_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesSameTable_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesSameTable_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesSameTable_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrS.Init();
        TrS.Id := 1;
        TrS.Insert(true);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(TrS.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GTrS.Get(1);
        Observer.Observe('g1', S.Off(GTrS.SystemRowVersion));
        GTrS.Get(101);
        Observer.Observe('written', S.Off(GTrS.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(TrS.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '2');
        Observer.Expect('lur_own', '2');
        Observer.Expect('g1', '2');
        Observer.Expect('written', '1');
        Observer.Expect('lur_get', '2');
        Observer.Expect('own_again', '2');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesSameTable_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesSameTable_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesSameTable_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesSameTable_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrS.Init();
        TrS.Id := 1;
        TrS.Insert(true);
        Observer.Observe('lur_ins', S.Lur());
        GTrS.Get(1);
        Observer.Observe('g1', S.Off(GTrS.SystemRowVersion));
        Observer.Observe('lur_g1', S.Lur());
        Observer.Observe('own', S.Off(TrS.SystemRowVersion));
        GTrS.Get(101);
        Observer.Observe('written', S.Off(GTrS.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('g1', '2');
        Observer.Expect('lur_g1', '2');
        Observer.Expect('own', '2');
        Observer.Expect('written', '1');
        Observer.Expect('lur_get', '2');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesSameTable_FiveInserts()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesSameTable_FiveInserts_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesSameTable_FiveInserts_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesSameTable_FiveInserts_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrS.Init();
        TrS.Id := 1;
        TrS.Insert(true);
        Observer.Observe('lur1', S.Lur());
        TrS.Init();
        TrS.Id := 2;
        TrS.Insert(true);
        Observer.Observe('lur2', S.Lur());
        TrS.Init();
        TrS.Id := 3;
        TrS.Insert(true);
        Observer.Observe('lur3', S.Lur());
        TrS.Init();
        TrS.Id := 4;
        TrS.Insert(true);
        Observer.Observe('lur4', S.Lur());
        TrS.Init();
        TrS.Id := 5;
        TrS.Insert(true);
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(TrS.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GTrS.Get(1);
        Observer.Observe('g1', S.Off(GTrS.SystemRowVersion));
        GTrS.Get(5);
        Observer.Observe('g5', S.Off(GTrS.SystemRowVersion));
        GTrS.Get(101);
        Observer.Observe('written1', S.Off(GTrS.SystemRowVersion));
        GTrS.Get(105);
        Observer.Observe('written5', S.Off(GTrS.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '5');
        Observer.Expect('lur4', '5');
        Observer.Expect('lur5', '10');
        Observer.Expect('own', '10');
        Observer.Expect('lur_own', '10');
        Observer.Expect('g1', '2');
        Observer.Expect('g5', '10');
        Observer.Expect('written1', '1');
        Observer.Expect('written5', '9');
        Observer.Expect('lur_get', '10');
        S.Clean();
    end;

    [Test]
    procedure OnInsertWritesSameTable_InsertWithoutTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            OnInsertWritesSameTable_InsertWithoutTrigger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        OnInsertWritesSameTable_InsertWithoutTrigger_Body(Observer);
        Observer.Verify();
    end;

    local procedure OnInsertWritesSameTable_InsertWithoutTrigger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        TrS.Init();
        TrS.Id := 1;
        TrS.Insert(false);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(TrS.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GTrS.Get(1);
        Observer.Observe('g1', S.Off(GTrS.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '1');
        Observer.Expect('lur_own', '1');
        Observer.Expect('g1', '1');
        S.Clean();
    end;

    [Test]
    procedure SubscriberWritesOtherTable_ReadOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SubscriberWritesOtherTable_ReadOwnFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        SubscriberWritesOtherTable_ReadOwnFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure SubscriberWritesOtherTable_ReadOwnFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        Sb.Init();
        Sb.Id := 1;
        Sb.Insert(true);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(Sb.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GSb.Get(1);
        Observer.Observe('g1', S.Off(GSb.SystemRowVersion));
        GO.Get(201);
        Observer.Observe('written', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Observe('own_again', S.Off(Sb.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '1');
        Observer.Expect('lur_own', '1');
        Observer.Expect('g1', '1');
        Observer.Expect('written', '2');
        Observer.Expect('lur_get', '2');
        Observer.Expect('own_again', '1');
        S.Clean();
    end;

    [Test]
    procedure SubscriberWritesOtherTable_GetFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SubscriberWritesOtherTable_GetFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        SubscriberWritesOtherTable_GetFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure SubscriberWritesOtherTable_GetFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        Sb.Init();
        Sb.Id := 1;
        Sb.Insert(true);
        Observer.Observe('lur_ins', S.Lur());
        GSb.Get(1);
        Observer.Observe('g1', S.Off(GSb.SystemRowVersion));
        Observer.Observe('lur_g1', S.Lur());
        Observer.Observe('own', S.Off(Sb.SystemRowVersion));
        GO.Get(201);
        Observer.Observe('written', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('g1', '1');
        Observer.Expect('lur_g1', '1');
        Observer.Expect('own', '1');
        Observer.Expect('written', '2');
        Observer.Expect('lur_get', '2');
        S.Clean();
    end;

    [Test]
    procedure SubscriberWritesOtherTable_FiveInserts()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SubscriberWritesOtherTable_FiveInserts_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        SubscriberWritesOtherTable_FiveInserts_Body(Observer);
        Observer.Verify();
    end;

    local procedure SubscriberWritesOtherTable_FiveInserts_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        Sb.Init();
        Sb.Id := 1;
        Sb.Insert(true);
        Observer.Observe('lur1', S.Lur());
        Sb.Init();
        Sb.Id := 2;
        Sb.Insert(true);
        Observer.Observe('lur2', S.Lur());
        Sb.Init();
        Sb.Id := 3;
        Sb.Insert(true);
        Observer.Observe('lur3', S.Lur());
        Sb.Init();
        Sb.Id := 4;
        Sb.Insert(true);
        Observer.Observe('lur4', S.Lur());
        Sb.Init();
        Sb.Id := 5;
        Sb.Insert(true);
        Observer.Observe('lur5', S.Lur());
        Observer.Observe('own', S.Off(Sb.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GSb.Get(1);
        Observer.Observe('g1', S.Off(GSb.SystemRowVersion));
        GSb.Get(5);
        Observer.Observe('g5', S.Off(GSb.SystemRowVersion));
        GO.Get(201);
        Observer.Observe('written1', S.Off(GO.SystemRowVersion));
        GO.Get(205);
        Observer.Observe('written5', S.Off(GO.SystemRowVersion));
        Observer.Observe('lur_get', S.Lur());
        Observer.Expect('lur1', '0');
        Observer.Expect('lur2', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur5', '10');
        Observer.Expect('own', '5');
        Observer.Expect('lur_own', '10');
        Observer.Expect('g1', '1');
        Observer.Expect('g5', '5');
        Observer.Expect('written1', '6');
        Observer.Expect('written5', '10');
        Observer.Expect('lur_get', '10');
        S.Clean();
    end;

    [Test]
    procedure SubscriberWritesOtherTable_InsertWithoutTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SubscriberWritesOtherTable_InsertWithoutTrigger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        SubscriberWritesOtherTable_InsertWithoutTrigger_Body(Observer);
        Observer.Verify();
    end;

    local procedure SubscriberWritesOtherTable_InsertWithoutTrigger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        Held: Record "RowVer Buffer Row";
        O1: Record "RowVer Buffer Other Row";
        O2: Record "RowVer Buffer Other Row";
        GO: Record "RowVer Buffer Other Row";
        TrO: Record "RowVer OnInsert Other Writer";
        GTrO: Record "RowVer OnInsert Other Writer";
        TrS: Record "RowVer OnInsert Self Writer";
        GTrS: Record "RowVer OnInsert Self Writer";
        Sb: Record "RowVer Subscribed Row";
        GSb: Record "RowVer Subscribed Row";
        Ref1: RecordRef;
        Ref2: RecordRef;
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        Sb.Init();
        Sb.Id := 1;
        Sb.Insert(false);
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('own', S.Off(Sb.SystemRowVersion));
        Observer.Observe('lur_own', S.Lur());
        GSb.Get(1);
        Observer.Observe('g1', S.Off(GSb.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('own', '1');
        Observer.Expect('lur_own', '1');
        Observer.Expect('g1', '1');
        S.Clean();
    end;

    [Test]
    procedure KeyNotAssigned_TwoWaitingRows_FirstVariableReadsBatchLast()
    // CLAIM: Two inserted rows wait; a version read of the second variable sends both, the first variable then reads the second row's version and Get reads each row's own.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyNotAssigned_TwoWaitingRows_FirstVariableReadsBatchLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyNotAssigned_TwoWaitingRows_FirstVariableReadsBatchLast_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyNotAssigned_TwoWaitingRows_FirstVariableReadsBatchLast_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('send_own2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_send', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Expect('lur_ins', '0');
        Observer.Expect('send_own2', '2');
        Observer.Expect('lur_send', '2');
        Observer.Expect('v1', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_Waiting_OtherOwnReadSends_AssignedReadsMaxBigInteger()
    // CLAIM: The key field of the first variable is assigned while its row waits; after the second variable's version read sent both rows, the first variable reads 9223372036854775807.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_Waiting_OtherOwnReadSends_AssignedReadsMaxBigInteger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_Waiting_OtherOwnReadSends_AssignedReadsMaxBigInteger_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_Waiting_OtherOwnReadSends_AssignedReadsMaxBigInteger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        N2.Info := 'x';
        Observer.Observe('lur_info', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        Observer.Observe('send_own2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_send', S.Lur());
        Observer.Observe('v1', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('get11', Format(G.Get(11), 0, 9));
        Observer.Observe('v1_again', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('lur_info', '0');
        Observer.Expect('lur_key', '0');
        Observer.Expect('send_own2', '2');
        Observer.Expect('lur_send', '2');
        Observer.Expect('v1', '9223372036854775807');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('get11', 'false');
        Observer.Expect('v1_again', '9223372036854775807');
        Observer.Expect('lur_end', '2');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_Waiting_GetSends_AssignedReadsMaxBigInteger()
    // CLAIM: The key field of the first variable is assigned while its row waits; after a Get sent both rows, the first variable reads 9223372036854775807.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_Waiting_GetSends_AssignedReadsMaxBigInteger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_Waiting_GetSends_AssignedReadsMaxBigInteger_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_Waiting_GetSends_AssignedReadsMaxBigInteger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        N2.Info := 'x';
        Observer.Observe('lur_info', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        G.Get(2);
        Observer.Observe('send_g2', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_send', S.Lur());
        Observer.Observe('v1', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('get11', Format(G.Get(11), 0, 9));
        Observer.Observe('v1_again', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('lur_info', '0');
        Observer.Expect('lur_key', '0');
        Observer.Expect('send_g2', '2');
        Observer.Expect('lur_send', '2');
        Observer.Expect('v1', '9223372036854775807');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('get11', 'false');
        Observer.Expect('v1_again', '9223372036854775807');
        Observer.Expect('lur_end', '2');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_Waiting_FullBufferSends_AssignedReadsMaxBigInteger()
    // CLAIM: The key field of the first variable is assigned while its row waits; after the fifth Insert sent the buffer, the first variable reads 9223372036854775807.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_Waiting_FullBufferSends_AssignedReadsMaxBigInteger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_Waiting_FullBufferSends_AssignedReadsMaxBigInteger_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_Waiting_FullBufferSends_AssignedReadsMaxBigInteger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        N2.Info := 'x';
        Observer.Observe('lur_info', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        Observer.Observe('lur3', S.Lur());
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur4', S.Lur());
        N5.Init();
        N5.Id := 5;
        N5.Insert();
        Observer.Observe('lur_send', S.Lur());
        Observer.Observe('v1', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('get11', Format(G.Get(11), 0, 9));
        Observer.Observe('v1_again', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('lur_info', '0');
        Observer.Expect('lur_key', '0');
        Observer.Expect('lur3', '0');
        Observer.Expect('lur4', '0');
        Observer.Expect('lur_send', '5');
        Observer.Expect('v1', '9223372036854775807');
        Observer.Expect('v2', '5');
        Observer.Expect('lur_v', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('get11', 'false');
        Observer.Expect('v1_again', '9223372036854775807');
        Observer.Expect('lur_end', '5');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_SentByOtherOwnRead_AssignedKeepsBatchLast()
    // CLAIM: The key field of the first variable is assigned after the second variable's version read sent both rows; it still reads the batch's last version.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_SentByOtherOwnRead_AssignedKeepsBatchLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_SentByOtherOwnRead_AssignedKeepsBatchLast_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_SentByOtherOwnRead_AssignedKeepsBatchLast_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('send_own2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_send', S.Lur());
        N2.Info := 'x';
        Observer.Observe('lur_info', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('get11', Format(G.Get(11), 0, 9));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('send_own2', '2');
        Observer.Expect('lur_send', '2');
        Observer.Expect('lur_info', '2');
        Observer.Expect('lur_key', '2');
        Observer.Expect('v1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('get11', 'false');
        Observer.Expect('v1_again', '2');
        Observer.Expect('lur_end', '2');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_SentByGet_AssignedKeepsBatchLast()
    // CLAIM: The key field of the first variable is assigned after a Get sent both rows; it still reads the batch's last version.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_SentByGet_AssignedKeepsBatchLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_SentByGet_AssignedKeepsBatchLast_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_SentByGet_AssignedKeepsBatchLast_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        G.Get(2);
        Observer.Observe('send_g2', S.Off(G.SystemRowVersion));
        Observer.Observe('lur_send', S.Lur());
        N2.Info := 'x';
        Observer.Observe('lur_info', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('get11', Format(G.Get(11), 0, 9));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('send_g2', '2');
        Observer.Expect('lur_send', '2');
        Observer.Expect('lur_info', '2');
        Observer.Expect('lur_key', '2');
        Observer.Expect('v1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('get11', 'false');
        Observer.Expect('v1_again', '2');
        Observer.Expect('lur_end', '2');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_SentByFullBuffer_AssignedKeepsBatchLast()
    // CLAIM: The key field of the first variable is assigned after the fifth Insert sent the buffer; it still reads the batch's last version.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_SentByFullBuffer_AssignedKeepsBatchLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_SentByFullBuffer_AssignedKeepsBatchLast_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_SentByFullBuffer_AssignedKeepsBatchLast_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        N3: Record "RowVer Buffer Row";
        N4: Record "RowVer Buffer Row";
        N5: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        N3.Init();
        N3.Id := 3;
        N3.Insert();
        N4.Init();
        N4.Id := 4;
        N4.Insert();
        Observer.Observe('lur_ins', S.Lur());
        N5.Init();
        N5.Id := 5;
        N5.Insert();
        Observer.Observe('lur_send', S.Lur());
        N2.Info := 'x';
        Observer.Observe('lur_info', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('get11', Format(G.Get(11), 0, 9));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('lur_send', '5');
        Observer.Expect('lur_info', '5');
        Observer.Expect('lur_key', '5');
        Observer.Expect('v1', '5');
        Observer.Expect('v2', '5');
        Observer.Expect('lur_v', '5');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('get11', 'false');
        Observer.Expect('v1_again', '5');
        Observer.Expect('lur_end', '5');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_Waiting_AssignedReadSends_ReadsMaxBigInteger()
    // CLAIM: The key field of the first variable is assigned while its row waits; its own version read, the first after that, sends both rows and reads 9223372036854775807.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_Waiting_AssignedReadSends_ReadsMaxBigInteger_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_Waiting_AssignedReadSends_ReadsMaxBigInteger_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_Waiting_AssignedReadSends_ReadsMaxBigInteger_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        Observer.Observe('v1', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('lur_v1', S.Lur());
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        Observer.Observe('lur_v2', S.Lur());
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('v1_again', Format(N1.SystemRowVersion, 0, 9));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('lur_key', '0');
        Observer.Expect('v1', '9223372036854775807');
        Observer.Expect('lur_v1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('lur_v2', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('v1_again', '9223372036854775807');
        Observer.Expect('lur_end', '2');
        S.Clean();
    end;

    [Test]
    procedure KeyAssigned_SentByOwnRead_AssignedKeepsBatchLast()
    // CLAIM: The key field of the first variable is assigned after its own version read sent both rows; it still reads the batch's last version.
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            KeyAssigned_SentByOwnRead_AssignedKeepsBatchLast_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        KeyAssigned_SentByOwnRead_AssignedKeepsBatchLast_Body(Observer);
        Observer.Verify();
    end;

    local procedure KeyAssigned_SentByOwnRead_AssignedKeepsBatchLast_Body(var Observer: Codeunit "Probe Observer")
    var
        N1: Record "RowVer Buffer Row";
        N2: Record "RowVer Buffer Row";
        G: Record "RowVer Buffer Row";
        S: Codeunit "RowVer Buffer Steps";
    begin
        S.Clean();
        S.Start();
        N1.Init();
        N1.Id := 1;
        N1.Insert();
        N2.Init();
        N2.Id := 2;
        N2.Insert();
        Observer.Observe('lur_ins', S.Lur());
        Observer.Observe('send_own1', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_send', S.Lur());
        N1.Id := 11;
        Observer.Observe('lur_key', S.Lur());
        Observer.Observe('v1', S.Off(N1.SystemRowVersion));
        Observer.Observe('v2', S.Off(N2.SystemRowVersion));
        G.Get(1);
        Observer.Observe('g1', S.Off(G.SystemRowVersion));
        G.Get(2);
        Observer.Observe('g2', S.Off(G.SystemRowVersion));
        Observer.Observe('v1_again', S.Off(N1.SystemRowVersion));
        Observer.Observe('lur_end', S.Lur());
        Observer.Expect('lur_ins', '0');
        Observer.Expect('send_own1', '2');
        Observer.Expect('lur_send', '2');
        Observer.Expect('lur_key', '2');
        Observer.Expect('v1', '2');
        Observer.Expect('v2', '2');
        Observer.Expect('g1', '1');
        Observer.Expect('g2', '2');
        Observer.Expect('v1_again', '2');
        Observer.Expect('lur_end', '2');
        S.Clean();
    end;
}
