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

codeunit 56606 "LT SD Floor 1753 General3"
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

    local procedure CellT(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date; T: Time)
    begin
        Cell(Observer, Kind, Op, 0D, CreateDateTime(D, T), true, 'get', false);
    end;

    local procedure CellN(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date; Next: Text)
    begin
        Cell(Observer, Kind, Op, D, 0DT, false, Next, false);
    end;

    local procedure TempCell(var Observer: Codeunit "Probe Observer"; Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean)
    var
        Stage: Text;
        Name: Text;
    begin
        if UseDt then
            Name := 'temp ' + Op + ' ' + Format(Stamp, 0, 9)
        else
            Name := 'temp ' + Op + ' ' + DName(D);
        Seed();
        asserterror AttemptTemp(Op, D, Stamp, UseDt, Stage);
        Observer.Observe(Name + '|stage', Stage);
        Observer.ObserveError(Name);
    end;

    local procedure AttemptTemp(Op: Text; D: Date; Stamp: DateTime; UseDt: Boolean; var Stage: Text)
    var
        Temp: Record "LT SD Floor Row" temporary;
        R: Record "LT SD Floor Row";
        Back: Record "LT SD Floor Row";
    begin
        Stage := 'start';
        Temp.Init();
        Temp.Id := 900;
        if Op = 'modify' then begin
            Temp.Dt := 20240102D;
            Temp.Insert();
            Stage := 'modify';
            if UseDt then
                Temp.Dtm := Stamp
            else
                Temp.Dt := D;
            Temp.Modify();
        end else begin
            if UseDt then
                Temp.Dtm := Stamp
            else
                Temp.Dt := D;
            Stage := 'insert';
            Temp.Insert();
        end;
        Stage := 'next';
        Temp.Get(900);
        if (Op = 'to-db') or (Op = 'assign-db') then begin
            Stage := 'db-assign';
            if Op = 'to-db' then
                R.TransferFields(Temp)
            else
                R := Temp;
            Stage := 'db-insert';
            R.Insert();
            Stage := 'db-next';
            Back.Get(900);
            Stage := 'db-after';
            Error('stored:' + Format(Back.Dt, 0, 9) + '|' + Format(Back.Dtm, 0, 9));
        end;
        Stage := 'after';
        Error('stored:' + Format(Temp.Dt, 0, 9) + '|' + Format(Temp.Dtm, 0, 9));
    end;

    [Test]
    procedure Trigger_DateTime_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'trig', 'insert-true', 17530615D, 030000T);
        CellT(Observer, 'trig', 'modify-true', 17530615D, 030000T);
        CellT(Observer, 'trig', 'modify-true', 17530615D, 130000T);
        CellT(Observer, 'trig', 'modify-result-true', 17530615D, 130000T);
        Observer.Expect('trig insert-true 1753-06-15T03:00:00Z|stage', 'next');
        Observer.Expect('trig insert-true 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Trig because the value is either too long or the content is invalid.');
        Observer.Expect('trig insert-true 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('trig modify-true 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('trig modify-true 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Trig because the value is either too long or the content is invalid.');
        Observer.Expect('trig modify-true 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('trig modify-true 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('trig modify-true 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Trig because the value is either too long or the content is invalid.');
        Observer.Expect('trig modify-true 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('trig modify-result-true 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('trig modify-result-true 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Trig because the value is either too long or the content is invalid.');
        Observer.Expect('trig modify-result-true 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_DateTime_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'trig', 'modify-true', 17540101D, 030000T);
        Observer.Expect('trig modify-true 1754-01-01T03:00:00Z|stage', 'after');
        Observer.Expect('trig modify-true 1754-01-01T03:00:00Z|text', 'stored:2024-01-02|1754-01-01T03:00:00Z|10');
        Observer.Expect('trig modify-true 1754-01-01T03:00:00Z|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Subscriber_DateTime_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'sub', 'insert-true', 17530615D, 030000T);
        CellT(Observer, 'sub', 'modify-true', 17530615D, 030000T);
        CellT(Observer, 'sub', 'modify-true', 17530615D, 130000T);
        Observer.Expect('sub insert-true 1753-06-15T03:00:00Z|stage', 'next');
        Observer.Expect('sub insert-true 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Sub because the value is either too long or the content is invalid.');
        Observer.Expect('sub insert-true 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('sub insert-true 1753-06-15T03:00:00Z|log', 'beforeInsert;afterInsert;');
        Observer.Expect('sub modify-true 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('sub modify-true 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Sub because the value is either too long or the content is invalid.');
        Observer.Expect('sub modify-true 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('sub modify-true 1753-06-15T03:00:00Z|log', 'beforeModify;');
        Observer.Expect('sub modify-true 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('sub modify-true 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Sub because the value is either too long or the content is invalid.');
        Observer.Expect('sub modify-true 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('sub modify-true 1753-06-15T13:00:00Z|log', 'beforeModify;');
        Observer.Verify();
    end;

    [Test]
    procedure Subscriber_DateTime_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'sub', 'modify-false', 17530615D, 130000T);
        CellT(Observer, 'sub', 'modify-true', 17540101D, 030000T);
        Observer.Expect('sub modify-false 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('sub modify-false 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Sub because the value is either too long or the content is invalid.');
        Observer.Expect('sub modify-false 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('sub modify-false 1753-06-15T13:00:00Z|log', 'beforeModify;');
        Observer.Expect('sub modify-true 1754-01-01T03:00:00Z|stage', 'after');
        Observer.Expect('sub modify-true 1754-01-01T03:00:00Z|text', 'stored:2024-01-02|1754-01-01T03:00:00Z|0');
        Observer.Expect('sub modify-true 1754-01-01T03:00:00Z|code', 'Dialog');
        Observer.Expect('sub modify-true 1754-01-01T03:00:00Z|log', 'beforeModify;afterModify;');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_DateTime_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'blob', 'insert', 17530615D, 030000T);
        CellT(Observer, 'blob', 'modify', 17530615D, 030000T);
        CellT(Observer, 'blob', 'modify', 17530615D, 130000T);
        CellT(Observer, 'blob', 'insert', 17540101D, 030000T);
        Observer.Expect('blob insert 1753-06-15T03:00:00Z|stage', 'insert');
        Observer.Expect('blob insert 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Blob because the value is either too long or the content is invalid.');
        Observer.Expect('blob insert 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('blob modify 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('blob modify 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Blob because the value is either too long or the content is invalid.');
        Observer.Expect('blob modify 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('blob modify 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('blob modify 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Blob because the value is either too long or the content is invalid.');
        Observer.Expect('blob modify 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('blob insert 1754-01-01T03:00:00Z|stage', 'after');
        Observer.Expect('blob insert 1754-01-01T03:00:00Z|text', 'stored:|1754-01-01T03:00:00Z|0');
        Observer.Expect('blob insert 1754-01-01T03:00:00Z|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_DateTime_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'blob', 'modify', 17540101D, 030000T);
        CellN(Observer, 'blob', 'insert', 17530615D, 'none');
        Observer.Expect('blob modify 1754-01-01T03:00:00Z|stage', 'after');
        Observer.Expect('blob modify 1754-01-01T03:00:00Z|text', 'stored:2024-01-02|1754-01-01T03:00:00Z|0');
        Observer.Expect('blob modify 1754-01-01T03:00:00Z|code', 'Dialog');
        Observer.Expect('blob insert 1753-06-15 n=none|stage', 'insert');
        Observer.Expect('blob insert 1753-06-15 n=none|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Blob because the value is either too long or the content is invalid.');
        Observer.Expect('blob insert 1753-06-15 n=none|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_DateTime_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TempCell(Observer, 'insert', 0D, CreateDateTime(17530615D, 030000T), true);
        TempCell(Observer, 'modify', 0D, CreateDateTime(17530615D, 030000T), true);
        TempCell(Observer, 'insert', 0D, CreateDateTime(17530101D, 000000T), true);
        TempCell(Observer, 'to-db', 0D, CreateDateTime(17530615D, 130000T), true);
        TempCell(Observer, 'assign-db', 0D, CreateDateTime(17530615D, 130000T), true);
        Observer.Expect('temp insert 1753-06-15T03:00:00Z|stage', 'after');
        Observer.Expect('temp insert 1753-06-15T03:00:00Z|text', 'stored:|1753-06-15T03:00:00Z');
        Observer.Expect('temp insert 1753-06-15T03:00:00Z|code', 'Dialog');
        Observer.Expect('temp modify 1753-06-15T03:00:00Z|stage', 'after');
        Observer.Expect('temp modify 1753-06-15T03:00:00Z|text', 'stored:2024-01-02|1753-06-15T03:00:00Z');
        Observer.Expect('temp modify 1753-06-15T03:00:00Z|code', 'Dialog');
        Observer.Expect('temp insert 1753-01-01T00:00:00Z|stage', 'after');
        Observer.Expect('temp insert 1753-01-01T00:00:00Z|text', 'stored:|1753-01-01T00:00:00Z');
        Observer.Expect('temp insert 1753-01-01T00:00:00Z|code', 'Dialog');
        Observer.Expect('temp to-db 1753-06-15T13:00:00Z|stage', 'db-next');
        Observer.Expect('temp to-db 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('temp to-db 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('temp assign-db 1753-06-15T13:00:00Z|stage', 'db-next');
        Observer.Expect('temp assign-db 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('temp assign-db 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_DateTime_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TempCell(Observer, 'to-db', 0D, CreateDateTime(17540101D, 000000T), true);
        Observer.Expect('temp to-db 1754-01-01T00:00:00Z|stage', 'db-after');
        Observer.Expect('temp to-db 1754-01-01T00:00:00Z|text', 'stored:|1754-01-01T00:00:00Z');
        Observer.Expect('temp to-db 1754-01-01T00:00:00Z|code', 'Dialog');
        Observer.Verify();
    end;
}
