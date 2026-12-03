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

table 70031 "LT SD Floor Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
        field(5; Fil; Date) { FieldClass = FlowFilter; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 70032 "LT SD Floor Trig"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Hits += 1;
    end;

    trigger OnModify()
    begin
        Hits += 10;
    end;
}

table 70033 "LT SD Floor Sub"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 70034 "LT SD Floor Blob"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
        field(5; Payload; Blob) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 70035 "LT SD Floor Date Key"
{
    fields
    {
        field(1; Dk; Date) { }
        field(2; Amount; Integer) { }
    }
    keys
    {
        key(PK; Dk) { Clustered = true; }
    }
}

table 70036 "LT SD Floor DateTime Key"
{
    fields
    {
        field(1; Dtk; DateTime) { }
        field(2; Amount; Integer) { }
    }
    keys
    {
        key(PK; Dtk) { Clustered = true; }
    }
}

table 74985 "LT SD Floor Trig Log"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT SD Floor Log";
    begin
        Log.Add('trigModify:' + Format(Dt, 0, 9));
    end;
}

table 74986 "LT SD Floor Trig Raise"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    begin
        Error('trigger raised');
    end;
}

table 74987 "LT SD Floor Trig SetDt"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    begin
        if Dt = 20240103D then
            Dt := 17530615D
        else
            Dt := 20240104D;
    end;
}

table 74988 "LT SD Floor Sub Read"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
        field(4; Hits; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 70037 "LT SD Floor Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(What: Text)
    begin
        Entries += What + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure Clear()
    begin
        Entries := '';
    end;
}

