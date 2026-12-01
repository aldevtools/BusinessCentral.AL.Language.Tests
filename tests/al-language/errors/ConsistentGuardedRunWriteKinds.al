// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 78314-78327 (GWK Kind, GWK X, GWK D, GWK V, GWK U, GWK Invoice Card,
//   GWK Mode, GWK Preview, GWK YesNo, GWK GL Post, GWK Inner Post, GWK Writes V, GWK Writes U, GWK Tests)
// Probe: from al-runner issue 8970 (runner pull request 9789). A guarded Codeunit.Run whose run sets Consistent(false) on a table
//   (the mark) while other record variables, which never call Consistent, are written in memory: the write kinds of Microsoft's
//   purchase posting (codeunit 90 RoundAmount / IncrAmount / GetPurchaseHeader, the posting buffers). Follow-up of the OV and OVP
//   cells of ConsistentGuardedRunPreviewArgs.al, which measure record methods and field assignments only.
// Area: the cells (the run under asserterror; then a Commit in the caller; then the durable rows):
//   - WK_<Path>_<Kind>_<Table>_<Arm>. Path Preview = the Invoice card (Document page, SourceTableView Doc Kind = Invoice, OnOpenPage
//     SetRange("Date Filter", 0D, WorkDate())) opened by Page.Run under Trap; its Preview action calls the Yes/No codeunit, which binds
//     itself and calls the preview codeunit; its [CommitBehavior(CommitBehavior::Error)] procedure raises an event; the bound
//     subscriber copies the record and runs GWK Inner Post guarded (Result := InnerPost.Run(D)), then the preview codeunit logs the
//     result, lifts GWK X with a new variable and raises Error('END'). Path Post = the same card opened with OpenEdit and
//     GoToRecord; its Post action calls a table procedure of GWK D that runs GWK Inner Post guarded on Rec without a
//     CommitBehavior (the SendToPosting shape), logs the result and raises Error('END').
//   - The mark: GWK GL Post holds the entry record GWK V in a global (GlobalV); mf = GlobalV.Consistent(false), ml =
//     GlobalV.Consistent(true). GWK Inner Post holds that GWK GL Post instance in a global. Arms: HeldErr =
//     <p>,mf,<b>,mf,<a>,err; LiftedErr = <p>,mf,<b>,ml,<a>,err; HeldEnd = <p>,mf,<b>,mf,<a> (the run ends with the mark held);
//     LiftedEnd = <p>,mf,<b>,ml,<a>. The Err arms start with startx on the Preview path (insert a GWK X row and Consistent(false)
//     on a local, the preview state) and with commit on the Post path. err = Error('inner failed').
//   - <p> (before the first mark), <b> (between the marks), <a> (after the last Consistent call) run one write kind on record
//     variables that never call Consistent: Table V = GWK V (the marked table: other variables than GlobalV), Table U = GWK U (never
//     marked). Every write is in memory only (no Insert, Modify or Delete on the database); each logs the variables it wrote:
//     Assign = Get, Mark(true), whole-record assignment to another variable, a field change, a second assignment, MarkedOnly counts
//       of both variables, and the GetPurchaseHeader shape (Copy := R; ReadIsolation; Get; R := Copy).
//     AssignTemp = temporary records: TA := R (non-temporary to temporary) and Insert into TA, TB := TA, a field change and Insert
//       into TB, the row counts of TA and TB and the name TA.Get(1) reads.
//     Round = the RoundAmount shape of codeunit 90 on globals of GWK Inner Post (Total, x, Acy of the table): a local line record
//       (Get) is passed by var to RoundAmount(Header by value, var Line, Qty), which calls IncrAmount(Header, Line by value, var
//       Total), adds to Total, assigns x := Line and Acy := Line, and rounds Line.Amount; the totals add up over the positions.
//     VarWriteBack = Get, a procedure with a var parameter changes Name and Amount, a procedure with a by-value parameter changes
//       Name (the caller keeps its value); then the same var procedure on a temporary record (Insert from R first).
//     Evaluate = Get, Evaluate into Name, Amount, Qty and the primary key Id, and Evaluate of 'bad' into Amount with its result.
//     RecRef = Get, RecordRef.GetTable, FieldRef value, RecordRef.SetTable into another variable; RecordRef.Open, FindFirst,
//       SetTable into a third; a temporary record through GetTable, FieldRef value, RecordRef.Modify (the temporary row), SetTable.
//     Transfer = Get of both tables, TransferFields from the other table into R, TransferFields(R) into the other table's variable,
//       TransferFields(other, false) into a temporary record and Insert.
//     ClearInit = Get, SetRange, Clear(R); Get, field change, Init; a temporary record with one row, Clear, its row count.
//     None = no write (the control). All = every kind on both tables at every position (only the run's end is observed).
//   Each cell reads: the error the asserterror sees, the run log (the inner codeunit's view of the argument, the run's return
//   value, last error text and code, the argument's view after the run), the write log, the error of a later Commit, the durable rows.
// What BC did (the same on 27.5, 28.5 and 29.0):
//   - No write kind on a variable that never calls Consistent changes the run's end, on either table, at any position, on both
//     paths: every cell gives the result of its arm's None control, and so does All (every kind on both tables at every position).
//     HeldErr and LiftedErr: run=No, text 'inner failed', code Dialog; the caller's asserterror sees END (TestWrapped:Dialog).
//     HeldEnd: the run raises past the guard: the caller sees "The transaction cannot be completed because it will cause
//     inconsistencies in the GWK V table. ..." (code TestWrapped:CSide, no run= log line). LiftedEnd: run=Yes, empty last error.
//     In every cell a later Commit in the caller works (END, Dialog) and nothing of the run is durable (x=0 d=3 v=1 u=1, v1 and
//     u1 unchanged): the writes are in memory only.
//   - The written buffers (the same in every arm and path, per table):
//     Assign: the source keeps its name (r=v1), both assigned variables get the changed name (r2=r3=as<pos>); MarkedOnly(true)
//       counts 1 on the variable that called Mark and 0 on the assigned one (a mark does not travel with :=); the GetPurchaseHeader
//       shape keeps the in-memory value (gph=hdr<pos>).
//     AssignTemp: TA := R then TA.Insert, TB := TA, TB.Id := 2 and TB.Insert: TA and TB count 1 row each (TB is temporary and
//       does not share TA's rows); TA.Get(1) reads the source name.
//     Round: Line.Amount is rounded (10/3 = 3.33, 20/3 = 6.67), the global Total adds up over the positions (10/2, 20/4, 30/6 on
//       V; 20/2, 40/4, 60/6 on U), x and Acy hold the line as it was before the rounding (v1/10, u1/20); the by-value line and
//       header changes in IncrAmount do not reach the caller.
//     VarWriteBack: the var procedure's changes reach the caller (wb<pos>, Amount + 1), the by-value procedure's do not; on a
//       temporary record the var procedure changes the variable (Amount + 1 again) and Get(1) reads the inserted row's name.
//     Evaluate: Name, Amount, Qty and Id take the values (7/ev<pos>/12/3); Evaluate(Amount, 'bad') returns false and keeps 12.
//     RecRef: SetTable copies the FieldRef value into the second variable (rr<pos>) and leaves the first (v1); Open, FindFirst,
//       SetTable reads the database row (v1); RecordRef.Modify on a temporary record changes the temporary row (rt<pos>), and
//       SetTable gives a temporary variable that value.
//     Transfer: TransferFields from the other table copies every field with the same number, the key included (1/u1/20 into V,
//       1/v1/10 into U); TransferFields(other, false) into a temporary record keeps its own key (9) and takes the name.
//     ClearInit: Clear empties the fields and removes the filters (0//[]); Init keeps the key and clears the rest (1//0);
//       Clear on a temporary record keeps its rows (count 1).
// local object: the tests must commit (a guarded Codeunit.Run commits), and the preview flow is the code under test.
// BC versions: 27.5, 28.5, 29.0

