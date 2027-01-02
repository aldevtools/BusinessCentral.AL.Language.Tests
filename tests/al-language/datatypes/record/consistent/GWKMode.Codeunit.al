// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 78314-78327 (GRA Kind, GWK X, GWK D, GWK V, GWK U, GWK Invoice Card,
//   GWK Mode, GWK Preview, GWK YesNo, GWK GL Post, GWK Inner Post, GWK Writes V, GWK Writes U, GWK Tests) and 78370-78372
//   (GWK Order Card, GWK Held V, GWK Held U)
// Probe: from al-runner issue 8970 (runner pull request 9789). A guarded Codeunit.Run whose run sets Consistent(false) on a table
//   (the mark) while other record variables, which never call Consistent, are written in memory: the write kinds of Microsoft's
//   purchase posting (codeunit 90 RoundAmount / IncrAmount / GetPurchaseHeader, the posting buffers). Follow-up of the OV and OVP
//   cells of ConsistentGuardedRunPreviewArgs.al, which measure record methods and field assignments only. The second part (the
//   Db, Held, Rec and Order cells) adds what Microsoft's code does next: database writes (Modify, Insert, Delete) after the write
//   kind on the same variable, the write kinds on Rec inside triggers and a table procedure, on globals of a codeunit that
//   GWK GL Post holds (two levels below the run codeunit), and the Order card. ConsistentGuardedRunWriteHolders.al measures
//   further holders (table procedures on held globals, the marker variable) with Insert and Modify.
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
//     FieldWrite = Get; assign a Guid field and Clear it (the API entity buffers' Update...Id procedures); pass a Code, Date,
//       Decimal and Integer field to a procedure's var parameters; compound assignment (+=) to a Decimal field; the same writes
//       on a temporary record, and assign the temporary record to a database variable; the same four fields of both records passed
//       to an integration event whose subscriber changes them (al-runner issue 9469, posting preview).
//       Cells WK_<Path>_FieldWrite_<Table>_<Arm>.
//     FieldWrite = Get; assign a Guid field and Clear it (the API entity buffers' Update...Id procedures); pass a Code, Date,
//       Decimal and Integer field to a procedure's var parameters; compound assignment (+=) to a Decimal field; the same writes
//       on a temporary record, and assign the temporary record to a database variable; the same four fields of both records passed
//       to an integration event whose subscriber changes them (al-runner issue 9469, posting preview).
//       Cells WK_<Path>_FieldWrite_<Table>_<Arm>.
//   - WK_<Path>_<Kind>_<Table>_LocalDb_<Arm>: the write kind as above (Round on the globals of GWK Inner Post), then on the same
//     variable: Id := 1, Amount += 100, Modify (row 1, also on GWK V while GlobalV holds the mark); Id := key, Insert; Id := key + 1,
//     Insert; Delete (the second new row). Keys are new per step (1010, 1020, ...).
//   - WK_<Path>_<Kind>_<Table>_HeldDb_<Arm>: the same, on record variables that are globals of GWK Held V / GWK Held U, which
//     GWK GL Post holds in a global (the shape of the globals of Gen. Jnl.-Post Line); every kind but Round. The global temporary
//     buffers are emptied (Reset, DeleteAll) at the start of each call.
//   - WK_<Path>_Rec<Trigger>_<Table>_<Arm>: the write kinds on Rec (Saved := Rec, Init, Rec := Saved; TransferFields(other,
//     false); Evaluate(Qty); a var write-back; an IncrAmount into var Rec; RecordRef GetTable, FieldRef value, SetTable(Rec);
//     temporary := Rec and Insert) inside: Validate = the OnValidate trigger of Qty (Get(1), Validate(Qty, 4), Modify);
//     Insert = OnInsert (Insert(true) of a new row); Modify = OnModify (Get(1), Modify(true)); Delete = OnDelete (Insert of a new
//     row, Delete(true)); Procedure = a table procedure (Get(1), R.KindsOnRec(), Modify).
//   - WK_<Path>_AllDb_<Arm>: every LocalDb, HeldDb and Rec step on both tables at every position (only the run's end and the
//     durable rows are observed). WK_<Path>_Order_None_<Arm> and WK_<Path>_Order_AllDb_<Arm>: None and AllDb on the Order card
//     (SourceTableView Doc Kind = Order, row (Order, 1) o1).
//   Each cell reads: the error the asserterror sees, the run log (the inner codeunit's view of the argument, the run's return
//   value, last error text and code, the argument's view after the run), the write log, the error of a later Commit, the durable rows.
// What BC did (the same on 27.5, 28.5 and 29.0):
//   - In the measured shapes no write kind on a variable that never calls Consistent changes the run's end: on locals of a
//     codeunit, on globals of the run codeunit and of a codeunit two levels below it, on Rec in OnValidate, OnInsert, OnModify,
//     OnDelete and a table procedure, with and without the database writes after it, on either table, at any position, on both
//     paths, on the Invoice and the Order card. Every cell gives the result of its arm's None control, and so do All and AllDb.
//     HeldErr and LiftedErr: run=No, text 'inner failed', code Dialog; the caller's asserterror sees END (TestWrapped:Dialog).
//     HeldEnd: the run raises past the guard: the caller sees "The transaction cannot be completed because it will cause
//     inconsistencies in the GWK V table. ..." (code TestWrapped:CSide, no run= log line). LiftedEnd: run=Yes, empty last error.
//     In every cell a later Commit in the caller works (END, Dialog). In the memory-only cells nothing of the run is durable
//     (x=0 d=3 v=1 u=1, v1 and u1 unchanged).
//   - Database writes: every Modify, Insert and Delete works, also Modify of a GWK V row by another variable while GlobalV holds
//     the mark, and the triggers run. HeldErr, LiftedErr and HeldEnd undo every database write of the run (x=0 d=3 v=1 u=1 v1=v1/10
//     u1=u1/20). LiftedEnd keeps them, on both paths (also inside the preview's CommitBehavior::Error) and on both cards: the
//     Db cells and RecInsert keep one new row per position (v=4 or u=4), every cell keeps row 1 as its last write left it, AllDb
//     keeps v=49 u=49.
//   - The Order card changes only the argument's filter (g2=[Doc Kind: Order], count=1, name=o1).
//   - Rec cells: Rec ends with the trigger's changes (name <trigger>-<table>-<pos>, Qty 4 from the RecordRef value), and the
//     caller's variable sees them after Insert(true), Modify(true), Delete(true) and Validate.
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
//   Not measured, so a runner must refuse these shapes: Rename and ModifyAll after a write kind; the Round kind on held globals (the
//     Round cells write globals of the run codeunit, which is where codeunit 90 keeps them; HeldDb is every kind but Round); holders
//     more than two codeunits below the run codeunit, and interface or list holders; the Credit Memo and Return Order cards
//     (ConsistentGuardedRunWriteHolders.al covers them with None and AllDb only); each write kind alone inside a trigger (the
//     Rec cells run all kinds together on Rec).
// local object: the tests must commit (a guarded Codeunit.Run commits), and the preview flow is the code under test.
// BC versions: 27.5, 28.5, 29.0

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
        field(1; "Doc Kind"; Enum "GRA Kind") { }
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
        field(5; Qty; Decimal)
        {
            trigger OnValidate()
            begin
                KindsOnRec();
            end;
        }
        field(6; "Ref Id"; Guid) { }
        field(7; "Code Value"; Code[20]) { }
        field(8; "Date Value"; Date) { }
        field(9; "Int Value"; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        KindsOnRec();
    end;

    trigger OnModify()
    begin
        KindsOnRec();
    end;

    trigger OnDelete()
    begin
        KindsOnRec();
    end;

    // The write kinds on Rec (from a trigger or as a table procedure), then a log of Rec. Only the Rec cells reach it: no other
    // cell calls Validate(Qty) or Insert, Modify or Delete with the trigger.
    procedure KindsOnRec()
    var
        Mode: Codeunit "GWK Mode";
        Saved: Record "GWK V";
        O: Record "GWK U";
        TA: Record "GWK V" temporary;
        RecRef: RecordRef;
    begin
        Saved := Rec;
        Rec.Init();
        Rec := Saved;
        O.Get(1);
        Rec.TransferFields(O, false);
        Evaluate(Rec.Qty, '3');
        ChangeVar(Rec, Mode.GetTag());
        IncrAmount(Saved, Rec);
        RecRef.GetTable(Rec);
        RecRef.Field(5).Value := Rec.Qty + 1;
        RecRef.SetTable(Rec);
        TA := Rec;
        TA.Insert();
        Mode.WriteLog(Mode.GetTag() + ':rec=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount) + '/' + Format(Rec.Qty) +
            ' ta=' + Format(TA.Count()));
    end;

    local procedure ChangeVar(var Target: Record "GWK V"; Tag: Text)
    begin
        Target.Name := CopyStr(Tag, 1, MaxStrLen(Target.Name));
        Target.Amount += 1;
    end;

    local procedure IncrAmount(Line: Record "GWK V"; var Total: Record "GWK V")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;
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
        field(5; Qty; Decimal)
        {
            trigger OnValidate()
            begin
                KindsOnRec();
            end;
        }
        field(6; "Ref Id"; Guid) { }
        field(7; "Code Value"; Code[20]) { }
        field(8; "Date Value"; Date) { }
        field(9; "Int Value"; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        KindsOnRec();
    end;

    trigger OnModify()
    begin
        KindsOnRec();
    end;

    trigger OnDelete()
    begin
        KindsOnRec();
    end;

    // The write kinds on Rec (from a trigger or as a table procedure), then a log of Rec. Only the Rec cells reach it: no other
    // cell calls Validate(Qty) or Insert, Modify or Delete with the trigger.
    procedure KindsOnRec()
    var
        Mode: Codeunit "GWK Mode";
        Saved: Record "GWK U";
        O: Record "GWK V";
        TA: Record "GWK U" temporary;
        RecRef: RecordRef;
    begin
        Saved := Rec;
        Rec.Init();
        Rec := Saved;
        O.Get(1);
        Rec.TransferFields(O, false);
        Evaluate(Rec.Qty, '3');
        ChangeVar(Rec, Mode.GetTag());
        IncrAmount(Saved, Rec);
        RecRef.GetTable(Rec);
        RecRef.Field(5).Value := Rec.Qty + 1;
        RecRef.SetTable(Rec);
        TA := Rec;
        TA.Insert();
        Mode.WriteLog(Mode.GetTag() + ':rec=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount) + '/' + Format(Rec.Qty) +
            ' ta=' + Format(TA.Count()));
    end;

    local procedure ChangeVar(var Target: Record "GWK U"; Tag: Text)
    begin
        Target.Name := CopyStr(Tag, 1, MaxStrLen(Target.Name));
        Target.Amount += 1;
    end;

    local procedure IncrAmount(Line: Record "GWK U"; var Total: Record "GWK U")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;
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

// The Order card: the Invoice card with SourceTableView Doc Kind = Order.
page 78370 "GWK Order Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWK D";
    SourceTableView = where("Doc Kind" = filter(Order));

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
        Tag: Text;

    procedure Set(NewSteps: Text)
    begin
        Steps := NewSteps;
        RunText := '';
        WriteText := '';
        Tag := '';
    end;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    procedure GetTag(): Text
    begin
        exit(Tag);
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
        HeldV: Codeunit "GWK Held V";
        HeldU: Codeunit "GWK Held U";

    // The held cells: write kinds on globals of a codeunit held in a global of this codeunit (held by GWK Inner Post).
    procedure HeldWrite(Kind: Text; T: Text; Pos: Text; RowKey: Integer)
    begin
        if T = 'v' then
            HeldV.Run(Kind, Pos, RowKey)
        else
            HeldU.Run(Kind, Pos, RowKey);
    end;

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
        RowKey: Integer;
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
                    // w-<kind>-<v|u>-<p|b|a>; d-, h- and r-<kind or trigger>-<v|u>-<p|b|a>-<key>
                    Parts := Step.Split('-');
                    if Parts.Get(1) <> 'w' then
                        Evaluate(RowKey, Parts.Get(5));
                    case Parts.Get(1) of
                        'w':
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
                        'd':
                            if Parts.Get(2) = 'round' then begin
                                if Parts.Get(3) = 'v' then begin
                                    RoundV(D, Parts.Get(4));
                                    RoundDbV(Parts.Get(4), RowKey);
                                end else begin
                                    RoundU(D, Parts.Get(4));
                                    RoundDbU(Parts.Get(4), RowKey);
                                end;
                            end else
                                if Parts.Get(3) = 'v' then
                                    WritesV.RunDb(Parts.Get(2), Parts.Get(4), RowKey)
                                else
                                    WritesU.RunDb(Parts.Get(2), Parts.Get(4), RowKey);
                        'h':
                            GLPost.HeldWrite(Parts.Get(2), Parts.Get(3), Parts.Get(4), RowKey);
                        'r':
                            if Parts.Get(3) = 'v' then
                                WritesV.RunRec(Parts.Get(2), Parts.Get(4), RowKey)
                            else
                                WritesU.RunRec(Parts.Get(2), Parts.Get(4), RowKey);
                    end;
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

    // Round, then database writes on the global total: Modify of row 1, Insert of two new rows, Delete of the second.
    local procedure RoundDbV(Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
    begin
        TotalV.Id := 1;
        TotalV.Amount += 100;
        TotalV.Modify();
        TotalV.Id := RowKey;
        TotalV.Insert();
        TotalV.Id := RowKey + 1;
        TotalV.Insert();
        TotalV.Delete();
        Mode.WriteLog('round-v-' + Pos + '-db:total=' + Format(TotalV.Amount));
    end;

    // Round, then database writes on the global total: Modify of row 1, Insert of two new rows, Delete of the second.
    local procedure RoundDbU(Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
    begin
        TotalU.Id := 1;
        TotalU.Amount += 100;
        TotalU.Modify();
        TotalU.Id := RowKey;
        TotalU.Insert();
        TotalU.Id := RowKey + 1;
        TotalU.Insert();
        TotalU.Delete();
        Mode.WriteLog('round-u-' + Pos + '-db:total=' + Format(TotalU.Amount));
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
        Mode.WriteLog(Kind + '-v-' + Pos + ':' + Write(Kind, Pos, 0));
    end;

    // The write kind, then database writes on the same variable (Modify of row 1, Insert of two new rows, Delete of the second).
    procedure RunDb(Kind: Text; Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
    begin
        Mode.WriteLog(Kind + '-v-' + Pos + '-db:' + Write(Kind, Pos, RowKey));
    end;

    // The Rec cells: the write kinds run on Rec inside a trigger the database write fires, or inside a table procedure.
    procedure RunRec(Trig: Text; Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
        R: Record "GWK V";
    begin
        Mode.SetTag(Trig + '-v-' + Pos);
        case Trig of
            'val':
                begin
                    R.Get(1);
                    R.Validate(Qty, 4);
                    R.Modify();
                end;
            'ins':
                begin
                    R.Init();
                    R.Id := RowKey;
                    R.Name := 'n';
                    R.Insert(true);
                end;
            'mod':
                begin
                    R.Get(1);
                    R.Modify(true);
                end;
            'del':
                begin
                    R.Init();
                    R.Id := RowKey;
                    R.Insert();
                    R.Delete(true);
                end;
            'proc':
                begin
                    R.Get(1);
                    R.KindsOnRec();
                    R.Modify();
                end;
        end;
        Mode.WriteLog(Trig + '-v-' + Pos + ':r=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount) + '/' + Format(R.Qty));
    end;

    local procedure Write(Kind: Text; Pos: Text; RowKey: Integer): Text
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
            'fieldwrite':
                begin
                    R.Get(1);
                    R."Ref Id" := CreateGuid();
                    Clear(R."Ref Id");
                    Result := 'null=' + Format(IsNullGuid(R."Ref Id"));
                    ChangeFields(R."Code Value", R."Date Value", R.Amount, R."Int Value");
                    R.Amount += 1;
                    Result += ' r=' + R."Code Value" + '/' + Format(R."Date Value", 0, 9) + '/' + Format(R.Amount) + '/' + Format(R."Int Value");
                    TA := R;
                    TA.Insert();
                    ChangeFields(TA."Code Value", TA."Date Value", TA.Amount, TA."Int Value");
                    TA.Amount += 1;
                    Result += ' ta=' + TA."Code Value" + '/' + Format(TA."Date Value", 0, 9) + '/' + Format(TA.Amount) + '/' + Format(TA."Int Value") + '/' + Format(TA.IsTemporary());
                    R2 := TA;
                    Result += ' r2=' + R2."Code Value" + '/' + Format(R2.Amount) + '/' + Format(R2.IsTemporary());
                    TA.Get(1);
                    Result += ' ta1=' + TA."Code Value" + '/' + Format(TA.Amount) + '/' + Format(TA."Int Value");
                    OnChangeFields(R."Code Value", R."Date Value", R.Amount, R."Int Value");
                    Result += ' ev=' + R."Code Value" + '/' + Format(R."Date Value", 0, 9) + '/' + Format(R.Amount) + '/' + Format(R."Int Value");
                    OnChangeFields(TA."Code Value", TA."Date Value", TA.Amount, TA."Int Value");
                    Result += ' evta=' + TA."Code Value" + '/' + Format(TA."Date Value", 0, 9) + '/' + Format(TA.Amount) + '/' + Format(TA."Int Value") + '/' + Format(TA.IsTemporary());
                end;
        end;
        if RowKey <> 0 then begin
            R.Id := 1;
            R.Amount += 100;
            R.Modify();
            R.Id := RowKey;
            R.Insert();
            R.Id := RowKey + 1;
            R.Insert();
            R.Delete();
            Result += ' db=' + Format(R.Amount);
        end;
        exit(Result);
    end;

    local procedure ChangeVar(var Target: Record "GWK V"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeFields(var CodeValue: Code[20]; var DateValue: Date; var Amount: Decimal; var IntValue: Integer)
    begin
        CodeValue := 'wf';
        DateValue := DMY2Date(1, 2, 2030);
        Amount += 5;
        IntValue += 3;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnChangeFields(var CodeValue: Code[20]; var DateValue: Date; var Amount: Decimal; var IntValue: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GWK Writes V", 'OnChangeFields', '', false, false)]
    local procedure ChangeFieldsOnEvent(var CodeValue: Code[20]; var DateValue: Date; var Amount: Decimal; var IntValue: Integer)
    begin
        CodeValue := 'ev';
        DateValue := DMY2Date(3, 4, 2031);
        Amount += 7;
        IntValue += 2;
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
        Mode.WriteLog(Kind + '-u-' + Pos + ':' + Write(Kind, Pos, 0));
    end;

    // The write kind, then database writes on the same variable (Modify of row 1, Insert of two new rows, Delete of the second).
    procedure RunDb(Kind: Text; Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
    begin
        Mode.WriteLog(Kind + '-u-' + Pos + '-db:' + Write(Kind, Pos, RowKey));
    end;

    // The Rec cells: the write kinds run on Rec inside a trigger the database write fires, or inside a table procedure.
    procedure RunRec(Trig: Text; Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
        R: Record "GWK U";
    begin
        Mode.SetTag(Trig + '-u-' + Pos);
        case Trig of
            'val':
                begin
                    R.Get(1);
                    R.Validate(Qty, 4);
                    R.Modify();
                end;
            'ins':
                begin
                    R.Init();
                    R.Id := RowKey;
                    R.Name := 'n';
                    R.Insert(true);
                end;
            'mod':
                begin
                    R.Get(1);
                    R.Modify(true);
                end;
            'del':
                begin
                    R.Init();
                    R.Id := RowKey;
                    R.Insert();
                    R.Delete(true);
                end;
            'proc':
                begin
                    R.Get(1);
                    R.KindsOnRec();
                    R.Modify();
                end;
        end;
        Mode.WriteLog(Trig + '-u-' + Pos + ':r=' + Format(R.Id) + '/' + R.Name + '/' + Format(R.Amount) + '/' + Format(R.Qty));
    end;

    local procedure Write(Kind: Text; Pos: Text; RowKey: Integer): Text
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
            'fieldwrite':
                begin
                    R.Get(1);
                    R."Ref Id" := CreateGuid();
                    Clear(R."Ref Id");
                    Result := 'null=' + Format(IsNullGuid(R."Ref Id"));
                    ChangeFields(R."Code Value", R."Date Value", R.Amount, R."Int Value");
                    R.Amount += 1;
                    Result += ' r=' + R."Code Value" + '/' + Format(R."Date Value", 0, 9) + '/' + Format(R.Amount) + '/' + Format(R."Int Value");
                    TA := R;
                    TA.Insert();
                    ChangeFields(TA."Code Value", TA."Date Value", TA.Amount, TA."Int Value");
                    TA.Amount += 1;
                    Result += ' ta=' + TA."Code Value" + '/' + Format(TA."Date Value", 0, 9) + '/' + Format(TA.Amount) + '/' + Format(TA."Int Value") + '/' + Format(TA.IsTemporary());
                    R2 := TA;
                    Result += ' r2=' + R2."Code Value" + '/' + Format(R2.Amount) + '/' + Format(R2.IsTemporary());
                    TA.Get(1);
                    Result += ' ta1=' + TA."Code Value" + '/' + Format(TA.Amount) + '/' + Format(TA."Int Value");
                    OnChangeFields(R."Code Value", R."Date Value", R.Amount, R."Int Value");
                    Result += ' ev=' + R."Code Value" + '/' + Format(R."Date Value", 0, 9) + '/' + Format(R.Amount) + '/' + Format(R."Int Value");
                    OnChangeFields(TA."Code Value", TA."Date Value", TA.Amount, TA."Int Value");
                    Result += ' evta=' + TA."Code Value" + '/' + Format(TA."Date Value", 0, 9) + '/' + Format(TA.Amount) + '/' + Format(TA."Int Value") + '/' + Format(TA.IsTemporary());
                end;
        end;
        if RowKey <> 0 then begin
            R.Id := 1;
            R.Amount += 100;
            R.Modify();
            R.Id := RowKey;
            R.Insert();
            R.Id := RowKey + 1;
            R.Insert();
            R.Delete();
            Result += ' db=' + Format(R.Amount);
        end;
        exit(Result);
    end;

    local procedure ChangeVar(var Target: Record "GWK U"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeFields(var CodeValue: Code[20]; var DateValue: Date; var Amount: Decimal; var IntValue: Integer)
    begin
        CodeValue := 'wf';
        DateValue := DMY2Date(1, 2, 2030);
        Amount += 5;
        IntValue += 3;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnChangeFields(var CodeValue: Code[20]; var DateValue: Date; var Amount: Decimal; var IntValue: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GWK Writes U", 'OnChangeFields', '', false, false)]
    local procedure ChangeFieldsOnEvent(var CodeValue: Code[20]; var DateValue: Date; var Amount: Decimal; var IntValue: Integer)
    begin
        CodeValue := 'ev';
        DateValue := DMY2Date(3, 4, 2031);
        Amount += 7;
        IntValue += 2;
    end;

    local procedure ChangeVal(Target: Record "GWK U"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

// The write kinds of GWK Writes V on record variables that are globals of this codeunit (GWK GL Post holds it in a global;
// the shape of the globals of Gen. Jnl.-Post Line), each followed by the database writes.
codeunit 78371 "GWK Held V"
{
    var
        R: Record "GWK V";
        R2: Record "GWK V";
        R3: Record "GWK V";
        Saved: Record "GWK V";
        TA: Record "GWK V" temporary;
        TB: Record "GWK V" temporary;
        O: Record "GWK U";
        RecRef: RecordRef;

    procedure Run(Kind: Text; Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
    begin
        Mode.WriteLog('held-' + Kind + '-v-' + Pos + ':' + Write(Kind, Pos, RowKey));
    end;

    local procedure Write(Kind: Text; Pos: Text; RowKey: Integer): Text
    var
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        // The temporary buffers are globals: empty them so a second call can insert again.
        TA.Reset();
        TA.DeleteAll();
        TB.Reset();
        TB.DeleteAll();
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
        if RowKey <> 0 then begin
            R.Id := 1;
            R.Amount += 100;
            R.Modify();
            R.Id := RowKey;
            R.Insert();
            R.Id := RowKey + 1;
            R.Insert();
            R.Delete();
            Result += ' db=' + Format(R.Amount);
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
    end;}

// The write kinds of GWK Writes U on record variables that are globals of this codeunit (GWK GL Post holds it in a global;
// the shape of the globals of Gen. Jnl.-Post Line), each followed by the database writes.
codeunit 78372 "GWK Held U"
{
    var
        R: Record "GWK U";
        R2: Record "GWK U";
        R3: Record "GWK U";
        Saved: Record "GWK U";
        TA: Record "GWK U" temporary;
        TB: Record "GWK U" temporary;
        O: Record "GWK V";
        RecRef: RecordRef;

    procedure Run(Kind: Text; Pos: Text; RowKey: Integer)
    var
        Mode: Codeunit "GWK Mode";
    begin
        Mode.WriteLog('held-' + Kind + '-u-' + Pos + ':' + Write(Kind, Pos, RowKey));
    end;

    local procedure Write(Kind: Text; Pos: Text; RowKey: Integer): Text
    var
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        // The temporary buffers are globals: empty them so a second call can insert again.
        TA.Reset();
        TA.DeleteAll();
        TB.Reset();
        TB.DeleteAll();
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
        if RowKey <> 0 then begin
            R.Id := 1;
            R.Amount += 100;
            R.Modify();
            R.Id := RowKey;
            R.Insert();
            R.Id := RowKey + 1;
            R.Insert();
            R.Delete();
            Result += ' db=' + Format(R.Amount);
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
    end;}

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

    local procedure InsertD(DocKind: Enum "GRA Kind"; No: Code[20]; NewName: Text[30])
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

    // Opens the Order card on (Order, 1) and invokes Preview (path Preview) or Post (path Post).
    local procedure OrderThenEnd(Path: Text)
    var
        D: Record "GWK D";
        OrderCard: TestPage "GWK Order Card";
    begin
        D.Get(D."Doc Kind"::Order, '1');
        case Path of
            'Preview':
                begin
                    OrderCard.Trap();
                    Page.Run(Page::"GWK Order Card", D);
                    OrderCard.Preview.Invoke();
                end;
            'Post':
                begin
                    OrderCard.OpenEdit();
                    OrderCard.GoToRecord(D);
                    OrderCard.Post.Invoke();
                end;
        end;
        Error('NOT REACHED');
    end;

    // One cell on the Order card: as Cell.
    local procedure OrderCell(var Observer: Codeunit "Probe Observer"; Path: Text; Steps: Text; WithWrites: Boolean)
    begin
        Initialize(Steps);
        asserterror OrderThenEnd(Path);
        Observer.ObserveError('run end');
        Observer.Observe('run log', Mode.GetRunLog());
        if WithWrites then
            Observer.Observe('write log', Mode.GetWriteLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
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

    [Test]
    procedure WK_Preview_Assign_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assign-v-p-1010,mf,d-assign-v-b-1020,mf,d-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assign-v-p-1010,mf,d-assign-v-b-1020,ml,d-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assign-v-p-1010,mf,d-assign-v-b-1020,mf,d-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assign-v-p-1010,mf,d-assign-v-b-1020,ml,d-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=hdra/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assign-u-p-1010,mf,d-assign-u-b-1020,mf,d-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assign-u-p-1010,mf,d-assign-u-b-1020,ml,d-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assign-u-p-1010,mf,d-assign-u-b-1020,mf,d-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assign-u-p-1010,mf,d-assign-u-b-1020,ml,d-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=hdra/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,mf,d-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,ml,d-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,mf,d-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,ml,d-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,mf,d-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,ml,d-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,mf,d-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,ml,d-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-round-v-p-1010,mf,d-round-v-b-1020,mf,d-round-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-round-v-p-1010,mf,d-round-v-b-1020,ml,d-round-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-round-v-p-1010,mf,d-round-v-b-1020,mf,d-round-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-round-v-p-1010,mf,d-round-v-b-1020,ml,d-round-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=/740 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-round-u-p-1010,mf,d-round-u-b-1020,mf,d-round-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-round-u-p-1010,mf,d-round-u-b-1020,ml,d-round-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-round-u-p-1010,mf,d-round-u-b-1020,mf,d-round-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Round_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-round-u-p-1010,mf,d-round-u-b-1020,ml,d-round-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=/780');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,mf,d-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,ml,d-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,mf,d-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,ml,d-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=wba/313 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,mf,d-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,ml,d-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,mf,d-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,ml,d-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=wba/323');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,mf,d-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,ml,d-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,mf,d-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,ml,d-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=eva/112 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,mf,d-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,ml,d-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,mf,d-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,ml,d-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=eva/112');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-recref-v-p-1010,mf,d-recref-v-b-1020,mf,d-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-recref-v-p-1010,mf,d-recref-v-b-1020,ml,d-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-recref-v-p-1010,mf,d-recref-v-b-1020,mf,d-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-recref-v-p-1010,mf,d-recref-v-b-1020,ml,d-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-recref-u-p-1010,mf,d-recref-u-b-1020,mf,d-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-recref-u-p-1010,mf,d-recref-u-b-1020,ml,d-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-recref-u-p-1010,mf,d-recref-u-b-1020,mf,d-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-recref-u-p-1010,mf,d-recref-u-b-1020,ml,d-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-transfer-v-p-1010,mf,d-transfer-v-b-1020,mf,d-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-transfer-v-p-1010,mf,d-transfer-v-b-1020,ml,d-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-transfer-v-p-1010,mf,d-transfer-v-b-1020,mf,d-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-transfer-v-p-1010,mf,d-transfer-v-b-1020,ml,d-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-transfer-u-p-1010,mf,d-transfer-u-b-1020,mf,d-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-transfer-u-p-1010,mf,d-transfer-u-b-1020,ml,d-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-transfer-u-p-1010,mf,d-transfer-u-b-1020,mf,d-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-transfer-u-p-1010,mf,d-transfer-u-b-1020,ml,d-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,mf,d-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,ml,d-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,mf,d-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,ml,d-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=/100 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,mf,d-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,ml,d-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,mf,d-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,ml,d-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=/100');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assign-v-p-1010,mf,h-assign-v-b-1020,mf,h-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assign-v-p-1010,mf,h-assign-v-b-1020,ml,h-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assign-v-p-1010,mf,h-assign-v-b-1020,mf,h-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assign-v-p-1010,mf,h-assign-v-b-1020,ml,h-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=hdra/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assign-u-p-1010,mf,h-assign-u-b-1020,mf,h-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assign-u-p-1010,mf,h-assign-u-b-1020,ml,h-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assign-u-p-1010,mf,h-assign-u-b-1020,mf,h-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Assign_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assign-u-p-1010,mf,h-assign-u-b-1020,ml,h-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=hdra/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,mf,h-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,ml,h-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,mf,h-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,ml,h-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,mf,h-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,ml,h-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,mf,h-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AssignTemp_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,ml,h-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,mf,h-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,ml,h-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,mf,h-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,ml,h-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=wba/313 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,mf,h-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,ml,h-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,mf,h-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_VarWriteBack_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,ml,h-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=wba/323');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,mf,h-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,ml,h-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,mf,h-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,ml,h-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=eva/112 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,mf,h-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,ml,h-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,mf,h-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Evaluate_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,ml,h-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=eva/112');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-recref-v-p-1010,mf,h-recref-v-b-1020,mf,h-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-recref-v-p-1010,mf,h-recref-v-b-1020,ml,h-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-recref-v-p-1010,mf,h-recref-v-b-1020,mf,h-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-recref-v-p-1010,mf,h-recref-v-b-1020,ml,h-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-recref-u-p-1010,mf,h-recref-u-b-1020,mf,h-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-recref-u-p-1010,mf,h-recref-u-b-1020,ml,h-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-recref-u-p-1010,mf,h-recref-u-b-1020,mf,h-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecRef_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-recref-u-p-1010,mf,h-recref-u-b-1020,ml,h-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-transfer-v-p-1010,mf,h-transfer-v-b-1020,mf,h-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-transfer-v-p-1010,mf,h-transfer-v-b-1020,ml,h-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-transfer-v-p-1010,mf,h-transfer-v-b-1020,mf,h-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-transfer-v-p-1010,mf,h-transfer-v-b-1020,ml,h-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-transfer-u-p-1010,mf,h-transfer-u-b-1020,mf,h-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-transfer-u-p-1010,mf,h-transfer-u-b-1020,ml,h-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-transfer-u-p-1010,mf,h-transfer-u-b-1020,mf,h-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Transfer_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-transfer-u-p-1010,mf,h-transfer-u-b-1020,ml,h-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,mf,h-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,ml,h-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,mf,h-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,ml,h-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=/100 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,mf,h-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,ml,h-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,mf,h-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_ClearInit_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,ml,h-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=/100');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-val-v-p-1010,mf,r-val-v-b-1020,mf,r-val-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-val-v-p-1010,mf,r-val-v-b-1020,ml,r-val-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-val-v-p-1010,mf,r-val-v-b-1020,mf,r-val-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-val-v-p-1010,mf,r-val-v-b-1020,ml,r-val-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=val-v-a/73 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-val-u-p-1010,mf,r-val-u-b-1020,mf,r-val-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-val-u-p-1010,mf,r-val-u-b-1020,ml,r-val-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-val-u-p-1010,mf,r-val-u-b-1020,mf,r-val-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecValidate_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-val-u-p-1010,mf,r-val-u-b-1020,ml,r-val-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=val-u-a/53');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-ins-v-p-1010,mf,r-ins-v-b-1020,mf,r-ins-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-ins-v-p-1010,mf,r-ins-v-b-1020,ml,r-ins-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-ins-v-p-1010,mf,r-ins-v-b-1020,mf,r-ins-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-ins-v-p-1010,mf,r-ins-v-b-1020,ml,r-ins-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-ins-u-p-1010,mf,r-ins-u-b-1020,mf,r-ins-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-ins-u-p-1010,mf,r-ins-u-b-1020,ml,r-ins-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-ins-u-p-1010,mf,r-ins-u-b-1020,mf,r-ins-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecInsert_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-ins-u-p-1010,mf,r-ins-u-b-1020,ml,r-ins-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-mod-v-p-1010,mf,r-mod-v-b-1020,mf,r-mod-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-mod-v-p-1010,mf,r-mod-v-b-1020,ml,r-mod-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-mod-v-p-1010,mf,r-mod-v-b-1020,mf,r-mod-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-mod-v-p-1010,mf,r-mod-v-b-1020,ml,r-mod-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=mod-v-a/73 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-mod-u-p-1010,mf,r-mod-u-b-1020,mf,r-mod-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-mod-u-p-1010,mf,r-mod-u-b-1020,ml,r-mod-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-mod-u-p-1010,mf,r-mod-u-b-1020,mf,r-mod-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecModify_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-mod-u-p-1010,mf,r-mod-u-b-1020,ml,r-mod-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=mod-u-a/53');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-del-v-p-1010,mf,r-del-v-b-1020,mf,r-del-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-del-v-p-1010,mf,r-del-v-b-1020,ml,r-del-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-del-v-p-1010,mf,r-del-v-b-1020,mf,r-del-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-del-v-p-1010,mf,r-del-v-b-1020,ml,r-del-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-del-u-p-1010,mf,r-del-u-b-1020,mf,r-del-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-del-u-p-1010,mf,r-del-u-b-1020,ml,r-del-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-del-u-p-1010,mf,r-del-u-b-1020,mf,r-del-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecDelete_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-del-u-p-1010,mf,r-del-u-b-1020,ml,r-del-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-proc-v-p-1010,mf,r-proc-v-b-1020,mf,r-proc-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-proc-v-p-1010,mf,r-proc-v-b-1020,ml,r-proc-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-proc-v-p-1010,mf,r-proc-v-b-1020,mf,r-proc-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-proc-v-p-1010,mf,r-proc-v-b-1020,ml,r-proc-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=proc-v-a/73 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-proc-u-p-1010,mf,r-proc-u-b-1020,mf,r-proc-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,r-proc-u-p-1010,mf,r-proc-u-b-1020,ml,r-proc-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-proc-u-p-1010,mf,r-proc-u-b-1020,mf,r-proc-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_RecProcedure_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'r-proc-u-p-1010,mf,r-proc-u-b-1020,ml,r-proc-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=proc-u-a/53');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=49 u=49 v1=proc-v-a/17,323 u1=proc-u-a/52,072');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'startx,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'startx,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'startx,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'startx,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_Order_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Preview', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=49 u=49 v1=proc-v-a/17,323 u1=proc-u-a/52,072');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assign-v-p-1010,mf,d-assign-v-b-1020,mf,d-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assign-v-p-1010,mf,d-assign-v-b-1020,ml,d-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assign-v-p-1010,mf,d-assign-v-b-1020,mf,d-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assign-v-p-1010,mf,d-assign-v-b-1020,ml,d-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-v-p-db:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;assign-v-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;assign-v-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=hdra/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assign-u-p-1010,mf,d-assign-u-b-1020,mf,d-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assign-u-p-1010,mf,d-assign-u-b-1020,ml,d-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assign-u-p-1010,mf,d-assign-u-b-1020,mf,d-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assign-u-p-1010,mf,d-assign-u-b-1020,ml,d-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-u-p-db:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;assign-u-b-db:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;assign-u-a-db:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=hdra/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,mf,d-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,ml,d-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,mf,d-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assigntemp-v-p-1010,mf,d-assigntemp-v-b-1020,ml,d-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-v-p-db:ta=1 tb=1 tbt=Yes ta1=v1 db=110;assigntemp-v-b-db:ta=1 tb=1 tbt=Yes ta1=v1 db=210;assigntemp-v-a-db:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,mf,d-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,ml,d-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,mf,d-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assigntemp-u-p-1010,mf,d-assigntemp-u-b-1020,ml,d-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assigntemp-u-p-db:ta=1 tb=1 tbt=Yes ta1=u1 db=120;assigntemp-u-b-db:ta=1 tb=1 tbt=Yes ta1=u1 db=220;assigntemp-u-a-db:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-round-v-p-1010,mf,d-round-v-b-1020,mf,d-round-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-round-v-p-1010,mf,d-round-v-b-1020,ml,d-round-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-round-v-p-1010,mf,d-round-v-b-1020,mf,d-round-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-round-v-p-1010,mf,d-round-v-b-1020,ml,d-round-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-v-p:line=3.33 total=10/2 x=v1/10 acy=10;round-v-p-db:total=110;round-v-b:line=36.67 total=220/4 x=/110 acy=110;round-v-b-db:total=320;round-v-a:line=106.67 total=640/6 x=/320 acy=320;round-v-a-db:total=740;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=/740 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-round-u-p-1010,mf,d-round-u-b-1020,mf,d-round-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-round-u-p-1010,mf,d-round-u-b-1020,ml,d-round-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-round-u-p-1010,mf,d-round-u-b-1020,mf,d-round-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Round_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-round-u-p-1010,mf,d-round-u-b-1020,ml,d-round-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'round-u-p:line=6.67 total=20/2 x=u1/20 acy=20;round-u-p-db:total=120;round-u-b:line=40 total=240/4 x=/120 acy=120;round-u-b-db:total=340;round-u-a:line=113.33 total=680/6 x=/340 acy=340;round-u-a-db:total=780;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=/780');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,mf,d-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,ml,d-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,mf,d-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-varwriteback-v-p-1010,mf,d-varwriteback-v-b-1020,ml,d-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-v-p-db:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;varwriteback-v-b-db:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;varwriteback-v-a-db:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=wba/313 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,mf,d-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,ml,d-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,mf,d-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-varwriteback-u-p-1010,mf,d-varwriteback-u-b-1020,ml,d-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'varwriteback-u-p-db:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;varwriteback-u-b-db:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;varwriteback-u-a-db:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=wba/323');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,mf,d-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,ml,d-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,mf,d-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-evaluate-v-p-1010,mf,d-evaluate-v-b-1020,ml,d-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-v-p-db:r=7/evp/12/3 ok=No db=112;evaluate-v-b-db:r=7/evb/12/3 ok=No db=112;evaluate-v-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=eva/112 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,mf,d-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,ml,d-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,mf,d-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-evaluate-u-p-1010,mf,d-evaluate-u-b-1020,ml,d-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'evaluate-u-p-db:r=7/evp/12/3 ok=No db=112;evaluate-u-b-db:r=7/evb/12/3 ok=No db=112;evaluate-u-a-db:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=eva/112');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-recref-v-p-1010,mf,d-recref-v-b-1020,mf,d-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-recref-v-p-1010,mf,d-recref-v-b-1020,ml,d-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-recref-v-p-1010,mf,d-recref-v-b-1020,mf,d-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-recref-v-p-1010,mf,d-recref-v-b-1020,ml,d-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-v-p-db:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;recref-v-b-db:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;recref-v-a-db:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-recref-u-p-1010,mf,d-recref-u-b-1020,mf,d-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-recref-u-p-1010,mf,d-recref-u-b-1020,ml,d-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-recref-u-p-1010,mf,d-recref-u-b-1020,mf,d-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-recref-u-p-1010,mf,d-recref-u-b-1020,ml,d-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'recref-u-p-db:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;recref-u-b-db:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;recref-u-a-db:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-transfer-v-p-1010,mf,d-transfer-v-b-1020,mf,d-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-transfer-v-p-1010,mf,d-transfer-v-b-1020,ml,d-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-transfer-v-p-1010,mf,d-transfer-v-b-1020,mf,d-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-transfer-v-p-1010,mf,d-transfer-v-b-1020,ml,d-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-v-p-db:r=1/u1/20 o=v1 ta=1/9/v1 db=110;transfer-v-b-db:r=1/u1/20 o=v1 ta=1/9/v1 db=210;transfer-v-a-db:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-transfer-u-p-1010,mf,d-transfer-u-b-1020,mf,d-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-transfer-u-p-1010,mf,d-transfer-u-b-1020,ml,d-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-transfer-u-p-1010,mf,d-transfer-u-b-1020,mf,d-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-transfer-u-p-1010,mf,d-transfer-u-b-1020,ml,d-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'transfer-u-p-db:r=1/v1/10 o=u1 ta=1/9/u1 db=120;transfer-u-b-db:r=1/v1/10 o=u1 ta=1/9/u1 db=220;transfer-u-a-db:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,mf,d-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,ml,d-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,mf,d-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-clearinit-v-p-1010,mf,d-clearinit-v-b-1020,ml,d-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-v-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-v-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=/100 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_LocalDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,mf,d-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_LocalDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,ml,d-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_LocalDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,mf,d-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_LocalDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-clearinit-u-p-1010,mf,d-clearinit-u-b-1020,ml,d-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'clearinit-u-p-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-b-db:clear=0//[] init=1//0 ta=1 db=100;clearinit-u-a-db:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=/100');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assign-v-p-1010,mf,h-assign-v-b-1020,mf,h-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assign-v-p-1010,mf,h-assign-v-b-1020,ml,h-assign-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assign-v-p-1010,mf,h-assign-v-b-1020,mf,h-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assign-v-p-1010,mf,h-assign-v-b-1020,ml,h-assign-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-v-p:r=v1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=110;held-assign-v-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=210;held-assign-v-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=hdra/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assign-u-p-1010,mf,h-assign-u-b-1020,mf,h-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assign-u-p-1010,mf,h-assign-u-b-1020,ml,h-assign-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assign-u-p-1010,mf,h-assign-u-b-1020,mf,h-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Assign_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assign-u-p-1010,mf,h-assign-u-b-1020,ml,h-assign-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assign-u-p:r=u1 r2=asp r3=asp rm=1 r2m=0 gph=hdrp db=120;held-assign-u-b:r=hdrp r2=asb r3=asb rm=1 r2m=0 gph=hdrb db=220;held-assign-u-a:r=hdrb r2=asa r3=asa rm=1 r2m=0 gph=hdra db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=hdra/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,mf,h-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,ml,h-assigntemp-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,mf,h-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assigntemp-v-p-1010,mf,h-assigntemp-v-b-1020,ml,h-assigntemp-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-v-p:ta=1 tb=1 tbt=Yes ta1=v1 db=110;held-assigntemp-v-b:ta=1 tb=1 tbt=Yes ta1=v1 db=210;held-assigntemp-v-a:ta=1 tb=1 tbt=Yes ta1=v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,mf,h-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,ml,h-assigntemp-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,mf,h-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AssignTemp_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-assigntemp-u-p-1010,mf,h-assigntemp-u-b-1020,ml,h-assigntemp-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-assigntemp-u-p:ta=1 tb=1 tbt=Yes ta1=u1 db=120;held-assigntemp-u-b:ta=1 tb=1 tbt=Yes ta1=u1 db=220;held-assigntemp-u-a:ta=1 tb=1 tbt=Yes ta1=u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,mf,h-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,ml,h-varwriteback-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,mf,h-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-varwriteback-v-p-1010,mf,h-varwriteback-v-b-1020,ml,h-varwriteback-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-v-p:r=wbp/11 ta=wbp/12/Yes ta1=wbp db=111;held-varwriteback-v-b:r=wbb/112 ta=wbb/113/Yes ta1=wbb db=212;held-varwriteback-v-a:r=wba/213 ta=wba/214/Yes ta1=wba db=313;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=wba/313 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,mf,h-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,ml,h-varwriteback-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,mf,h-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_VarWriteBack_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-varwriteback-u-p-1010,mf,h-varwriteback-u-b-1020,ml,h-varwriteback-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-varwriteback-u-p:r=wbp/21 ta=wbp/22/Yes ta1=wbp db=121;held-varwriteback-u-b:r=wbb/122 ta=wbb/123/Yes ta1=wbb db=222;held-varwriteback-u-a:r=wba/223 ta=wba/224/Yes ta1=wba db=323;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=wba/323');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,mf,h-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,ml,h-evaluate-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,mf,h-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-evaluate-v-p-1010,mf,h-evaluate-v-b-1020,ml,h-evaluate-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-v-p:r=7/evp/12/3 ok=No db=112;held-evaluate-v-b:r=7/evb/12/3 ok=No db=112;held-evaluate-v-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=eva/112 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,mf,h-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,ml,h-evaluate-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,mf,h-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Evaluate_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-evaluate-u-p-1010,mf,h-evaluate-u-b-1020,ml,h-evaluate-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-evaluate-u-p:r=7/evp/12/3 ok=No db=112;held-evaluate-u-b:r=7/evb/12/3 ok=No db=112;held-evaluate-u-a:r=7/eva/12/3 ok=No db=112;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=eva/112');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-recref-v-p-1010,mf,h-recref-v-b-1020,mf,h-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-recref-v-p-1010,mf,h-recref-v-b-1020,ml,h-recref-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-recref-v-p-1010,mf,h-recref-v-b-1020,mf,h-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-recref-v-p-1010,mf,h-recref-v-b-1020,ml,h-recref-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-v-p:r=v1 r2=rrp r3=v1 ta1=rtp tb=rtp/Yes db=110;held-recref-v-b:r=v1 r2=rrb r3=v1 ta1=rtb tb=rtb/Yes db=210;held-recref-v-a:r=v1 r2=rra r3=v1 ta1=rta tb=rta/Yes db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-recref-u-p-1010,mf,h-recref-u-b-1020,mf,h-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-recref-u-p-1010,mf,h-recref-u-b-1020,ml,h-recref-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-recref-u-p-1010,mf,h-recref-u-b-1020,mf,h-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecRef_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-recref-u-p-1010,mf,h-recref-u-b-1020,ml,h-recref-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-recref-u-p:r=u1 r2=rrp r3=u1 ta1=rtp tb=rtp/Yes db=120;held-recref-u-b:r=u1 r2=rrb r3=u1 ta1=rtb tb=rtb/Yes db=220;held-recref-u-a:r=u1 r2=rra r3=u1 ta1=rta tb=rta/Yes db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-transfer-v-p-1010,mf,h-transfer-v-b-1020,mf,h-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-transfer-v-p-1010,mf,h-transfer-v-b-1020,ml,h-transfer-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-transfer-v-p-1010,mf,h-transfer-v-b-1020,mf,h-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-transfer-v-p-1010,mf,h-transfer-v-b-1020,ml,h-transfer-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-v-p:r=1/u1/20 o=v1 ta=1/9/v1 db=110;held-transfer-v-b:r=1/u1/20 o=v1 ta=1/9/v1 db=210;held-transfer-v-a:r=1/u1/20 o=v1 ta=1/9/v1 db=310;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/310 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-transfer-u-p-1010,mf,h-transfer-u-b-1020,mf,h-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-transfer-u-p-1010,mf,h-transfer-u-b-1020,ml,h-transfer-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-transfer-u-p-1010,mf,h-transfer-u-b-1020,mf,h-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Transfer_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-transfer-u-p-1010,mf,h-transfer-u-b-1020,ml,h-transfer-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-transfer-u-p:r=1/v1/10 o=u1 ta=1/9/u1 db=120;held-transfer-u-b:r=1/v1/10 o=u1 ta=1/9/u1 db=220;held-transfer-u-a:r=1/v1/10 o=u1 ta=1/9/u1 db=320;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/320');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,mf,h-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,ml,h-clearinit-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,mf,h-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_V_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-clearinit-v-p-1010,mf,h-clearinit-v-b-1020,ml,h-clearinit-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-v-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-v-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=/100 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_HeldDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,mf,h-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_HeldDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,ml,h-clearinit-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_HeldDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,mf,h-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_ClearInit_U_HeldDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'h-clearinit-u-p-1010,mf,h-clearinit-u-b-1020,ml,h-clearinit-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'held-clearinit-u-p:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-b:clear=0//[] init=1//0 ta=1 db=100;held-clearinit-u-a:clear=0//[] init=1//0 ta=1 db=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=/100');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-val-v-p-1010,mf,r-val-v-b-1020,mf,r-val-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-val-v-p-1010,mf,r-val-v-b-1020,ml,r-val-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-val-v-p-1010,mf,r-val-v-b-1020,mf,r-val-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-val-v-p-1010,mf,r-val-v-b-1020,ml,r-val-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-v-p:rec=1/val-v-p/31/4 ta=1;val-v-p:r=1/val-v-p/31/4;val-v-b:rec=1/val-v-b/52/4 ta=1;val-v-b:r=1/val-v-b/52/4;val-v-a:rec=1/val-v-a/73/4 ta=1;val-v-a:r=1/val-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=val-v-a/73 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-val-u-p-1010,mf,r-val-u-b-1020,mf,r-val-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-val-u-p-1010,mf,r-val-u-b-1020,ml,r-val-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-val-u-p-1010,mf,r-val-u-b-1020,mf,r-val-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecValidate_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-val-u-p-1010,mf,r-val-u-b-1020,ml,r-val-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'val-u-p:rec=1/val-u-p/31/4 ta=1;val-u-p:r=1/val-u-p/31/4;val-u-b:rec=1/val-u-b/42/4 ta=1;val-u-b:r=1/val-u-b/42/4;val-u-a:rec=1/val-u-a/53/4 ta=1;val-u-a:r=1/val-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=val-u-a/53');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-ins-v-p-1010,mf,r-ins-v-b-1020,mf,r-ins-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-ins-v-p-1010,mf,r-ins-v-b-1020,ml,r-ins-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-ins-v-p-1010,mf,r-ins-v-b-1020,mf,r-ins-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-ins-v-p-1010,mf,r-ins-v-b-1020,ml,r-ins-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v-p:rec=1010/ins-v-p/21/4 ta=1;ins-v-p:r=1010/ins-v-p/21/4;ins-v-b:rec=1020/ins-v-b/21/4 ta=1;ins-v-b:r=1020/ins-v-b/21/4;ins-v-a:rec=1030/ins-v-a/21/4 ta=1;ins-v-a:r=1030/ins-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=4 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-ins-u-p-1010,mf,r-ins-u-b-1020,mf,r-ins-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-ins-u-p-1010,mf,r-ins-u-b-1020,ml,r-ins-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-ins-u-p-1010,mf,r-ins-u-b-1020,mf,r-ins-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecInsert_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-ins-u-p-1010,mf,r-ins-u-b-1020,ml,r-ins-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u-p:rec=1010/ins-u-p/11/4 ta=1;ins-u-p:r=1010/ins-u-p/11/4;ins-u-b:rec=1020/ins-u-b/11/4 ta=1;ins-u-b:r=1020/ins-u-b/11/4;ins-u-a:rec=1030/ins-u-a/11/4 ta=1;ins-u-a:r=1030/ins-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=4 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-mod-v-p-1010,mf,r-mod-v-b-1020,mf,r-mod-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-mod-v-p-1010,mf,r-mod-v-b-1020,ml,r-mod-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-mod-v-p-1010,mf,r-mod-v-b-1020,mf,r-mod-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-mod-v-p-1010,mf,r-mod-v-b-1020,ml,r-mod-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v-p:rec=1/mod-v-p/31/4 ta=1;mod-v-p:r=1/mod-v-p/31/4;mod-v-b:rec=1/mod-v-b/52/4 ta=1;mod-v-b:r=1/mod-v-b/52/4;mod-v-a:rec=1/mod-v-a/73/4 ta=1;mod-v-a:r=1/mod-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=mod-v-a/73 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-mod-u-p-1010,mf,r-mod-u-b-1020,mf,r-mod-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-mod-u-p-1010,mf,r-mod-u-b-1020,ml,r-mod-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-mod-u-p-1010,mf,r-mod-u-b-1020,mf,r-mod-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecModify_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-mod-u-p-1010,mf,r-mod-u-b-1020,ml,r-mod-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u-p:rec=1/mod-u-p/31/4 ta=1;mod-u-p:r=1/mod-u-p/31/4;mod-u-b:rec=1/mod-u-b/42/4 ta=1;mod-u-b:r=1/mod-u-b/42/4;mod-u-a:rec=1/mod-u-a/53/4 ta=1;mod-u-a:r=1/mod-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=mod-u-a/53');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-del-v-p-1010,mf,r-del-v-b-1020,mf,r-del-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-del-v-p-1010,mf,r-del-v-b-1020,ml,r-del-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-del-v-p-1010,mf,r-del-v-b-1020,mf,r-del-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-del-v-p-1010,mf,r-del-v-b-1020,ml,r-del-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v-p:rec=1010/del-v-p/21/4 ta=1;del-v-p:r=1010/del-v-p/21/4;del-v-b:rec=1020/del-v-b/21/4 ta=1;del-v-b:r=1020/del-v-b/21/4;del-v-a:rec=1030/del-v-a/21/4 ta=1;del-v-a:r=1030/del-v-a/21/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-del-u-p-1010,mf,r-del-u-b-1020,mf,r-del-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-del-u-p-1010,mf,r-del-u-b-1020,ml,r-del-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-del-u-p-1010,mf,r-del-u-b-1020,mf,r-del-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecDelete_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-del-u-p-1010,mf,r-del-u-b-1020,ml,r-del-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u-p:rec=1010/del-u-p/11/4 ta=1;del-u-p:r=1010/del-u-p/11/4;del-u-b:rec=1020/del-u-b/11/4 ta=1;del-u-b:r=1020/del-u-b/11/4;del-u-a:rec=1030/del-u-a/11/4 ta=1;del-u-a:r=1030/del-u-a/11/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-proc-v-p-1010,mf,r-proc-v-b-1020,mf,r-proc-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-proc-v-p-1010,mf,r-proc-v-b-1020,ml,r-proc-v-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-proc-v-p-1010,mf,r-proc-v-b-1020,mf,r-proc-v-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-proc-v-p-1010,mf,r-proc-v-b-1020,ml,r-proc-v-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-v-p:rec=1/proc-v-p/31/4 ta=1;proc-v-p:r=1/proc-v-p/31/4;proc-v-b:rec=1/proc-v-b/52/4 ta=1;proc-v-b:r=1/proc-v-b/52/4;proc-v-a:rec=1/proc-v-a/73/4 ta=1;proc-v-a:r=1/proc-v-a/73/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=proc-v-a/73 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-proc-u-p-1010,mf,r-proc-u-b-1020,mf,r-proc-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,r-proc-u-p-1010,mf,r-proc-u-b-1020,ml,r-proc-u-a-1030,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-proc-u-p-1010,mf,r-proc-u-b-1020,mf,r-proc-u-a-1030', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_RecProcedure_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'r-proc-u-p-1010,mf,r-proc-u-b-1020,ml,r-proc-u-a-1030', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'proc-u-p:rec=1/proc-u-p/31/4 ta=1;proc-u-p:r=1/proc-u-p/31/4;proc-u-b:rec=1/proc-u-b/42/4 ta=1;proc-u-b:r=1/proc-u-b/42/4;proc-u-a:rec=1/proc-u-a/53/4 ta=1;proc-u-a:r=1/proc-u-a/53/4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=proc-u-a/53');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=49 u=49 v1=proc-v-a/17,323 u1=proc-u-a/52,072');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'commit,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'commit,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'commit,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'commit,d-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,mf,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_Order_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OrderCell(Observer, 'Post', 'd-assign-v-p-1010,d-assigntemp-v-p-1020,d-round-v-p-1030,d-varwriteback-v-p-1040,d-evaluate-v-p-1050,d-recref-v-p-1060,d-transfer-v-p-1070,d-clearinit-v-p-1080,h-assign-v-p-1090,h-assigntemp-v-p-1100,h-varwriteback-v-p-1110,h-evaluate-v-p-1120,h-recref-v-p-1130,h-transfer-v-p-1140,h-clearinit-v-p-1150,r-val-v-p-1160,r-ins-v-p-1170,r-mod-v-p-1180,r-del-v-p-1190,r-proc-v-p-1200,d-assign-u-p-1210,d-assigntemp-u-p-1220,d-round-u-p-1230,d-varwriteback-u-p-1240,d-evaluate-u-p-1250,d-recref-u-p-1260,d-transfer-u-p-1270,d-clearinit-u-p-1280,h-assign-u-p-1290,h-assigntemp-u-p-1300,h-varwriteback-u-p-1310,h-evaluate-u-p-1320,h-recref-u-p-1330,h-transfer-u-p-1340,h-clearinit-u-p-1350,r-val-u-p-1360,r-ins-u-p-1370,r-mod-u-p-1380,r-del-u-p-1390,r-proc-u-p-1400,mf,d-assign-v-b-1410,d-assigntemp-v-b-1420,d-round-v-b-1430,d-varwriteback-v-b-1440,d-evaluate-v-b-1450,d-recref-v-b-1460,d-transfer-v-b-1470,d-clearinit-v-b-1480,h-assign-v-b-1490,h-assigntemp-v-b-1500,h-varwriteback-v-b-1510,h-evaluate-v-b-1520,h-recref-v-b-1530,h-transfer-v-b-1540,h-clearinit-v-b-1550,r-val-v-b-1560,r-ins-v-b-1570,r-mod-v-b-1580,r-del-v-b-1590,r-proc-v-b-1600,d-assign-u-b-1610,d-assigntemp-u-b-1620,d-round-u-b-1630,d-varwriteback-u-b-1640,d-evaluate-u-b-1650,d-recref-u-b-1660,d-transfer-u-b-1670,d-clearinit-u-b-1680,h-assign-u-b-1690,h-assigntemp-u-b-1700,h-varwriteback-u-b-1710,h-evaluate-u-b-1720,h-recref-u-b-1730,h-transfer-u-b-1740,h-clearinit-u-b-1750,r-val-u-b-1760,r-ins-u-b-1770,r-mod-u-b-1780,r-del-u-b-1790,r-proc-u-b-1800,ml,d-assign-v-a-1810,d-assigntemp-v-a-1820,d-round-v-a-1830,d-varwriteback-v-a-1840,d-evaluate-v-a-1850,d-recref-v-a-1860,d-transfer-v-a-1870,d-clearinit-v-a-1880,h-assign-v-a-1890,h-assigntemp-v-a-1900,h-varwriteback-v-a-1910,h-evaluate-v-a-1920,h-recref-v-a-1930,h-transfer-v-a-1940,h-clearinit-v-a-1950,r-val-v-a-1960,r-ins-v-a-1970,r-mod-v-a-1980,r-del-v-a-1990,r-proc-v-a-2000,d-assign-u-a-2010,d-assigntemp-u-a-2020,d-round-u-a-2030,d-varwriteback-u-a-2040,d-evaluate-u-a-2050,d-recref-u-a-2060,d-transfer-u-a-2070,d-clearinit-u-a-2080,h-assign-u-a-2090,h-assigntemp-u-a-2100,h-varwriteback-u-a-2110,h-evaluate-u-a-2120,h-recref-u-a-2130,h-transfer-u-a-2140,h-clearinit-u-a-2150,r-val-u-a-2160,r-ins-u-a-2170,r-mod-u-a-2180,r-del-u-a-2190,r-proc-u-a-2200', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=49 u=49 v1=proc-v-a/17,323 u1=proc-u-a/52,072');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-fieldwrite-v-p,mf,w-fieldwrite-v-b,mf,w-fieldwrite-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-fieldwrite-v-p,mf,w-fieldwrite-v-b,ml,w-fieldwrite-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-fieldwrite-v-p,mf,w-fieldwrite-v-b,mf,w-fieldwrite-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-fieldwrite-v-p,mf,w-fieldwrite-v-b,ml,w-fieldwrite-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-fieldwrite-u-p,mf,w-fieldwrite-u-b,mf,w-fieldwrite-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-fieldwrite-u-p,mf,w-fieldwrite-u-b,ml,w-fieldwrite-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-fieldwrite-u-p,mf,w-fieldwrite-u-b,mf,w-fieldwrite-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Preview_FieldWrite_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-fieldwrite-u-p,mf,w-fieldwrite-u-b,ml,w-fieldwrite-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_V_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-fieldwrite-v-p,mf,w-fieldwrite-v-b,mf,w-fieldwrite-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_V_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-fieldwrite-v-p,mf,w-fieldwrite-v-b,ml,w-fieldwrite-v-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_V_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-fieldwrite-v-p,mf,w-fieldwrite-v-b,mf,w-fieldwrite-v-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_V_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-fieldwrite-v-p,mf,w-fieldwrite-v-b,ml,w-fieldwrite-v-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-v-p:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-b:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;fieldwrite-v-a:null=Yes r=WF/2030-02-01/16/3 ta=WF/2030-02-01/22/6/Yes r2=WF/22/No ta1=WF/16/3 ev=EV/2031-04-03/23/5 evta=EV/2031-04-03/23/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_U_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-fieldwrite-u-p,mf,w-fieldwrite-u-b,mf,w-fieldwrite-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_U_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-fieldwrite-u-p,mf,w-fieldwrite-u-b,ml,w-fieldwrite-u-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_U_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-fieldwrite-u-p,mf,w-fieldwrite-u-b,mf,w-fieldwrite-u-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWK V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WK_Post_FieldWrite_U_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-fieldwrite-u-p,mf,w-fieldwrite-u-b,ml,w-fieldwrite-u-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'fieldwrite-u-p:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-b:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;fieldwrite-u-a:null=Yes r=WF/2030-02-01/26/3 ta=WF/2030-02-01/32/6/Yes r2=WF/32/No ta1=WF/26/3 ev=EV/2031-04-03/33/5 evta=EV/2031-04-03/33/5/Yes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=3 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;
}
