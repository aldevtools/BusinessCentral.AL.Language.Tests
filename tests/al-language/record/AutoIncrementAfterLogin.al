// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/AilXaLoginLog.al (tables 99910-99912, memo 99913,
//   OnAfterLogin and OnAfterInsertEvent subscribers 99914).
// Probe (al-runner PR 9797, the change log a partner login turns on): XApp A's "System Initialization".OnAfterLogin subscriber
//   appends one row to a table with an AutoIncrement key (Integer, and a BigInteger twin) before the first test. The tests append to
//   the same table and read the key in every form: the field, Format(Rec), Format(RecordId), GetPosition, FieldRef.Value,
//   RecordRef.RecordId, SetRecFilter with GetFilters / GetView / GetRangeMin / Count / CopyFilter, TestField's error, Get by the key,
//   Modify, a second Insert of the same record (plain, after Init, of a copy), Mark and MarkedOnly over two appends, RecordIds of two
//   appends compared, in a List and a Dictionary, and as a filter on a RecordId field, Insert(true), RecordRef.Insert, and an append
//   from an OnAfterInsertEvent subscriber. Texts show the key as <key> (it depends on how often the table's counter was used);
//   the key itself is asserted as a difference to a key noted before (the memo of XApp A).
// Facts (standalone app with the same objects, local BC 29.0 with the CI setup of the corpus; the PR's CI run confirms them here):
//   - The login ran once in the test session before the first test. Its key is the number of login rows: the login runs in every
//     client session, and the counter starts at 1 in the fresh database. That number depends on the test host, not on the BC
//     version: the websocket test runner opens a new client session after a test that loses its session (one that sets
//     TransactionType Browse), and that session raises the login again. The CI shard of BC 27.5 (websocket runner) ran such a test
//     before this file and had key 2 and 2 login rows (corpus PR 1758, first CI run); 28 and 29 (altool runner) had key 1. A
//     local standalone app gave key 2 and 2 rows on 27.5, 28.5 and 29.0 when such a test ran first on the websocket runner, and
//     key 1 and 1 row without it. The key is asserted against the row count, never as a number.
//   - Each append takes the previous key + 1: after the login row, between tests, between test codeunits (nothing resets the
//     counter: rolled back inserts, asserterror and failed tests included), from a table event subscriber and by RecordRef.
//   - A second Insert of the appended record (plain, after Init, or of a copy) fails: "The record in table ... already exists.
//     Identification fields and values: Entry No.='<key>'", code DB:RecordExists. Init keeps the key.
//   - RecordIds of two appends differ (List.Contains No, Dictionary takes both); a mark stays on the first append's key only.
// BC versions: 27 - 29

// local object: holds a RecordId and an Integer of the appended rows, to filter on the appended key
table 99930 "LT AIL Hold"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Rid; RecordId) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// The helpers both test codeunits share (not a test codeunit).
codeunit 99931 "LT AIL Probe"
{
    // Text with every occurrence of the key's digits (not part of a longer number) shown as <key>: the key depends on how
    // often the table's identity was used before, the rest of the text does not.
    procedure Hide(Value: Text; KeyValue: BigInteger): Text
    var
        K: Text;
        R: Text;
        I: Integer;
        Before: Boolean;
        After: Boolean;
    begin
        K := Format(KeyValue, 0, 9);
        I := 1;
        while I <= StrLen(Value) do begin
            if CopyStr(Value, I, StrLen(K)) = K then begin
                Before := false;
                if I > 1 then
                    Before := Value[I - 1] in ['0' .. '9'];
                After := false;
                if I + StrLen(K) <= StrLen(Value) then
                    After := Value[I + StrLen(K)] in ['0' .. '9'];
                if not Before and not After then begin
                    R += '<key>';
                    I += StrLen(K);
                end else begin
                    R += CopyStr(Value, I, 1);
                    I += 1;
                end;
            end else begin
                R += CopyStr(Value, I, 1);
                I += 1;
            end;
        end;
        exit(R);
    end;

    procedure Took(KeyValue: Integer)
    var
        Memo: Codeunit "LT AIL XA Memo";
    begin
        Memo.SetLastTestKey(KeyValue);
    end;
}