enum 78314 "GWK Kind"
{
    Extensible = false;

    value(0; Quote) { }
    value(1; Order) { }
    value(2; Invoice) { }
}

// The preview state table: startx marks it from a local; the preview codeunit lifts it after the run.
table 78315 "GWK X"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 78316 "GWK D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Kind"; Enum "GWK Kind") { }
        field(2; "No."; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; "Doc Kind", "No.") { Clustered = true; }
    }

    // The SendToPosting shape: the guarded run on the record itself, without a CommitBehavior.
    procedure SendToPosting()
    var
        Mode: Codeunit "GWK Mode";
        RecRef: RecordRef;
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"GWK Inner Post", Rec);
        Mode.RunLog('run=' + Format(Ok));
        Mode.RunLog('text=' + GetLastErrorText());
        Mode.RunLog('code=' + GetLastErrorCode());
        RecRef.GetTable(Rec);
        Mode.RunLog('arg ' + Mode.Describe(RecRef) + ' name=' + Rec.Name);
        ClearLastError();
        Error('END');
    end;
}

// The marked table (the entry table): only GlobalV of GWK GL Post calls Consistent on it.
table 78317 "GWK V"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                Upper := UpperCase(Name);
            end;
        }
        field(3; Upper; Text[30]) { }
        field(4; Amount; Decimal) { }
        field(5; Qty; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The never-marked buffer table (the shape of Purchase Line): the same fields as GWK V.
table 78318 "GWK U"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                Upper := UpperCase(Name);
            end;
        }
        field(3; Upper; Text[30]) { }
        field(4; Amount; Decimal) { }
        field(5; Qty; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 78319 "GWK Invoice Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWK D";
    SourceTableView = where("Doc Kind" = filter(Invoice));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Preview)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    YesNo: Codeunit "GWK YesNo";
                begin
                    YesNo.Preview(Rec);
                end;
            }
            action(Post)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SendToPosting();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}

// The steps and two logs (a SingleInstance codeunit is not rolled back): the run log and the write log.
codeunit 78320 "GWK Mode"
{
    SingleInstance = true;

    var
        Steps: Text;
        RunText: Text;
        WriteText: Text;

    procedure Set(NewSteps: Text)
    begin
        Steps := NewSteps;
        RunText := '';
        WriteText := '';
    end;

    procedure GetSteps(): Text
    begin
        exit(Steps);
    end;

    procedure RunLog(Line: Text)
    begin
        RunText += Line + ';';
    end;

    procedure GetRunLog(): Text
    begin
        exit(RunText);
    end;

    procedure WriteLog(Line: Text)
    begin
        WriteText += Line + ';';
    end;

    procedure GetWriteLog(): Text
    begin
        exit(WriteText);
    end;

    // The filter state of a record: the FilterGroup it reports, the filters of groups 0 and 2 and the filtered count.
    procedure Describe(var RecRef: RecordRef): Text
    var
        Original: Integer;
        Result: Text;
    begin
        Original := RecRef.FilterGroup();
        Result := 'fg=' + Format(Original);
        RecRef.FilterGroup(0);
        Result += ' g0=[' + RecRef.GetFilters() + ']';
        RecRef.FilterGroup(2);
        Result += ' g2=[' + RecRef.GetFilters() + ']';
        RecRef.FilterGroup(Original);
        Result += ' count=' + Format(RecRef.Count());
        // The work date differs between BC builds: the log shows it as WORKDATE.
        Result := Result.Replace(Format(WorkDate()), 'WORKDATE');
        exit(Result);
    end;
}

