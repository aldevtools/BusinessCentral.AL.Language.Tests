// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: own table 73548, Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: SetFilter on a Date field with a literal TEXT (no %1): the session's own formatted date (Format(D) and Format(D, 0, 0..9)), custom formats, 6 and 8 digit forms,
//   separators, month names, operators with those texts, an empty text, '', <>'', blanks, date words and formulas (T, W, CM, 1M ...), count and GetFilter, or the error text and code
// Settles issue 130 reasons 7, 14, 21, 22 (SetFilter: text filter value for Date: an empty '', a formula such as 1M, a region's date format)
// BC versions: 29 (27 and 28 by CI)

codeunit 56601 "LT P130 Date Filters Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // al-runtime-rs backlog (partner gap, owner 2026-10-20, writer QA): a TEMPORARY record's Time and DateTime fields holding milliseconds that the SQL
    // column of a database table rounds (1/300 s; .999 rolls over, see BT_DateTimeAndTime_MillisecondsAfterWrite above): the value after assignment,
    // after Insert (the variable), after Get, a SetRange on the exact value, and after Modify then Get. Each value is Format(Tm, 0, 9)|Format(Dtm, 0, 9).
    // Measured on 27.5, 28.5 and 29.0 (the same): a temporary table keeps the milliseconds whole (.001, .998, .999, 23:59:59.999 do not round or roll
    // over); the rounding happens when the value is written to a database table (Insert of TransferFields, Copy or := of the temporary record).
    local procedure TmDtm(var R: Record "LT P130 Filter Row"): Text
    begin
        exit(Format(R.Tm, 0, 9) + '|' + Format(R.Dtm, 0, 9));
    end;

    [Test]
    procedure QA_TempRecord_Milliseconds_InsertGetModify()
    var
        Observer: Codeunit "Probe Observer";
        TempR: Record "LT P130 Filter Row" temporary;
        Ms: List of [Integer];
        M: Integer;
        T: Time;
        DT: DateTime;
        N: Text;
    begin
        Ms.AddRange(1, 998, 999);
        foreach M in Ms do begin
            N := Format(M) + ' ';
            T := 000000T + M;
            DT := CreateDateTime(20240325D, T);
            TempR.Init();
            TempR.Id := M;
            TempR.Tm := T;
            TempR.Dtm := DT;
            Observer.Observe(N + 'assign', TmDtm(TempR));
            TempR.Insert();
            Observer.Observe(N + 'insert', TmDtm(TempR));
            TempR.Init();
            TempR.Get(M);
            Observer.Observe(N + 'get', TmDtm(TempR) + '|' + Format(TempR.Tm = T) + '|' + Format(TempR.Dtm = DT));
            TempR.SetRange(Tm, T);
            Observer.Observe(N + 'setrange tm', Format(TempR.Count()));
            TempR.SetRange(Tm);
            TempR.SetRange(Dtm, DT);
            Observer.Observe(N + 'setrange dtm', Format(TempR.Count()));
            TempR.SetRange(Dtm);
            TempR.Get(M);
            TempR.Tm := 000001T + M;
            TempR.Dtm := CreateDateTime(20240326D, 000001T + M);
            TempR.Modify();
            TempR.Init();
            TempR.Get(M);
            Observer.Observe(N + 'modify get', TmDtm(TempR));
        end;
        TempR.Init();
        TempR.Id := 5000;
        TempR.Tm := 235959.999T;
        TempR.Dtm := CreateDateTime(20240325D, 235959.999T);
        TempR.Insert();
        TempR.Init();
        TempR.Get(5000);
        Observer.Observe('235959.999 get', TmDtm(TempR));
        Observer.Expect('1 assign', '00:00:00.001|2024-03-25T00:00:00.001Z');
        Observer.Expect('1 insert', '00:00:00.001|2024-03-25T00:00:00.001Z');
        Observer.Expect('1 get', '00:00:00.001|2024-03-25T00:00:00.001Z|Yes|Yes');
        Observer.Expect('1 setrange tm', '1');
        Observer.Expect('1 setrange dtm', '1');
        Observer.Expect('1 modify get', '00:00:01.001|2024-03-26T00:00:01.001Z');
        Observer.Expect('998 assign', '00:00:00.998|2024-03-25T00:00:00.998Z');
        Observer.Expect('998 insert', '00:00:00.998|2024-03-25T00:00:00.998Z');
        Observer.Expect('998 get', '00:00:00.998|2024-03-25T00:00:00.998Z|Yes|Yes');
        Observer.Expect('998 setrange tm', '1');
        Observer.Expect('998 setrange dtm', '1');
        Observer.Expect('998 modify get', '00:00:01.998|2024-03-26T00:00:01.998Z');
        Observer.Expect('999 assign', '00:00:00.999|2024-03-25T00:00:00.999Z');
        Observer.Expect('999 insert', '00:00:00.999|2024-03-25T00:00:00.999Z');
        Observer.Expect('999 get', '00:00:00.999|2024-03-25T00:00:00.999Z|Yes|Yes');
        Observer.Expect('999 setrange tm', '1');
        Observer.Expect('999 setrange dtm', '1');
        Observer.Expect('999 modify get', '00:00:01.999|2024-03-26T00:00:01.999Z');
        Observer.Expect('235959.999 get', '23:59:59.999|2024-03-25T23:59:59.999Z');
        Observer.Verify();
    end;

    local procedure KeyTime(var K: Record "LT RH Time Key Row"): Text
    begin
        exit(K."Entry Code" + '|' + Format(K."Entry Time", 0, 9) + '|' + Format(K."Entry Time" - 000000T) + '|' + K.Note);
    end;

    local procedure GetTime(var Observer: Codeunit "Probe Observer"; Name: Text; Code: Code[20]; T: Time)
    var
        K: Record "LT RH Time Key Row";
    begin
        if K.Get(Code, T) then
            Observer.Observe(Name, 'found|' + KeyTime(K))
        else
            Observer.Observe(Name, 'not found');
    end;

    // al-runner issue 5689: a Time primary key field written with milliseconds the SQL column rounds (.001 -> .000, .002 -> .003, 23:59:59.999 -> midnight):
    // what Insert answers, what the record variable holds after Insert, which values Get finds the row by, what FindFirst reads back, a second Insert whose value
    // rounds to the same key, Modify, Rename and Delete through the unrounded value.
    // Measured on 27.5, 28.5 and 29.0 (the same): the variable keeps .001 after Insert, Get with .001 or .000 finds the row and reads 10:00:00; Insert with a
    // return value of a key that rounds to an existing one answers false; without a return value the Insert raises nothing and the duplicate error
    // (DB:RecordExists) comes at the next read of the table (Count).
    [Test]
    procedure RH_TimeKey_Milliseconds_InsertGet()
    var
        Observer: Codeunit "Probe Observer";
        K: Record "LT RH Time Key Row";
        Stage: Text;
        Cnt: Integer;
    begin
        K.DeleteAll();
        K.Init();
        K."Entry Code" := 'A';
        K."Entry Time" := 100000T + 1;
        K.Note := 'first';
        Observer.Observe('insert', Format(K.Insert(true)));
        Observer.Observe('var after insert', KeyTime(K));
        GetTime(Observer, 'get .001', 'A', 100000T + 1);
        GetTime(Observer, 'get .000', 'A', 100000T);
        GetTime(Observer, 'get .002', 'A', 100000T + 2);
        K.Reset();
        K.FindFirst();
        Observer.Observe('findfirst', KeyTime(K));
        Observer.Observe('count', Format(K.Count()));
        K.SetRange("Entry Time", 100000T + 1);
        Observer.Observe('setrange .001 count', Format(K.Count()));
        K.Reset();

        K.Init();
        K."Entry Code" := 'A';
        K."Entry Time" := 100000T;
        K.Note := 'second';
        Observer.Observe('insert .000 return', Format(K.Insert()));
        // Insert without a return value: where the duplicate key error is raised (Stage names the last step that ran).
        ClearLastError();
        asserterror begin
            Stage := 'insert';
            K.Init();
            K."Entry Code" := 'A';
            K."Entry Time" := 100000T;
            K.Note := 'third';
            K.Insert();
            Stage := 'count';
            K.Reset();
            Cnt := K.Count();
            Stage := 'done';
        end;
        Observer.Observe('plain insert .000 stage', Stage);
        Observer.ObserveError('plain insert .000 error');
        K.Reset();
        Observer.Observe('count after duplicate', Format(K.Count()));
        if K.FindSet() then
            repeat
                Observer.Observe('row after duplicate', KeyTime(K));
            until K.Next() = 0;

        K.Init();
        K."Entry Code" := 'A';
        K."Entry Time" := 100000T + 2;
        K.Note := 'two';
        Observer.Observe('insert .002', Format(K.Insert()));
        GetTime(Observer, 'get .003', 'A', 100000T + 3);
        GetTime(Observer, 'get .002 after', 'A', 100000T + 2);
        K.Reset();
        Observer.Observe('count after .002', Format(K.Count()));

        K.Init();
        K."Entry Code" := 'B';
        K."Entry Time" := 235959.999T;
        K.Note := 'late';
        Observer.Observe('insert .999', Format(K.Insert()));
        GetTime(Observer, 'get .999', 'B', 235959.999T);
        GetTime(Observer, 'get midnight', 'B', 000000T);
        Observer.Expect('insert', 'Yes');
        Observer.Expect('var after insert', 'A|10:00:00.001|36000001|first');
        Observer.Expect('get .001', 'found|A|10:00:00|36000000|first');
        Observer.Expect('get .000', 'found|A|10:00:00|36000000|first');
        Observer.Expect('get .002', 'not found');
        Observer.Expect('findfirst', 'A|10:00:00|36000000|first');
        Observer.Expect('count', '1');
        Observer.Expect('setrange .001 count', '1');
        Observer.Expect('insert .000 return', 'No');
        Observer.Expect('plain insert .000 stage', 'count');
        Observer.Expect('plain insert .000 error|text', 'The record in table LT RH Time Key Row already exists. Identification fields and values: Entry Code=''A'',Entry Time=''10:00:00 AM''');
        Observer.Expect('plain insert .000 error|code', 'DB:RecordExists');
        Observer.Expect('count after duplicate', '0');
        Observer.Expect('insert .002', 'Yes');
        Observer.Expect('get .003', 'found|A|10:00:00.003|36000003|two');
        Observer.Expect('get .002 after', 'found|A|10:00:00.003|36000003|two');
        Observer.Expect('count after .002', '1');
        Observer.Expect('insert .999', 'Yes');
        Observer.Expect('get .999', 'found|B|00:00:00|0|late');
        Observer.Expect('get midnight', 'found|B|00:00:00|0|late');
        Observer.Verify();
    end;

    // The same for a DateTime primary key field.
    [Test]
    procedure RH_DateTimeKey_Milliseconds_InsertGet()
    var
        Observer: Codeunit "Probe Observer";
        K: Record "LT RH DateTime Key Row";
        Base: DateTime;
        Stage: Text;
        Cnt: Integer;
    begin
        Base := CreateDateTime(20240325D, 100000T);
        K.DeleteAll();
        K.Init();
        K."At" := Base + 1;
        K.Note := 'first';
        Observer.Observe('insert', Format(K.Insert()));
        Observer.Observe('var after insert', Format(K."At", 0, 9));
        Clear(K);
        Observer.Observe('get .001', Format(K.Get(Base + 1)) + '|' + Format(K."At", 0, 9));
        Clear(K);
        Observer.Observe('get .000', Format(K.Get(Base)) + '|' + Format(K."At", 0, 9));
        K.Reset();
        K.FindFirst();
        Observer.Observe('findfirst', Format(K."At", 0, 9) + '|' + Format(K."At" - Base));
        K.Init();
        K."At" := Base;
        K.Note := 'second';
        Observer.Observe('insert .000 return', Format(K.Insert()));
        ClearLastError();
        asserterror begin
            Stage := 'insert';
            K.Init();
            K."At" := Base;
            K.Note := 'third';
            K.Insert();
            Stage := 'count';
            K.Reset();
            Cnt := K.Count();
            Stage := 'done';
        end;
        Observer.Observe('plain insert .000 stage', Stage);
        Observer.ObserveError('plain insert .000 error');
        K.Reset();
        Observer.Observe('count after duplicate', Format(K.Count()));
        K.Init();
        K."At" := CreateDateTime(20240325D, 235959.999T);
        K.Note := 'late';
        Observer.Observe('insert .999', Format(K.Insert()));
        Clear(K);
        Observer.Observe('get next day', Format(K.Get(CreateDateTime(20240326D, 000000T))) + '|' + Format(K."At", 0, 9));
        K.Reset();
        Observer.Observe('count', Format(K.Count()));
        if K.FindSet() then
            repeat
                Observer.Observe('row', Format(K."At", 0, 9) + '|' + K.Note);
            until K.Next() = 0;
        Observer.Expect('insert', 'Yes');
        Observer.Expect('var after insert', '2024-03-25T10:00:00.001Z');
        Observer.Expect('get .001', 'Yes|2024-03-25T10:00:00Z');
        Observer.Expect('get .000', 'Yes|2024-03-25T10:00:00Z');
        Observer.Expect('findfirst', '2024-03-25T10:00:00Z|');
        Observer.Expect('insert .000 return', 'No');
        Observer.Expect('plain insert .000 stage', 'count');
        Observer.Expect('plain insert .000 error|text', 'The record in table LT RH DateTime Key Row already exists. Identification fields and values: At=''03/25/24 10:00 AM''');
        Observer.Expect('plain insert .000 error|code', 'DB:RecordExists');
        Observer.Expect('count after duplicate', '0');
        Observer.Expect('insert .999', 'Yes');
        Observer.Expect('get next day', 'Yes|2024-03-26T00:00:00Z');
        Observer.Expect('count', '1');
        Observer.Expect('row', '2024-03-26T00:00:00Z|late');
        Observer.Verify();
    end;
}