codeunit 99932 "LT AIL First"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT AIL Probe";
        Memo: Codeunit "LT AIL XA Memo";

    // The keys the login took, before any test of this app wrote the tables. Every client session of the run raises the login,
    // so its key counts the client sessions the test host opened so far (see the header): asserted as the number of login rows.
    [Test]
    procedure Append_LoginKeys_BeforeTheFirstTest()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        B: Record "LT AIL XA Big Log";
    begin
        Observer.Observe('login calls in the session', Format(Memo.GetLoginCalls()));
        L.SetRange(Note, 'login');
        B.SetRange(Note, 'login');
        Observer.Observe('login rows > 0', Format(L.Count() > 0));
        Observer.Observe('login key = login rows', Format(Memo.GetLoginKey() = L.Count()));
        Observer.Observe('login big key = login big rows', Format(Memo.GetLoginBigKey() = B.Count()));
        L.FindLast();
        Observer.Observe('last login row key - login key', Format(L."Entry No." - Memo.GetLoginKey()));
        Observer.Expect('login calls in the session', '1');
        Observer.Expect('login rows > 0', 'Yes');
        Observer.Expect('login key = login rows', 'Yes');
        Observer.Expect('login big key = login big rows', 'Yes');
        Observer.Expect('last login row key - login key', '0');
        Observer.Verify();
    end;

    // The first test of the first codeunit that writes: the login appended one row to each table before it.
    [Test]
    procedure Append_FirstTest_KeyFollowsTheLoginRow()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        B: Record "LT AIL XA Big Log";
        First: Integer;
    begin
        Observer.Observe('login calls in the session', Format(Memo.GetLoginCalls()));
        Observer.Observe('login key > 0', Format(Memo.GetLoginKey() > 0));
        Observer.Observe('login big key > 0', Format(Memo.GetLoginBigKey() > 0));
        L.Note := 'first';
        L.Insert();
        First := L."Entry No.";
        Observer.Observe('key - login key', Format(First - Memo.GetLoginKey()));
        Clear(L);
        L.Note := 'second';
        L.Insert();
        Observer.Observe('second key - first key', Format(L."Entry No." - First));
        Probe.Took(L."Entry No.");
        B.Note := 'first';
        B.Insert();
        Observer.Observe('big key - login big key', Format(B."Entry No." - Memo.GetLoginBigKey()));
        L.Reset();
        L.FindLast();
        Observer.Observe('last row key - second key', Format(L."Entry No." - Memo.GetLastTestKey()));
        L.SetRange(Note, 'login');
        Observer.Observe('login rows = login key', Format(L.Count() = Memo.GetLoginKey()));
        L.FindLast();
        Observer.Observe('last login row key - login key', Format(L."Entry No." - Memo.GetLoginKey()));
        Observer.Expect('login calls in the session', '1');
        Observer.Expect('login key > 0', 'Yes');
        Observer.Expect('login big key > 0', 'Yes');
        Observer.Expect('key - login key', '1');
        Observer.Expect('second key - first key', '1');
        Observer.Expect('big key - login big key', '1');
        Observer.Expect('last row key - second key', '0');
        Observer.Expect('login rows = login key', 'Yes');
        Observer.Expect('last login row key - login key', '0');
        Observer.Verify();
    end;

    // The next test of the same codeunit: the counter goes on from the previous test.
    [Test]
    procedure Append_NextTest_KeyFollowsThePreviousTest()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
    begin
        Observer.Observe('login calls in the session', Format(Memo.GetLoginCalls()));
        L.Insert();
        Observer.Observe('key - previous test key', Format(L."Entry No." - Memo.GetLastTestKey()));
        Probe.Took(L."Entry No.");
        Observer.Expect('login calls in the session', '1');
        Observer.Expect('key - previous test key', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Append_ReadShapes_KeyInEveryForm()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        R: RecordRef;
        F: FieldRef;
        K: Integer;
    begin
        L.Note := 'read';
        L.Insert();
        K := L."Entry No.";
        Probe.Took(K);
        Observer.Observe('Format(Rec)', Probe.Hide(Format(L), K));
        Observer.Observe('Format(RecordId)', Probe.Hide(Format(L.RecordId()), K));
        Observer.Observe('GetPosition', Probe.Hide(L.GetPosition(), K));
        R.GetTable(L);
        F := R.Field(1);
        Observer.Observe('FieldRef.Value = key', Format(Format(F.Value()) = Format(K)));
        Observer.Observe('RecordRef.RecordId = Rec.RecordId', Format(R.RecordId() = L.RecordId()));
        L.SetRecFilter();
        Observer.Observe('SetRecFilter GetFilters', Probe.Hide(L.GetFilters(), K));
        Observer.Observe('SetRecFilter GetView', Probe.Hide(L.GetView(), K));
        Observer.Observe('GetRangeMin = key', Format(L.GetRangeMin("Entry No.") = K));
        Observer.Observe('SetRecFilter Count', Format(L.Count()));
        asserterror L.TestField("Entry No.", 0);
        Observer.Observe('TestField error', Probe.Hide(GetLastErrorText(), K));
        Observer.Observe('TestField code', GetLastErrorCode());
        ClearLastError();
        Observer.Expect('Format(Rec)', '<key>\tread');
        Observer.Expect('Format(RecordId)', 'LT AIL XA Log: <key>');
        Observer.Expect('GetPosition', 'Entry No.=CONST(<key>)');
        Observer.Expect('FieldRef.Value = key', 'Yes');
        Observer.Expect('RecordRef.RecordId = Rec.RecordId', 'Yes');
        Observer.Expect('SetRecFilter GetFilters', 'Entry No.: <key>');
        Observer.Expect('SetRecFilter GetView', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(<key>))');
        Observer.Expect('GetRangeMin = key', 'Yes');
        Observer.Expect('SetRecFilter Count', '1');
        Observer.Expect('TestField error', 'Entry No. must be equal to ''0''  in LT AIL XA Log: Entry No.=<key>. Current value is ''<key>''.');
        Observer.Expect('TestField code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure Append_InsertAgain_Duplicate()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        K: Integer;
    begin
        L.Insert();
        K := L."Entry No.";
        Probe.Took(K);
        asserterror L.Insert();
        Observer.Observe('error', Probe.Hide(GetLastErrorText(), K));
        Observer.Observe('code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('key after = key', Format(L."Entry No." = K));
        Observer.Expect('error', 'The record in table LT AIL XA Log already exists. Identification fields and values: Entry No.=''<key>''');
        Observer.Expect('code', 'DB:RecordExists');
        Observer.Expect('key after = key', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Append_InitThenInsertAgain_Duplicate()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        K: Integer;
    begin
        L.Insert();
        K := L."Entry No.";
        Probe.Took(K);
        L.Init();
        Observer.Observe('key after Init = key', Format(L."Entry No." = K));
        L.Note := 'second';
        asserterror L.Insert();
        Observer.Observe('error', Probe.Hide(GetLastErrorText(), K));
        Observer.Observe('code', GetLastErrorCode());
        ClearLastError();
        Observer.Expect('key after Init = key', 'Yes');
        Observer.Expect('error', 'The record in table LT AIL XA Log already exists. Identification fields and values: Entry No.=''<key>''');
        Observer.Expect('code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Append_InsertACopy_Duplicate()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        L2: Record "LT AIL XA Log";
        K: Integer;
    begin
        L.Insert();
        K := L."Entry No.";
        Probe.Took(K);
        L2 := L;
        Observer.Observe('copy key = key', Format(L2."Entry No." = K));
        asserterror L2.Insert();
        Observer.Observe('error', Probe.Hide(GetLastErrorText(), K));
        Observer.Observe('code', GetLastErrorCode());
        ClearLastError();
        Observer.Expect('copy key = key', 'Yes');
        Observer.Expect('error', 'The record in table LT AIL XA Log already exists. Identification fields and values: Entry No.=''<key>''');
        Observer.Expect('code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Append_GetByTheKey()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        L2: Record "LT AIL XA Log";
        K: Integer;
    begin
        L.Note := 'get';
        L.Insert();
        K := L."Entry No.";
        Probe.Took(K);
        Observer.Observe('Get(key)', Format(L2.Get(K)));
        Observer.Observe('Note', L2.Note);
        Observer.Observe('RecordId equal', Format(L2.RecordId() = L.RecordId()));
        L.Note := 'modified';
        L.Modify();
        Clear(L2);
        L2.Get(K);
        Observer.Observe('Note after Modify', L2.Note);
        Observer.Observe('Get(key + 1)', Format(L2.Get(K + 1)));
        Observer.Expect('Get(key)', 'Yes');
        Observer.Expect('Note', 'get');
        Observer.Expect('RecordId equal', 'Yes');
        Observer.Expect('Note after Modify', 'modified');
        Observer.Expect('Get(key + 1)', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Append_Mark_TwoAppends()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        K: Integer;
    begin
        L.Insert();
        K := L."Entry No.";
        L.Mark(true);
        Observer.Observe('Mark after Mark(true)', Format(L.Mark()));
        L."Entry No." := 0;
        L.Insert();
        Probe.Took(L."Entry No.");
        Observer.Observe('second key - first key', Format(L."Entry No." - K));
        Observer.Observe('Mark of the second append', Format(L.Mark()));
        L.MarkedOnly(true);
        Observer.Observe('MarkedOnly Count', Format(L.Count()));
        L.FindFirst();
        Observer.Observe('marked row = first append', Format(L."Entry No." = K));
        Observer.Expect('Mark after Mark(true)', 'Yes');
        Observer.Expect('second key - first key', '1');
        Observer.Expect('Mark of the second append', 'No');
        Observer.Expect('MarkedOnly Count', '1');
        Observer.Expect('marked row = first append', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Append_RecordIds_TwoAppends()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        R: RecordId;
        Lst: List of [RecordId];
        D: Dictionary of [RecordId, Integer];
    begin
        L.Insert();
        R := L.RecordId();
        Lst.Add(L.RecordId());
        D.Add(L.RecordId(), 1);
        L."Entry No." := 0;
        L.Insert();
        Probe.Took(L."Entry No.");
        Observer.Observe('RecordIds equal', Format(R = L.RecordId()));
        Observer.Observe('List contains the second', Format(Lst.Contains(L.RecordId())));
        D.Add(L.RecordId(), 2);
        Observer.Observe('Dictionary count', Format(D.Count()));
        Observer.Expect('RecordIds equal', 'No');
        Observer.Expect('List contains the second', 'No');
        Observer.Expect('Dictionary count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Append_FilterARecordIdField()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        C: Record "LT AIL Hold";
        R: RecordId;
    begin
        C.DeleteAll();
        L.Insert();
        R := L.RecordId();
        C.K := 1;
        C.Rid := L.RecordId();
        C.Insert();
        L."Entry No." := 0;
        L.Insert();
        Probe.Took(L."Entry No.");
        C.SetRange(Rid, L.RecordId());
        Observer.Observe('rows with the second RecordId', Format(C.Count()));
        C.SetRange(Rid, R);
        Observer.Observe('rows with the first RecordId', Format(C.Count()));
        Observer.Expect('rows with the second RecordId', '0');
        Observer.Expect('rows with the first RecordId', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Append_CopyTheRecFilter()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        C: Record "LT AIL Hold";
        K: Integer;
    begin
        C.DeleteAll();
        L.Insert();
        K := L."Entry No.";
        Probe.Took(K);
        C.K := K - 1;
        C.Insert();
        C.K := K;
        C.Insert();
        C.K := K + 1;
        C.Insert();
        L.SetRecFilter();
        L.CopyFilter("Entry No.", C.K);
        Observer.Observe('Hold rows in the filter', Format(C.Count()));
        C.FindFirst();
        Observer.Observe('the row is the key', Format(C.K = K));
        Observer.Expect('Hold rows in the filter', '1');
        Observer.Expect('the row is the key', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Append_InsertTrueThenRecordRef()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        R: RecordRef;
        K: Integer;
        K2: Integer;
    begin
        L.Note := 'true';
        L.Insert(true);
        K := L."Entry No.";
        Observer.Observe('Insert(true) key > 0', Format(K > 0));
        R.Open(Database::"LT AIL XA Log");
        R.Insert();
        K2 := R.Field(1).Value();
        Probe.Took(K2);
        Observer.Observe('RecordRef key - Insert(true) key', Format(K2 - K));
        Observer.Expect('Insert(true) key > 0', 'Yes');
        Observer.Expect('RecordRef key - Insert(true) key', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Append_FromAnInsertEvent()
    var
        Observer: Codeunit "Probe Observer";
        W: Record "LT AIL XA Watched";
        L: Record "LT AIL XA Log";
        L2: Record "LT AIL XA Log";
        Before: Integer;
    begin
        W.DeleteAll();
        Before := Memo.GetLastTestKey();
        W.K := 'W';
        W.Insert();
        Observer.Observe('event key - previous test key', Format(Memo.GetEventKey() - Before));
        L.Insert();
        Probe.Took(L."Entry No.");
        Observer.Observe('key - event key', Format(L."Entry No." - Memo.GetEventKey()));
        Observer.Observe('Get(event key)', Format(L2.Get(Memo.GetEventKey())));
        Observer.Observe('event row Note', L2.Note);
        Observer.Expect('event key - previous test key', '1');
        Observer.Expect('key - event key', '1');
        Observer.Expect('Get(event key)', 'Yes');
        Observer.Expect('event row Note', 'W');
        Observer.Verify();
    end;
}

// The next test codeunit: is the login raised again, and where does the counter go on from.
codeunit 99933 "LT AIL Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT AIL Probe";
        Memo: Codeunit "LT AIL XA Memo";

    [Test]
    procedure Append_NextCodeunit_KeyFollowsThePreviousCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        L: Record "LT AIL XA Log";
        B: Record "LT AIL XA Big Log";
    begin
        Observer.Observe('login calls in the session', Format(Memo.GetLoginCalls()));
        L.Insert();
        Observer.Observe('key - last key of the previous codeunit', Format(L."Entry No." - Memo.GetLastTestKey()));
        Probe.Took(L."Entry No.");
        B.Insert();
        Observer.Observe('big key > login big key', Format(B."Entry No." > Memo.GetLoginBigKey()));
        Observer.Expect('login calls in the session', '1');
        Observer.Expect('key - last key of the previous codeunit', '1');
        Observer.Expect('big key > login big key', 'Yes');
        Observer.Verify();
    end;
}
