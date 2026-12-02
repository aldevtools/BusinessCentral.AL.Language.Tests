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

codeunit 56603 "LT SD Floor 1753 General"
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

    local procedure RowAfter(Kind: Text): Text
    var
        Row: Record "LT SD Floor Row";
        Trig: Record "LT SD Floor Trig";
        Sub: Record "LT SD Floor Sub";
        Blob: Record "LT SD Floor Blob";
    begin
        case Kind of
            'row':
                begin
                    Row.Get(1);
                    exit(Format(Row.Dt, 0, 9) + '|' + Format(Row.Dtm, 0, 9));
                end;
            'trig':
                begin
                    Trig.Get(1);
                    exit(Format(Trig.Dt, 0, 9) + '|' + Format(Trig.Dtm, 0, 9) + '|' + Format(Trig.Hits));
                end;
            'sub':
                begin
                    Sub.Get(1);
                    exit(Format(Sub.Dt, 0, 9) + '|' + Format(Sub.Dtm, 0, 9));
                end;
            'blob':
                begin
                    Blob.Get(1);
                    exit(Format(Blob.Dt, 0, 9) + '|' + Format(Blob.Dtm, 0, 9));
                end;
        end;
    end;

    local procedure AttemptRow(Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; Next: Text; var Stage: Text)
    var
        R: Record "LT SD Floor Row";
        Back: Record "LT SD Floor Row";
        Other: Record "LT SD Floor Date Key";
        RowId: Integer;
        Counted: Integer;
    begin
        Stage := 'start';
        RowId := 1;
        case Op of
            'insert', 'insert-true':
                begin
                    RowId := 900;
                    R.Init();
                    R.Id := RowId;
                    if UseDt then
                        R.Dtm := Stamp
                    else
                        R.Dt := D;
                    Stage := 'insert';
                    if Op = 'insert' then
                        R.Insert()
                    else
                        R.Insert(true);
                end;
            'modify', 'modify-true', 'modify-false', 'modify-result', 'modify-result-true', 'validate-modify':
                begin
                    R.Get(1);
                    Stage := 'assign';
                    if Op = 'validate-modify' then begin
                        if UseDt then
                            R.Validate(Dtm, Stamp)
                        else
                            R.Validate(Dt, D);
                    end else
                        if UseDt then
                            R.Dtm := Stamp
                        else
                            R.Dt := D;
                    Stage := 'modify';
                    case Op of
                        'modify', 'validate-modify':
                            R.Modify();
                        'modify-true':
                            R.Modify(true);
                        'modify-false':
                            R.Modify(false);
                        'modify-result':
                            if not R.Modify() then
                                Error('modify returned false');
                        'modify-result-true':
                            if not R.Modify(true) then
                                Error('modify returned false');
                    end;
                end;
            'modifyall', 'modifyall-true', 'modifyall-empty':
                begin
                    if Op = 'modifyall-empty' then
                        R.SetRange(Id, 99);
                    Stage := 'modifyall';
                    if UseDt then
                        R.ModifyAll(Dtm, Stamp, Op = 'modifyall-true')
                    else
                        R.ModifyAll(Dt, D, Op = 'modifyall-true');
                end;
        end;
        Stage := 'next';
        case Next of
            'get':
                Back.Get(RowId);
            'count':
                Counted := Back.Count();
            'other':
                Counted := Other.Count();
            'commit':
                Commit();
        end;
        Stage := 'after';
        if Next = 'get' then
            Error('stored:' + Format(Back.Dt, 0, 9) + '|' + Format(Back.Dtm, 0, 9) + '|' + Format(Back.Hits));
        Error('no read: ' + Next);
    end;

    local procedure AttemptTrig(Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; Next: Text; var Stage: Text)
    var
        R: Record "LT SD Floor Trig";
        Back: Record "LT SD Floor Trig";
        Other: Record "LT SD Floor Date Key";
        RowId: Integer;
        Counted: Integer;
    begin
        Stage := 'start';
        RowId := 1;
        case Op of
            'insert', 'insert-true':
                begin
                    RowId := 900;
                    R.Init();
                    R.Id := RowId;
                    if UseDt then
                        R.Dtm := Stamp
                    else
                        R.Dt := D;
                    Stage := 'insert';
                    if Op = 'insert' then
                        R.Insert()
                    else
                        R.Insert(true);
                end;
            'modify', 'modify-true', 'modify-false', 'modify-result', 'modify-result-true', 'validate-modify':
                begin
                    R.Get(1);
                    Stage := 'assign';
                    if Op = 'validate-modify' then begin
                        if UseDt then
                            R.Validate(Dtm, Stamp)
                        else
                            R.Validate(Dt, D);
                    end else
                        if UseDt then
                            R.Dtm := Stamp
                        else
                            R.Dt := D;
                    Stage := 'modify';
                    case Op of
                        'modify', 'validate-modify':
                            R.Modify();
                        'modify-true':
                            R.Modify(true);
                        'modify-false':
                            R.Modify(false);
                        'modify-result':
                            if not R.Modify() then
                                Error('modify returned false');
                        'modify-result-true':
                            if not R.Modify(true) then
                                Error('modify returned false');
                    end;
                end;
            'modifyall', 'modifyall-true', 'modifyall-empty':
                begin
                    if Op = 'modifyall-empty' then
                        R.SetRange(Id, 99);
                    Stage := 'modifyall';
                    if UseDt then
                        R.ModifyAll(Dtm, Stamp, Op = 'modifyall-true')
                    else
                        R.ModifyAll(Dt, D, Op = 'modifyall-true');
                end;
        end;
        Stage := 'next';
        case Next of
            'get':
                Back.Get(RowId);
            'count':
                Counted := Back.Count();
            'other':
                Counted := Other.Count();
            'commit':
                Commit();
        end;
        Stage := 'after';
        if Next = 'get' then
            Error('stored:' + Format(Back.Dt, 0, 9) + '|' + Format(Back.Dtm, 0, 9) + '|' + Format(Back.Hits));
        Error('no read: ' + Next);
    end;

    local procedure AttemptSub(Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; Next: Text; var Stage: Text)
    var
        R: Record "LT SD Floor Sub";
        Back: Record "LT SD Floor Sub";
        Other: Record "LT SD Floor Date Key";
        RowId: Integer;
        Counted: Integer;
    begin
        Stage := 'start';
        RowId := 1;
        case Op of
            'insert', 'insert-true':
                begin
                    RowId := 900;
                    R.Init();
                    R.Id := RowId;
                    if UseDt then
                        R.Dtm := Stamp
                    else
                        R.Dt := D;
                    Stage := 'insert';
                    if Op = 'insert' then
                        R.Insert()
                    else
                        R.Insert(true);
                end;
            'modify', 'modify-true', 'modify-false', 'modify-result', 'modify-result-true', 'validate-modify':
                begin
                    R.Get(1);
                    Stage := 'assign';
                    if Op = 'validate-modify' then begin
                        if UseDt then
                            R.Validate(Dtm, Stamp)
                        else
                            R.Validate(Dt, D);
                    end else
                        if UseDt then
                            R.Dtm := Stamp
                        else
                            R.Dt := D;
                    Stage := 'modify';
                    case Op of
                        'modify', 'validate-modify':
                            R.Modify();
                        'modify-true':
                            R.Modify(true);
                        'modify-false':
                            R.Modify(false);
                        'modify-result':
                            if not R.Modify() then
                                Error('modify returned false');
                        'modify-result-true':
                            if not R.Modify(true) then
                                Error('modify returned false');
                    end;
                end;
            'modifyall', 'modifyall-true', 'modifyall-empty':
                begin
                    if Op = 'modifyall-empty' then
                        R.SetRange(Id, 99);
                    Stage := 'modifyall';
                    if UseDt then
                        R.ModifyAll(Dtm, Stamp, Op = 'modifyall-true')
                    else
                        R.ModifyAll(Dt, D, Op = 'modifyall-true');
                end;
        end;
        Stage := 'next';
        case Next of
            'get':
                Back.Get(RowId);
            'count':
                Counted := Back.Count();
            'other':
                Counted := Other.Count();
            'commit':
                Commit();
        end;
        Stage := 'after';
        if Next = 'get' then
            Error('stored:' + Format(Back.Dt, 0, 9) + '|' + Format(Back.Dtm, 0, 9) + '|' + Format(Back.Hits));
        Error('no read: ' + Next);
    end;

    local procedure AttemptBlob(Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; Next: Text; var Stage: Text)
    var
        R: Record "LT SD Floor Blob";
        Back: Record "LT SD Floor Blob";
        Other: Record "LT SD Floor Date Key";
        RowId: Integer;
        Counted: Integer;
    begin
        Stage := 'start';
        RowId := 1;
        case Op of
            'insert', 'insert-true':
                begin
                    RowId := 900;
                    R.Init();
                    R.Id := RowId;
                    if UseDt then
                        R.Dtm := Stamp
                    else
                        R.Dt := D;
                    Stage := 'insert';
                    if Op = 'insert' then
                        R.Insert()
                    else
                        R.Insert(true);
                end;
            'modify', 'modify-true', 'modify-false', 'modify-result', 'modify-result-true', 'validate-modify':
                begin
                    R.Get(1);
                    Stage := 'assign';
                    if Op = 'validate-modify' then begin
                        if UseDt then
                            R.Validate(Dtm, Stamp)
                        else
                            R.Validate(Dt, D);
                    end else
                        if UseDt then
                            R.Dtm := Stamp
                        else
                            R.Dt := D;
                    Stage := 'modify';
                    case Op of
                        'modify', 'validate-modify':
                            R.Modify();
                        'modify-true':
                            R.Modify(true);
                        'modify-false':
                            R.Modify(false);
                        'modify-result':
                            if not R.Modify() then
                                Error('modify returned false');
                        'modify-result-true':
                            if not R.Modify(true) then
                                Error('modify returned false');
                    end;
                end;
            'modifyall', 'modifyall-true', 'modifyall-empty':
                begin
                    if Op = 'modifyall-empty' then
                        R.SetRange(Id, 99);
                    Stage := 'modifyall';
                    if UseDt then
                        R.ModifyAll(Dtm, Stamp, Op = 'modifyall-true')
                    else
                        R.ModifyAll(Dt, D, Op = 'modifyall-true');
                end;
        end;
        Stage := 'next';
        case Next of
            'get':
                Back.Get(RowId);
            'count':
                Counted := Back.Count();
            'other':
                Counted := Other.Count();
            'commit':
                Commit();
        end;
        Stage := 'after';
        if Next = 'get' then
            Error('stored:' + Format(Back.Dt, 0, 9) + '|' + Format(Back.Dtm, 0, 9) + '|' + Format(Back.Hits));
        Error('no read: ' + Next);
    end;
    local procedure Dispatch(Kind: Text; Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; Next: Text; var Stage: Text)
    begin
        case Kind of
            'row':
                AttemptRow(Op, D, Stamp, UseDt, Next, Stage);
            'trig':
                AttemptTrig(Op, D, Stamp, UseDt, Next, Stage);
            'sub':
                AttemptSub(Op, D, Stamp, UseDt, Next, Stage);
            'blob':
                AttemptBlob(Op, D, Stamp, UseDt, Next, Stage);
        end;
    end;


    local procedure DName(D: Date): Text
    begin
        if D = 0D then
            exit('0D');
        if D <> NormalDate(D) then
            exit('C' + Format(NormalDate(D), 0, 9));
        exit(Format(D, 0, 9));
    end;

    // One cell: seed and commit, run Attempt inside asserterror, record the stage, the error (and with ShowRow row 1 afterwards; with the Sub table the event log).
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; Next: Text; ShowRow: Boolean)
    var
        Log: Codeunit "LT SD Floor Log";
        Stage: Text;
        Name: Text;
    begin
        if UseDt then
            Name := Op + ' ' + Format(Stamp, 0, 9)
        else
            Name := Op + ' ' + DName(D);
        if Kind <> 'row' then
            Name := Kind + ' ' + Name;
        if Next <> 'get' then
            Name += ' n=' + Next;
        Seed();
        asserterror Dispatch(Kind, Op, D, Stamp, UseDt, Next, Stage);
        Observer.Observe(Name + '|stage', Stage);
        Observer.ObserveError(Name);
        if ShowRow then
            Observer.Observe(Name + '|row', RowAfter(Kind));
        if Kind = 'sub' then
            Observer.Observe(Name + '|log', Log.Dump());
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

    local procedure CellR(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date)
    begin
        Cell(Observer, Kind, Op, D, 0DT, false, 'get', true);
    end;

    local procedure FilterCell(var Observer: Codeunit "Probe Observer"; Op: Text; D: Date; Stamp: DateTime)
    var
        Stage: Text;
        Name: Text;
    begin
        if Stamp <> 0DT then
            Name := Op + ' ' + Format(Stamp, 0, 9)
        else
            Name := Op + ' ' + Format(D, 0, 9);
        Seed();
        asserterror AttemptFilter(Op, D, Stamp, Stage);
        Observer.Observe(Name + '|stage', Stage);
        Observer.ObserveError(Name);
    end;

    local procedure AttemptFilter(Op: Text; D: Date; Stamp: DateTime; var Stage: Text)
    var
        R: Record "LT SD Floor Row";
        Back: Record "LT SD Floor Row";
    begin
        Stage := 'start';
        case Op of
            'ff-setrange':
                begin
                    Stage := 'filter';
                    R.SetRange(Fil, D);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Fil));
                end;
            'ff-setfilter-text':
                begin
                    Stage := 'filter';
                    R.SetFilter(Fil, Format(D));
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Fil));
                end;
            'ff-setfilter-arg':
                begin
                    Stage := 'filter';
                    R.SetFilter(Fil, '..%1', D);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Fil));
                end;
            'ff-assign-insert':
                begin
                    R.Init();
                    R.Id := 900;
                    R.Fil := D;
                    Stage := 'insert';
                    R.Insert();
                    Stage := 'next';
                    Back.Get(900);
                    Stage := 'after';
                    Error('stored:' + Format(Back.Fil, 0, 9) + '|' + Format(R.Fil, 0, 9));
                end;
            'ff-assign-modify':
                begin
                    R.Get(1);
                    R.Fil := D;
                    Stage := 'modify';
                    R.Modify();
                    Stage := 'next';
                    Back.Get(1);
                    Stage := 'after';
                    Error('stored:' + Format(Back.Fil, 0, 9) + '|' + Format(R.Fil, 0, 9));
                end;
            'dt-setrange':
                begin
                    Stage := 'filter';
                    R.SetRange(Dt, D);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Dt));
                end;
            'dt-setrange-span':
                begin
                    Stage := 'filter';
                    R.SetRange(Dt, 17530101D, D);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Dt));
                end;
            'dt-setfilter-arg':
                begin
                    Stage := 'filter';
                    R.SetFilter(Dt, '..%1', D);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Dt));
                end;
            'dtm-setrange':
                begin
                    Stage := 'filter';
                    R.SetRange(Dtm, Stamp);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Dtm));
                end;
            'dtm-setfilter-arg':
                begin
                    Stage := 'filter';
                    R.SetFilter(Dtm, '..%1', Stamp);
                    Stage := 'count';
                    Error('count=' + Format(R.Count()) + ' filter=' + R.GetFilter(Dtm));
                end;
        end;
    end;

    [Test]
    procedure Extra_TriggerLog()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 'tl-1753');
        XCell(Observer, 'tl-1754');
        XCell(Observer, 'tl-1753-notrig');
        Observer.Expect('tl-1753|stage', 'modify');
        Observer.Expect('tl-1753|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Trig Log because the value is either too long or the content is invalid.');
        Observer.Expect('tl-1753|code', 'NDBCS:BadCSideData');
        Observer.Expect('tl-1753|log', 'trigModify:1753-06-15;');
        Observer.Expect('tl-1753|state', '2024-01-02');
        Observer.Expect('tl-1754|stage', 'after');
        Observer.Expect('tl-1754|text', 'no error');
        Observer.Expect('tl-1754|code', 'Dialog');
        Observer.Expect('tl-1754|log', 'trigModify:1754-01-01;');
        Observer.Expect('tl-1754|state', '2024-01-02');
        Observer.Expect('tl-1753-notrig|stage', 'modify');
        Observer.Expect('tl-1753-notrig|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Trig Log because the value is either too long or the content is invalid.');
        Observer.Expect('tl-1753-notrig|code', 'NDBCS:BadCSideData');
        Observer.Expect('tl-1753-notrig|log', '');
        Observer.Expect('tl-1753-notrig|state', '2024-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure Extra_TriggerRaise()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 'tr-1753');
        XCell(Observer, 'tr-1754');
        Observer.Expect('tr-1753|stage', 'modify');
        Observer.Expect('tr-1753|text', 'trigger raised');
        Observer.Expect('tr-1753|code', 'Dialog');
        Observer.Expect('tr-1753|log', '');
        Observer.Expect('tr-1753|state', '2024-01-02');
        Observer.Expect('tr-1754|stage', 'modify');
        Observer.Expect('tr-1754|text', 'trigger raised');
        Observer.Expect('tr-1754|code', 'Dialog');
        Observer.Expect('tr-1754|log', '');
        Observer.Expect('tr-1754|state', '2024-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure Extra_TriggerSetsDate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 'ts-sets-1753');
        XCell(Observer, 'ts-1753-set-ok');
        Observer.Expect('ts-sets-1753|stage', 'modify');
        Observer.Expect('ts-sets-1753|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Trig SetDt because the value is either too long or the content is invalid.');
        Observer.Expect('ts-sets-1753|code', 'NDBCS:BadCSideData');
        Observer.Expect('ts-sets-1753|log', '');
        Observer.Expect('ts-sets-1753|state', '2024-01-02');
        Observer.Expect('ts-1753-set-ok|stage', 'after');
        Observer.Expect('ts-1753-set-ok|text', 'no error');
        Observer.Expect('ts-1753-set-ok|code', 'Dialog');
        Observer.Expect('ts-1753-set-ok|log', '');
        Observer.Expect('ts-1753-set-ok|state', '2024-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure Extra_SubscriberReadsDate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 's2-insert-1753');
        XCell(Observer, 's2-insert-1754');
        Observer.Expect('s2-insert-1753|stage', 'next');
        Observer.Expect('s2-insert-1753|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Sub Read because the value is either too long or the content is invalid.');
        Observer.Expect('s2-insert-1753|code', 'NDBCS:BadCSideData');
        Observer.Expect('s2-insert-1753|log', 'afterInsertRead:1753-06-15;');
        Observer.Expect('s2-insert-1753|state', '1|No');
        Observer.Expect('s2-insert-1754|stage', 'after');
        Observer.Expect('s2-insert-1754|text', 'no error');
        Observer.Expect('s2-insert-1754|code', 'Dialog');
        Observer.Expect('s2-insert-1754|log', 'afterInsertRead:1754-01-01;');
        Observer.Expect('s2-insert-1754|state', '1|No');
        Observer.Verify();
    end;

    [Test]
    procedure Extra_BlobContent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        XCell(Observer, 'blob-content-1753');
        XCell(Observer, 'blob-content-1754');
        Observer.Expect('blob-content-1753|stage', 'insert');
        Observer.Expect('blob-content-1753|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Blob because the value is either too long or the content is invalid.');
        Observer.Expect('blob-content-1753|code', 'NDBCS:BadCSideData');
        Observer.Expect('blob-content-1753|log', '');
        Observer.Expect('blob-content-1753|state', '1|No');
        Observer.Expect('blob-content-1754|stage', 'after');
        Observer.Expect('blob-content-1754|text', 'no error');
        Observer.Expect('blob-content-1754|code', 'Dialog');
        Observer.Expect('blob-content-1754|log', '');
        Observer.Expect('blob-content-1754|state', '1|No');
        Observer.Verify();
    end;

    [Test]
    procedure RowAfterError_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellR(Observer, 'row', 'modify', 17530615D);
        CellR(Observer, 'trig', 'modify-true', 17530615D);
        CellR(Observer, 'sub', 'modify-true', 17530615D);
        Observer.Expect('modify 1753-06-15|stage', 'modify');
        Observer.Expect('modify 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Expect('trig modify-true 1753-06-15|stage', 'modify');
        Observer.Expect('trig modify-true 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Trig because the value is either too long or the content is invalid.');
        Observer.Expect('trig modify-true 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('trig modify-true 1753-06-15|row', '2024-01-02|2024-01-02T12:00:00Z|0');
        Observer.Expect('sub modify-true 1753-06-15|stage', 'modify');
        Observer.Expect('sub modify-true 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Sub because the value is either too long or the content is invalid.');
        Observer.Expect('sub modify-true 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('sub modify-true 1753-06-15|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Expect('sub modify-true 1753-06-15|log', 'beforeModify;');
        Observer.Verify();
    end;

    [Test]
    procedure RowAfterError_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellR(Observer, 'blob', 'modify', 17530615D);
        CellR(Observer, 'row', 'modifyall', 17530615D);
        CellR(Observer, 'row', 'modify', 17540101D);
        Observer.Expect('blob modify 1753-06-15|stage', 'modify');
        Observer.Expect('blob modify 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Blob because the value is either too long or the content is invalid.');
        Observer.Expect('blob modify 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('blob modify 1753-06-15|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Expect('modifyall 1753-06-15|stage', 'modifyall');
        Observer.Expect('modifyall 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modifyall 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modifyall 1753-06-15|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Expect('modify 1754-01-01|stage', 'after');
        Observer.Expect('modify 1754-01-01|text', 'stored:1754-01-01|2024-01-02T12:00:00Z|0');
        Observer.Expect('modify 1754-01-01|code', 'Dialog');
        Observer.Expect('modify 1754-01-01|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_DateAndDateTimeFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FilterCell(Observer, 'dt-setrange', 17530615D, 0DT);
        FilterCell(Observer, 'dt-setrange-span', 17530615D, 0DT);
        FilterCell(Observer, 'dt-setfilter-arg', 17531231D, 0DT);
        FilterCell(Observer, 'dt-setfilter-arg', 17540101D, 0DT);
        FilterCell(Observer, 'dtm-setrange', 0D, CreateDateTime(17530615D, 030000T));
        FilterCell(Observer, 'dtm-setfilter-arg', 0D, CreateDateTime(17530615D, 130000T));
        Observer.Expect('dt-setrange 1753-06-15|stage', 'count');
        Observer.Expect('dt-setrange 1753-06-15|text', 'count=0 filter=06/15/1753');
        Observer.Expect('dt-setrange 1753-06-15|code', 'Dialog');
        Observer.Expect('dt-setrange-span 1753-06-15|stage', 'count');
        Observer.Expect('dt-setrange-span 1753-06-15|text', 'count=0 filter=01/01/1753..06/15/1753');
        Observer.Expect('dt-setrange-span 1753-06-15|code', 'Dialog');
        Observer.Expect('dt-setfilter-arg 1753-12-31|stage', 'count');
        Observer.Expect('dt-setfilter-arg 1753-12-31|text', 'count=0 filter=..12/31/1753');
        Observer.Expect('dt-setfilter-arg 1753-12-31|code', 'Dialog');
        Observer.Expect('dt-setfilter-arg 1754-01-01|stage', 'count');
        Observer.Expect('dt-setfilter-arg 1754-01-01|text', 'count=0 filter=..01/01/1754');
        Observer.Expect('dt-setfilter-arg 1754-01-01|code', 'Dialog');
        Observer.Expect('dtm-setrange 1753-06-15T03:00:00Z|stage', 'count');
        Observer.Expect('dtm-setrange 1753-06-15T03:00:00Z|text', 'count=0 filter=06/15/1753 03:00 AM');
        Observer.Expect('dtm-setrange 1753-06-15T03:00:00Z|code', 'Dialog');
        Observer.Expect('dtm-setfilter-arg 1753-06-15T13:00:00Z|stage', 'count');
        Observer.Expect('dtm-setfilter-arg 1753-06-15T13:00:00Z|text', 'count=0 filter=..06/15/1753 01:00 PM');
        Observer.Expect('dtm-setfilter-arg 1753-06-15T13:00:00Z|code', 'Dialog');
        Observer.Verify();
    end;
}