codeunit 70038 "LT SD Floor Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"LT SD Floor Sub", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertSub(var Rec: Record "LT SD Floor Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SD Floor Log";
    begin
        Log.Add('beforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SD Floor Sub", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertSub(var Rec: Record "LT SD Floor Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SD Floor Log";
    begin
        Log.Add('afterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SD Floor Sub", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModifySub(var Rec: Record "LT SD Floor Sub"; var xRec: Record "LT SD Floor Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SD Floor Log";
    begin
        Log.Add('beforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SD Floor Sub", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifySub(var Rec: Record "LT SD Floor Sub"; var xRec: Record "LT SD Floor Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SD Floor Log";
    begin
        Log.Add('afterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT SD Floor Sub Read", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertSubRead(var Rec: Record "LT SD Floor Sub Read"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT SD Floor Log";
    begin
        Log.Add('afterInsertRead:' + Format(Rec.Dt, 0, 9));
    end;
}

codeunit 70039 "LT SD Floor 1753"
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

    local procedure CellD(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date)
    begin
        Cell(Observer, Kind, Op, D, 0DT, false, 'get', false);
    end;

    [TryFunction]
    local procedure TryClosing(Base: Date; var D: Date)
    begin
        D := ClosingDate(Base);
    end;

    local procedure CellC(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; Base: Date)
    var
        D: Date;
    begin
        if not TryClosing(Base, D) then begin
            Observer.Observe('closing ' + Format(Base, 0, 9) + '|error', GetLastErrorText());
            exit;
        end;
        CellD(Observer, Kind, Op, D);
    end;

    local procedure KeptAttempt(D: Date; var Stage: Text)
    begin
        Stage := 'get';
        KeptRec.Get(1);
        Stage := 'assign';
        KeptRec.Dt := D;
        Stage := 'modify';
        KeptRec.Modify(true);
        Stage := 'after';
        Error('no error');
    end;

    // The record variable after the error of a Modify(true) on the trigger table: does it keep what the trigger set (Hits) and the assigned Date.
    local procedure KeptCell(var Observer: Codeunit "Probe Observer"; D: Date)
    var
        Stage: Text;
        Name: Text;
    begin
        Name := 'kept ' + Format(D, 0, 9);
        Seed();
        Clear(KeptRec);
        asserterror KeptAttempt(D, Stage);
        Observer.Observe(Name + '|stage', Stage);
        Observer.ObserveError(Name);
        Observer.Observe(Name + '|var', Format(KeptRec.Dt, 0, 9) + '|' + Format(KeptRec.Hits) + '|' + Format(KeptRec.Dtm, 0, 9));
        Observer.Observe(Name + '|row', RowAfter('trig'));
    end;

    local procedure OutCell(var Observer: Codeunit "Probe Observer"; Op: Text; D: Date; T: Time; UseDt: Boolean)
    begin
        if UseDt then
            Cell(Observer, 'row', Op, 0D, CreateDateTime(D, T), true, 'get', true)
        else
            Cell(Observer, 'row', Op, D, 0DT, false, 'get', true);
    end;

    local procedure CellT(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date; T: Time)
    begin
        Cell(Observer, Kind, Op, 0D, CreateDateTime(D, T), true, 'get', false);
    end;

    local procedure CellN(var Observer: Codeunit "Probe Observer"; Kind: Text; Op: Text; D: Date; Next: Text)
    begin
        Cell(Observer, Kind, Op, D, 0DT, false, Next, false);
    end;

    [Test]
    procedure Modify_Date_1753()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellD(Observer, 'row', 'modify', 17530101D);
        CellD(Observer, 'row', 'modify', 17530102D);
        CellD(Observer, 'row', 'modify', 17530615D);
        CellD(Observer, 'row', 'modify', 17531231D);
        CellD(Observer, 'row', 'modify', 17540101D);
        Observer.Expect('modify 1753-01-01|stage', 'modify');
        Observer.Expect('modify 1753-01-01|text', 'Cannot write the value 01/01/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-01-01|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-01-02|stage', 'modify');
        Observer.Expect('modify 1753-01-02|text', 'Cannot write the value 01/02/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-01-02|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15|stage', 'modify');
        Observer.Expect('modify 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-12-31|stage', 'modify');
        Observer.Expect('modify 1753-12-31|text', 'Cannot write the value 12/31/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-12-31|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1754-01-01|stage', 'after');
        Observer.Expect('modify 1754-01-01|text', 'stored:1754-01-01|2024-01-02T12:00:00Z|0');
        Observer.Expect('modify 1754-01-01|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_ClosingAndOutside_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellC(Observer, 'row', 'modify', 17530615D);
        Observer.Expect('modify C1753-06-15|stage', 'modify');
        Observer.Expect('modify C1753-06-15|text', 'Cannot write the value C06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify C1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_ClosingAndOutside_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellC(Observer, 'row', 'modify', 17531231D);
        Observer.Expect('modify C1753-12-31|stage', 'modify');
        Observer.Expect('modify C1753-12-31|text', 'Cannot write the value C12/31/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify C1753-12-31|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_ClosingAndOutside_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellD(Observer, 'row', 'modify', 17521231D);
        Observer.Expect('modify 1752-12-31|stage', 'modify');
        Observer.Expect('modify 1752-12-31|text', 'Cannot write the value 12/31/1752 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1752-12-31|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_ClosingAndOutside_4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellD(Observer, 'row', 'modify', 0D);
        Observer.Expect('modify 0D|stage', 'after');
        Observer.Expect('modify 0D|text', 'stored:|2024-01-02T12:00:00Z|0');
        Observer.Expect('modify 0D|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_ClosingAndOutside_5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellC(Observer, 'row', 'modify', 17540101D);
        Observer.Expect('modify C1754-01-01|stage', 'after');
        Observer.Expect('modify C1754-01-01|text', 'stored:1754-01-01|2024-01-02T12:00:00Z|0');
        Observer.Expect('modify C1754-01-01|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Outside_Date_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OutCell(Observer, 'modify', 17000101D, 0T, false);
        OutCell(Observer, 'modify', 17521231D, 0T, false);
        Observer.Expect('modify 1700-01-01|stage', 'modify');
        Observer.Expect('modify 1700-01-01|text', 'Cannot write the value 01/01/1700 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1700-01-01|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1700-01-01|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Expect('modify 1752-12-31|stage', 'modify');
        Observer.Expect('modify 1752-12-31|text', 'Cannot write the value 12/31/1752 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1752-12-31|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1752-12-31|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure Outside_DateTime_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OutCell(Observer, 'modify', 17000101D, 120000T, true);
        OutCell(Observer, 'modify', 17521231D, 235900T, true);
        Observer.Expect('modify 1700-01-01T12:00:00Z|stage', 'modify');
        Observer.Expect('modify 1700-01-01T12:00:00Z|text', 'Cannot write the value 01/01/1700 12:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1700-01-01T12:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1700-01-01T12:00:00Z|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Expect('modify 1752-12-31T23:59:00Z|stage', 'modify');
        Observer.Expect('modify 1752-12-31T23:59:00Z|text', 'Cannot write the value 12/31/1752 11:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1752-12-31T23:59:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1752-12-31T23:59:00Z|row', '2024-01-02|2024-01-02T12:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_RecordAfterModifyError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        KeptCell(Observer, 17530615D);
        KeptCell(Observer, 17540101D);
        Observer.Expect('kept 1753-06-15|stage', 'modify');
        Observer.Expect('kept 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Trig because the value is either too long or the content is invalid.');
        Observer.Expect('kept 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('kept 1753-06-15|var', '1753-06-15|10|2024-01-02T12:00:00Z');
        Observer.Expect('kept 1753-06-15|row', '2024-01-02|2024-01-02T12:00:00Z|0');
        Observer.Expect('kept 1754-01-01|stage', 'after');
        Observer.Expect('kept 1754-01-01|text', 'no error');
        Observer.Expect('kept 1754-01-01|code', 'Dialog');
        Observer.Expect('kept 1754-01-01|var', '1754-01-01|10|2024-01-02T12:00:00Z');
        Observer.Expect('kept 1754-01-01|row', '2024-01-02|2024-01-02T12:00:00Z|0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_MorningHours_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify', 17530615D, 000001T);
        CellT(Observer, 'row', 'modify', 17530615D, 010000T);
        CellT(Observer, 'row', 'modify', 17530615D, 030000T);
        CellT(Observer, 'row', 'modify', 17530615D, 090000T);
        Observer.Expect('modify 1753-06-15T00:00:01Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T00:00:01Z|text', 'Cannot write the value 06/15/1753 12:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T00:00:01Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T01:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T01:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T01:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T09:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T09:00:00Z|text', 'Cannot write the value 06/15/1753 09:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T09:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_MorningHours_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify', 17530615D, 100000T);
        CellT(Observer, 'row', 'modify', 17530615D, 113000T);
        Observer.Expect('modify 1753-06-15T10:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T10:00:00Z|text', 'Cannot write the value 06/15/1753 10:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T10:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T11:30:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T11:30:00Z|text', 'Cannot write the value 06/15/1753 11:30 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T11:30:00Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_AfternoonHours_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify', 17530615D, 120000T);
        CellT(Observer, 'row', 'modify', 17530615D, 130000T);
        CellT(Observer, 'row', 'modify', 17530615D, 150000T);
        CellT(Observer, 'row', 'modify', 17530615D, 215959T);
        Observer.Expect('modify 1753-06-15T12:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T12:00:00Z|text', 'Cannot write the value 06/15/1753 12:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T12:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T15:00:00Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T15:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T15:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15T21:59:59Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T21:59:59Z|text', 'Cannot write the value 06/15/1753 09:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T21:59:59Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_AfternoonHours_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify', 17530615D, 235959T);
        CellT(Observer, 'row', 'modify', 17530101D, 000001T);
        Observer.Expect('modify 1753-06-15T23:59:59Z|stage', 'modify');
        Observer.Expect('modify 1753-06-15T23:59:59Z|text', 'Cannot write the value 06/15/1753 11:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15T23:59:59Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-01-01T00:00:01Z|stage', 'modify');
        Observer.Expect('modify 1753-01-01T00:00:01Z|text', 'Cannot write the value 01/01/1753 12:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-01-01T00:00:01Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_RoundingEdge_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify', 17531231D, 235959T);
        CellT(Observer, 'row', 'modify', 17531231D, 235959.997T);
        CellT(Observer, 'row', 'modify', 17531231D, 235959.998T);
        CellT(Observer, 'row', 'modify', 17531231D, 235959.999T);
        Observer.Expect('modify 1753-12-31T23:59:59Z|stage', 'modify');
        Observer.Expect('modify 1753-12-31T23:59:59Z|text', 'Cannot write the value 12/31/1753 11:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-12-31T23:59:59Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-12-31T23:59:59.997Z|stage', 'modify');
        Observer.Expect('modify 1753-12-31T23:59:59.997Z|text', 'Cannot write the value 12/31/1753 11:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-12-31T23:59:59.997Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-12-31T23:59:59.998Z|stage', 'modify');
        Observer.Expect('modify 1753-12-31T23:59:59.998Z|text', 'Cannot write the value 12/31/1753 11:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-12-31T23:59:59.998Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-12-31T23:59:59.999Z|stage', 'modify');
        Observer.Expect('modify 1753-12-31T23:59:59.999Z|text', 'Cannot write the value 12/31/1753 11:59 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-12-31T23:59:59.999Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_RoundingEdge_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify', 17540101D, 000000T);
        CellT(Observer, 'row', 'modify', 17521231D, 120000T);
        Observer.Expect('modify 1754-01-01T00:00:00Z|stage', 'after');
        Observer.Expect('modify 1754-01-01T00:00:00Z|text', 'stored:2024-01-02|1754-01-01T00:00:00Z|0');
        Observer.Expect('modify 1754-01-01T00:00:00Z|code', 'Dialog');
        Observer.Expect('modify 1752-12-31T12:00:00Z|stage', 'modify');
        Observer.Expect('modify 1752-12-31T12:00:00Z|text', 'Cannot write the value 12/31/1752 12:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1752-12-31T12:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_NextAccess_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellN(Observer, 'row', 'modify', 17530615D, 'other');
        CellN(Observer, 'row', 'modify', 17530615D, 'count');
        CellN(Observer, 'row', 'modify', 17530615D, 'commit');
        CellN(Observer, 'row', 'modify', 17530615D, 'none');
        Observer.Expect('modify 1753-06-15 n=other|stage', 'modify');
        Observer.Expect('modify 1753-06-15 n=other|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15 n=other|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15 n=count|stage', 'modify');
        Observer.Expect('modify 1753-06-15 n=count|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15 n=count|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15 n=commit|stage', 'modify');
        Observer.Expect('modify 1753-06-15 n=commit|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15 n=commit|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify 1753-06-15 n=none|stage', 'modify');
        Observer.Expect('modify 1753-06-15 n=none|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify 1753-06-15 n=none|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_NextAccess_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellN(Observer, 'row', 'modify', 17540101D, 'none');
        Observer.Expect('modify 1754-01-01 n=none|stage', 'after');
        Observer.Expect('modify 1754-01-01 n=none|text', 'no read: none');
        Observer.Expect('modify 1754-01-01 n=none|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_Forms_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellD(Observer, 'row', 'modify-result', 17530615D);
        CellD(Observer, 'row', 'modify-result-true', 17530615D);
        CellD(Observer, 'row', 'modify-true', 17530615D);
        CellD(Observer, 'row', 'modify-false', 17530615D);
        CellD(Observer, 'row', 'modify-result', 17540101D);
        Observer.Expect('modify-result 1753-06-15|stage', 'modify');
        Observer.Expect('modify-result 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-result 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-result-true 1753-06-15|stage', 'modify');
        Observer.Expect('modify-result-true 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-result-true 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-true 1753-06-15|stage', 'modify');
        Observer.Expect('modify-true 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-true 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-false 1753-06-15|stage', 'modify');
        Observer.Expect('modify-false 1753-06-15|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-false 1753-06-15|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-result 1754-01-01|stage', 'after');
        Observer.Expect('modify-result 1754-01-01|text', 'stored:1754-01-01|2024-01-02T12:00:00Z|0');
        Observer.Expect('modify-result 1754-01-01|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Date_Forms_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellN(Observer, 'row', 'modify-result', 17530615D, 'none');
        Observer.Expect('modify-result 1753-06-15 n=none|stage', 'modify');
        Observer.Expect('modify-result 1753-06-15 n=none|text', 'Cannot write the value 06/15/1753 to the field Dt in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-result 1753-06-15 n=none|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_Forms_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify-result', 17530615D, 030000T);
        CellT(Observer, 'row', 'modify-result-true', 17530615D, 030000T);
        CellT(Observer, 'row', 'modify-true', 17530615D, 030000T);
        CellT(Observer, 'row', 'modify-false', 17530615D, 130000T);
        Observer.Expect('modify-result 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('modify-result 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-result 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-result-true 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('modify-result-true 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-result-true 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-true 1753-06-15T03:00:00Z|stage', 'modify');
        Observer.Expect('modify-true 1753-06-15T03:00:00Z|text', 'Cannot write the value 06/15/1753 03:00 AM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-true 1753-06-15T03:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Expect('modify-false 1753-06-15T13:00:00Z|stage', 'modify');
        Observer.Expect('modify-false 1753-06-15T13:00:00Z|text', 'Cannot write the value 06/15/1753 01:00 PM to the field Dtm in the table LT SD Floor Row because the value is either too long or the content is invalid.');
        Observer.Expect('modify-false 1753-06-15T13:00:00Z|code', 'NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_DateTime_Forms_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellT(Observer, 'row', 'modify-result', 17540101D, 030000T);
        Observer.Expect('modify-result 1754-01-01T03:00:00Z|stage', 'after');
        Observer.Expect('modify-result 1754-01-01T03:00:00Z|text', 'stored:2024-01-02|1754-01-01T03:00:00Z|0');
        Observer.Expect('modify-result 1754-01-01T03:00:00Z|code', 'Dialog');
        Observer.Verify();
    end;
}
