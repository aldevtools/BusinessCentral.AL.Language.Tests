// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XRecViewObjects.al
// Probe (al-runner issue 11090): which parts of the view of a record Rec and its xRec share. Sources: an insert by a card after a
//   typed key, Insert(true) from a test, and Validate from a test; acts by the OnAfterInsert trigger of a table extension, by
//   OnValidate, by validate event subscribers and by the caller, each on Rec or on xRec, read on both at the later moments.
// Measured on BC 28.5: filters (also of group 2), the filter group, the key, Ascending, MarkedOnly and the row count of a Copy
//   are one state for Rec and xRec, in both directions, and the caller's record shows it afterwards. Only field values differ
//   (before a card insert xRec is blank), so Mark() answers for each record's own row.
// Not measured: a card without OnNewRecord, list pages, Modify, Delete, Rename, temporary tables.
// BC versions: 27, 28, 29 (measured on 28.5)

codeunit 72640 "XOV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XOV Log";
        Observer: Codeunit "Probe Observer";

    local procedure Start()
    var
        Row: Record "XOV Row";
    begin
        Row.DeleteAll();
        Row.K := 'XPC8';
        Row.V := 'ZZ';
        Row.Insert();
        Row.K := 'XPC9';
        Row.V := 'AA';
        Row.Insert();
        Log.Reset();
    end;

    // a new card: OnNewRecord sets V, the typed key inserts the row
    local procedure CardInsert(): Text
    var
        Card: TestPage "XOV Card";
    begin
        Card.OpenNew();
        Card.K.SetValue('XPC1');
        Card.Close();
        exit(Log.Take());
    end;

    // Insert(true) on a record variable that carries a filter
    local procedure DirectInsert(): Text
    var
        Row: Record "XOV Row";
    begin
        Row.K := 'XPC1';
        Row.V := 'CALLER';
        Row.SetRange(Other, '');
        Row.Insert(true);
        AddCallerView(Row);
        exit(Log.Take());
    end;

    // Validate from test code on a stored row
    local procedure PlainValidate(): Text
    var
        Row: Record "XOV Row";
    begin
        Row.Get('XPC8');
        case Log.ActAt('caller') of
            'Rec filter':
                Row.SetRange(V, 'ZZ');
            'Rec filter expression':
                Row.SetFilter(V, 'A*|Z*');
            'Rec group 2':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(V, 'ZZ');
                end;
            'Rec group 2 and back':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(V, 'ZZ');
                    Row.FilterGroup(0);
                end;
            'Rec key':
                Row.SetCurrentKey(V);
            'Rec descending':
                Row.Ascending(false);
            'Rec filter then Reset':
                begin
                    Row.SetRange(V, 'ZZ');
                    Row.Reset();
                end;
            'Rec SetRecFilter':
                Row.SetRecFilter();
            'Rec mark':
                Row.Mark(true);
            'Rec marked only':
                begin
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
        end;
        Row.Validate(Chain, 1);
        AddCallerView(Row);
        exit(Log.Take());
    end;

    // what the caller's record shows after the call
    local procedure AddCallerView(var Row: Record "XOV Row")
    var
        CopyOfRow: Record "XOV Row";
    begin
        CopyOfRow.Copy(Row);
        Log.Line('caller[' + Row.GetFilters() + '|' + Log.OfCopy(CopyOfRow) + '|' + Row.CurrentKey() + '|' + Format(Row.Ascending()) + '|' + Format(Row.FilterGroup()) + '|' + Format(Row.MarkedOnly()) + ']');
    end;

    [Test]
    procedure CardInsert_TriggerActsOnNothing()
    // CLAIM: with no act, xRec and Rec show one view at every moment.
    begin
        Start();
        Log.Arm('insert', 'view');
        Observer.Observe('no act', CardInsert());
        Observer.Expect('no act', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_TriggerActsOnRec_XRecShowsTheSameView()
    // CLAIM: what the trigger sets on the view of Rec, xRec shows.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Observer.Observe('Rec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter expression');
        Observer.Observe('Rec filter expression', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Observer.Observe('Rec group 2', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2 and back');
        Observer.Observe('Rec group 2 and back', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Observer.Observe('Rec key', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec descending');
        Observer.Observe('Rec descending', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter then Reset');
        Observer.Observe('Rec filter then Reset', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec SetRecFilter');
        Observer.Observe('Rec SetRecFilter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec mark');
        Observer.Observe('Rec mark', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec marked only');
        Observer.Observe('Rec marked only', CardInsert());
        Observer.Expect('Rec filter', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: ZZ||1|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter expression', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: A*|Z*||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: ZZ|V: ZZ|1|K|Yes|2|No] ; ');
        Observer.Expect('Rec group 2 and back', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[|V: ZZ|1|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|No|0|No] ; ');
        Observer.Expect('Rec filter then Reset', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec SetRecFilter', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[K: XPC1||1|K|Yes|0|No] ; ');
        Observer.Expect('Rec mark', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=Yes both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=Yes both[Marked: Yes|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_TriggerActsOnXRec_RecShowsTheSameView()
    // CLAIM: what the trigger sets on the view of xRec, Rec shows.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Observer.Observe('xRec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec key');
        Observer.Observe('xRec key', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter then Rec.Reset');
        Observer.Observe('xRec filter then Rec.Reset', CardInsert());
        Observer.Expect('xRec filter', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter then Rec.Reset', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_ValidateActsOnXRec_EveryLaterReaderSeesIt()
    // CLAIM: what OnValidate sets on the view of xRec, Rec and the later moments show.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec filter');
        Observer.Observe('xRec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec key');
        Observer.Observe('xRec key', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec group 2');
        Observer.Observe('xRec group 2', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec Reset');
        Observer.Observe('xRec Reset', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec mark');
        Observer.Observe('xRec mark', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec descending');
        Observer.Observe('xRec descending', CardInsert());
        Observer.Expect('xRec filter', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec Reset', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec mark', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=Yes r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|No|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_ValidateActsOnRec_EveryLaterReaderSeesIt()
    // CLAIM: what OnValidate sets on the view of Rec, xRec and the later moments show.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec filter');
        Observer.Observe('Rec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec key');
        Observer.Observe('Rec key', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec group 2');
        Observer.Observe('Rec group 2', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec Reset');
        Observer.Observe('Rec Reset', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec marked only');
        Observer.Observe('Rec marked only', CardInsert());
        Observer.Expect('Rec filter', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec Reset', 'AI SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'AI SB: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=Yes both[Marked: Yes|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_SubscriberActs_EveryLaterReaderSeesIt()
    // CLAIM: what a validate event subscriber sets on xRec or Rec, both show from then on.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('before', 'xRec filter');
        Observer.Observe('before xRec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('before', 'Rec filter');
        Observer.Observe('before Rec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('after', 'xRec filter');
        Observer.Observe('after xRec filter', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('after', 'Rec filter');
        Observer.Observe('after Rec filter', CardInsert());
        Observer.Expect('before xRec filter', 'AI: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('before Rec filter', 'AI: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; SB V SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('after xRec filter', 'AI SB V: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('after Rec filter', 'AI SB V: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; SA AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_ExtProcedureFromSubscriber_ReadsTriggerXRec()
    // CLAIM: xRec in a table extension procedure called while the trigger validates is the trigger's xRec, not Rec.
    begin
        Start();
        Log.Arm('insert', 'reader');
        Log.Arm('reader', 'direct');
        Observer.Observe('direct', CardInsert());
        Start();
        Log.Arm('insert', 'reader');
        Log.Arm('reader', 'codeunit');
        Observer.Observe('codeunit', CardInsert());
        Observer.Expect('direct', 'AI x=/DEF ; SB x=/DEF f=[] ; P r=XPC1/DEF ; SA x=/DEF f=[] ; ');
        Observer.Expect('codeunit', 'AI x=/DEF ; SB x=/DEF f=[] ; P r=XPC1/DEF ; SA x=/DEF f=[] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_XRecFieldWrite_StaysForLaterReaders()
    // CLAIM: a field assigned to xRec in OnValidate is read by the next OnValidate, the trigger and a procedure.
    begin
        Start();
        Log.Arm('insert', 'write');
        Observer.Observe('write', CardInsert());
        Observer.Expect('write', 'W x=/W r=XPC1/DEF ; W x=/W r=XPC1/DEF ; AI-end x=/W r=XPC1/DEF ; AI codeunit x=/W f=[] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_TriggerActsOnNothing()
    // CLAIM: with no act, xRec and Rec show one view at every moment.
    begin
        Start();
        Log.Arm('insert', 'view');
        Observer.Observe('no act', DirectInsert());
        Observer.Expect('no act', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; caller[Other: ''''||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_TriggerActsOnRec_XRecShowsTheSameView()
    // CLAIM: what the trigger sets on the view of Rec, xRec shows.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Observer.Observe('Rec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter expression');
        Observer.Observe('Rec filter expression', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Observer.Observe('Rec group 2', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2 and back');
        Observer.Observe('Rec group 2 and back', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Observer.Observe('Rec key', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec descending');
        Observer.Observe('Rec descending', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter then Reset');
        Observer.Observe('Rec filter then Reset', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec SetRecFilter');
        Observer.Observe('Rec SetRecFilter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec mark');
        Observer.Observe('Rec mark', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec marked only');
        Observer.Observe('Rec marked only', DirectInsert());
        Observer.Expect('Rec filter', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: ZZ, Other: ''''||1|K|Yes|0|No] ; caller[V: ZZ, Other: ''''||1|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter expression', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: A*|Z*, Other: ''''||2|K|Yes|0|No] ; caller[V: A*|Z*, Other: ''''||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: ZZ|V: ZZ|1|K|Yes|2|No] ; caller[V: ZZ|V: ZZ|1|K|Yes|2|No] ; ');
        Observer.Expect('Rec group 2 and back', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''|V: ZZ|1|K|Yes|0|No] ; caller[Other: ''''|V: ZZ|1|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|V|Yes|0|No] ; caller[Other: ''''||3|V|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|No|0|No] ; caller[Other: ''''||3|K|No|0|No] ; ');
        Observer.Expect('Rec filter then Reset', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec SetRecFilter', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[K: XPC1, Other: ''''||1|K|Yes|0|No] ; caller[K: XPC1, Other: ''''||1|K|Yes|0|No] ; ');
        Observer.Expect('Rec mark', 'AI SB V SA AI-end: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Other: ''''||3|K|Yes|0|No] ; caller[Other: ''''||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'AI SB V SA AI-end: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Marked: Yes, Other: ''''|Marked: Yes|1|K|Yes|0|Yes] ; caller[Marked: Yes, Other: ''''|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_TriggerActsOnXRec_RecShowsTheSameView()
    // CLAIM: what the trigger sets on the view of xRec, Rec shows.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Observer.Observe('xRec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec key');
        Observer.Observe('xRec key', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter then Rec.Reset');
        Observer.Observe('xRec filter then Rec.Reset', DirectInsert());
        Observer.Expect('xRec filter', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: ''''||0|K|Yes|0|No] ; caller[V: Q, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|V|Yes|0|No] ; caller[Other: ''''||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter then Rec.Reset', 'AI SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_ValidateActsOnXRec_EveryLaterReaderSeesIt()
    // CLAIM: what OnValidate sets on the view of xRec, Rec and the later moments show.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec filter');
        Observer.Observe('xRec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec key');
        Observer.Observe('xRec key', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec group 2');
        Observer.Observe('xRec group 2', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec Reset');
        Observer.Observe('xRec Reset', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec mark');
        Observer.Observe('xRec mark', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'xRec descending');
        Observer.Observe('xRec descending', DirectInsert());
        Observer.Expect('xRec filter', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: ''''||0|K|Yes|0|No] ; caller[V: Q, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|V|Yes|0|No] ; caller[Other: ''''||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; caller[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec Reset', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec mark', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Other: ''''||3|K|Yes|0|No] ; caller[Other: ''''||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|No|0|No] ; caller[Other: ''''||3|K|No|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_ValidateActsOnRec_EveryLaterReaderSeesIt()
    // CLAIM: what OnValidate sets on the view of Rec, xRec and the later moments show.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec filter');
        Observer.Observe('Rec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec key');
        Observer.Observe('Rec key', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec group 2');
        Observer.Observe('Rec group 2', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec Reset');
        Observer.Observe('Rec Reset', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('validate', 'Rec marked only');
        Observer.Observe('Rec marked only', DirectInsert());
        Observer.Expect('Rec filter', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R, Other: ''''||0|K|Yes|0|No] ; caller[V: R, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|V|Yes|0|No] ; caller[Other: ''''||3|V|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R|V: R|0|K|Yes|2|No] ; caller[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec Reset', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'AI SB: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; V SA AI-end: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Marked: Yes, Other: ''''|Marked: Yes|1|K|Yes|0|Yes] ; caller[Marked: Yes, Other: ''''|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_SubscriberActs_EveryLaterReaderSeesIt()
    // CLAIM: what a validate event subscriber sets on xRec or Rec, both show from then on.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('before', 'xRec filter');
        Observer.Observe('before xRec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('before', 'Rec filter');
        Observer.Observe('before Rec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('after', 'xRec filter');
        Observer.Observe('after xRec filter', DirectInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('after', 'Rec filter');
        Observer.Observe('after Rec filter', DirectInsert());
        Observer.Expect('before xRec filter', 'AI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: ''''||0|K|Yes|0|No] ; caller[V: Q, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Expect('before Rec filter', 'AI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; SB V SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R, Other: ''''||0|K|Yes|0|No] ; caller[V: R, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Expect('after xRec filter', 'AI SB V: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: ''''||0|K|Yes|0|No] ; caller[V: Q, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Expect('after Rec filter', 'AI SB V: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: ''''||3|K|Yes|0|No] ; SA AI-end: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R, Other: ''''||0|K|Yes|0|No] ; caller[V: R, Other: ''''||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_ExtProcedureFromSubscriber_ReadsTriggerXRec()
    // CLAIM: xRec in a table extension procedure called while the trigger validates is the trigger's xRec, not Rec.
    begin
        Start();
        Log.Arm('insert', 'reader');
        Log.Arm('reader', 'direct');
        Observer.Observe('direct', DirectInsert());
        Start();
        Log.Arm('insert', 'reader');
        Log.Arm('reader', 'codeunit');
        Observer.Observe('codeunit', DirectInsert());
        Observer.Expect('direct', 'AI x=XPC1/CALLER ; SB x=XPC1/CALLER f=[Other: ''''] ; P r=XPC1/CALLER ; SA x=XPC1/CALLER f=[Other: ''''] ; caller[Other: ''''||3|K|Yes|0|No] ; ');
        Observer.Expect('codeunit', 'AI x=XPC1/CALLER ; SB x=XPC1/CALLER f=[Other: ''''] ; P r=XPC1/CALLER ; SA x=XPC1/CALLER f=[Other: ''''] ; caller[Other: ''''||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure DirectInsert_XRecFieldWrite_StaysForLaterReaders()
    // CLAIM: a field assigned to xRec in OnValidate is read by the next OnValidate, the trigger and a procedure.
    begin
        Start();
        Log.Arm('insert', 'write');
        Observer.Observe('write', DirectInsert());
        Observer.Expect('write', 'W x=XPC1/W r=XPC1/CALLER ; W x=XPC1/W r=XPC1/CALLER ; AI-end x=XPC1/W r=XPC1/CALLER ; AI codeunit x=XPC1/W f=[Other: ''''] ; caller[Other: ''''||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_AfterRecfilter_LaterActWins()
    // CLAIM: after the trigger did 'Rec filter', a later act on either record changes the one view.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Log.Arm('validate', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Log.Arm('validate', 'Rec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Log.Arm('validate', 'xRec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Log.Arm('validate', 'Rec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec filter');
        Log.Arm('before', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at before', CardInsert());
        Observer.Expect('xRec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter at before', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_AfterRecgroup2_LaterActWins()
    // CLAIM: after the trigger did 'Rec group 2', a later act on either record changes the one view.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Log.Arm('validate', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Log.Arm('validate', 'Rec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Log.Arm('validate', 'xRec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Log.Arm('validate', 'Rec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec group 2');
        Log.Arm('before', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at before', CardInsert());
        Observer.Expect('xRec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter at before', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_AfterReckey_LaterActWins()
    // CLAIM: after the trigger did 'Rec key', a later act on either record changes the one view.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Log.Arm('validate', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Log.Arm('validate', 'Rec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Log.Arm('validate', 'xRec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Log.Arm('validate', 'Rec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'Rec key');
        Log.Arm('before', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at before', CardInsert());
        Observer.Expect('xRec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|V|Yes|0|No] ; ');
        Observer.Expect('Rec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R||0|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter at before', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|V|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure CardInsert_AfterXRecfilter_LaterActWins()
    // CLAIM: after the trigger did 'xRec filter', a later act on either record changes the one view.
    begin
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Log.Arm('validate', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Log.Arm('validate', 'Rec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec filter at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Log.Arm('validate', 'xRec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Log.Arm('validate', 'Rec Reset');
        Log.Arm('only', 'AI-end');
        Observer.Observe('Rec Reset at validate', CardInsert());
        Start();
        Log.Arm('insert', 'view');
        Log.Arm('trigger', 'xRec filter');
        Log.Arm('before', 'xRec filter');
        Log.Arm('only', 'AI-end');
        Observer.Observe('xRec filter at before', CardInsert());
        Observer.Expect('xRec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('Rec Reset at validate', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter at before', 'AI-end: x=/DEF mark=No r=XPC1/DEF mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_CallerActsBefore_XRecShowsTheSameView()
    // CLAIM: in a Validate run from code, xRec shows the view the caller set on the record.
    begin
        Start();
        Observer.Observe('no act', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec filter');
        Observer.Observe('Rec filter', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec filter expression');
        Observer.Observe('Rec filter expression', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec group 2');
        Observer.Observe('Rec group 2', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec group 2 and back');
        Observer.Observe('Rec group 2 and back', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec key');
        Observer.Observe('Rec key', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec descending');
        Observer.Observe('Rec descending', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec filter then Reset');
        Observer.Observe('Rec filter then Reset', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec SetRecFilter');
        Observer.Observe('Rec SetRecFilter', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec mark');
        Observer.Observe('Rec mark', PlainValidate());
        Start();
        Log.Arm('caller', 'Rec marked only');
        Observer.Observe('Rec marked only', PlainValidate());
        Observer.Expect('no act', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; caller[||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: ZZ||1|K|Yes|0|No] ; caller[V: ZZ||1|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter expression', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: A*|Z*||2|K|Yes|0|No] ; caller[V: A*|Z*||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: ZZ|V: ZZ|1|K|Yes|2|No] ; caller[V: ZZ|V: ZZ|1|K|Yes|2|No] ; ');
        Observer.Expect('Rec group 2 and back', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[|V: ZZ|1|K|Yes|0|No] ; caller[|V: ZZ|1|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; caller[||2|V|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|No|0|No] ; caller[||2|K|No|0|No] ; ');
        Observer.Expect('Rec filter then Reset', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; caller[||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec SetRecFilter', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[K: XPC8||1|K|Yes|0|No] ; caller[K: XPC8||1|K|Yes|0|No] ; ');
        Observer.Expect('Rec mark', 'SB V SA: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[||2|K|Yes|0|No] ; caller[||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'SB V SA: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[Marked: Yes|Marked: Yes|1|K|Yes|0|Yes] ; caller[Marked: Yes|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ValidateActsOnXRec_CallerSeesIt()
    // CLAIM: what OnValidate sets on the view of xRec, Rec and the caller's record show.
    begin
        Start();
        Log.Arm('validate', 'xRec filter');
        Observer.Observe('xRec filter', PlainValidate());
        Start();
        Log.Arm('validate', 'xRec key');
        Observer.Observe('xRec key', PlainValidate());
        Start();
        Log.Arm('validate', 'xRec group 2');
        Observer.Observe('xRec group 2', PlainValidate());
        Start();
        Log.Arm('validate', 'xRec Reset');
        Observer.Observe('xRec Reset', PlainValidate());
        Start();
        Log.Arm('validate', 'xRec mark');
        Observer.Observe('xRec mark', PlainValidate());
        Start();
        Log.Arm('validate', 'xRec descending');
        Observer.Observe('xRec descending', PlainValidate());
        Observer.Expect('xRec filter', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q||0|K|Yes|0|No] ; caller[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; caller[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; caller[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec Reset', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; caller[||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec mark', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[||2|K|Yes|0|No] ; caller[||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|No|0|No] ; caller[||2|K|No|0|No] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_ValidateActsOnRec_XRecShowsIt()
    // CLAIM: what OnValidate sets on the view of Rec, xRec and the caller's record show.
    begin
        Start();
        Log.Arm('validate', 'Rec filter');
        Observer.Observe('Rec filter', PlainValidate());
        Start();
        Log.Arm('validate', 'Rec key');
        Observer.Observe('Rec key', PlainValidate());
        Start();
        Log.Arm('validate', 'Rec group 2');
        Observer.Observe('Rec group 2', PlainValidate());
        Start();
        Log.Arm('validate', 'Rec Reset');
        Observer.Observe('Rec Reset', PlainValidate());
        Start();
        Log.Arm('validate', 'Rec marked only');
        Observer.Observe('Rec marked only', PlainValidate());
        Observer.Expect('Rec filter', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R||0|K|Yes|0|No] ; caller[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; caller[||2|V|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R|V: R|0|K|Yes|2|No] ; caller[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec Reset', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; caller[||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'SB: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; V SA: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[Marked: Yes|Marked: Yes|1|K|Yes|0|Yes] ; caller[Marked: Yes|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_SubscriberActs_EveryLaterReaderSeesIt()
    // CLAIM: what a validate event subscriber sets on xRec or Rec, both and the caller show.
    begin
        Start();
        Log.Arm('before', 'xRec filter');
        Observer.Observe('before xRec filter', PlainValidate());
        Start();
        Log.Arm('before', 'Rec filter');
        Observer.Observe('before Rec filter', PlainValidate());
        Start();
        Log.Arm('after', 'xRec filter');
        Observer.Observe('after xRec filter', PlainValidate());
        Start();
        Log.Arm('after', 'Rec filter');
        Observer.Observe('after Rec filter', PlainValidate());
        Observer.Expect('before xRec filter', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q||0|K|Yes|0|No] ; caller[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('before Rec filter', 'SB V SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R||0|K|Yes|0|No] ; caller[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('after xRec filter', 'SB V: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q||0|K|Yes|0|No] ; caller[V: Q||0|K|Yes|0|No] ; ');
        Observer.Expect('after Rec filter', 'SB V: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; SA: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R||0|K|Yes|0|No] ; caller[V: R||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;
}