// The preview codeunit: Preview -> PreviewStart (CommitBehavior Error) -> RunPreview -> the OnRunPreview event; after the run it
// logs the result, lifts GWK X with a new variable (the StopPreviewMode shape) and raises Error('END').
codeunit 78321 "GWK Preview"
{
    procedure Preview(Subscriber: Variant; RecVar: Variant)
    begin
        PreviewStart(Subscriber, RecVar);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart(Subscriber: Variant; RecVar: Variant)
    var
        Mode: Codeunit "GWK Mode";
        RunResult: Boolean;
    begin
        RunResult := RunPreview(Subscriber, RecVar);
        Mode.RunLog('run=' + Format(RunResult));
        Mode.RunLog('text=' + GetLastErrorText());
        Mode.RunLog('code=' + GetLastErrorCode());
        StopX();
        ClearLastError();
        Error('END');
    end;

    local procedure RunPreview(Subscriber: Variant; RecVar: Variant): Boolean
    var
        Result: Boolean;
    begin
        OnRunPreview(Result, Subscriber, RecVar);
        exit(Result);
    end;

    local procedure StopX()
    var
        X: Record "GWK X";
    begin
        X.Consistent(true);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    begin
    end;
}

// The "Yes/No" codeunit: binds an instance of itself and calls the preview; its subscriber copies RecVar and runs the inner
// posting codeunit guarded.
codeunit 78322 "GWK YesNo"
{
    EventSubscriberInstance = Manual;

    procedure Preview(var D: Record "GWK D")
    var
        GWKPreview: Codeunit "GWK Preview";
        YesNo: Codeunit "GWK YesNo";
    begin
        BindSubscription(YesNo);
        GWKPreview.Preview(YesNo, D);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GWK Preview", 'OnRunPreview', '', false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    var
        D: Record "GWK D";
        InnerPost: Codeunit "GWK Inner Post";
        Mode: Codeunit "GWK Mode";
        RecRef: RecordRef;
    begin
        D.Copy(RecVar);
        Result := InnerPost.Run(D);
        RecRef.GetTable(D);
        Mode.RunLog('arg ' + Mode.Describe(RecRef) + ' name=' + D.Name);
    end;
}

// The general ledger posting codeunit: its global GWK V is the entry record, the only variable that calls Consistent on GWK V.
codeunit 78323 "GWK GL Post"
{
    var
        GlobalV: Record "GWK V";

    procedure Mark()
    begin
        GlobalV.Consistent(false);
    end;

    procedure Lift()
    begin
        GlobalV.Consistent(true);
    end;
}

// The inner posting codeunit (the shape of codeunit 90): its globals are the GWK GL Post instance that marks, and the buffer
// records of RoundAmount (Total, x and Acy of both tables). It logs the filter state of its argument, then runs the steps.
codeunit 78324 "GWK Inner Post"
{
    TableNo = "GWK D";

    var
        GLPost: Codeunit "GWK GL Post";
        TotalV: Record "GWK V";
        XV: Record "GWK V";
        AcyV: Record "GWK V";
        TotalU: Record "GWK U";
        XU: Record "GWK U";
        AcyU: Record "GWK U";

    trigger OnRun()
    var
        Mode: Codeunit "GWK Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.RunLog('inner ' + Mode.Describe(RecRef) + ' name=' + Rec.Name);
        RunSteps(Rec);
    end;

    local procedure RunSteps(var D: Record "GWK D")
    var
        Mode: Codeunit "GWK Mode";
        WritesV: Codeunit "GWK Writes V";
        WritesU: Codeunit "GWK Writes U";
        Parts: List of [Text];
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(',') do
            case Step of
                'startx':
                    StartX();
                'mf':
                    GLPost.Mark();
                'ml':
                    GLPost.Lift();
                'commit':
                    Commit();
                'err':
                    Error('inner failed');
                else begin
                    // w-<kind>-<v|u>-<p|b|a>
                    Parts := Step.Split('-');
                    if Parts.Get(2) = 'round' then begin
                        if Parts.Get(3) = 'v' then
                            RoundV(D, Parts.Get(4))
                        else
                            RoundU(D, Parts.Get(4));
                    end else
                        if Parts.Get(3) = 'v' then
                            WritesV.Run(Parts.Get(2), Parts.Get(4))
                        else
                            WritesU.Run(Parts.Get(2), Parts.Get(4));
                end;
            end;
    end;

    // The preview state shape: insert a row and mark the table from a local variable that is gone when the procedure returns.
    local procedure StartX()
    var
        X: Record "GWK X";
    begin
        X.Init();
        X.Id := 50;
        X.Name := 'state';
        X.Insert();
        X.Consistent(false);
    end;

    // Round on GWK V: a local line record through the RoundAmount shape on the globals TotalV, XV, AcyV.
    local procedure RoundV(D: Record "GWK D"; Pos: Text)
    var
        Mode: Codeunit "GWK Mode";
        LineV: Record "GWK V";
    begin
        LineV.Get(1);
        RoundAmountV(D, LineV, 2);
        Mode.WriteLog(StrSubstNo('round-v-%1:line=%2 total=%3/%4 x=%5/%6 acy=%7', Pos, Format(LineV.Amount), Format(TotalV.Amount),
            Format(TotalV.Qty), XV.Name, Format(XV.Amount), Format(AcyV.Amount)));
    end;

    local procedure RoundAmountV(Header: Record "GWK D"; var Line: Record "GWK V"; LineQty: Decimal)
    begin
        IncrAmountV(Header, Line, TotalV);
        TotalV.Qty += LineQty;
        XV := Line;
        AcyV := Line;
        Line.Amount := Round(Line.Amount / 3, 0.01);
        Header.Amount := Line.Amount;
    end;

    local procedure IncrAmountV(Header: Record "GWK D"; Line: Record "GWK V"; var Total: Record "GWK V")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
        Header.Name := 'changed';
    end;

    // Round on GWK U: as RoundV, on the globals TotalU, XU, AcyU.
    local procedure RoundU(D: Record "GWK D"; Pos: Text)
    var
        Mode: Codeunit "GWK Mode";
        LineU: Record "GWK U";
    begin
        LineU.Get(1);
        RoundAmountU(D, LineU, 2);
        Mode.WriteLog(StrSubstNo('round-u-%1:line=%2 total=%3/%4 x=%5/%6 acy=%7', Pos, Format(LineU.Amount), Format(TotalU.Amount),
            Format(TotalU.Qty), XU.Name, Format(XU.Amount), Format(AcyU.Amount)));
    end;

    local procedure RoundAmountU(Header: Record "GWK D"; var Line: Record "GWK U"; LineQty: Decimal)
    begin
        IncrAmountU(Header, Line, TotalU);
        TotalU.Qty += LineQty;
        XU := Line;
        AcyU := Line;
        Line.Amount := Round(Line.Amount / 3, 0.01);
        Header.Amount := Line.Amount;
    end;

    local procedure IncrAmountU(Header: Record "GWK D"; Line: Record "GWK U"; var Total: Record "GWK U")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
        Header.Name := 'changed';
    end;
}

