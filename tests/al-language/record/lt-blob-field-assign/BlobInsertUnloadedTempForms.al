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
// Measured by CI run 51027505112 on BC 27.5, 28.5 and 29.0, the same on all three. No content is stored and HasValue stays Yes until
//   CalcFields loads it empty (as T12_FindFirst reads), except: the CalcFields control keeps the content; the database row of H_DatabaseTarget
//   answers HasValue No at once (before = body=No raw=No ext=No); M_FindSetModify, where the stored row keeps its content after a Modify with
//   no stream write while the record's own Blob reads empty; and H_DatabaseModify_FindSet and H_DatabaseModify_Get, where Db.Modify() raises
//   no error, Db's own Blobs read Yes and empty and the database row keeps its content ('db', 'db-raw', 'db-ext').
//   C_FindSet also matches the reading of BC 28.4 in issue 11072.
// SetTable_* (runner pull request 11079): temporary rows A (T1 to T3 with content), RR.GetTable(A), T1 read by RR.Get or RR.FindSet without
//   CalcField, then RR.SetTable into a temporary record C, without share (C has its own row T1 'own') or with share (A's table). Then C.Modify of
//   a new Note, or C.Insert under T9; the row is read again, with its Note.
// MEASURED by an earlier CI run, the same on BC 27.5, 28.5 and 29.0: every SetTable_* cell; a Blob that was never loaded is not written, as
//   for := and Copy. A Blob that CalcField loaded is written by C.Modify, also over content another variable wrote since.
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
    // CLAIM: after FindSet, an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty and
    // the stored row holds no Blob content.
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
    // CLAIM: after FindSet and Next, an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and
    // empty and the stored row holds no Blob content.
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
    // CLAIM: after FindLast, an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty and
    // the stored row holds no Blob content.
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
    // CLAIM: after Find('-'), an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty
    // and the stored row holds no Blob content.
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
    // CLAIM: after Find('+'), an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty
    // and the stored row holds no Blob content.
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
    // CLAIM: after Find('='), an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty
    // and the stored row holds no Blob content.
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
    // CLAIM: after Find('<'), an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty
    // and the stored row holds no Blob content.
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
    // CLAIM: after Find('>'), an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes and empty
    // and the stored row holds no Blob content.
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
    // CLAIM: after Next without a Find, an Insert of the same temporary record under a new key: the record's own Blobs read HasValue Yes
    // and empty and the stored row holds no Blob content.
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
    // CLAIM: after GetBySystemId of a given SystemId, an Insert of the same temporary record under a new key: the record's own Blobs read
    // HasValue Yes and empty and the stored row holds no Blob content.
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
    // CLAIM: after a RecordRef FindFirst on a temporary row, an Insert under a new key stores no Blob content.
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
    // CLAIM: after a RecordRef FindSet on a temporary row, an Insert under a new key stores no Blob content.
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
    // CLAIM: after a RecordRef Get on a temporary row, an Insert under a new key stores no Blob content.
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
    // CLAIM: after FindSet, C := S and C.Insert() into a second temporary record: C's own Blobs read HasValue Yes and empty and the stored
    // row holds no Blob content.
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
    // CLAIM: after FindSet and Next, C := S and C.Insert() into a second temporary record: C's own Blobs read HasValue Yes and empty and
    // the stored row holds no Blob content.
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
    // CLAIM: after FindLast, C := S and C.Insert() into a second temporary record: C's own Blobs read HasValue Yes and empty and the stored
    // row holds no Blob content.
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
    // CLAIM: after Find('-'), C := S and C.Insert() into a second temporary record: C's own Blobs read HasValue Yes and empty and the
    // stored row holds no Blob content.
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
    // CLAIM: after Get, C := S and C.Insert() into a second temporary record: C's own Blobs read HasValue Yes and empty and the stored row
    // holds no Blob content.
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
    // CLAIM: after FindFirst, C := S and C.Insert() into a second temporary record: C's own Blobs read HasValue Yes and empty and the
    // stored row holds no Blob content.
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
    // CLAIM: after FindSet and CalcFields on the source, C := S and C.Insert() keeps the content, in C's own Blobs and in the stored row.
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
    // CLAIM: after FindSet, C.Copy(S) and C.Insert(): C's own Blobs read HasValue Yes and empty and the stored row holds no Blob content.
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
    // CLAIM: after FindSet, an Insert of a by-value temporary parameter under a new key: the parameter's Blobs read HasValue Yes and empty
    // and the stored row holds no Blob content.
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
    // CLAIM: after FindSet on a temporary row, Db := S and Db.Insert(): Db's own Blobs read HasValue Yes and empty, the stored database row
    // answers HasValue No.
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
    // CLAIM: after FindSet on a temporary row, Db := S and Db.Modify(): Db's own Blobs read HasValue Yes and empty, the database row keeps
    // its content.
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
    // CLAIM: after Get on a temporary row, Db := S and Db.Modify(): Db's own Blobs read HasValue Yes and empty, the database row keeps its
    // content.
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
    // CLAIM: after FindSet, C.Copy(S, true) and C.Insert() under a new key: C's own Blobs read HasValue Yes and empty and the stored row
    // holds no Blob content.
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
    // CLAIM: after FindSet, C := S, Clear(S) and C.Insert(): C's own Blobs read HasValue Yes and empty and the stored row holds no Blob
    // content.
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
    // CLAIM: after FindSet, a Modify with no stream write: the record's own Blobs read HasValue Yes and empty, the stored row keeps its
    // content.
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

    [Test]
    procedure SetTable_Own_Get_Modify_KeepsContent()
    // CLAIM: SetTable(C) after RR.Get without CalcField, then C.Modify of a new Note: C's own row T1 keeps its content.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        SeedOwnRow(C);
        ReadByGet(A, RR);
        RR.SetTable(C);
        Observer.Observe('note after SetTable', C.Note);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('note after SetTable', 'a');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[own]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[own-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[own-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Own_Get_Insert_NoContent()
    // CLAIM: SetTable(C) after RR.Get without CalcField, then C.Insert under the key T9: no content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        SeedOwnRow(C);
        ReadByGet(A, RR);
        RR.SetTable(C);
        C."No." := 'T9';
        C.Note := 'changed';
        C.Insert();
        ReadStored(Observer, C, 'T9');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Own_FindSet_Modify_KeepsContent()
    // CLAIM: SetTable(C) after RR.FindSet without CalcField, then C.Modify of a new Note: C's own row T1 keeps its content.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        SeedOwnRow(C);
        ReadByFindSet(A, RR);
        RR.SetTable(C);
        Observer.Observe('note after SetTable', C.Note);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('note after SetTable', 'a');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[own]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[own-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[own-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Own_FindSet_Insert_NoContent()
    // CLAIM: SetTable(C) after RR.FindSet without CalcField, then C.Insert under the key T9: no content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        SeedOwnRow(C);
        ReadByFindSet(A, RR);
        RR.SetTable(C);
        C."No." := 'T9';
        C.Note := 'changed';
        C.Insert();
        ReadStored(Observer, C, 'T9');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Own_CalcField_Modify_StoresContent()
    // CLAIM: Control: CalcField on the RecordRef before SetTable(C), then C.Modify: the source content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        SeedOwnRow(C);
        ReadByGet(A, RR);
        CalcAll(RR);
        RR.SetTable(C);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[a1]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[a1-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[a1-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Own_CalcField_Insert_StoresContent()
    // CLAIM: Control: CalcField on the RecordRef before SetTable(C), then C.Insert under T9: the source content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        SeedOwnRow(C);
        ReadByGet(A, RR);
        CalcAll(RR);
        RR.SetTable(C);
        C."No." := 'T9';
        C.Note := 'changed';
        C.Insert();
        ReadStored(Observer, C, 'T9');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[a1]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[a1-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[a1-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_Get_Modify_KeepsContent()
    // CLAIM: SetTable(C, true) after RR.Get without CalcField, then C.Modify of a new Note: the shared row T1 keeps its content.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByGet(A, RR);
        RR.SetTable(C, true);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[a1]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[a1-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[a1-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_Get_Insert_NoContent()
    // CLAIM: SetTable(C, true) after RR.Get without CalcField, then C.Insert under the key T9: no content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByGet(A, RR);
        RR.SetTable(C, true);
        C."No." := 'T9';
        C.Note := 'changed';
        C.Insert();
        ReadStored(Observer, C, 'T9');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_Get_OtherWrote_Modify_KeepsNewer()
    // CLAIM: SetTable(C, true) after RR.Get; another variable writes T1's Blobs before C.Modify: the newer content stays.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByGet(A, RR);
        RR.SetTable(C, true);
        WriteNewer(A);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[newer]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[newer-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[newer-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_FindSet_Modify_KeepsContent()
    // CLAIM: SetTable(C, true) after RR.FindSet without CalcField, then C.Modify of a new Note: the shared row T1 keeps its content.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByFindSet(A, RR);
        RR.SetTable(C, true);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[a1]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[a1-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[a1-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_FindSet_Insert_NoContent()
    // CLAIM: SetTable(C, true) after RR.FindSet without CalcField, then C.Insert under the key T9: no content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByFindSet(A, RR);
        RR.SetTable(C, true);
        C."No." := 'T9';
        C.Note := 'changed';
        C.Insert();
        ReadStored(Observer, C, 'T9');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_FindSet_OtherWrote_Modify_KeepsNewer()
    // CLAIM: SetTable(C, true) after RR.FindSet; another variable writes T1's Blobs before C.Modify: the newer content stays.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByFindSet(A, RR);
        RR.SetTable(C, true);
        WriteNewer(A);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[newer]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[newer-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[newer-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_CalcField_OtherWrote_Modify_WritesLoadedContent()
    // CLAIM: CalcField on the RecordRef before SetTable(C, true); another variable writes T1's Blobs before C.Modify: the Modify writes the
    //   content CalcField had loaded over the newer content.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByGet(A, RR);
        CalcAll(RR);
        RR.SetTable(C, true);
        WriteNewer(A);
        C.Note := 'changed';
        C.Modify();
        ReadStored(Observer, C, 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[a1]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[a1-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[a1-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Shared_CalcField_Insert_StoresContent()
    // CLAIM: Control: CalcField on the RecordRef before SetTable(C, true), then C.Insert under T9: the source content is stored.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT BIU Row" temporary;
        C: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedSource(A);
        ReadByGet(A, RR);
        CalcAll(RR);
        RR.SetTable(C, true);
        C."No." := 'T9';
        C.Note := 'changed';
        C.Insert();
        ReadStored(Observer, C, 'T9');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=Yes text=[a1]');
        Observer.Expect('stored_raw', 'hasValue=Yes text=[a1-raw]');
        Observer.Expect('stored_ext', 'hasValue=Yes text=[a1-ext]');
        Observer.Expect('note', 'changed');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        ClearLastError();
    end;

    // The source: temporary rows T1 to T3 with content 'a1', 'a2', 'a3'.
    local procedure SeedSource(var A: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
        I: Integer;
        Content: Text;
    begin
        for I := 1 to 3 do begin
            A.Init();
            A."No." := 'T' + Format(I);
            A.Note := 'a';
            Content := 'a' + Format(I);
            Clear(A.Body);
            Clear(A.Raw);
            Clear(A.Ext);
            Probe.Write(A, Content, Content + '-raw', Content + '-ext');
            A.Insert();
        end;
    end;

    // C's own row T1, in a temporary table of its own.
    local procedure SeedOwnRow(var C: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        C.Init();
        C."No." := 'T1';
        C.Note := 'c';
        Probe.Write(C, 'own', 'own-raw', 'own-ext');
        C.Insert();
    end;

    local procedure ReadByGet(var A: Record "LT BIU Row" temporary; var RR: RecordRef)
    var
        Id: RecordId;
    begin
        A.Get('T1');
        Id := A.RecordId();
        Clear(A);
        RR.GetTable(A);
        RR.Get(Id);
    end;

    local procedure ReadByFindSet(var A: Record "LT BIU Row" temporary; var RR: RecordRef)
    var
        KeyRef: FieldRef;
    begin
        Clear(A);
        RR.GetTable(A);
        KeyRef := RR.Field(1);
        KeyRef.SetRange('T1');
        RR.FindSet();
    end;

    local procedure CalcAll(var RR: RecordRef)
    var
        FieldRef: FieldRef;
    begin
        FieldRef := RR.Field(2);
        FieldRef.CalcField();
        FieldRef := RR.Field(3);
        FieldRef.CalcField();
        FieldRef := RR.Field(73780);
        FieldRef.CalcField();
    end;

    // Another variable on the source's table writes T1's Blobs anew.
    local procedure WriteNewer(var A: Record "LT BIU Row" temporary)
    var
        B: Record "LT BIU Row" temporary;
        Probe: Codeunit "LT BIU Probe";
    begin
        B.Copy(A, true);
        B.Reset();
        B.Get('T1');
        B.CalcFields(Body, Raw, Ext);
        Probe.Write(B, 'newer', 'newer-raw', 'newer-ext');
        B.Modify();
    end;

    // The row No read again through T, then its Note.
    local procedure ReadStored(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary; No: Code[20])
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        Probe.StoredTemp(Observer, T, No);
        Observer.Observe('note', T.Note);
    end;
}
