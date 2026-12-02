// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: own tables 70031 to 70036, own log and subscriber codeunits 70037 and 70038, Probe Observer 69160
// Probe: measured on Business Central 27.5, 28.5 and 29.0 (the corpus CI legs); the three agree on every cell, so no version guard. Every literal asserted below is what those tiers produced.
// Facts: a Date or DateTime in the year 1753 written to a field of a database table. The SQL datetime column cannot hold it; the corpus already pins
//   the error text and code of an Insert of 1753-01-01 (record/filters/P130DateFilters.al, BT_DateAndDateTime_SqlRangeOnInsert). These tests measure
//   the other dates of 1753, 1752-12-31, 1754-01-01 (the first year after: accepted), closing dates, DateTimes on a one-digit and a two-digit 12-hour
//   clock hour (the error text pads the hour to two digits: 01:00 AM, 12:00 AM for 00:00:01) and at the edge of the year
//   (1753-12-31 23:59:59.999 is refused like every other 1753 value, it is not rounded into 1754; 1754-01-01 00:00:00.001 is accepted), for Insert,
//   Modify (plain, Modify(true) with a table trigger, with an event subscriber, `if not Modify()`), Validate then Modify, ModifyAll, Rename of a Date
//   and a DateTime key, a table with a Blob field, a temporary record, a Date FlowFilter field and filters on a Date and a DateTime field.
//   Each cell is `<op>|<value>|stage` (the last statement the code reached before the error: `next` for an Insert, where the error shows at the
//   next access of the table, `modify`, `modifyall`, `rename` and `insert` for a table with a Blob field, where the write itself raises it; `after`
//   when the write succeeded), `|text`, `|code` (GetLastErrorText and GetLastErrorCode inside asserterror) and `|row` (row 1 after the asserterror).
//   A temporary record, a FlowFilter and a filter on a 1753 value raise no error. The error of an Insert reaches the table triggers and subscribers
//   (the log shows `beforeInsert;afterInsert;`), the error of a Modify stops before the after-event (`beforeModify;`).
//   Dates before 1753 (1700-01-01, 1752-12-31) and DateTimes (1700-01-01 12:00, 1752-12-31 23:59) fail like 1753: Insert at the next access, Modify at the Modify call,
//   same text and code. After the error of a Modify(true) on a table with an OnModify trigger the record variable keeps the assigned Date and the trigger's
//   Hits (10) while the stored row has the old Date and Hits 0 (Kept_RecordAfterModifyError).
// BC versions: 27, 28 and 29