// The write kinds on GWK V (the marked table) through variables that never call Consistent (see the header). Writes in memory only.
codeunit 78325 "GWK Writes V"
{
    procedure Run(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWK Mode";
    begin
        Mode.WriteLog(Kind + '-v-' + Pos + ':' + Write(Kind, Pos));
    end;

    local procedure Write(Kind: Text; Pos: Text): Text
    var
        R: Record "GWK V";
        R2: Record "GWK V";
        R3: Record "GWK V";
        Saved: Record "GWK V";
        TA: Record "GWK V" temporary;
        TB: Record "GWK V" temporary;
        O: Record "GWK U";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    R.Get(1);
                    R.Mark(true);
                    R2 := R;
                    R2.Name := 'as' + Pos;
                    R3 := R2;
                    Result := 'r=' + R.Name + ' r2=' + R2.Name + ' r3=' + R3.Name;
                    R.MarkedOnly(true);
                    R2.MarkedOnly(true);
                    Result += ' rm=' + Format(R.Count()) + ' r2m=' + Format(R2.Count());
                    R.Get(1);
                    R.Name := 'hdr' + Pos;
                    Saved := R;
                    R.ReadIsolation := IsolationLevel::ReadCommitted;
                    R.Get(1);
                    R := Saved;
                    Result += ' gph=' + R.Name;
                end;
            'assigntemp':
                begin
                    R.Get(1);
                    TA := R;
                    TA.Insert();
                    TB := TA;
                    TB.Id := 2;
                    TB.Name := 'tb' + Pos;
                    TB.Insert();
                    Result := 'ta=' + Format(TA.Count()) + ' tb=' + Format(TB.Count()) + ' tbt=' + Format(TB.IsTemporary());
                    TA.Get(1);
                    Result += ' ta1=' + TA.Name;
                end;
            'varwriteback':
                begin
                    R.Get(1);
                    ChangeVar(R, Pos);
                    ChangeVal(R, Pos);
                    Result := 'r=' + R.Name + '/' + Format(R.Amount);
                    TA := R;
                    TA.Insert();
                    ChangeVar(TA, Pos);
                    Result += ' ta=' + TA.Name + '/' + Format(TA.Amount) + '/' + Format(TA.IsTemporary());
                    TA.Get(1);
                    Result += ' ta1=' + TA.Name;
                end;
            'evaluate':
                begin
                    R.Get(1);
                    Evaluate(R.Name, 'ev' + Pos);
                    Evaluate(R.Amount, '12');
                    Evaluate(R.Qty, '3');
                    Evaluate(R.Id, '7');
                    Ok := Evaluate(R.Amount, 'bad');
                    Result := 'r=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount) + '/' + Format(R.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    R.Get(1);
                    RecRef.GetTable(R);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(R2);
                    Result := 'r=' + R.Name + ' r2=' + R2.Name;
                    RecRef.Close();
                    RecRef.Open(Database::"GWK V");
                    RecRef.FindFirst();
                    RecRef.SetTable(R3);
                    Result += ' r3=' + R3.Name;
                    RecRef.Close();
                    TA := R;
                    TA.Insert();
                    RecRef.GetTable(TA);
                    RecRef.Field(2).Value := 'rt' + Pos;
                    RecRef.Modify();
                    RecRef.SetTable(TB);
                    TA.Get(1);
                    Result += ' ta1=' + TA.Name + ' tb=' + TB.Name + '/' + Format(TB.IsTemporary());
                end;
            'transfer':
                begin
                    R.Get(1);
                    O.Get(1);
                    R.TransferFields(O);
                    Result := 'r=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount);
                    R.Get(1);
                    O.TransferFields(R);
                    Result += ' o=' + O.Name;
                    TA.Init();
                    TA.Id := 9;
                    TA.TransferFields(O, false);
                    TA.Insert();
                    Result += ' ta=' + Format(TA.Count()) + '/' + Format(TA.Id) + '/' + TA.Name;
                end;
            'clearinit':
                begin
                    R.Get(1);
                    R.SetRange(Id, 1);
                    Clear(R);
                    Result := 'clear=' + Format(R.Id) + '/' + R.Name + '/[' + R.GetFilters() + ']';
                    R.Get(1);
                    R.Name := 'ci' + Pos;
                    R.Init();
                    Result += ' init=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount);
                    TA := R;
                    TA.Insert();
                    Clear(TA);
                    Result += ' ta=' + Format(TA.Count());
                end;
        end;
        exit(Result);
    end;

    local procedure ChangeVar(var Target: Record "GWK V"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeVal(Target: Record "GWK V"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

// The write kinds on GWK U (never marked): as GWK Writes V.
codeunit 78326 "GWK Writes U"
{
    procedure Run(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWK Mode";
    begin
        Mode.WriteLog(Kind + '-u-' + Pos + ':' + Write(Kind, Pos));
    end;

    local procedure Write(Kind: Text; Pos: Text): Text
    var
        R: Record "GWK U";
        R2: Record "GWK U";
        R3: Record "GWK U";
        Saved: Record "GWK U";
        TA: Record "GWK U" temporary;
        TB: Record "GWK U" temporary;
        O: Record "GWK V";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    R.Get(1);
                    R.Mark(true);
                    R2 := R;
                    R2.Name := 'as' + Pos;
                    R3 := R2;
                    Result := 'r=' + R.Name + ' r2=' + R2.Name + ' r3=' + R3.Name;
                    R.MarkedOnly(true);
                    R2.MarkedOnly(true);
                    Result += ' rm=' + Format(R.Count()) + ' r2m=' + Format(R2.Count());
                    R.Get(1);
                    R.Name := 'hdr' + Pos;
                    Saved := R;
                    R.ReadIsolation := IsolationLevel::ReadCommitted;
                    R.Get(1);
                    R := Saved;
                    Result += ' gph=' + R.Name;
                end;
            'assigntemp':
                begin
                    R.Get(1);
                    TA := R;
                    TA.Insert();
                    TB := TA;
                    TB.Id := 2;
                    TB.Name := 'tb' + Pos;
                    TB.Insert();
                    Result := 'ta=' + Format(TA.Count()) + ' tb=' + Format(TB.Count()) + ' tbt=' + Format(TB.IsTemporary());
                    TA.Get(1);
                    Result += ' ta1=' + TA.Name;
                end;
            'varwriteback':
                begin
                    R.Get(1);
                    ChangeVar(R, Pos);
                    ChangeVal(R, Pos);
                    Result := 'r=' + R.Name + '/' + Format(R.Amount);
                    TA := R;
                    TA.Insert();
                    ChangeVar(TA, Pos);
                    Result += ' ta=' + TA.Name + '/' + Format(TA.Amount) + '/' + Format(TA.IsTemporary());
                    TA.Get(1);
                    Result += ' ta1=' + TA.Name;
                end;
            'evaluate':
                begin
                    R.Get(1);
                    Evaluate(R.Name, 'ev' + Pos);
                    Evaluate(R.Amount, '12');
                    Evaluate(R.Qty, '3');
                    Evaluate(R.Id, '7');
                    Ok := Evaluate(R.Amount, 'bad');
                    Result := 'r=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount) + '/' + Format(R.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    R.Get(1);
                    RecRef.GetTable(R);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(R2);
                    Result := 'r=' + R.Name + ' r2=' + R2.Name;
                    RecRef.Close();
                    RecRef.Open(Database::"GWK U");
                    RecRef.FindFirst();
                    RecRef.SetTable(R3);
                    Result += ' r3=' + R3.Name;
                    RecRef.Close();
                    TA := R;
                    TA.Insert();
                    RecRef.GetTable(TA);
                    RecRef.Field(2).Value := 'rt' + Pos;
                    RecRef.Modify();
                    RecRef.SetTable(TB);
                    TA.Get(1);
                    Result += ' ta1=' + TA.Name + ' tb=' + TB.Name + '/' + Format(TB.IsTemporary());
                end;
            'transfer':
                begin
                    R.Get(1);
                    O.Get(1);
                    R.TransferFields(O);
                    Result := 'r=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount);
                    R.Get(1);
                    O.TransferFields(R);
                    Result += ' o=' + O.Name;
                    TA.Init();
                    TA.Id := 9;
                    TA.TransferFields(O, false);
                    TA.Insert();
                    Result += ' ta=' + Format(TA.Count()) + '/' + Format(TA.Id) + '/' + TA.Name;
                end;
            'clearinit':
                begin
                    R.Get(1);
                    R.SetRange(Id, 1);
                    Clear(R);
                    Result := 'clear=' + Format(R.Id) + '/' + R.Name + '/[' + R.GetFilters() + ']';
                    R.Get(1);
                    R.Name := 'ci' + Pos;
                    R.Init();
                    Result += ' init=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount);
                    TA := R;
                    TA.Insert();
                    Clear(TA);
                    Result += ' ta=' + Format(TA.Count());
                end;
        end;
        exit(Result);
    end;

    local procedure ChangeVar(var Target: Record "GWK U"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeVal(Target: Record "GWK U"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

codeunit 78327 "GWK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "GWK Mode";

    // Every cell starts with committed rows: GWK D (Invoice, 1) i1, (Invoice, 2) i2, (Order, 1) o1; GWK V 1 v1 Amount 10;
    // GWK U 1 u1 Amount 20; GWK X empty.
    local procedure Initialize(Steps: Text)
    var
        X: Record "GWK X";
        V: Record "GWK V";
        U: Record "GWK U";
        D: Record "GWK D";
    begin
        X.Consistent(true);
        V.Consistent(true);
        X.DeleteAll();
        V.DeleteAll();
        U.DeleteAll();
        D.DeleteAll();
        InsertD(D."Doc Kind"::Invoice, '1', 'i1');
        InsertD(D."Doc Kind"::Invoice, '2', 'i2');
        InsertD(D."Doc Kind"::Order, '1', 'o1');
        V.Init();
        V.Id := 1;
        V.Name := 'v1';
        V.Amount := 10;
        V.Insert();
        U.Init();
        U.Id := 1;
        U.Name := 'u1';
        U.Amount := 20;
        U.Insert();
        Commit();
        ClearLastError();
        Mode.Set(Steps);
    end;

    local procedure InsertD(DocKind: Enum "GWK Kind"; No: Code[20]; NewName: Text[30])
    var
        D: Record "GWK D";
    begin
        D.Init();
        D."Doc Kind" := DocKind;
        D."No." := No;
        D.Name := NewName;
        D.Insert();
    end;

    // The rows a commit made durable: an unrelated error undoes every write since the last commit.
    local procedure DurableRows(): Text
    var
        X: Record "GWK X";
        V: Record "GWK V";
        U: Record "GWK U";
        D: Record "GWK D";
        Result: Text;
    begin
        asserterror Error('unrelated');
        ClearLastError();
        Result := StrSubstNo('x=%1 d=%2 v=%3 u=%4', X.Count(), D.Count(), V.Count(), U.Count());
        if V.Get(1) then
            Result += ' v1=' + V.Name + '/' + Format(V.Amount);
        if U.Get(1) then
            Result += ' u1=' + U.Name + '/' + Format(U.Amount);
        exit(Result);
    end;

    local procedure CommitThenEnd()
    begin
        Commit();
        Error('END');
    end;

    // Opens the Invoice card and invokes Preview (path Preview) or Post (path Post).
    local procedure DocThenEnd(Path: Text)
    var
        D: Record "GWK D";
        InvoiceCard: TestPage "GWK Invoice Card";
    begin
        D.Get(D."Doc Kind"::Invoice, '1');
        case Path of
            'Preview':
                begin
                    InvoiceCard.Trap();
                    Page.Run(Page::"GWK Invoice Card", D);
                    InvoiceCard.Preview.Invoke();
                end;
            'Post':
                begin
                    InvoiceCard.OpenEdit();
                    InvoiceCard.GoToRecord(D);
                    InvoiceCard.Post.Invoke();
                end;
        end;
        Error('NOT REACHED');
    end;

    // One cell: the run under asserterror, its logs (the write log only when WithWrites), a later Commit, the durable rows.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Path: Text; Steps: Text; WithWrites: Boolean)
    begin
        Initialize(Steps);
        asserterror DocThenEnd(Path);
        Observer.ObserveError('run end');
        Observer.Observe('run log', Mode.GetRunLog());
        if WithWrites then
            Observer.Observe('write log', Mode.GetWriteLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    [Test]
    procedure WK_Preview_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assign-v-p,mf,w-assign-v-b,mf,w-assign-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assign-v-p,mf,w-assign-v-b,ml,w-assign-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assign-v-p,mf,w-assign-v-b,mf,w-assign-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assign-v-p,mf,w-assign-v-b,ml,w-assign-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assign-u-p,mf,w-assign-u-b,mf,w-assign-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assign-u-p,mf,w-assign-u-b,ml,w-assign-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assign-u-p,mf,w-assign-u-b,mf,w-assign-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assign-u-p,mf,w-assign-u-b,ml,w-assign-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assigntemp-v-p,mf,w-assigntemp-v-b,mf,w-assigntemp-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assigntemp-v-p,mf,w-assigntemp-v-b,ml,w-assigntemp-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assigntemp-v-p,mf,w-assigntemp-v-b,mf,w-assigntemp-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assigntemp-v-p,mf,w-assigntemp-v-b,ml,w-assigntemp-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assigntemp-u-p,mf,w-assigntemp-u-b,mf,w-assigntemp-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assigntemp-u-p,mf,w-assigntemp-u-b,ml,w-assigntemp-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assigntemp-u-p,mf,w-assigntemp-u-b,mf,w-assigntemp-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assigntemp-u-p,mf,w-assigntemp-u-b,ml,w-assigntemp-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-round-v-p,mf,w-round-v-b,mf,w-round-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-round-v-p,mf,w-round-v-b,ml,w-round-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-round-v-p,mf,w-round-v-b,mf,w-round-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-round-v-p,mf,w-round-v-b,ml,w-round-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-round-u-p,mf,w-round-u-b,mf,w-round-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-round-u-p,mf,w-round-u-b,ml,w-round-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-round-u-p,mf,w-round-u-b,mf,w-round-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-round-u-p,mf,w-round-u-b,ml,w-round-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-varwriteback-v-p,mf,w-varwriteback-v-b,mf,w-varwriteback-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-varwriteback-v-p,mf,w-varwriteback-v-b,ml,w-varwriteback-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-varwriteback-v-p,mf,w-varwriteback-v-b,mf,w-varwriteback-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-varwriteback-v-p,mf,w-varwriteback-v-b,ml,w-varwriteback-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-varwriteback-u-p,mf,w-varwriteback-u-b,mf,w-varwriteback-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-varwriteback-u-p,mf,w-varwriteback-u-b,ml,w-varwriteback-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-varwriteback-u-p,mf,w-varwriteback-u-b,mf,w-varwriteback-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-varwriteback-u-p,mf,w-varwriteback-u-b,ml,w-varwriteback-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-evaluate-v-p,mf,w-evaluate-v-b,mf,w-evaluate-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-evaluate-v-p,mf,w-evaluate-v-b,ml,w-evaluate-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-evaluate-v-p,mf,w-evaluate-v-b,mf,w-evaluate-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-evaluate-v-p,mf,w-evaluate-v-b,ml,w-evaluate-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-evaluate-u-p,mf,w-evaluate-u-b,mf,w-evaluate-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-evaluate-u-p,mf,w-evaluate-u-b,ml,w-evaluate-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-evaluate-u-p,mf,w-evaluate-u-b,mf,w-evaluate-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-evaluate-u-p,mf,w-evaluate-u-b,ml,w-evaluate-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-recref-v-p,mf,w-recref-v-b,mf,w-recref-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-recref-v-p,mf,w-recref-v-b,ml,w-recref-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-recref-v-p,mf,w-recref-v-b,mf,w-recref-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-recref-v-p,mf,w-recref-v-b,ml,w-recref-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-recref-u-p,mf,w-recref-u-b,mf,w-recref-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-recref-u-p,mf,w-recref-u-b,ml,w-recref-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-recref-u-p,mf,w-recref-u-b,mf,w-recref-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-recref-u-p,mf,w-recref-u-b,ml,w-recref-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-transfer-v-p,mf,w-transfer-v-b,mf,w-transfer-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-transfer-v-p,mf,w-transfer-v-b,ml,w-transfer-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-transfer-v-p,mf,w-transfer-v-b,mf,w-transfer-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-transfer-v-p,mf,w-transfer-v-b,ml,w-transfer-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-transfer-u-p,mf,w-transfer-u-b,mf,w-transfer-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-transfer-u-p,mf,w-transfer-u-b,ml,w-transfer-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-transfer-u-p,mf,w-transfer-u-b,mf,w-transfer-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-transfer-u-p,mf,w-transfer-u-b,ml,w-transfer-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-clearinit-v-p,mf,w-clearinit-v-b,mf,w-clearinit-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-clearinit-v-p,mf,w-clearinit-v-b,ml,w-clearinit-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-clearinit-v-p,mf,w-clearinit-v-b,mf,w-clearinit-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-clearinit-v-p,mf,w-clearinit-v-b,ml,w-clearinit-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-clearinit-u-p,mf,w-clearinit-u-b,mf,w-clearinit-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-clearinit-u-p,mf,w-clearinit-u-b,ml,w-clearinit-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-clearinit-u-p,mf,w-clearinit-u-b,mf,w-clearinit-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-clearinit-u-p,mf,w-clearinit-u-b,ml,w-clearinit-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_All_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,mf,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_All_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,ml,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_All_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,mf,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_All_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,ml,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assign-v-p,mf,w-assign-v-b,mf,w-assign-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assign-v-p,mf,w-assign-v-b,ml,w-assign-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assign-v-p,mf,w-assign-v-b,mf,w-assign-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assign-v-p,mf,w-assign-v-b,ml,w-assign-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-v-b:r=v1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-v-a:r=v1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assign-u-p,mf,w-assign-u-b,mf,w-assign-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assign-u-p,mf,w-assign-u-b,ml,w-assign-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assign-u-p,mf,w-assign-u-b,mf,w-assign-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assign-u-p,mf,w-assign-u-b,ml,w-assign-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp;assign-u-b:r=u1 r2=asb r3=asb rm=1 r2m=0 gph=hdrb;assign-u-a:r=u1 r2=asa r3=asa rm=1 r2m=0 gph=hdra;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assigntemp-v-p,mf,w-assigntemp-v-b,mf,w-assigntemp-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assigntemp-v-p,mf,w-assigntemp-v-b,ml,w-assigntemp-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assigntemp-v-p,mf,w-assigntemp-v-b,mf,w-assigntemp-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assigntemp-v-p,mf,w-assigntemp-v-b,ml,w-assigntemp-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1;assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assigntemp-u-p,mf,w-assigntemp-u-b,mf,w-assigntemp-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assigntemp-u-p,mf,w-assigntemp-u-b,ml,w-assigntemp-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assigntemp-u-p,mf,w-assigntemp-u-b,mf,w-assigntemp-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assigntemp-u-p,mf,w-assigntemp-u-b,ml,w-assigntemp-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1;assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-round-v-p,mf,w-round-v-b,mf,w-round-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-round-v-p,mf,w-round-v-b,ml,w-round-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-round-v-p,mf,w-round-v-b,mf,w-round-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-round-v-p,mf,w-round-v-b,ml,w-round-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-b:line=3.33 total=20/4 x=v1/10 acy=10;round-v-a:line=3.33 total=30/6 x=v1/10 acy=10;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-round-u-p,mf,w-round-u-b,mf,w-round-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-round-u-p,mf,w-round-u-b,ml,w-round-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-round-u-p,mf,w-round-u-b,mf,w-round-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-round-u-p,mf,w-round-u-b,ml,w-round-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-b:line=6.67 total=40/4 x=u1/20 acy=20;round-u-a:line=6.67 total=60/6 x=u1/20 acy=20;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-varwriteback-v-p,mf,w-varwriteback-v-b,mf,w-varwriteback-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-varwriteback-v-p,mf,w-varwriteback-v-b,ml,w-varwriteback-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-varwriteback-v-p,mf,w-varwriteback-v-b,mf,w-varwriteback-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-varwriteback-v-p,mf,w-varwriteback-v-b,ml,w-varwriteback-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp;varwriteback-v-b:r=wbb/11 ta=wbb/12/Yes ta1=wbb;varwriteback-v-a:r=wba/11 ta=wba/12/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-varwriteback-u-p,mf,w-varwriteback-u-b,mf,w-varwriteback-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-varwriteback-u-p,mf,w-varwriteback-u-b,ml,w-varwriteback-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-varwriteback-u-p,mf,w-varwriteback-u-b,mf,w-varwriteback-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-varwriteback-u-p,mf,w-varwriteback-u-b,ml,w-varwriteback-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp;varwriteback-u-b:r=wbb/21 ta=wbb/22/Yes ta1=wbb;varwriteback-u-a:r=wba/21 ta=wba/22/Yes ta1=wba;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-evaluate-v-p,mf,w-evaluate-v-b,mf,w-evaluate-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-evaluate-v-p,mf,w-evaluate-v-b,ml,w-evaluate-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-evaluate-v-p,mf,w-evaluate-v-b,mf,w-evaluate-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-evaluate-v-p,mf,w-evaluate-v-b,ml,w-evaluate-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p:r=7/evp/12/3 ok=No;evaluate-v-b:r=7/evb/12/3 ok=No;evaluate-v-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-evaluate-u-p,mf,w-evaluate-u-b,mf,w-evaluate-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-evaluate-u-p,mf,w-evaluate-u-b,ml,w-evaluate-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-evaluate-u-p,mf,w-evaluate-u-b,mf,w-evaluate-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-evaluate-u-p,mf,w-evaluate-u-b,ml,w-evaluate-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p:r=7/evp/12/3 ok=No;evaluate-u-b:r=7/evb/12/3 ok=No;evaluate-u-a:r=7/eva/12/3 ok=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-recref-v-p,mf,w-recref-v-b,mf,w-recref-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-recref-v-p,mf,w-recref-v-b,ml,w-recref-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-recref-v-p,mf,w-recref-v-b,mf,w-recref-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-recref-v-p,mf,w-recref-v-b,ml,w-recref-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes;recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes;recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-recref-u-p,mf,w-recref-u-b,mf,w-recref-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-recref-u-p,mf,w-recref-u-b,ml,w-recref-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-recref-u-p,mf,w-recref-u-b,mf,w-recref-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-recref-u-p,mf,w-recref-u-b,ml,w-recref-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes;recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes;recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-transfer-v-p,mf,w-transfer-v-b,mf,w-transfer-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-transfer-v-p,mf,w-transfer-v-b,ml,w-transfer-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-transfer-v-p,mf,w-transfer-v-b,mf,w-transfer-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-transfer-v-p,mf,w-transfer-v-b,ml,w-transfer-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1;transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-transfer-u-p,mf,w-transfer-u-b,mf,w-transfer-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-transfer-u-p,mf,w-transfer-u-b,ml,w-transfer-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-transfer-u-p,mf,w-transfer-u-b,mf,w-transfer-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-transfer-u-p,mf,w-transfer-u-b,ml,w-transfer-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1;transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-clearinit-v-p,mf,w-clearinit-v-b,mf,w-clearinit-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-clearinit-v-p,mf,w-clearinit-v-b,ml,w-clearinit-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-clearinit-v-p,mf,w-clearinit-v-b,mf,w-clearinit-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-clearinit-v-p,mf,w-clearinit-v-b,ml,w-clearinit-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p:clear=0//[] init=1//0 ta=1;clearinit-v-b:clear=0//[] init=1//0 ta=1;clearinit-v-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-clearinit-u-p,mf,w-clearinit-u-b,mf,w-clearinit-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-clearinit-u-p,mf,w-clearinit-u-b,ml,w-clearinit-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-clearinit-u-p,mf,w-clearinit-u-b,mf,w-clearinit-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-clearinit-u-p,mf,w-clearinit-u-b,ml,w-clearinit-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p:clear=0//[] init=1//0 ta=1;clearinit-u-b:clear=0//[] init=1//0 ta=1;clearinit-u-a:clear=0//[] init=1//0 ta=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_All_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,mf,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_All_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,ml,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_All_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,mf,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_All_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-assign-v-p,w-assign-u-p,w-assigntemp-v-p,w-assigntemp-u-p,w-round-v-p,w-round-u-p,w-varwriteback-v-p,w-varwriteback-u-p,w-evaluate-v-p,w-evaluate-u-p,w-recref-v-p,w-recref-u-p,w-transfer-v-p,w-transfer-u-p,w-clearinit-v-p,w-clearinit-u-p,mf,w-assign-v-b,w-assign-u-b,w-assigntemp-v-b,w-assigntemp-u-b,w-round-v-b,w-round-u-b,w-varwriteback-v-b,w-varwriteback-u-b,w-evaluate-v-b,w-evaluate-u-b,w-recref-v-b,w-recref-u-b,w-transfer-v-b,w-transfer-u-b,w-clearinit-v-b,w-clearinit-u-b,ml,w-assign-v-a,w-assign-u-a,w-assigntemp-v-a,w-assigntemp-u-a,w-round-v-a,w-round-u-a,w-varwriteback-v-a,w-varwriteback-u-a,w-evaluate-v-a,w-evaluate-u-a,w-recref-v-a,w-recref-u-a,w-transfer-v-a,w-transfer-u-a,w-clearinit-v-a,w-clearinit-u-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

}
