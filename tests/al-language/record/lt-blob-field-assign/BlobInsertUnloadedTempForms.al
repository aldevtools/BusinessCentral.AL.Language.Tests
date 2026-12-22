// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73780, table extension 73780 and helper codeunit 73780 of BlobInsertUnloaded.al;
//   own test codeunit 73787
// Probe (AL Runner issue 11072): does a Blob that a temporary row never loaded travel with a copy or a new-key Insert, depending
//   on how the row was read? Follow-up of BlobInsertUnloaded.al (T12) and BlobInsertUnloadedTemp.al (T12_FindFirst,
//   T12_GetBySystemIdNull, and the Rename forms T1_FindSetNext, T1_FindLast, T1_Find...), which these cells do not repeat.
// Rows: SeedTempRows of BlobInsertUnloadedTemp.al: T0 ('zero', ...) and T1 ('mem', 'mem-raw', 'mem-ext').
// Cells, each read without CalcFields unless stated:
//   T12_*: the source is read (FindSet, FindSet then Next, FindLast, Find('-'), Find('+'), Find('='), Find('<'), Find('>'), Next
//     without a Find, GetBySystemId of a given SystemId, or through a RecordRef: FindFirst, FindSet, Get), then the same record
//     under the new key NEW is inserted.
//   C_*: the issue's copy form, C := S; C.Insert() into a second temporary record under the same key.
//   H_*: after FindSet, the copy by Copy(S), by a by-value parameter, into a database record, by Copy(S, true) and with S
//     Cleared before the Insert.
//   H_DatabaseModify_*: the database table holds a row T1 with other content ('db', 'db-raw', 'db-ext'); S is read with FindSet or
//     Get, then Db := S and Db.Modify().
//   M_FindSetModify: after FindSet, a Modify with no stream write, then Get.
// Readings: own = the inserting record's own Blobs right after the Insert, without CalcFields; before and stored = the row read
//   again with Get, HasValue before and the Blobs after CalcFields. The RecordRef cells read only the stored row.
// Measured by an earlier CI run of this pull request on BC 27.5, 28.5 and 29.0, the same on all three. No content is stored and HasValue
//   stays Yes until CalcFields loads it empty (as T12_FindFirst reads), except: the CalcFields control keeps the content; the database
//   row of H_DatabaseTarget answers HasValue No at once (before = body=No raw=No ext=No); and M_FindSetModify, where the stored row
//   keeps its content after a Modify with no stream write while the record's own Blob reads empty.
//   C_FindSet also matches the reading of BC 28.4 in issue 11072.
// PREDICTED, not measured yet (from C11 and M1 of BlobInsertUnloaded.al): H_DatabaseModify_FindSet and H_DatabaseModify_Get. The record's own
//   Blobs read Yes and empty, and the stored row keeps the database content.
// BC versions: 27, 28, 29 by CI
codeunit 73787 "LT BIU Temp Forms Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Rows and ids as in BlobInsertUnloadedTemp.al: T0 ('zero', ...) and T1 ('mem', 'mem-raw', 'mem-ext').
    local procedure SeedTempRows(var T: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        T.Reset();
        T.DeleteAll();
        T.Init();
        T."No." := 'T0';
        Probe.Write(T, 'zero', 'zero-raw', 'zero-ext');
        T.Insert();
        T.Init();
        T."No." := 'T1';
        Probe.Write(T, 'mem', 'mem-raw', 'mem-ext');
        T.Insert();
    end;

    // As SeedTempRows, with the SystemIds given (Insert(false, true)).
    local procedure SeedTempRowsWithIds(var T: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        T.Reset();
        T.DeleteAll();
        T.Init();
        T."No." := 'T0';
        T.SystemId := '{00000000-0000-0000-0000-0000000000A0}';
        Probe.Write(T, 'zero', 'zero-raw', 'zero-ext');
        T.Insert(false, true);
        T.Init();
        T."No." := 'T1';
        T.SystemId := '{00000000-0000-0000-0000-0000000000A1}';
        Probe.Write(T, 'mem', 'mem-raw', 'mem-ext');
        T.Insert(false, true);
    end;

    // The new key NEW, Insert; then the own Blobs and the stored row NEW.
    local procedure NewKeyInsert(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        T."No." := 'NEW';
        T.Insert();
        Probe.Own(Observer, T);
        Probe.StoredTemp(Observer, T, 'NEW');
    end;

    // The copy's own Blobs, then the row it inserted read again.
    local procedure CopyReads(var Observer: Codeunit "Probe Observer"; var C: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        Probe.Own(Observer, C);
        Probe.StoredTemp(Observer, C, C."No.");
    end;

    local procedure InsertByValue(var Observer: Codeunit "Probe Observer"; R: Record "LT BIU Row" temporary; No: Code[20])
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        R."No." := No;
        R.Insert();
        Probe.Own(Observer, R);
        Probe.StoredTemp(Observer, R, No);
    end;

    [Test]
    procedure T12_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        T.SetRange("No.", 'T1');
        T.FindSet();
        T.SetRange("No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        T.FindSet();
        T.Next();
        Observer.Observe('read', T."No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        T.SetRange("No.", 'T1');
        T.FindLast();
        T.SetRange("No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        T.SetRange("No.", 'T1');
        T.Find('-');
        T.SetRange("No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        T.SetRange("No.", 'T1');
        T.Find('+');
        T.SetRange("No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindEquals()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        Clear(T);
        T."No." := 'T1';
        T.Find('=');
        NewKeyInsert(Observer, T);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindBefore()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        Clear(T);
        T."No." := 'T9';
        T.Find('<');
        Observer.Observe('read', T."No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_FindAfter()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        Clear(T);
        T."No." := 'T0';
        T.Find('>');
        Observer.Observe('read', T."No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_NextWithoutFind()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T);
        Clear(T);
        T."No." := 'T0';
        T.Next();
        Observer.Observe('read', T."No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_GetBySystemIdGiven()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRowsWithIds(T);
        Clear(T);
        T.GetBySystemId('{00000000-0000-0000-0000-0000000000A1}');
        Observer.Observe('read', T."No.");
        NewKeyInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_RecordRefFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Probe: Codeunit "LT BIU Probe";
        RecRef: RecordRef;
        KeyRef: FieldRef;
    begin
        SeedTempRows(T);
        Clear(T);
        RecRef.GetTable(T);
        KeyRef := RecRef.Field(1);
        KeyRef.SetRange('T1');
        RecRef.FindFirst();
        KeyRef.SetRange();
        KeyRef.Value := 'NEW';
        RecRef.Insert();
        Probe.StoredTemp(Observer, T, 'NEW');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_RecordRefFindSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Probe: Codeunit "LT BIU Probe";
        RecRef: RecordRef;
        KeyRef: FieldRef;
    begin
        SeedTempRows(T);
        Clear(T);
        RecRef.GetTable(T);
        KeyRef := RecRef.Field(1);
        KeyRef.SetRange('T1');
        RecRef.FindSet();
        KeyRef.SetRange();
        KeyRef.Value := 'NEW';
        RecRef.Insert();
        Probe.StoredTemp(Observer, T, 'NEW');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T12_RecordRefGet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Probe: Codeunit "LT BIU Probe";
        RecRef: RecordRef;
        KeyRef: FieldRef;
        Id: RecordId;
    begin
        SeedTempRows(T);
        T.Get('T1');
        Id := T.RecordId;
        Clear(T);
        RecRef.GetTable(T);
        RecRef.Get(Id);
        KeyRef := RecRef.Field(1);
        KeyRef.Value := 'NEW';
        RecRef.Insert();
        Probe.StoredTemp(Observer, T, 'NEW');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // The shape of the issue: BC 28.4 stored no content (issue 11072), as on 27.5, 28.5 and 29.0.
    [Test]
    procedure C_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.FindSet();
        S.Next();
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindLast();
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.Find('-');
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_Get_Control()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.Get('T1');
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_FindFirst_Control()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindFirst();
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // Control: CalcFields on the source before the copy.
    [Test]
    procedure C_FindSetCalcFields_Control()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        S.CalcFields(Body, Raw, Ext);
        C := S;
        C.Insert();
        Observer.Observe('key', C."No.");
        CopyReads(Observer, C);
        Observer.Expect('key', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[mem]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[mem-raw]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[mem-ext]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[mem]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[mem-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[mem-ext]');
        Observer.Verify();
    end;

    // C.Copy(S), C its own temporary table.
    [Test]
    procedure H_Copy()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        C.Copy(S);
        C.Insert();
        CopyReads(Observer, C);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // A by-value temporary parameter, inserted under a new key in the callee and read there.
    [Test]
    procedure H_ByValue()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        InsertByValue(Observer, S, 'NEW');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // The target is a database record.
    [Test]
    procedure H_DatabaseTarget()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        Db: Record "LT BIU Row";
        Probe: Codeunit "LT BIU Probe";
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        Db.DeleteAll();
        Db := S;
        Db.Insert();
        Probe.Own(Observer, Db);
        Probe.Stored(Observer, 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=No raw=No ext=No');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // The target is a database row with other content, modified from a source read with FindSet.
    [Test]
    procedure H_DatabaseModify_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        Existing: Record "LT BIU Row";
        Db: Record "LT BIU Row";
        Probe: Codeunit "LT BIU Probe";
    begin
        SeedTempRows(S);
        Existing.DeleteAll();
        Existing.Init();
        Existing."No." := 'T1';
        Probe.Write(Existing, 'db', 'db-raw', 'db-ext');
        Existing.Insert();
        S.SetRange("No.", 'T1');
        S.FindSet();
        Db := S;
        Db.Modify();
        Probe.Own(Observer, Db);
        Probe.Stored(Observer, 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[db]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[db-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[db-ext]');
        Observer.Verify();
    end;

    // The target is a database row with other content, modified from a source read with Get.
    [Test]
    procedure H_DatabaseModify_Get()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        Existing: Record "LT BIU Row";
        Db: Record "LT BIU Row";
        Probe: Codeunit "LT BIU Probe";
    begin
        SeedTempRows(S);
        Existing.DeleteAll();
        Existing.Init();
        Existing."No." := 'T1';
        Probe.Write(Existing, 'db', 'db-raw', 'db-ext');
        Existing.Insert();
        S.Get('T1');
        Db := S;
        Db.Modify();
        Probe.Own(Observer, Db);
        Probe.Stored(Observer, 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[db]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[db-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[db-ext]');
        Observer.Verify();
    end;

    // C.Copy(S, true) shares the table, so the copy goes under a new key and is read through S.
    [Test]
    procedure H_SharedTable()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        Probe: Codeunit "LT BIU Probe";
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        C.Copy(S, true);
        C."No." := 'NEW';
        C.Insert();
        Probe.Own(Observer, C);
        Probe.StoredTemp(Observer, S, 'NEW');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // The source is Cleared before the Insert.
    [Test]
    procedure H_SourceCleared()
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(S);
        S.SetRange("No.", 'T1');
        S.FindSet();
        C := S;
        Clear(S);
        C.Insert();
        CopyReads(Observer, C);
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // A Modify with no stream write, then the row read again with Get: the stored content stays, the record's own Blob reads empty.
    [Test]
    procedure M_FindSetModify()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Probe: Codeunit "LT BIU Probe";
    begin
        SeedTempRows(T);
        T.SetRange("No.", 'T1');
        T.FindSet();
        T.Note := 'changed';
        T.Modify();
        Probe.Own(Observer, T);
        Probe.StoredTemp(Observer, T, 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[mem]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[mem-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[mem-ext]');
        Observer.Verify();
    end;
}