codeunit 56604 "LT SD Floor 1753 Rename"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        KeptRec: Record "LT SD Floor Trig";

    local procedure Seed()
    var
        Row: Record "LT SD Floor Row";
        Trig: Record "LT SD Floor Trig";
        Sub: Record "LT SD Floor Sub";
        Blob: Record "LT SD Floor Blob";
        DateKey: Record "LT SD Floor Date Key";
        DtKey: Record "LT SD Floor DateTime Key";
        Log: Codeunit "LT SD Floor Log";
        Old: DateTime;
    begin
        Row.DeleteAll();
        Trig.DeleteAll();
        Sub.DeleteAll();
        Blob.DeleteAll();
        DateKey.DeleteAll();
        DtKey.DeleteAll();
        Old := CreateDateTime(20240102D, 120000T);
        Row.Id := 1;
        Row.Dt := 20240102D;
        Row.Dtm := Old;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Trig.Id := 1;
        Trig.Dt := 20240102D;
        Trig.Dtm := Old;
        Trig.Insert();
        Sub.Id := 1;
        Sub.Dt := 20240102D;
        Sub.Dtm := Old;
        Sub.Insert();
        Blob.Id := 1;
        Blob.Dt := 20240102D;
        Blob.Dtm := Old;
        Blob.Insert();
        DateKey.Dk := 20240102D;
        DateKey.Insert();
        DtKey.Dtk := Old;
        DtKey.Insert();
        Log.Clear();
        Commit();
    end;

    local procedure SeedX()
    var
        TL: Record "LT SD Floor Trig Log";
        TR: Record "LT SD Floor Trig Raise";
        TS: Record "LT SD Floor Trig SetDt";
        S2: Record "LT SD Floor Sub Read";
        Blob: Record "LT SD Floor Blob";
        DateKey: Record "LT SD Floor Date Key";
        DtKey: Record "LT SD Floor DateTime Key";
        Log: Codeunit "LT SD Floor Log";
        Old: DateTime;
    begin
        TL.DeleteAll();
        TR.DeleteAll();
        TS.DeleteAll();
        S2.DeleteAll();
        Blob.DeleteAll();
        DateKey.DeleteAll();
        DtKey.DeleteAll();
        Old := CreateDateTime(20240102D, 120000T);
        TL.Id := 1;
        TL.Dt := 20240102D;
        TL.Dtm := Old;
        TL.Insert();
        TR.Id := 1;
        TR.Dt := 20240102D;
        TR.Dtm := Old;
        TR.Insert();
        TS.Id := 1;
        TS.Dt := 20240102D;
        TS.Dtm := Old;
        TS.Insert();
        S2.Id := 1;
        S2.Dt := 20240102D;
        S2.Dtm := Old;
        S2.Insert();
        Blob.Id := 1;
        Blob.Dt := 20240102D;
        Blob.Dtm := Old;
        Blob.Insert();
        DateKey.Dk := 20240102D;
        DateKey.Insert();
        DtKey.Dtk := Old;
        DtKey.Insert();
        Log.Clear();
        Commit();
    end;

    local procedure XAttempt(Which: Text; var Stage: Text)
    var
        TL: Record "LT SD Floor Trig Log";
        TR: Record "LT SD Floor Trig Raise";
        TS: Record "LT SD Floor Trig SetDt";
        S2: Record "LT SD Floor Sub Read";
        Blob: Record "LT SD Floor Blob";
        DateKey: Record "LT SD Floor Date Key";
        DtKey: Record "LT SD Floor DateTime Key";
        Out: OutStream;
    begin
        Stage := 'start';
        case Which of
            'tl-1753', 'tl-1754', 'tl-1753-notrig':
                begin
                    TL.Get(1);
                    if Which = 'tl-1754' then
                        TL.Dt := 17540101D
                    else
                        TL.Dt := 17530615D;
                    Stage := 'modify';
                    TL.Modify(Which <> 'tl-1753-notrig');
                end;
            'tr-1753', 'tr-1754':
                begin
                    TR.Get(1);
                    if Which = 'tr-1754' then
                        TR.Dt := 17540101D
                    else
                        TR.Dt := 17530615D;
                    Stage := 'modify';
                    TR.Modify(true);
                end;
            'ts-sets-1753', 'ts-1753-set-ok':
                begin
                    TS.Get(1);
                    if Which = 'ts-sets-1753' then
                        TS.Dt := 20240103D
                    else
                        TS.Dt := 17530615D;
                    Stage := 'modify';
                    TS.Modify(true);
                end;
            's2-insert-1753', 's2-insert-1754':
                begin
                    S2.Id := 900;
                    if Which = 's2-insert-1754' then
                        S2.Dt := 17540101D
                    else
                        S2.Dt := 17530615D;
                    Stage := 'insert';
                    S2.Insert(true);
                end;
            'blob-content-1753', 'blob-content-1754':
                begin
                    Blob.Id := 900;
                    if Which = 'blob-content-1754' then
                        Blob.Dt := 17540101D
                    else
                        Blob.Dt := 17530615D;
                    Blob.Payload.CreateOutStream(Out);
                    Out.WriteText('payload');
                    Stage := 'insert';
                    Blob.Insert();
                end;
            'dk-absent-1753', 'dk-absent-1754':
                begin
                    DateKey.Dk := 20250505D;
                    Stage := 'rename';
                    if Which = 'dk-absent-1754' then
                        DateKey.Rename(17540101D)
                    else
                        DateKey.Rename(17530615D);
                end;
            'dtk-absent-1753', 'dtk-absent-1754':
                begin
                    DtKey.Dtk := CreateDateTime(20250505D, 120000T);
                    Stage := 'rename';
                    if Which = 'dtk-absent-1754' then
                        DtKey.Rename(CreateDateTime(17540101D, 030000T))
                    else
                        DtKey.Rename(CreateDateTime(17530615D, 030000T));
                end;
        end;
        Stage := 'next';
        XState(Which);
        Stage := 'after';
        Error('no error');
    end;

    local procedure XState(Which: Text): Text
    var
        TL: Record "LT SD Floor Trig Log";
        TR: Record "LT SD Floor Trig Raise";
        TS: Record "LT SD Floor Trig SetDt";
        S2: Record "LT SD Floor Sub Read";
        Blob: Record "LT SD Floor Blob";
        DateKey: Record "LT SD Floor Date Key";
        DtKey: Record "LT SD Floor DateTime Key";
    begin
        case CopyStr(Which, 1, 2) of
            'tl':
                begin
                    TL.Get(1);
                    exit(Format(TL.Dt, 0, 9));
                end;
            'tr':
                begin
                    TR.Get(1);
                    exit(Format(TR.Dt, 0, 9));
                end;
            'ts':
                begin
                    TS.Get(1);
                    exit(Format(TS.Dt, 0, 9));
                end;
            's2':
                begin
                    exit(Format(S2.Count()) + '|' + Format(S2.Get(900)));
                end;
            'bl':
                begin
                    exit(Format(Blob.Count()) + '|' + Format(Blob.Get(900)));
                end;
            'dk':
                begin
                    exit(Format(DateKey.Count()) + '|' + Format(DateKey.FindFirst()) + '|' + Format(DateKey.Dk, 0, 9));
                end;
            'dt':
                begin
                    exit(Format(DtKey.Count()) + '|' + Format(DtKey.FindFirst()) + '|' + Format(DtKey.Dtk, 0, 9));
                end;
        end;
    end;

    local procedure XCell(var Observer: Codeunit "Probe Observer"; Which: Text)
    var
        Log: Codeunit "LT SD Floor Log";
        Stage: Text;
    begin
        SeedX();
        asserterror XAttempt(Which, Stage);
        Observer.Observe(Which + '|stage', Stage);
        Observer.ObserveError(Which);
        Observer.Observe(Which + '|log', Log.Dump());
        Observer.Observe(Which + '|state', XState(Which));
    end;

    local procedure KeyCell(var Observer: Codeunit "Probe Observer"; Op: Text; D: Date; Next: Text)
    var
        DateKey: Record "LT SD Floor Date Key";
        Stage: Text;
        Name: Text;
    begin
        Name := 'dk ' + Op + ' ' + Format(D, 0, 9);
        if Next <> 'get' then
            Name += ' n=' + Next;
        Seed();
        asserterror AttemptDateKey(Op, D, Next, Stage);
        Observer.Observe(Name + '|stage', Stage);
        Observer.ObserveError(Name);
        DateKey.FindFirst();
        Observer.Observe(Name + '|key', Format(DateKey.Dk, 0, 9) + '|' + Format(DateKey.Count()));
    end;

    local procedure DtKeyCell(var Observer: Codeunit "Probe Observer"; Op: Text; D: Date; T: Time; Next: Text)
    var
        DtKey: Record "LT SD Floor DateTime Key";
        Stage: Text;
        Name: Text;
        Stamp: DateTime;
    begin
        Stamp := CreateDateTime(D, T);
        Name := 'dtk ' + Op + ' ' + Format(Stamp, 0, 9);
        if Next <> 'get' then
            Name += ' n=' + Next;
        Seed();
        asserterror AttemptDtKey(Op, Stamp, Next, Stage);
        Observer.Observe(Name + '|stage', Stage);
        Observer.ObserveError(Name);
        DtKey.FindFirst();
        Observer.Observe(Name + '|key', Format(DtKey.Dtk, 0, 9) + '|' + Format(DtKey.Count()));
    end;

    local procedure AttemptDateKey(Op: Text; D: Date; Next: Text; var Stage: Text)
    var
        R: Record "LT SD Floor Date Key";
        Back: Record "LT SD Floor Date Key";
        Other: Record "LT SD Floor Row";
        Counted: Integer;
    begin
        Stage := 'start';
        case Op of
            'insert':
                begin
                    R.Dk := D;
                    Stage := 'insert';
                    R.Insert();
                end;
            'rename':
                begin
                    R.Get(20240102D);
                    Stage := 'rename';
                    R.Rename(D);
                end;
        end;
        Stage := 'next';
        case Next of
            'get':
                Back.Get(D);
            'other':
                Counted := Other.Count();
            'commit':
                Commit();
        end;
        Stage := 'after';
        Error('stored:' + Format(Back.Dk, 0, 9) + '|' + Format(R.Dk, 0, 9));
    end;

    local procedure AttemptDtKey(Op: Text; Stamp: DateTime; Next: Text; var Stage: Text)
    var
        R: Record "LT SD Floor DateTime Key";
        Back: Record "LT SD Floor DateTime Key";
        Other: Record "LT SD Floor Row";
        Counted: Integer;
    begin
        Stage := 'start';
        case Op of
            'insert':
                begin
                    R.Dtk := Stamp;
                    Stage := 'insert';
                    R.Insert();
                end;
            'rename':
                begin
                    R.Get(CreateDateTime(20240102D, 120000T));
                    Stage := 'rename';
                    R.Rename(Stamp);
                end;
        end;
        Stage := 'next';
        case Next of
            'get':
                Back.Get(Stamp);
            'other':
                Counted := Other.Count();
            'commit':
                Commit();
        end;
        Stage := 'after';
        Error('stored:' + Format(Back.Dtk, 0, 9) + '|' + Format(R.Dtk, 0, 9));
    end;

    [Test]
    procedure Extra_RenameAbsentKey_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 'dk-absent-1753');
        XCell(Observer, 'dk-absent-1754');
        Observer.Expect('dk-absent-1753|stage', 'rename');
        Observer.Expect('dk-absent-1753|text', 'The LT SD Floor Date Key does not exist. Identification fields and values: Dk=''05/05/25''');
        Observer.Expect('dk-absent-1753|code', 'DB:RecordNotFound');
        Observer.Expect('dk-absent-1753|log', '');
        Observer.Expect('dk-absent-1753|state', '1|Yes|2024-01-02');
        Observer.Expect('dk-absent-1754|stage', 'rename');
        Observer.Expect('dk-absent-1754|text', 'The LT SD Floor Date Key does not exist. Identification fields and values: Dk=''05/05/25''');
        Observer.Expect('dk-absent-1754|code', 'DB:RecordNotFound');
        Observer.Expect('dk-absent-1754|log', '');
        Observer.Expect('dk-absent-1754|state', '1|Yes|2024-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure Extra_RenameAbsentKey_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 'dtk-absent-1753');
        XCell(Observer, 'dtk-absent-1754');
        Observer.Expect('dtk-absent-1753|stage', 'rename');
        Observer.Expect('dtk-absent-1753|text', 'The LT SD Floor DateTime Key does not exist. Identification fields and values: Dtk=''05/05/25 12:00 PM''');
        Observer.Expect('dtk-absent-1753|code', 'DB:RecordNotFound');
        Observer.Expect('dtk-absent-1753|log', '');
        Observer.Expect('dtk-absent-1753|state', '1|Yes|2024-01-02T12:00:00Z');
        Observer.Expect('dtk-absent-1754|stage', 'rename');
        Observer.Expect('dtk-absent-1754|text', 'The LT SD Floor DateTime Key does not exist. Identification fields and values: Dtk=''05/05/25 12:00 PM''');
        Observer.Expect('dtk-absent-1754|code', 'DB:RecordNotFound');
        Observer.Expect('dtk-absent-1754|log', '');
        Observer.Expect('dtk-absent-1754|state', '1|Yes|2024-01-02T12:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_DateKey_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyCell(Observer, 'rename', 17530102D, 'get');
        KeyCell(Observer, 'rename', 17530615D, 'get');
        KeyCell(Observer, 'rename', 17531231D, 'get');
        KeyCell(Observer, 'rename', 17540101D, 'get');
        KeyCell(Observer, 'rename', 17530101D, 'get');
        Observer.Expect('dk rename 1753-01-02|stage', 'rename');
        Observer.Expect('dk rename 1753-01-02|text', 'Cannot write the value 01/02/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-01-02|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-01-02|key', '2024-01-02|1');
        Observer.Expect('dk rename 1753-06-15|stage', 'rename');
        Observer.Expect('dk rename 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-06-15|key', '2024-01-02|1');
        Observer.Expect('dk rename 1753-12-31|stage', 'rename');
        Observer.Expect('dk rename 1753-12-31|text', 'Cannot write the value 12/31/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-12-31|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-12-31|key', '2024-01-02|1');
        Observer.Expect('dk rename 1754-01-01|stage', 'after');
        Observer.Expect('dk rename 1754-01-01|text', 'stored:1754-01-01|1754-01-01');
        Observer.Expect('dk rename 1754-01-01|code', 'Dialog');
        Observer.Expect('dk rename 1754-01-01|key', '2024-01-02|1');
        Observer.Expect('dk rename 1753-01-01|stage', 'rename');
        Observer.Expect('dk rename 1753-01-01|text', 'Cannot write the value 01/01/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-01-01|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-01-01|key', '2024-01-02|1');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_DateKey_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyCell(Observer, 'rename', 17521231D, 'get');
        Observer.Expect('dk rename 1752-12-31|stage', 'rename');
        Observer.Expect('dk rename 1752-12-31|text', 'Cannot write the value 12/31/1752 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1752-12-31|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1752-12-31|key', '2024-01-02|1');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_DateKey_NextAccess_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyCell(Observer, 'rename', 17530615D, 'other');
        KeyCell(Observer, 'rename', 17530615D, 'commit');
        KeyCell(Observer, 'rename', 17530615D, 'none');
        KeyCell(Observer, 'insert', 17530615D, 'get');
        KeyCell(Observer, 'insert', 17530615D, 'none');
        Observer.Expect('dk rename 1753-06-15 n=other|stage', 'rename');
        Observer.Expect('dk rename 1753-06-15 n=other|text', 'Cannot write the value 06/15/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-06-15 n=other|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-06-15 n=other|key', '2024-01-02|1');
        Observer.Expect('dk rename 1753-06-15 n=commit|stage', 'rename');
        Observer.Expect('dk rename 1753-06-15 n=commit|text', 'Cannot write the value 06/15/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-06-15 n=commit|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-06-15 n=commit|key', '2024-01-02|1');
        Observer.Expect('dk rename 1753-06-15 n=none|stage', 'rename');
        Observer.Expect('dk rename 1753-06-15 n=none|text', 'Cannot write the value 06/15/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk rename 1753-06-15 n=none|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk rename 1753-06-15 n=none|key', '2024-01-02|1');
        Observer.Expect('dk insert 1753-06-15|stage', 'next');
        Observer.Expect('dk insert 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dk in the table LT SD Floor Date Key because the value is either too long or the content is invalid.');
        Observer.Expect('dk insert 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('dk insert 1753-06-15|key', '2024-01-02|1');
        Observer.Expect('dk insert 1753-06-15 n=none|stage', 'after');
        Observer.Expect('dk insert 1753-06-15 n=none|text', 'stored:|1753-06-15');
        Observer.Expect('dk insert 1753-06-15 n=none|code', 'Dialog');
        Observer.Expect('dk insert 1753-06-15 n=none|key', '2024-01-02|1');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_DateKey_NextAccess_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeyCell(Observer, 'insert', 17540101D, 'get');
        Observer.Expect('dk insert 1754-01-01|stage', 'after');
        Observer.Expect('dk insert 1754-01-01|text', 'stored:1754-01-01|1754-01-01');
        Observer.Expect('dk insert 1754-01-01|code', 'Dialog');
        Observer.Expect('dk insert 1754-01-01|key', '2024-01-02|1');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_DateTimeKey_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DtKeyCell(Observer, 'rename', 17530615D, 030000T, 'get');
        DtKeyCell(Observer, 'rename', 17530615D, 130000T, 'get');
        DtKeyCell(Observer, 'rename', 17540101D, 000000T, 'get');
        DtKeyCell(Observer, 'rename', 17530615D, 130000T, 'none');
        Observer.Expect('dtk rename 1753-06-15T03:00:00Z|stage', 'rename');
        Observer.Expect('dtk rename 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtk in the table LT SD Floor DateTime Key because the value is either too long or the content is invalid.');
        Observer.Expect('dtk rename 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('dtk rename 1753-06-15T03:00:00Z|key', '2024-01-02T12:00:00Z|1');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z|stage', 'rename');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtk in the table LT SD Floor DateTime Key because the value is either too long or the content is invalid.');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z|key', '2024-01-02T12:00:00Z|1');
        Observer.Expect('dtk rename 1754-01-01T00:00:00Z|stage', 'after');
        Observer.Expect('dtk rename 1754-01-01T00:00:00Z|text', 'stored:1754-01-01T00:00:00Z|1754-01-01T00:00:00Z');
        Observer.Expect('dtk rename 1754-01-01T00:00:00Z|code', 'Dialog');
        Observer.Expect('dtk rename 1754-01-01T00:00:00Z|key', '2024-01-02T12:00:00Z|1');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z n=none|stage', 'rename');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z n=none|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtk in the table LT SD Floor DateTime Key because the value is either too long or the content is invalid.');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z n=none|code', 'NDBCS:BadCSideData');
        Observer.Expect('dtk rename 1753-06-15T13:00:00Z n=none|key', '2024-01-02T12:00:00Z|1');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_DateTimeKey_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DtKeyCell(Observer, 'insert', 17530615D, 030000T, 'get');
        DtKeyCell(Observer, 'insert', 17540101D, 000000T, 'get');
        Observer.Expect('dtk insert 1753-06-15T03:00:00Z|stage', 'next');
        Observer.Expect('dtk insert 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtk in the table LT SD Floor DateTime Key because the value is either too long or the content is invalid.');
        Observer.Expect('dtk insert 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('dtk insert 1753-06-15T03:00:00Z|key', '2024-01-02T12:00:00Z|1');
        Observer.Expect('dtk insert 1754-01-01T00:00:00Z|stage', 'after');
        Observer.Expect('dtk insert 1754-01-01T00:00:00Z|text', 'stored:1754-01-01T00:00:00Z|1754-01-01T00:00:00Z');
        Observer.Expect('dtk insert 1754-01-01T00:00:00Z|code', 'Dialog');
        Observer.Expect('dtk insert 1754-01-01T00:00:00Z|key', '2024-01-02T12:00:00Z|1');
        Observer.Verify();
    end;
}
