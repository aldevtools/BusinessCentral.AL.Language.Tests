// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XRecViewObjects.al

// Probe (al-runner issue 11090): which parts of the view of a record Rec and its xRec share.
// Sources of the first part ("XOV Row"): an insert by a card after a typed key, Insert(true) from a test, Validate from a test;
//   acts by the OnAfterInsert trigger of a table extension, OnValidate, validate event subscribers and the caller.
// Sources of the second part ("XOV Op"): the table's OnInsert, OnModify, OnDelete and OnRename; all twelve triggers of a table
//   extension; the record event subscribers of insert, modify, delete and rename; a procedure of the table and of the extension
//   called from a test; OnOpenPage, OnNewRecord, OnInsertRecord, OnModifyRecord, OnAfterGetCurrRecord of a card and the table
//   trigger below it; xRec and Rec passed by value. Acts and reads of the second part go through var parameters.
//
// Measured on BC 28.5:
//   - Filters (also of group 2), the filter group, the key, Ascending, MarkedOnly and the row count of a Copy are one state for
//     Rec and xRec, in both directions, at every point read. Only field values differ (before an insert from a card xRec is
//     blank; in a procedure called from a test xRec is blank), so Mark() answers for each record's own row.
//   - What one point changes, every later point and the caller's record show.
//   - Rename is different: what OnBeforeRename, OnRename or the OnBeforeRenameEvent subscriber change on the view is gone at
//     OnAfterRename, OnAfterRenameEvent and on the caller, which have the caller's view from before the Rename. What
//     OnAfterRename or OnAfterRenameEvent change stays.
//   - By-value parameters get a view of their own without the caller's filter, and what the callee changes on it stays there.
// Not measured: OnDeleteRecord, list pages, a card without OnNewRecord, temporary tables, filter acts at card triggers other
//   than OnModifyRecord (a filter can put the card's row outside the page's view).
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

    // Op: the same two stored rows, both with Other = 'CF'; the caller's record filters Other
    local procedure StartOp()
    var
        Row: Record "XOV Op";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.K := 'XPC8';
        Row.V := 'ZZ';
        Row.Other := 'CF';
        Row.Insert();
        Row.K := 'XPC9';
        Row.V := 'AA';
        Row.Insert();
    end;

    local procedure Operate(Operation: Text; Point: Text; Act: Text): Text
    var
        Row: Record "XOV Op";
    begin
        StartOp();
        Log.Arm('on', 'yes');
        if Point <> '' then
            Log.Arm(Point, Act);
        if Operation = 'insert' then begin
            Row.K := 'XPC1';
            Row.V := 'CALLER';
            Row.Other := 'CF';
        end else
            Row.Get('XPC8');
        Row.SetRange(Other, 'CF');
        case Operation of
            'insert':
                Row.Insert(true);
            'modify':
                begin
                    Row.V := 'NEW';
                    Row.Modify(true);
                end;
            'delete':
                Row.Delete(true);
            'rename':
                Row.Rename('XPC7');
            'validate':
                Row.Validate(V, 'NEW');
            'table procedure':
                Row.ProcDump();
            'extension procedure':
                Row.ProcDumpExt();
        end;
        Caller(Row);
        exit(Log.Take());
    end;

    local procedure Caller(var Row: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
        CopyOfRow: Record "XOV Op";
    begin
        CopyOfRow.Copy(Row);
        Log.Line('caller ' + Row.K + '/' + Row.V + '[' + Acts.View(Row, CopyOfRow) + ']');
    end;

    // a card of the Op table: a new record typed in, or a stored one edited
    local procedure UseCard(NewRecord: Boolean; Point: Text; Act: Text): Text
    var
        Row: Record "XOV Op";
        Card: TestPage "XOV Op Card";
    begin
        StartOp();
        Log.Arm('on', 'yes');
        Log.Arm(Point, Act);
        // only the armed point and the table trigger below it are read
        if NewRecord then begin
            Card.OpenNew();
            Card.K.SetValue('XPC1');
            Card.V.SetValue('TYPED');
        end else begin
            Card.OpenEdit();
            Card.GoToKey('XPC8');
            Card.V.SetValue('NEW');
        end;
        Card.Close();
        exit(Log.Take());
    end;

    [Test]
    procedure TableInsertTrigger_ActsOnRec()
    // CLAIM: what OnInsert of the table sets on the view shows on xRec, at every later point and on the caller.
    begin
        Observer.Observe('Rec filter', Operate('insert', 'TI', 'Rec filter'));
        Observer.Observe('Rec group 2', Operate('insert', 'TI', 'Rec group 2'));
        Observer.Observe('Rec key', Operate('insert', 'TI', 'Rec key'));
        Observer.Observe('Rec descending', Operate('insert', 'TI', 'Rec descending'));
        Observer.Observe('Rec marked only', Operate('insert', 'TI', 'Rec marked only'));
        Observer.Observe('Rec Reset', Operate('insert', 'TI', 'Rec Reset'));
        Observer.Expect('Rec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R|V: R|0|K|Yes|2|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: R|V: R|0|K|Yes|2|No] ; caller XPC1/CALLER[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|V|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|No|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|K|No|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|K|No|0|No] ; caller XPC1/CALLER[Other: CF||3|K|No|0|No] ; ');
        Observer.Expect('Rec marked only', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|0|K|Yes|0|Yes] ; XAI: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|1|K|Yes|0|Yes] ; SAI: x=none r=XPC1/CALLER mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|1|K|Yes|0|Yes] ; caller XPC1/CALLER[Marked: Yes, Other: CF|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Expect('Rec Reset', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller XPC1/CALLER[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableInsertTrigger_ActsOnXRec()
    // CLAIM: what OnInsert of the table sets on the view shows on Rec, at every later point and on the caller.
    begin
        Observer.Observe('xRec filter', Operate('insert', 'TI', 'xRec filter'));
        Observer.Observe('xRec group 2', Operate('insert', 'TI', 'xRec group 2'));
        Observer.Observe('xRec key', Operate('insert', 'TI', 'xRec key'));
        Observer.Observe('xRec descending', Operate('insert', 'TI', 'xRec descending'));
        Observer.Observe('xRec mark', Operate('insert', 'TI', 'xRec mark'));
        Observer.Observe('xRec Reset', Operate('insert', 'TI', 'xRec Reset'));
        Observer.Expect('xRec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; caller XPC1/CALLER[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|V|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|No|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|K|No|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|K|No|0|No] ; caller XPC1/CALLER[Other: CF||3|K|No|0|No] ; ');
        Observer.Expect('xRec mark', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=Yes r=XPC1/CALLER mark=Yes both[Other: CF||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=Yes both[Other: CF||3|K|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller XPC1/CALLER[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableModifyTrigger_ActsOnRec()
    // CLAIM: what OnModify of the table sets on the view shows on xRec, at every later point and on the caller.
    begin
        Observer.Observe('Rec filter', Operate('modify', 'TM', 'Rec filter'));
        Observer.Observe('Rec group 2', Operate('modify', 'TM', 'Rec group 2'));
        Observer.Observe('Rec key', Operate('modify', 'TM', 'Rec key'));
        Observer.Observe('Rec descending', Operate('modify', 'TM', 'Rec descending'));
        Observer.Observe('Rec marked only', Operate('modify', 'TM', 'Rec marked only'));
        Observer.Observe('Rec Reset', Operate('modify', 'TM', 'Rec Reset'));
        Observer.Expect('Rec filter', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: R|V: R|0|K|Yes|2|No] ; caller XPC8/NEW[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec key', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|No|0|No] ; caller XPC8/NEW[Other: CF||2|K|No|0|No] ; ');
        Observer.Expect('Rec marked only', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=Yes r=XPC8/NEW mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|1|K|Yes|0|Yes] ; caller XPC8/NEW[Marked: Yes, Other: CF|Marked: Yes|1|K|Yes|0|Yes] ; ');
        Observer.Expect('Rec Reset', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableModifyTrigger_ActsOnXRec()
    // CLAIM: what OnModify of the table sets on the view shows on Rec, at every later point and on the caller.
    begin
        Observer.Observe('xRec filter', Operate('modify', 'TM', 'xRec filter'));
        Observer.Observe('xRec group 2', Operate('modify', 'TM', 'xRec group 2'));
        Observer.Observe('xRec key', Operate('modify', 'TM', 'xRec key'));
        Observer.Observe('xRec descending', Operate('modify', 'TM', 'xRec descending'));
        Observer.Observe('xRec mark', Operate('modify', 'TM', 'xRec mark'));
        Observer.Observe('xRec Reset', Operate('modify', 'TM', 'xRec Reset'));
        Observer.Expect('xRec filter', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; caller XPC8/NEW[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec key', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|No|0|No] ; caller XPC8/NEW[Other: CF||2|K|No|0|No] ; ');
        Observer.Expect('xRec mark', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=Yes r=XPC8/NEW mark=Yes both[Other: CF||2|K|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableDeleteTrigger_ActsOnRec()
    // CLAIM: what OnDelete of the table sets on the view shows on xRec, at every later point and on the caller.
    begin
        Observer.Observe('Rec filter', Operate('delete', 'TD', 'Rec filter'));
        Observer.Observe('Rec group 2', Operate('delete', 'TD', 'Rec group 2'));
        Observer.Observe('Rec key', Operate('delete', 'TD', 'Rec key'));
        Observer.Observe('Rec descending', Operate('delete', 'TD', 'Rec descending'));
        Observer.Observe('Rec marked only', Operate('delete', 'TD', 'Rec marked only'));
        Observer.Observe('Rec Reset', Operate('delete', 'TD', 'Rec Reset'));
        Observer.Expect('Rec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R|V: R|0|K|Yes|2|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: R|V: R|0|K|Yes|2|No] ; caller XPC8/ZZ[V: R|V: R|0|K|Yes|2|No] ; ');
        Observer.Expect('Rec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|No|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|K|No|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|K|No|0|No] ; caller XPC8/ZZ[Other: CF||1|K|No|0|No] ; ');
        Observer.Expect('Rec marked only', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|1|K|Yes|0|Yes] ; XAD: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|0|K|Yes|0|Yes] ; SAD: x=none r=XPC8/ZZ mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|0|K|Yes|0|Yes] ; caller XPC8/ZZ[Marked: Yes, Other: CF|Marked: Yes|0|K|Yes|0|Yes] ; ');
        Observer.Expect('Rec Reset', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; caller XPC8/ZZ[||1|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableDeleteTrigger_ActsOnXRec()
    // CLAIM: what OnDelete of the table sets on the view shows on Rec, at every later point and on the caller.
    begin
        Observer.Observe('xRec filter', Operate('delete', 'TD', 'xRec filter'));
        Observer.Observe('xRec group 2', Operate('delete', 'TD', 'xRec group 2'));
        Observer.Observe('xRec key', Operate('delete', 'TD', 'xRec key'));
        Observer.Observe('xRec descending', Operate('delete', 'TD', 'xRec descending'));
        Observer.Observe('xRec mark', Operate('delete', 'TD', 'xRec mark'));
        Observer.Observe('xRec Reset', Operate('delete', 'TD', 'xRec Reset'));
        Observer.Expect('xRec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; caller XPC8/ZZ[V: Q|V: Q|0|K|Yes|2|No] ; ');
        Observer.Expect('xRec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|No|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|K|No|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|K|No|0|No] ; caller XPC8/ZZ[Other: CF||1|K|No|0|No] ; ');
        Observer.Expect('xRec mark', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[Other: CF||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=Yes r=XPC8/ZZ mark=Yes both[Other: CF||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=Yes both[Other: CF||1|K|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; caller XPC8/ZZ[||1|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableRenameTrigger_ActsOnRec()
    // CLAIM: what OnRename of the table sets on the view shows on xRec, and is gone at OnAfterRename and on the caller.
    begin
        Observer.Observe('Rec filter', Operate('rename', 'TR', 'Rec filter'));
        Observer.Observe('Rec group 2', Operate('rename', 'TR', 'Rec group 2'));
        Observer.Observe('Rec key', Operate('rename', 'TR', 'Rec key'));
        Observer.Observe('Rec descending', Operate('rename', 'TR', 'Rec descending'));
        Observer.Observe('Rec marked only', Operate('rename', 'TR', 'Rec marked only'));
        Observer.Observe('Rec Reset', Operate('rename', 'TR', 'Rec Reset'));
        Observer.Expect('Rec filter', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec group 2', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: R|V: R|0|K|Yes|2|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec descending', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|No|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec marked only', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=Yes both[Marked: Yes, Other: CF|Marked: Yes|0|K|Yes|0|Yes] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec Reset', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableRenameTrigger_ActsOnXRec()
    // CLAIM: what OnRename of the table sets on the view shows on Rec, and is gone at OnAfterRename and on the caller.
    begin
        Observer.Observe('xRec filter', Operate('rename', 'TR', 'xRec filter'));
        Observer.Observe('xRec group 2', Operate('rename', 'TR', 'xRec group 2'));
        Observer.Observe('xRec key', Operate('rename', 'TR', 'xRec key'));
        Observer.Observe('xRec descending', Operate('rename', 'TR', 'xRec descending'));
        Observer.Observe('xRec mark', Operate('rename', 'TR', 'xRec mark'));
        Observer.Observe('xRec Reset', Operate('rename', 'TR', 'xRec Reset'));
        Observer.Expect('xRec filter', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec group 2', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q|V: Q|0|K|Yes|2|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec descending', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|No|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec mark', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=Yes r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBR XBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnBeforeInsert_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('insert', 'XBI', 'Rec key'));
        Observer.Observe('xRec filter', Operate('insert', 'XBI', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('insert', 'XBI', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|V|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller XPC1/CALLER[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnInsert_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('insert', 'XI', 'Rec key'));
        Observer.Observe('xRec filter', Operate('insert', 'XI', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('insert', 'XI', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|V|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller XPC1/CALLER[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnAfterInsert_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('insert', 'XAI', 'Rec key'));
        Observer.Observe('xRec filter', Operate('insert', 'XAI', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('insert', 'XAI', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[||3|K|Yes|0|No] ; caller XPC1/CALLER[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnBeforeModify_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('modify', 'XBM', 'Rec key'));
        Observer.Observe('xRec filter', Operate('modify', 'XBM', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('modify', 'XBM', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnModify_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('modify', 'XM', 'Rec key'));
        Observer.Observe('xRec filter', Operate('modify', 'XM', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('modify', 'XM', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBM XBM TM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBM XBM TM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBM XBM TM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnAfterModify_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('modify', 'XAM', 'Rec key'));
        Observer.Observe('xRec filter', Operate('modify', 'XAM', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('modify', 'XAM', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBM XBM TM XM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBM XBM TM XM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBM XBM TM XM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnBeforeDelete_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('delete', 'XBD', 'Rec key'));
        Observer.Observe('xRec filter', Operate('delete', 'XBD', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('delete', 'XBD', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; caller XPC8/ZZ[||1|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnDelete_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('delete', 'XD', 'Rec key'));
        Observer.Observe('xRec filter', Operate('delete', 'XD', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('delete', 'XD', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; caller XPC8/ZZ[||1|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnAfterDelete_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec key', Operate('delete', 'XAD', 'Rec key'));
        Observer.Observe('xRec filter', Operate('delete', 'XAD', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('delete', 'XAD', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[||1|K|Yes|0|No] ; caller XPC8/ZZ[||1|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnBeforeRename_ActIsSeenDownThePath()
    // CLAIM: a change to the view before or during the rename is gone at OnAfterRename and on the caller.
    begin
        Observer.Observe('Rec key', Operate('rename', 'XBR', 'Rec key'));
        Observer.Observe('xRec filter', Operate('rename', 'XBR', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('rename', 'XBR', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnRename_ActIsSeenDownThePath()
    // CLAIM: a change to the view before or during the rename is gone at OnAfterRename and on the caller.
    begin
        Observer.Observe('Rec key', Operate('rename', 'XR', 'Rec key'));
        Observer.Observe('xRec filter', Operate('rename', 'XR', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('rename', 'XR', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBR XBR TR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBR XBR TR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBR XBR TR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionOnAfterRename_ActIsSeenDownThePath()
    // CLAIM: a change to the view after the rename stays, for the later points and the caller.
    begin
        Observer.Observe('Rec key', Operate('rename', 'XAR', 'Rec key'));
        Observer.Observe('xRec filter', Operate('rename', 'XAR', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('rename', 'XAR', 'xRec Reset'));
        Observer.Expect('Rec key', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC7/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; caller XPC7/ZZ[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberBeforeInsertEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec filter', Operate('insert', 'SBI', 'Rec filter'));
        Observer.Observe('Rec key', Operate('insert', 'SBI', 'Rec key'));
        Observer.Expect('Rec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; XBI TI XI XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|V|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|V|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberAfterInsertEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec filter', Operate('insert', 'SAI', 'Rec filter'));
        Observer.Observe('Rec key', Operate('insert', 'SAI', 'Rec key'));
        Observer.Expect('Rec filter', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC1/CALLER[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|V|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|V|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberBeforeModifyEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec filter', Operate('modify', 'SBM', 'Rec filter'));
        Observer.Observe('xRec filter', Operate('modify', 'SBM', 'xRec filter'));
        Observer.Observe('xRec key', Operate('modify', 'SBM', 'xRec key'));
        Observer.Observe('xRec Reset', Operate('modify', 'SBM', 'xRec Reset'));
        Observer.Expect('Rec filter', 'SBM XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBM XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'SBM XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBM XBM TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberAfterModifyEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec filter', Operate('modify', 'SAM', 'Rec filter'));
        Observer.Observe('xRec filter', Operate('modify', 'SAM', 'xRec filter'));
        Observer.Observe('xRec key', Operate('modify', 'SAM', 'xRec key'));
        Observer.Observe('xRec Reset', Operate('modify', 'SAM', 'xRec Reset'));
        Observer.Expect('Rec filter', 'SBM XBM TM XM XAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBM XBM TM XM XAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/NEW[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'SBM XBM TM XM XAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBM XBM TM XM XAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; caller XPC8/NEW[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberBeforeDeleteEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec filter', Operate('delete', 'SBD', 'Rec filter'));
        Observer.Observe('Rec key', Operate('delete', 'SBD', 'Rec key'));
        Observer.Expect('Rec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; XBD TD XD XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberAfterDeleteEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view at this point is seen by every later point and by the caller.
    begin
        Observer.Observe('Rec filter', Operate('delete', 'SAD', 'Rec filter'));
        Observer.Observe('Rec key', Operate('delete', 'SAD', 'Rec key'));
        Observer.Expect('Rec filter', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'SBD: x=none r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XBD TD XD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; XAD: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[Other: CF||1|K|Yes|0|No] ; SAD: x=none r=XPC8/ZZ mark=No both[Other: CF||1|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||1|V|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberBeforeRenameEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view before or during the rename is gone at OnAfterRename and on the caller.
    begin
        Observer.Observe('Rec filter', Operate('rename', 'SBR', 'Rec filter'));
        Observer.Observe('xRec filter', Operate('rename', 'SBR', 'xRec filter'));
        Observer.Observe('xRec key', Operate('rename', 'SBR', 'xRec key'));
        Observer.Observe('xRec Reset', Operate('rename', 'SBR', 'xRec Reset'));
        Observer.Expect('Rec filter', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBR XBR TR XR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; XAR SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure SubscriberAfterRenameEvent_ActIsSeenDownThePath()
    // CLAIM: a change to the view after the rename stays, for the later points and the caller.
    begin
        Observer.Observe('Rec filter', Operate('rename', 'SAR', 'Rec filter'));
        Observer.Observe('xRec filter', Operate('rename', 'SAR', 'xRec filter'));
        Observer.Observe('xRec key', Operate('rename', 'SAR', 'xRec key'));
        Observer.Observe('xRec Reset', Operate('rename', 'SAR', 'xRec Reset'));
        Observer.Expect('Rec filter', 'SBR XBR TR XR XAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: R, Other: CF||0|K|Yes|0|No] ; caller XPC7/ZZ[V: R, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'SBR XBR TR XR XAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC7/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'SBR XBR TR XR XAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC7/ZZ[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'SBR XBR TR XR XAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; SAR: x=XPC8/ZZ mark=No r=XPC7/ZZ mark=No both[||2|K|Yes|0|No] ; caller XPC7/ZZ[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure TableProcedure_XRecHasRecsView()
    // CLAIM: xRec in a table procedure called from test code has blank fields and the view of Rec.
    begin
        Observer.Observe('none', Operate('table procedure', 'TP', 'none'));
        Observer.Observe('Rec key', Operate('table procedure', 'TP', 'Rec key'));
        Observer.Observe('xRec filter', Operate('table procedure', 'TP', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('table procedure', 'TP', 'xRec Reset'));
        Observer.Expect('none', 'TP: x=/ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC8/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'TP: x=/ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'TP: x=/ mark=No r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'TP: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; caller XPC8/ZZ[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ExtensionProcedure_XRecHasRecsView()
    // CLAIM: the same for a procedure of a table extension.
    begin
        Observer.Observe('none', Operate('extension procedure', 'XP', 'none'));
        Observer.Observe('Rec key', Operate('extension procedure', 'XP', 'Rec key'));
        Observer.Observe('xRec filter', Operate('extension procedure', 'XP', 'xRec filter'));
        Observer.Observe('xRec Reset', Operate('extension procedure', 'XP', 'xRec Reset'));
        Observer.Expect('none', 'XP: x=/ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC8/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec key', 'XP: x=/ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|V|Yes|0|No] ; caller XPC8/ZZ[Other: CF||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'XP: x=/ mark=No r=XPC8/ZZ mark=No both[V: Q, Other: CF||0|K|Yes|0|No] ; caller XPC8/ZZ[V: Q, Other: CF||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'XP: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; caller XPC8/ZZ[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure ByValueParameters_GetViewsOfTheirOwn()
    // CLAIM: xRec and Rec passed by value: what view the copies have, and what their changes leave behind.
    begin
        Observer.Observe('insert trigger', Operate('insert', 'TI', 'by value'));
        Observer.Observe('modify trigger', Operate('modify', 'TM', 'by value'));
        Observer.Observe('table procedure', Operate('table procedure', 'TP', 'by value'));
        Observer.Expect('insert trigger', 'SBI: x=none r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XBI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; copies x=XPC1/CALLER [||2|K|Yes|0|No] r=XPC1/CALLER [||2|K|Yes|0|No] ; TI XI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||2|K|Yes|0|No] ; XAI: x=XPC1/CALLER mark=No r=XPC1/CALLER mark=No both[Other: CF||3|K|Yes|0|No] ; SAI: x=none r=XPC1/CALLER mark=No both[Other: CF||3|K|Yes|0|No] ; caller XPC1/CALLER[Other: CF||3|K|Yes|0|No] ; ');
        Observer.Expect('modify trigger', 'SBM XBM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; copies x=XPC8/NEW [||2|K|Yes|0|No] r=XPC8/NEW [||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/NEW mark=No r=XPC8/NEW mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC8/NEW[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Expect('table procedure', 'copies x=/ [||2|K|Yes|0|No] r=XPC8/ZZ [||2|K|Yes|0|No] ; TP: x=/ mark=No r=XPC8/ZZ mark=No both[Other: CF||2|K|Yes|0|No] ; caller XPC8/ZZ[Other: CF||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardNew_OnOpenPage()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(true, 'PO', 'Rec key'));
        Observer.Observe('xRec key', UseCard(true, 'PO', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(true, 'PO', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PN: x=XPC8/ZZ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PN: x=XPC8/ZZ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardNew_OnNewRecord()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(true, 'PN', 'Rec key'));
        Observer.Observe('xRec key', UseCard(true, 'PN', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(true, 'PN', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardNew_OnInsertRecord()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(true, 'PI', 'Rec key'));
        Observer.Observe('xRec key', UseCard(true, 'PI', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(true, 'PI', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardNew_OnAfterGetCurrRecord()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(true, 'PG', 'Rec key'));
        Observer.Observe('xRec key', UseCard(true, 'PG', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(true, 'PG', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardNew_TableOnInsert()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(true, 'TI', 'Rec key'));
        Observer.Observe('xRec key', UseCard(true, 'TI', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(true, 'TI', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|V|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|V|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PN: x=XPC9/AA mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; SBI: x=none r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XBI TI XI: x=/ mark=No r=XPC1/ mark=No both[||2|K|Yes|0|No] ; XAI: x=/ mark=No r=XPC1/ mark=No both[||3|K|Yes|0|No] ; SAI: x=none r=XPC1/ mark=No both[||3|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC1/ mark=No r=XPC1/TYPED mark=No both[||3|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardEdit_OnOpenPage()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(false, 'PO', 'Rec key'));
        Observer.Observe('xRec key', UseCard(false, 'PO', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(false, 'PO', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PG: x=/ mark=No r=XPC9/AA mark=No both[||2|V|Yes|0|No] ; PG: x=XPC9/AA mark=No r=XPC9/AA mark=No both[||2|V|Yes|0|No] ; PG: x=XPC9/AA mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|V|Yes|0|No] ; PG: x=/ mark=No r=XPC9/AA mark=No both[||2|V|Yes|0|No] ; PG: x=XPC9/AA mark=No r=XPC9/AA mark=No both[||2|V|Yes|0|No] ; PG: x=XPC9/AA mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardEdit_OnModifyRecord()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(false, 'PM', 'Rec key'));
        Observer.Observe('xRec key', UseCard(false, 'PM', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(false, 'PM', 'xRec Reset'));
        Observer.Observe('Rec filter', UseCard(false, 'PM', 'Rec filter'));
        Observer.Observe('xRec filter', UseCard(false, 'PM', 'xRec filter'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardEdit_OnAfterGetCurrRecord()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(false, 'PG', 'Rec key'));
        Observer.Observe('xRec key', UseCard(false, 'PG', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(false, 'PG', 'xRec Reset'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC9/AA mark=No both[||2|V|Yes|0|No] ; PG: x=XPC9/AA mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC9/AA mark=No both[||2|V|Yes|0|No] ; PG: x=XPC9/AA mark=No r=XPC8/ZZ mark=No both[||2|V|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; ');
        Observer.Verify();
    end;









    [Test]
    procedure CardEdit_TableOnModify()
    // CLAIM: a change to the view at this point of the page is one view for Rec and xRec, here and later.
    begin
        Observer.Observe('Rec key', UseCard(false, 'TM', 'Rec key'));
        Observer.Observe('xRec key', UseCard(false, 'TM', 'xRec key'));
        Observer.Observe('xRec Reset', UseCard(false, 'TM', 'xRec Reset'));
        Observer.Observe('Rec filter', UseCard(false, 'TM', 'Rec filter'));
        Observer.Observe('xRec filter', UseCard(false, 'TM', 'xRec filter'));
        Observer.Expect('Rec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec key', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|V|Yes|0|No] ; ');
        Observer.Expect('xRec Reset', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; ');
        Observer.Expect('Rec filter', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[V: R||0|K|Yes|0|No] ; ');
        Observer.Expect('xRec filter', 'PO: x=/ mark=No r=/ mark=No both[||2|K|Yes|0|No] ; PG: x=/ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PG: x=XPC8/ZZ mark=No r=XPC8/ZZ mark=No both[||2|K|Yes|0|No] ; PM SBM XBM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[||2|K|Yes|0|No] ; TM XM XAM SAM: x=XPC8/ZZ mark=No r=XPC8/NEW mark=No both[V: Q||0|K|Yes|0|No] ; ');
        Observer.Verify();
    end;








}
