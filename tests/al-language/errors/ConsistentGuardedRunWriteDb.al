// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-rename-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 78400-78414 (GWM Kind, GWM X, GWM D, GWM V, GWM U, GWM Invoice Card,
//   GWM Mode, GWM Preview, GWM YesNo, GWM GL Post, GWM Inner Post, GWM Ops L, GWM Held, GWM Deep, GWM Tests)
// Probe: from al-runner issue 10623 (the posting preview deep holders, lost Microsoft tests of issue 9469). Follow-up of
//   ConsistentGuardedRunWriteKinds.al (corpus PR 1801), which lists "Rename and ModifyAll after a write kind" and "holders more than two
//   codeunits below the run codeunit" as not measured. The scaffold is the same: a guarded Codeunit.Run whose run sets Consistent(false)
//   on a table (the mark, GlobalV of GWM GL Post) and writes records of other variables that never call Consistent. This file adds the
//   database write kinds Rename, ModifyAll (with and without triggers, filtered and unfiltered), DeleteAll (the same), Insert + Modify +
//   Delete, the same kinds on a temporary record, IsolatedStorage (Module and Company scope) and NumberSequence (Insert, Next, Current,
//   Restart, Delete), on the marked table (GWM V) and on a never-marked table (GWM U), on four holders of the record variable: a local of
//   a codeunit (L), a global of the run codeunit (G), a global of a codeunit held in a global of GWM GL Post (H, level 2 below the run
//   codeunit), and a global of a codeunit held by that one (D, level 3: the Gen. Jnl.-Post Line shape of Microsoft's posting preview).
// Area: the cells (the run under asserterror; then a Commit in the caller; then the durable state):
//   - WM_<Path>_<Kind>_<Holder><Table>_<Arm>. Paths as in ConsistentGuardedRunWriteKinds.al: Preview = the Invoice card's Preview action
//     (Yes/No codeunit, preview codeunit with CommitBehavior::Error, event subscriber runs GWM Inner Post guarded on a copy of the page
//     record); Post = the card's Post action (a table procedure runs GWM Inner Post guarded on Rec, no CommitBehavior).
//     Arms: HeldErr = <p>,mf,<b>,mf,<a>,err; LiftedErr = <p>,mf,<b>,ml,<a>,err; HeldEnd = <p>,mf,<b>,mf,<a> (the run ends with the mark
//     held); LiftedEnd = <p>,mf,<b>,ml,<a>. The Err arms start with startx on Preview (insert a GWM X row, Consistent(false) on a local) and
//     with commit on Post; the Bare arms (HeldErrBare, LiftedErrBare) leave that start step out. err = Error('inner failed').
//   - <p>, <b>, <a> are the positions before the first mark, between the marks and after the last Consistent call. Each runs the kind on
//     its own seeded row: p row 2, b row 3, a row 4 (rows 1 to 4 of both tables are seeded and committed; GWM V v1..v4 Amount 10, GWM U
//     u1..u4 Amount 20). The tables log their triggers (OnInsert, OnModify, OnDelete, OnRename) to the write log.
//   - Kinds: ren = Get(row), Rename(row + 100); mall = SetRange(Id, row), ModifyAll(Name), ModifyAll(Amount, 5) without triggers;
//     mallt = the same with ModifyAll(..., true); dall = SetRange(Id, row), DeleteAll(); dallt = DeleteAll(true); mallu = ModifyAll(Amount)
//     without a filter (positions b and a); dallu = DeleteAll() without a filter (positions b and a); imd = Insert(true) of a new row,
//     Modify(true), Delete(true) of the seeded row (holder D only); tmp = Insert(true) of three rows of a temporary record, Rename of
//     one, ModifyAll(true) of the second, DeleteAll(true) of the third, then DeleteAll of the buffer (holders L and H); iso =
//     IsolatedStorage Set at each position, Delete of the first key at b, Get of the second at a, Contains of all three (Module scope);
//     isoc = the same in Company scope; seq = NumberSequence.Insert('GWM SEQ', 10, 5) at p, two Next at b, Current + Restart(100) + Next
//     at a; seqdel = Insert + Next at p, Delete at b, Exists at a. None = no write (the control).
//   - Holders: the cells are run for holders L, G, H and D on Preview (every db kind but imd, tmp, iso, seq), and L and D on Post. imd runs on
//     holder D, tmp on L and H, iso and seq on L (they have no record variable). The Bare arms run the L holder on GWM V only.
//   Each cell reads: the error the asserterror sees, the run log (the inner codeunit's view of the argument, the run's return value, last
//   error text and code, the argument's view after the run), the write log (the trigger and kind logs), the error of a later Commit, and
//   the durable state (the rows of both tables, the isolated storage keys of both scopes with their values, the number sequence).
// What BC did (the same on 27.5, 28.5 and 29.0):
//   - No write kind changes how the guarded run ends. In every cell the run end, the run log and the later Commit equal the cell's None
//     control of the same path and arm, on both tables, all four holders, both paths and the Bare arms. HeldErr and LiftedErr: run=No,
//     text 'inner failed', code Dialog; the caller's asserterror sees END (TestWrapped:Dialog). HeldEnd: the run raises past the guard;
//     the caller sees "The transaction cannot be completed because it will cause inconsistencies in the GWM V table. ..." (code
//     TestWrapped:CSide, no run= log line). LiftedEnd: run=Yes, empty last error. In every cell a later Commit in the caller works.
//   - The state after the run follows the arm and not the kind or the holder. HeldErr, LiftedErr and HeldEnd undo every database write
//     of the run (rows of both tables as seeded, no isolated storage key, no number sequence). LiftedEnd keeps them: Rename moves rows 2
//     to 4 to 102 to 104; ModifyAll keeps the new values (mall: row names map, mab, maa and Amount 5; mallu: Amount 11 on every row);
//     DeleteAll removes the filtered rows (dall, dallt) or all rows (dallu); imd keeps the three new rows (2000, 3000, 4000) and
//     deletes rows 2 to 4. The temporary record kinds leave no durable row. The result is the same for holders L, G, H and D and for both
//     tables (the marked GWM V while GlobalV holds the mark, and the never-marked GWM U).
//   - The triggers run in memory in every arm: Rename logs ren-<t><old>><new>, ModifyAll(true) logs one mod- per row, DeleteAll(true)
//     one del- per row; ModifyAll and DeleteAll without true log no trigger. A temporary record runs the triggers too.
//   - IsolatedStorage: Set, Delete, Get and Contains work while the mark is held, in both scopes. HeldErr, LiftedErr and HeldEnd undo the
//     writes; LiftedEnd keeps the keys left at the end (gwm-b and gwm-a with their values, gwm-p was deleted at b).
//   - NumberSequence: Insert, Next, Current, Restart and Delete work in the run (the Next values are 10 and 15, Current 15, after
//     Restart(100) the next value is 100). The Err arms and HeldEnd undo the Insert (no sequence after the run); LiftedEnd keeps the
//     sequence (Restart value 100 current); seqdel leaves no sequence in any arm. The one exception: on the Post path with the commit
//     start step (HeldErr, LiftedErr) the sequence the run inserted survives the error with current value 100, while the database rows
//     and the isolated storage keys of the same run are undone. With no commit before (the Bare arms) the Insert is undone.
// Not measured: Rename or ModifyAll with a filter on a non-key field; DeleteAll or ModifyAll on a record with a filter set by a caller;
//   record variables held in an interface or a list; more than three levels; the Credit Memo, Return Order and Order cards.
// local object: the tests must commit (a guarded Codeunit.Run commits), and the preview flow is the code under test.
// BC versions: 27.5, 28.5, 29.0

enum 78400 "GWM Kind"
{
    Extensible = false;

    value(0; Quote) { }
    value(1; Order) { }
    value(2; Invoice) { }
}

// The preview state table: startx marks it from a local; the preview codeunit lifts it after the run.
table 78401 "GWM X"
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

table 78402 "GWM D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Kind"; Enum "GWM Kind") { }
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
        Mode: Codeunit "GWM Mode";
        RecRef: RecordRef;
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"GWM Inner Post", Rec);
        Mode.RunLog('run=' + Format(Ok));
        Mode.RunLog('text=' + GetLastErrorText());
        Mode.RunLog('code=' + GetLastErrorCode());
        RecRef.GetTable(Rec);
        Mode.RunLog('arg ' + Mode.Describe(RecRef) + ' name=' + Rec.Name);
        ClearLastError();
        Error('END');
    end;
}

// The marked table (the entry table): only GlobalV of GWM GL Post calls Consistent on it. The triggers log to the write log.
table 78403 "GWM V"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('ins-v' + Format(Rec.Id));
    end;

    trigger OnModify()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('mod-v' + Format(Rec.Id));
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('del-v' + Format(Rec.Id));
    end;

    trigger OnRename()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('ren-v' + Format(xRec.Id) + '>' + Format(Rec.Id));
    end;
}

// The never-marked table: the same fields as GWM V.
table 78404 "GWM U"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('ins-u' + Format(Rec.Id));
    end;

    trigger OnModify()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('mod-u' + Format(Rec.Id));
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('del-u' + Format(Rec.Id));
    end;

    trigger OnRename()
    var
        Mode: Codeunit "GWM Mode";
    begin
        Mode.WriteLog('ren-u' + Format(xRec.Id) + '>' + Format(Rec.Id));
    end;
}

page 78405 "GWM Invoice Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWM D";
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
                    YesNo: Codeunit "GWM YesNo";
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

codeunit 78406 "GWM Mode"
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

    // The row a position acts on: p = 2, b = 3, a = 4.
    procedure RowOf(Pos: Text): Integer
    begin
        case Pos of
            'p':
                exit(2);
            'b':
                exit(3);
        end;
        exit(4);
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

codeunit 78407 "GWM Preview"
{
    procedure Preview(Subscriber: Variant; RecVar: Variant)
    begin
        PreviewStart(Subscriber, RecVar);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart(Subscriber: Variant; RecVar: Variant)
    var
        Mode: Codeunit "GWM Mode";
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
        X: Record "GWM X";
    begin
        X.Consistent(true);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    begin
    end;
}

codeunit 78408 "GWM YesNo"
{
    EventSubscriberInstance = Manual;

    procedure Preview(var D: Record "GWM D")
    var
        GWMPreview: Codeunit "GWM Preview";
        YesNo: Codeunit "GWM YesNo";
    begin
        BindSubscription(YesNo);
        GWMPreview.Preview(YesNo, D);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GWM Preview", 'OnRunPreview', '', false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    var
        D: Record "GWM D";
        InnerPost: Codeunit "GWM Inner Post";
        Mode: Codeunit "GWM Mode";
        RecRef: RecordRef;
    begin
        D.Copy(RecVar);
        Result := InnerPost.Run(D);
        RecRef.GetTable(D);
        Mode.RunLog('arg ' + Mode.Describe(RecRef) + ' name=' + D.Name);
    end;
}

// The general ledger posting codeunit: its global GWM V is the entry record, the only variable that calls Consistent on GWM V.
// It holds GWM Held (level 2 below the run codeunit), which holds GWM Deep (level 3).
codeunit 78409 "GWM GL Post"
{
    var
        GlobalV: Record "GWM V";
        Held: Codeunit "GWM Held";

    procedure HeldWrite(Level: Text; T: Text; Kind: Text; Pos: Text)
    begin
        Held.Write(Level, T, Kind, Pos);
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

codeunit 78410 "GWM Inner Post"
{
    TableNo = "GWM D";

    var
        GLPost: Codeunit "GWM GL Post";
        RV: Record "GWM V";
        RU: Record "GWM U";
        TpV: Record "GWM V" temporary;
        TpU: Record "GWM U" temporary;

    trigger OnRun()
    var
        Mode: Codeunit "GWM Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.RunLog('inner ' + Mode.Describe(RecRef) + ' name=' + Rec.Name);
        RunSteps();
    end;

    local procedure RunSteps()
    var
        Mode: Codeunit "GWM Mode";
        OpsL: Codeunit "GWM Ops L";
        Parts: List of [Text];
        Step: Text;
        Holder: Text;
        T: Text;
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
                    // w-<kind>-<holder><table>-<pos>: holder L local, G global of this codeunit, H global of GWM Held, D global of GWM Deep;
                    // table v, u, or x (no table: isolated storage and number sequences)
                    Parts := Step.Split('-');
                    Holder := CopyStr(Parts.Get(3), 1, 1);
                    T := CopyStr(Parts.Get(3), 2, 1);
                    if T = 'x' then
                        OpsL.DoMisc(Parts.Get(2), Parts.Get(4))
                    else
                        case Holder of
                            'L':
                                if T = 'v' then
                                    OpsL.DoV(Parts.Get(2), Parts.Get(4))
                                else
                                    OpsL.DoU(Parts.Get(2), Parts.Get(4));
                            'G':
                                if T = 'v' then
                                    DoV(Parts.Get(2), Parts.Get(4))
                                else
                                    DoU(Parts.Get(2), Parts.Get(4));
                            else
                                GLPost.HeldWrite(Holder, T, Parts.Get(2), Parts.Get(4));
                        end;
                end;
            end;
    end;

    // The preview state shape: insert a row and mark the table from a local variable that is gone when the procedure returns.
    local procedure StartX()
    var
        X: Record "GWM X";
    begin
        X.Init();
        X.Id := 50;
        X.Name := 'state';
        X.Insert();
        X.Consistent(false);
    end;

    procedure DoV(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RV.Reset();
        case Kind of
            'ren':
                begin
                    RV.Get(Row);
                    RV.Rename(Row + 100);
                    Log := 'id=' + Format(RV.Id) + ' name=' + RV.Name;
                end;
            'mall':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'ma' + Pos);
                    RV.ModifyAll(Amount, 5);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'mt' + Pos, true);
                    RV.ModifyAll(Amount, 6, true);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallu':
                begin
                    RV.ModifyAll(Amount, 7 + Row);
                    RV.FindFirst();
                    Log := 'first=' + Format(RV.Id) + '/' + Format(RV.Amount) + ' count=' + Format(RV.Count());
                end;
            'dall':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll(true);
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallu':
                begin
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                end;
            'imd':
                begin
                    RV.Init();
                    RV.Id := Row * 1000;
                    RV.Name := 'im' + Pos;
                    RV.Insert(true);
                    RV.Amount := 99;
                    RV.Modify(true);
                    RV.Get(Row);
                    RV.Delete(true);
                    Log := 'count=' + Format(RV.Count());
                end;
            'tmp':
                begin
                    TpV.Reset();
                    TpV.DeleteAll();
                    TpV.Init();
                    TpV.Id := Row * 10;
                    TpV.Name := 't1';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 1;
                    TpV.Name := 't2';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 2;
                    TpV.Name := 't3';
                    TpV.Insert(true);
                    TpV.Get(Row * 10);
                    TpV.Rename(Row * 10 + 5);
                    TpV.SetRange(Id, Row * 10 + 1);
                    TpV.ModifyAll(Name, 'tm', true);
                    TpV.Reset();
                    TpV.SetRange(Id, Row * 10 + 2);
                    TpV.DeleteAll(true);
                    TpV.Reset();
                    Log := 'count=' + Format(TpV.Count());
                    if TpV.FindSet() then
                        repeat
                            Log += ' ' + Format(TpV.Id) + ':' + TpV.Name;
                        until TpV.Next() = 0;
                    TpV.Reset();
                    TpV.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-v-' + Pos + ':' + Log);
    end;

    procedure DoU(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RU.Reset();
        case Kind of
            'ren':
                begin
                    RU.Get(Row);
                    RU.Rename(Row + 100);
                    Log := 'id=' + Format(RU.Id) + ' name=' + RU.Name;
                end;
            'mall':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'ma' + Pos);
                    RU.ModifyAll(Amount, 5);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'mt' + Pos, true);
                    RU.ModifyAll(Amount, 6, true);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallu':
                begin
                    RU.ModifyAll(Amount, 7 + Row);
                    RU.FindFirst();
                    Log := 'first=' + Format(RU.Id) + '/' + Format(RU.Amount) + ' count=' + Format(RU.Count());
                end;
            'dall':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll(true);
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallu':
                begin
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                end;
            'imd':
                begin
                    RU.Init();
                    RU.Id := Row * 1000;
                    RU.Name := 'im' + Pos;
                    RU.Insert(true);
                    RU.Amount := 99;
                    RU.Modify(true);
                    RU.Get(Row);
                    RU.Delete(true);
                    Log := 'count=' + Format(RU.Count());
                end;
            'tmp':
                begin
                    TpU.Reset();
                    TpU.DeleteAll();
                    TpU.Init();
                    TpU.Id := Row * 10;
                    TpU.Name := 't1';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 1;
                    TpU.Name := 't2';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 2;
                    TpU.Name := 't3';
                    TpU.Insert(true);
                    TpU.Get(Row * 10);
                    TpU.Rename(Row * 10 + 5);
                    TpU.SetRange(Id, Row * 10 + 1);
                    TpU.ModifyAll(Name, 'tm', true);
                    TpU.Reset();
                    TpU.SetRange(Id, Row * 10 + 2);
                    TpU.DeleteAll(true);
                    TpU.Reset();
                    Log := 'count=' + Format(TpU.Count());
                    if TpU.FindSet() then
                        repeat
                            Log += ' ' + Format(TpU.Id) + ':' + TpU.Name;
                        until TpU.Next() = 0;
                    TpU.Reset();
                    TpU.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-u-' + Pos + ':' + Log);
    end;
}

// Holder L: the record variables are locals of the procedures.
codeunit 78411 "GWM Ops L"
{
    procedure DoV(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        RV: Record "GWM V";
        TpV: Record "GWM V" temporary;
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RV.Reset();
        case Kind of
            'ren':
                begin
                    RV.Get(Row);
                    RV.Rename(Row + 100);
                    Log := 'id=' + Format(RV.Id) + ' name=' + RV.Name;
                end;
            'mall':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'ma' + Pos);
                    RV.ModifyAll(Amount, 5);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'mt' + Pos, true);
                    RV.ModifyAll(Amount, 6, true);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallu':
                begin
                    RV.ModifyAll(Amount, 7 + Row);
                    RV.FindFirst();
                    Log := 'first=' + Format(RV.Id) + '/' + Format(RV.Amount) + ' count=' + Format(RV.Count());
                end;
            'dall':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll(true);
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallu':
                begin
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                end;
            'imd':
                begin
                    RV.Init();
                    RV.Id := Row * 1000;
                    RV.Name := 'im' + Pos;
                    RV.Insert(true);
                    RV.Amount := 99;
                    RV.Modify(true);
                    RV.Get(Row);
                    RV.Delete(true);
                    Log := 'count=' + Format(RV.Count());
                end;
            'tmp':
                begin
                    TpV.Reset();
                    TpV.DeleteAll();
                    TpV.Init();
                    TpV.Id := Row * 10;
                    TpV.Name := 't1';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 1;
                    TpV.Name := 't2';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 2;
                    TpV.Name := 't3';
                    TpV.Insert(true);
                    TpV.Get(Row * 10);
                    TpV.Rename(Row * 10 + 5);
                    TpV.SetRange(Id, Row * 10 + 1);
                    TpV.ModifyAll(Name, 'tm', true);
                    TpV.Reset();
                    TpV.SetRange(Id, Row * 10 + 2);
                    TpV.DeleteAll(true);
                    TpV.Reset();
                    Log := 'count=' + Format(TpV.Count());
                    if TpV.FindSet() then
                        repeat
                            Log += ' ' + Format(TpV.Id) + ':' + TpV.Name;
                        until TpV.Next() = 0;
                    TpV.Reset();
                    TpV.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-v-' + Pos + ':' + Log);
    end;

    procedure DoU(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        RU: Record "GWM U";
        TpU: Record "GWM U" temporary;
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RU.Reset();
        case Kind of
            'ren':
                begin
                    RU.Get(Row);
                    RU.Rename(Row + 100);
                    Log := 'id=' + Format(RU.Id) + ' name=' + RU.Name;
                end;
            'mall':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'ma' + Pos);
                    RU.ModifyAll(Amount, 5);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'mt' + Pos, true);
                    RU.ModifyAll(Amount, 6, true);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallu':
                begin
                    RU.ModifyAll(Amount, 7 + Row);
                    RU.FindFirst();
                    Log := 'first=' + Format(RU.Id) + '/' + Format(RU.Amount) + ' count=' + Format(RU.Count());
                end;
            'dall':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll(true);
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallu':
                begin
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                end;
            'imd':
                begin
                    RU.Init();
                    RU.Id := Row * 1000;
                    RU.Name := 'im' + Pos;
                    RU.Insert(true);
                    RU.Amount := 99;
                    RU.Modify(true);
                    RU.Get(Row);
                    RU.Delete(true);
                    Log := 'count=' + Format(RU.Count());
                end;
            'tmp':
                begin
                    TpU.Reset();
                    TpU.DeleteAll();
                    TpU.Init();
                    TpU.Id := Row * 10;
                    TpU.Name := 't1';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 1;
                    TpU.Name := 't2';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 2;
                    TpU.Name := 't3';
                    TpU.Insert(true);
                    TpU.Get(Row * 10);
                    TpU.Rename(Row * 10 + 5);
                    TpU.SetRange(Id, Row * 10 + 1);
                    TpU.ModifyAll(Name, 'tm', true);
                    TpU.Reset();
                    TpU.SetRange(Id, Row * 10 + 2);
                    TpU.DeleteAll(true);
                    TpU.Reset();
                    Log := 'count=' + Format(TpU.Count());
                    if TpU.FindSet() then
                        repeat
                            Log += ' ' + Format(TpU.Id) + ':' + TpU.Name;
                        until TpU.Next() = 0;
                    TpU.Reset();
                    TpU.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-u-' + Pos + ':' + Log);
    end;

    procedure DoMisc(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Log: Text;
        Value: Text;
    begin
        case Kind of
            'iso':
                Log := Iso(Pos, DataScope::Module);
            'isoc':
                Log := Iso(Pos, DataScope::Company);
            'seq':
                case Pos of
                    'p':
                        begin
                            NumberSequence.Insert('GWM SEQ', 10, 5);
                            Log := 'inserted';
                        end;
                    'b':
                        Log := 'n1=' + Format(NumberSequence.Next('GWM SEQ')) + ' n2=' + Format(NumberSequence.Next('GWM SEQ'));
                    else begin
                        Log := 'cur=' + Format(NumberSequence.Current('GWM SEQ'));
                        NumberSequence.Restart('GWM SEQ', 100);
                        Log += ' next=' + Format(NumberSequence.Next('GWM SEQ'));
                    end;
                end;
            'seqdel':
                case Pos of
                    'p':
                        begin
                            NumberSequence.Insert('GWM SEQ', 10, 5);
                            Log := 'next=' + Format(NumberSequence.Next('GWM SEQ'));
                        end;
                    'b':
                        begin
                            NumberSequence.Delete('GWM SEQ');
                            Log := 'deleted';
                        end;
                    else
                        Log := 'exists=' + Format(NumberSequence.Exists('GWM SEQ'));
                end;
        end;
        Mode.WriteLog(Kind + '-x-' + Pos + ':' + Log);
    end;

    local procedure Iso(Pos: Text; Scope: DataScope): Text
    var
        Value: Text;
        Log: Text;
    begin
        IsolatedStorage.Set('gwm-' + Pos, 'val-' + Pos, Scope);
        Log := 'set-' + Pos;
        if Pos = 'b' then begin
            if IsolatedStorage.Contains('gwm-p', Scope) then
                Log += ' del-p=' + Format(IsolatedStorage.Delete('gwm-p', Scope));
        end;
        if Pos = 'a' then begin
            IsolatedStorage.Get('gwm-b', Scope, Value);
            Log += ' get-b=' + Value;
        end;
        Log += ' has=' + Format(IsolatedStorage.Contains('gwm-p', Scope)) + Format(IsolatedStorage.Contains('gwm-b', Scope)) + Format(IsolatedStorage.Contains('gwm-a', Scope));
        exit(Log);
    end;
}

// Holder H: globals of a codeunit held in a global of GWM GL Post (level 2 below the run codeunit); it holds GWM Deep.
codeunit 78412 "GWM Held"
{
    var
        Deep: Codeunit "GWM Deep";
        RV: Record "GWM V";
        RU: Record "GWM U";
        TpV: Record "GWM V" temporary;
        TpU: Record "GWM U" temporary;

    procedure Write(Level: Text; T: Text; Kind: Text; Pos: Text)
    begin
        if Level = 'D' then begin
            Deep.Write(Level, T, Kind, Pos);
            exit;
        end;
        if T = 'v' then
            DoV(Kind, Pos)
        else
            DoU(Kind, Pos);
    end;

    procedure DoV(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RV.Reset();
        case Kind of
            'ren':
                begin
                    RV.Get(Row);
                    RV.Rename(Row + 100);
                    Log := 'id=' + Format(RV.Id) + ' name=' + RV.Name;
                end;
            'mall':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'ma' + Pos);
                    RV.ModifyAll(Amount, 5);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'mt' + Pos, true);
                    RV.ModifyAll(Amount, 6, true);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallu':
                begin
                    RV.ModifyAll(Amount, 7 + Row);
                    RV.FindFirst();
                    Log := 'first=' + Format(RV.Id) + '/' + Format(RV.Amount) + ' count=' + Format(RV.Count());
                end;
            'dall':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll(true);
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallu':
                begin
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                end;
            'imd':
                begin
                    RV.Init();
                    RV.Id := Row * 1000;
                    RV.Name := 'im' + Pos;
                    RV.Insert(true);
                    RV.Amount := 99;
                    RV.Modify(true);
                    RV.Get(Row);
                    RV.Delete(true);
                    Log := 'count=' + Format(RV.Count());
                end;
            'tmp':
                begin
                    TpV.Reset();
                    TpV.DeleteAll();
                    TpV.Init();
                    TpV.Id := Row * 10;
                    TpV.Name := 't1';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 1;
                    TpV.Name := 't2';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 2;
                    TpV.Name := 't3';
                    TpV.Insert(true);
                    TpV.Get(Row * 10);
                    TpV.Rename(Row * 10 + 5);
                    TpV.SetRange(Id, Row * 10 + 1);
                    TpV.ModifyAll(Name, 'tm', true);
                    TpV.Reset();
                    TpV.SetRange(Id, Row * 10 + 2);
                    TpV.DeleteAll(true);
                    TpV.Reset();
                    Log := 'count=' + Format(TpV.Count());
                    if TpV.FindSet() then
                        repeat
                            Log += ' ' + Format(TpV.Id) + ':' + TpV.Name;
                        until TpV.Next() = 0;
                    TpV.Reset();
                    TpV.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-v-' + Pos + ':' + Log);
    end;

    procedure DoU(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RU.Reset();
        case Kind of
            'ren':
                begin
                    RU.Get(Row);
                    RU.Rename(Row + 100);
                    Log := 'id=' + Format(RU.Id) + ' name=' + RU.Name;
                end;
            'mall':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'ma' + Pos);
                    RU.ModifyAll(Amount, 5);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'mt' + Pos, true);
                    RU.ModifyAll(Amount, 6, true);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallu':
                begin
                    RU.ModifyAll(Amount, 7 + Row);
                    RU.FindFirst();
                    Log := 'first=' + Format(RU.Id) + '/' + Format(RU.Amount) + ' count=' + Format(RU.Count());
                end;
            'dall':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll(true);
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallu':
                begin
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                end;
            'imd':
                begin
                    RU.Init();
                    RU.Id := Row * 1000;
                    RU.Name := 'im' + Pos;
                    RU.Insert(true);
                    RU.Amount := 99;
                    RU.Modify(true);
                    RU.Get(Row);
                    RU.Delete(true);
                    Log := 'count=' + Format(RU.Count());
                end;
            'tmp':
                begin
                    TpU.Reset();
                    TpU.DeleteAll();
                    TpU.Init();
                    TpU.Id := Row * 10;
                    TpU.Name := 't1';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 1;
                    TpU.Name := 't2';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 2;
                    TpU.Name := 't3';
                    TpU.Insert(true);
                    TpU.Get(Row * 10);
                    TpU.Rename(Row * 10 + 5);
                    TpU.SetRange(Id, Row * 10 + 1);
                    TpU.ModifyAll(Name, 'tm', true);
                    TpU.Reset();
                    TpU.SetRange(Id, Row * 10 + 2);
                    TpU.DeleteAll(true);
                    TpU.Reset();
                    Log := 'count=' + Format(TpU.Count());
                    if TpU.FindSet() then
                        repeat
                            Log += ' ' + Format(TpU.Id) + ':' + TpU.Name;
                        until TpU.Next() = 0;
                    TpU.Reset();
                    TpU.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-u-' + Pos + ':' + Log);
    end;
}

// Holder D: globals of a codeunit held by GWM Held (level 3 below the run codeunit).
codeunit 78413 "GWM Deep"
{
    var
        RV: Record "GWM V";
        RU: Record "GWM U";
        TpV: Record "GWM V" temporary;
        TpU: Record "GWM U" temporary;

    procedure Write(Level: Text; T: Text; Kind: Text; Pos: Text)
    begin
        if T = 'v' then
            DoV(Kind, Pos)
        else
            DoU(Kind, Pos);
    end;

    procedure DoV(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RV.Reset();
        case Kind of
            'ren':
                begin
                    RV.Get(Row);
                    RV.Rename(Row + 100);
                    Log := 'id=' + Format(RV.Id) + ' name=' + RV.Name;
                end;
            'mall':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'ma' + Pos);
                    RV.ModifyAll(Amount, 5);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.ModifyAll(Name, 'mt' + Pos, true);
                    RV.ModifyAll(Amount, 6, true);
                    RV.FindFirst();
                    Log := 'name=' + RV.Name + ' amount=' + Format(RV.Amount);
                    RV.Reset();
                end;
            'mallu':
                begin
                    RV.ModifyAll(Amount, 7 + Row);
                    RV.FindFirst();
                    Log := 'first=' + Format(RV.Id) + '/' + Format(RV.Amount) + ' count=' + Format(RV.Count());
                end;
            'dall':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallt':
                begin
                    RV.SetRange(Id, Row);
                    RV.DeleteAll(true);
                    Log := 'count=' + Format(RV.Count());
                    RV.Reset();
                end;
            'dallu':
                begin
                    RV.DeleteAll();
                    Log := 'count=' + Format(RV.Count());
                end;
            'imd':
                begin
                    RV.Init();
                    RV.Id := Row * 1000;
                    RV.Name := 'im' + Pos;
                    RV.Insert(true);
                    RV.Amount := 99;
                    RV.Modify(true);
                    RV.Get(Row);
                    RV.Delete(true);
                    Log := 'count=' + Format(RV.Count());
                end;
            'tmp':
                begin
                    TpV.Reset();
                    TpV.DeleteAll();
                    TpV.Init();
                    TpV.Id := Row * 10;
                    TpV.Name := 't1';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 1;
                    TpV.Name := 't2';
                    TpV.Insert(true);
                    TpV.Id := Row * 10 + 2;
                    TpV.Name := 't3';
                    TpV.Insert(true);
                    TpV.Get(Row * 10);
                    TpV.Rename(Row * 10 + 5);
                    TpV.SetRange(Id, Row * 10 + 1);
                    TpV.ModifyAll(Name, 'tm', true);
                    TpV.Reset();
                    TpV.SetRange(Id, Row * 10 + 2);
                    TpV.DeleteAll(true);
                    TpV.Reset();
                    Log := 'count=' + Format(TpV.Count());
                    if TpV.FindSet() then
                        repeat
                            Log += ' ' + Format(TpV.Id) + ':' + TpV.Name;
                        until TpV.Next() = 0;
                    TpV.Reset();
                    TpV.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-v-' + Pos + ':' + Log);
    end;

    procedure DoU(Kind: Text; Pos: Text)
    var
        Mode: Codeunit "GWM Mode";
        Row: Integer;
        Log: Text;
    begin
        Row := Mode.RowOf(Pos);
        RU.Reset();
        case Kind of
            'ren':
                begin
                    RU.Get(Row);
                    RU.Rename(Row + 100);
                    Log := 'id=' + Format(RU.Id) + ' name=' + RU.Name;
                end;
            'mall':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'ma' + Pos);
                    RU.ModifyAll(Amount, 5);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.ModifyAll(Name, 'mt' + Pos, true);
                    RU.ModifyAll(Amount, 6, true);
                    RU.FindFirst();
                    Log := 'name=' + RU.Name + ' amount=' + Format(RU.Amount);
                    RU.Reset();
                end;
            'mallu':
                begin
                    RU.ModifyAll(Amount, 7 + Row);
                    RU.FindFirst();
                    Log := 'first=' + Format(RU.Id) + '/' + Format(RU.Amount) + ' count=' + Format(RU.Count());
                end;
            'dall':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallt':
                begin
                    RU.SetRange(Id, Row);
                    RU.DeleteAll(true);
                    Log := 'count=' + Format(RU.Count());
                    RU.Reset();
                end;
            'dallu':
                begin
                    RU.DeleteAll();
                    Log := 'count=' + Format(RU.Count());
                end;
            'imd':
                begin
                    RU.Init();
                    RU.Id := Row * 1000;
                    RU.Name := 'im' + Pos;
                    RU.Insert(true);
                    RU.Amount := 99;
                    RU.Modify(true);
                    RU.Get(Row);
                    RU.Delete(true);
                    Log := 'count=' + Format(RU.Count());
                end;
            'tmp':
                begin
                    TpU.Reset();
                    TpU.DeleteAll();
                    TpU.Init();
                    TpU.Id := Row * 10;
                    TpU.Name := 't1';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 1;
                    TpU.Name := 't2';
                    TpU.Insert(true);
                    TpU.Id := Row * 10 + 2;
                    TpU.Name := 't3';
                    TpU.Insert(true);
                    TpU.Get(Row * 10);
                    TpU.Rename(Row * 10 + 5);
                    TpU.SetRange(Id, Row * 10 + 1);
                    TpU.ModifyAll(Name, 'tm', true);
                    TpU.Reset();
                    TpU.SetRange(Id, Row * 10 + 2);
                    TpU.DeleteAll(true);
                    TpU.Reset();
                    Log := 'count=' + Format(TpU.Count());
                    if TpU.FindSet() then
                        repeat
                            Log += ' ' + Format(TpU.Id) + ':' + TpU.Name;
                        until TpU.Next() = 0;
                    TpU.Reset();
                    TpU.DeleteAll();
                end;
        end;
        Mode.WriteLog(Kind + '-u-' + Pos + ':' + Log);
    end;
}

codeunit 78414 "GWM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "GWM Mode";

    // Every cell starts with committed rows: GWM D (Invoice, 1) i1, (Invoice, 2) i2, (Order, 1) o1; GWM V and GWM U rows 1 to 4
    // (v1..v4 with Amount 10, u1..u4 with Amount 20); GWM X empty; no isolated storage key gwm-p, gwm-b, gwm-a; no number sequence GWM SEQ.
    local procedure Initialize(Steps: Text)
    var
        X: Record "GWM X";
        V: Record "GWM V";
        U: Record "GWM U";
        D: Record "GWM D";
        i: Integer;
        KeyName: Text;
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
        for i := 1 to 4 do begin
            V.Init();
            V.Id := i;
            V.Name := 'v' + Format(i);
            V.Amount := 10;
            V.Insert();
            U.Init();
            U.Id := i;
            U.Name := 'u' + Format(i);
            U.Amount := 20;
            U.Insert();
        end;
        foreach KeyName in Keys() do begin
            if IsolatedStorage.Contains(KeyName, DataScope::Module) then
                IsolatedStorage.Delete(KeyName, DataScope::Module);
            if IsolatedStorage.Contains(KeyName, DataScope::Company) then
                IsolatedStorage.Delete(KeyName, DataScope::Company);
        end;
        if NumberSequence.Exists('GWM SEQ') then
            NumberSequence.Delete('GWM SEQ');
        Commit();
        ClearLastError();
        Mode.Set(Steps);
    end;

    local procedure Keys() Result: List of [Text]
    begin
        Result.Add('gwm-p');
        Result.Add('gwm-b');
        Result.Add('gwm-a');
    end;

    local procedure InsertD(DocKind: Enum "GWM Kind"; No: Code[20]; NewName: Text[30])
    var
        D: Record "GWM D";
    begin
        D.Init();
        D."Doc Kind" := DocKind;
        D."No." := No;
        D.Name := NewName;
        D.Insert();
    end;

    [TryFunction]
    local procedure TryCurrent(var Value: Integer)
    begin
        Value := NumberSequence.Current('GWM SEQ');
    end;

    // The state a commit made durable (the later Commit of the caller keeps what the run left): an unrelated error undoes every
    // write since the last commit.
    local procedure DurableRows(): Text
    var
        X: Record "GWM X";
        V: Record "GWM V";
        U: Record "GWM U";
        D: Record "GWM D";
        Result: Text;
        Cur: Integer;
        KeyName: Text;
        Value: Text;
    begin
        asserterror Error('unrelated');
        ClearLastError();
        Result := StrSubstNo('x=%1 d=%2', X.Count(), D.Count());
        Result += ' v=[';
        if V.FindSet() then
            repeat
                Result += StrSubstNo('%1:%2/%3 ', V.Id, V.Name, V.Amount);
            until V.Next() = 0;
        Result += '] u=[';
        if U.FindSet() then
            repeat
                Result += StrSubstNo('%1:%2/%3 ', U.Id, U.Name, U.Amount);
            until U.Next() = 0;
        Result += ']';
        Result += ' iso=';
        foreach KeyName in Keys() do begin
            Result += Format(IsolatedStorage.Contains(KeyName, DataScope::Module)) + Format(IsolatedStorage.Contains(KeyName, DataScope::Company)) + '.';
            if IsolatedStorage.Get(KeyName, DataScope::Module, Value) then
                Result += Value + '.';
            if IsolatedStorage.Get(KeyName, DataScope::Company, Value) then
                Result += Value + '.';
        end;
        Result += ' seq=' + Format(NumberSequence.Exists('GWM SEQ'));
        if NumberSequence.Exists('GWM SEQ') then begin
            if TryCurrent(Cur) then
                Result += '/cur=' + Format(Cur)
            else
                Result += '/cur-error';
        end;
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
        D: Record "GWM D";
        InvoiceCard: TestPage "GWM Invoice Card";
    begin
        D.Get(D."Doc Kind"::Invoice, '1');
        case Path of
            'Preview':
                begin
                    InvoiceCard.Trap();
                    Page.Run(Page::"GWM Invoice Card", D);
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

    // One cell: the run under asserterror, its logs, a later Commit, the durable state.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Path: Text; Steps: Text)
    begin
        Initialize(Steps);
        asserterror DocThenEnd(Path);
        Observer.ObserveError('run end');
        Observer.Observe('run log', Mode.GetRunLog());
        Observer.Observe('write log', Mode.GetWriteLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable', DurableRows());
        Cleanup();
    end;

    // Leaves no number sequence and no isolated storage key behind.
    local procedure Cleanup()
    var
        KeyName: Text;
    begin
        foreach KeyName in Keys() do begin
            if IsolatedStorage.Contains(KeyName, DataScope::Module) then
                IsolatedStorage.Delete(KeyName, DataScope::Module);
            if IsolatedStorage.Contains(KeyName, DataScope::Company) then
                IsolatedStorage.Delete(KeyName, DataScope::Company);
        end;
        if NumberSequence.Exists('GWM SEQ') then
            NumberSequence.Delete('GWM SEQ');
        Commit();
    end;

    [Test]
    procedure WM_Preview_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,mf,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,ml,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,mf');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,ml');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,mf,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,ml,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,mf');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,ml');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Lv-p,mf,w-ren-Lv-b,mf,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Lv-p,mf,w-ren-Lv-b,ml,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Lv-p,mf,w-ren-Lv-b,mf,w-ren-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Lv-p,mf,w-ren-Lv-b,ml,w-ren-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 102:v2/10 103:v3/10 104:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Lu-p,mf,w-ren-Lu-b,mf,w-ren-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Lu-p,mf,w-ren-Lu-b,ml,w-ren-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Lu-p,mf,w-ren-Lu-b,mf,w-ren-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Lu-p,mf,w-ren-Lu-b,ml,w-ren-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 102:u2/20 103:u3/20 104:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Gv-p,mf,w-ren-Gv-b,mf,w-ren-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Gv-p,mf,w-ren-Gv-b,ml,w-ren-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Gv-p,mf,w-ren-Gv-b,mf,w-ren-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Gv-p,mf,w-ren-Gv-b,ml,w-ren-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 102:v2/10 103:v3/10 104:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Gu-p,mf,w-ren-Gu-b,mf,w-ren-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Gu-p,mf,w-ren-Gu-b,ml,w-ren-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Gu-p,mf,w-ren-Gu-b,mf,w-ren-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Gu-p,mf,w-ren-Gu-b,ml,w-ren-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 102:u2/20 103:u3/20 104:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Hv-p,mf,w-ren-Hv-b,mf,w-ren-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Hv-p,mf,w-ren-Hv-b,ml,w-ren-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Hv-p,mf,w-ren-Hv-b,mf,w-ren-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Hv-p,mf,w-ren-Hv-b,ml,w-ren-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 102:v2/10 103:v3/10 104:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Hu-p,mf,w-ren-Hu-b,mf,w-ren-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Hu-p,mf,w-ren-Hu-b,ml,w-ren-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Hu-p,mf,w-ren-Hu-b,mf,w-ren-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Hu-p,mf,w-ren-Hu-b,ml,w-ren-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 102:u2/20 103:u3/20 104:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Dv-p,mf,w-ren-Dv-b,mf,w-ren-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Dv-p,mf,w-ren-Dv-b,ml,w-ren-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Dv-p,mf,w-ren-Dv-b,mf,w-ren-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Dv-p,mf,w-ren-Dv-b,ml,w-ren-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 102:v2/10 103:v3/10 104:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Du-p,mf,w-ren-Du-b,mf,w-ren-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-ren-Du-p,mf,w-ren-Du-b,ml,w-ren-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Du-p,mf,w-ren-Du-b,mf,w-ren-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Du-p,mf,w-ren-Du-b,ml,w-ren-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 102:u2/20 103:u3/20 104:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Lv-p,mf,w-mall-Lv-b,mf,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Lv-p,mf,w-mall-Lv-b,ml,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Lv-p,mf,w-mall-Lv-b,mf,w-mall-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Lv-p,mf,w-mall-Lv-b,ml,w-mall-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:map/5 3:mab/5 4:maa/5 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Lu-p,mf,w-mall-Lu-b,mf,w-mall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Lu-p,mf,w-mall-Lu-b,ml,w-mall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Lu-p,mf,w-mall-Lu-b,mf,w-mall-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Lu-p,mf,w-mall-Lu-b,ml,w-mall-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:map/5 3:mab/5 4:maa/5 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Gv-p,mf,w-mall-Gv-b,mf,w-mall-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Gv-p,mf,w-mall-Gv-b,ml,w-mall-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Gv-p,mf,w-mall-Gv-b,mf,w-mall-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Gv-p,mf,w-mall-Gv-b,ml,w-mall-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:map/5 3:mab/5 4:maa/5 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Gu-p,mf,w-mall-Gu-b,mf,w-mall-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Gu-p,mf,w-mall-Gu-b,ml,w-mall-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Gu-p,mf,w-mall-Gu-b,mf,w-mall-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Gu-p,mf,w-mall-Gu-b,ml,w-mall-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:map/5 3:mab/5 4:maa/5 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Hv-p,mf,w-mall-Hv-b,mf,w-mall-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Hv-p,mf,w-mall-Hv-b,ml,w-mall-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Hv-p,mf,w-mall-Hv-b,mf,w-mall-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Hv-p,mf,w-mall-Hv-b,ml,w-mall-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:map/5 3:mab/5 4:maa/5 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Hu-p,mf,w-mall-Hu-b,mf,w-mall-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Hu-p,mf,w-mall-Hu-b,ml,w-mall-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Hu-p,mf,w-mall-Hu-b,mf,w-mall-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Hu-p,mf,w-mall-Hu-b,ml,w-mall-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:map/5 3:mab/5 4:maa/5 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Dv-p,mf,w-mall-Dv-b,mf,w-mall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Dv-p,mf,w-mall-Dv-b,ml,w-mall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Dv-p,mf,w-mall-Dv-b,mf,w-mall-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Dv-p,mf,w-mall-Dv-b,ml,w-mall-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:map/5 3:mab/5 4:maa/5 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Du-p,mf,w-mall-Du-b,mf,w-mall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mall-Du-p,mf,w-mall-Du-b,ml,w-mall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Du-p,mf,w-mall-Du-b,mf,w-mall-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Du-p,mf,w-mall-Du-b,ml,w-mall-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:map/5 3:mab/5 4:maa/5 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Lv-p,mf,w-mallt-Lv-b,mf,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Lv-p,mf,w-mallt-Lv-b,ml,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,mf,w-mallt-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,ml,w-mallt-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:mtp/6 3:mtb/6 4:mta/6 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Lu-p,mf,w-mallt-Lu-b,mf,w-mallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Lu-p,mf,w-mallt-Lu-b,ml,w-mallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Lu-p,mf,w-mallt-Lu-b,mf,w-mallt-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Lu-p,mf,w-mallt-Lu-b,ml,w-mallt-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:mtp/6 3:mtb/6 4:mta/6 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Gv-p,mf,w-mallt-Gv-b,mf,w-mallt-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Gv-p,mf,w-mallt-Gv-b,ml,w-mallt-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Gv-p,mf,w-mallt-Gv-b,mf,w-mallt-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Gv-p,mf,w-mallt-Gv-b,ml,w-mallt-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:mtp/6 3:mtb/6 4:mta/6 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Gu-p,mf,w-mallt-Gu-b,mf,w-mallt-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Gu-p,mf,w-mallt-Gu-b,ml,w-mallt-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Gu-p,mf,w-mallt-Gu-b,mf,w-mallt-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Gu-p,mf,w-mallt-Gu-b,ml,w-mallt-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:mtp/6 3:mtb/6 4:mta/6 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Hv-p,mf,w-mallt-Hv-b,mf,w-mallt-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Hv-p,mf,w-mallt-Hv-b,ml,w-mallt-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Hv-p,mf,w-mallt-Hv-b,mf,w-mallt-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Hv-p,mf,w-mallt-Hv-b,ml,w-mallt-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:mtp/6 3:mtb/6 4:mta/6 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Hu-p,mf,w-mallt-Hu-b,mf,w-mallt-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Hu-p,mf,w-mallt-Hu-b,ml,w-mallt-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Hu-p,mf,w-mallt-Hu-b,mf,w-mallt-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Hu-p,mf,w-mallt-Hu-b,ml,w-mallt-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:mtp/6 3:mtb/6 4:mta/6 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Dv-p,mf,w-mallt-Dv-b,mf,w-mallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Dv-p,mf,w-mallt-Dv-b,ml,w-mallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Dv-p,mf,w-mallt-Dv-b,mf,w-mallt-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Dv-p,mf,w-mallt-Dv-b,ml,w-mallt-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:mtp/6 3:mtb/6 4:mta/6 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Du-p,mf,w-mallt-Du-b,mf,w-mallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-mallt-Du-p,mf,w-mallt-Du-b,ml,w-mallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Du-p,mf,w-mallt-Du-b,mf,w-mallt-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Du-p,mf,w-mallt-Du-b,ml,w-mallt-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:mtp/6 3:mtb/6 4:mta/6 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Lv-p,mf,w-dall-Lv-b,mf,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Lv-p,mf,w-dall-Lv-b,ml,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Lv-p,mf,w-dall-Lv-b,mf,w-dall-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Lv-p,mf,w-dall-Lv-b,ml,w-dall-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Lu-p,mf,w-dall-Lu-b,mf,w-dall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Lu-p,mf,w-dall-Lu-b,ml,w-dall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Lu-p,mf,w-dall-Lu-b,mf,w-dall-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Lu-p,mf,w-dall-Lu-b,ml,w-dall-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Gv-p,mf,w-dall-Gv-b,mf,w-dall-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Gv-p,mf,w-dall-Gv-b,ml,w-dall-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Gv-p,mf,w-dall-Gv-b,mf,w-dall-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Gv-p,mf,w-dall-Gv-b,ml,w-dall-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Gu-p,mf,w-dall-Gu-b,mf,w-dall-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Gu-p,mf,w-dall-Gu-b,ml,w-dall-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Gu-p,mf,w-dall-Gu-b,mf,w-dall-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Gu-p,mf,w-dall-Gu-b,ml,w-dall-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Hv-p,mf,w-dall-Hv-b,mf,w-dall-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Hv-p,mf,w-dall-Hv-b,ml,w-dall-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Hv-p,mf,w-dall-Hv-b,mf,w-dall-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Hv-p,mf,w-dall-Hv-b,ml,w-dall-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Hu-p,mf,w-dall-Hu-b,mf,w-dall-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Hu-p,mf,w-dall-Hu-b,ml,w-dall-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Hu-p,mf,w-dall-Hu-b,mf,w-dall-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Hu-p,mf,w-dall-Hu-b,ml,w-dall-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Dv-p,mf,w-dall-Dv-b,mf,w-dall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Dv-p,mf,w-dall-Dv-b,ml,w-dall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Dv-p,mf,w-dall-Dv-b,mf,w-dall-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Dv-p,mf,w-dall-Dv-b,ml,w-dall-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Du-p,mf,w-dall-Du-b,mf,w-dall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dall-Du-p,mf,w-dall-Du-b,ml,w-dall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Du-p,mf,w-dall-Du-b,mf,w-dall-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Du-p,mf,w-dall-Du-b,ml,w-dall-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Lv-p,mf,w-dallt-Lv-b,mf,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Lv-p,mf,w-dallt-Lv-b,ml,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,mf,w-dallt-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,ml,w-dallt-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Lu-p,mf,w-dallt-Lu-b,mf,w-dallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Lu-p,mf,w-dallt-Lu-b,ml,w-dallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Lu-p,mf,w-dallt-Lu-b,mf,w-dallt-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Lu-p,mf,w-dallt-Lu-b,ml,w-dallt-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Gv-p,mf,w-dallt-Gv-b,mf,w-dallt-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Gv-p,mf,w-dallt-Gv-b,ml,w-dallt-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Gv-p,mf,w-dallt-Gv-b,mf,w-dallt-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Gv-p,mf,w-dallt-Gv-b,ml,w-dallt-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Gu-p,mf,w-dallt-Gu-b,mf,w-dallt-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Gu-p,mf,w-dallt-Gu-b,ml,w-dallt-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Gu-p,mf,w-dallt-Gu-b,mf,w-dallt-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Gu-p,mf,w-dallt-Gu-b,ml,w-dallt-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Hv-p,mf,w-dallt-Hv-b,mf,w-dallt-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Hv-p,mf,w-dallt-Hv-b,ml,w-dallt-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Hv-p,mf,w-dallt-Hv-b,mf,w-dallt-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Hv-p,mf,w-dallt-Hv-b,ml,w-dallt-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Hu-p,mf,w-dallt-Hu-b,mf,w-dallt-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Hu-p,mf,w-dallt-Hu-b,ml,w-dallt-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Hu-p,mf,w-dallt-Hu-b,mf,w-dallt-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Hu-p,mf,w-dallt-Hu-b,ml,w-dallt-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Dv-p,mf,w-dallt-Dv-b,mf,w-dallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Dv-p,mf,w-dallt-Dv-b,ml,w-dallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Dv-p,mf,w-dallt-Dv-b,mf,w-dallt-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Dv-p,mf,w-dallt-Dv-b,ml,w-dallt-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Du-p,mf,w-dallt-Du-b,mf,w-dallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-dallt-Du-p,mf,w-dallt-Du-b,ml,w-dallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Du-p,mf,w-dallt-Du-b,mf,w-dallt-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Du-p,mf,w-dallt-Du-b,ml,w-dallt-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Lv-b,mf,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Lv-b,ml,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Lv-b,mf,w-mallu-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Lv-b,ml,w-mallu-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/11 2:v2/11 3:v3/11 4:v4/11 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Lu-b,mf,w-mallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Lu-b,ml,w-mallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Lu-b,mf,w-mallu-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Lu-b,ml,w-mallu-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/11 2:u2/11 3:u3/11 4:u4/11 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Gv-b,mf,w-mallu-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Gv-b,ml,w-mallu-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Gv-b,mf,w-mallu-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Gv-b,ml,w-mallu-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/11 2:v2/11 3:v3/11 4:v4/11 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Gu-b,mf,w-mallu-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Gu-b,ml,w-mallu-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Gu-b,mf,w-mallu-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Gu-b,ml,w-mallu-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/11 2:u2/11 3:u3/11 4:u4/11 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Hv-b,mf,w-mallu-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Hv-b,ml,w-mallu-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Hv-b,mf,w-mallu-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Hv-b,ml,w-mallu-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/11 2:v2/11 3:v3/11 4:v4/11 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Hu-b,mf,w-mallu-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Hu-b,ml,w-mallu-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Hu-b,mf,w-mallu-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Hu-b,ml,w-mallu-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/11 2:u2/11 3:u3/11 4:u4/11 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Dv-b,mf,w-mallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Dv-b,ml,w-mallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Dv-b,mf,w-mallu-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Dv-b,ml,w-mallu-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/11 2:v2/11 3:v3/11 4:v4/11 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Du-b,mf,w-mallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-mallu-Du-b,ml,w-mallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Du-b,mf,w-mallu-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Du-b,ml,w-mallu-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/11 2:u2/11 3:u3/11 4:u4/11 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Lv-b,mf,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Lv-b,ml,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Lv-b,mf,w-dallu-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Lv-b,ml,w-dallu-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Lu-b,mf,w-dallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Lu-b,ml,w-dallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Lu-b,mf,w-dallu-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Lu-b,ml,w-dallu-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Gv-b,mf,w-dallu-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Gv-b,ml,w-dallu-Gv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Gv-b,mf,w-dallu-Gv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Gv-b,ml,w-dallu-Gv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Gu-b,mf,w-dallu-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Gu-b,ml,w-dallu-Gu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Gu-b,mf,w-dallu-Gu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_GU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Gu-b,ml,w-dallu-Gu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Hv-b,mf,w-dallu-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Hv-b,ml,w-dallu-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Hv-b,mf,w-dallu-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Hv-b,ml,w-dallu-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Hu-b,mf,w-dallu-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Hu-b,ml,w-dallu-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Hu-b,mf,w-dallu-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Hu-b,ml,w-dallu-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Dv-b,mf,w-dallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Dv-b,ml,w-dallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Dv-b,mf,w-dallu-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Dv-b,ml,w-dallu-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Du-b,mf,w-dallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,mf,w-dallu-Du-b,ml,w-dallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Du-b,mf,w-dallu-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Du-b,ml,w-dallu-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Lv-p,mf,w-ren-Lv-b,mf,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Lv-p,mf,w-ren-Lv-b,ml,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Lv-p,mf,w-ren-Lv-b,mf,w-ren-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Lv-p,mf,w-ren-Lv-b,ml,w-ren-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 102:v2/10 103:v3/10 104:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Lu-p,mf,w-ren-Lu-b,mf,w-ren-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Lu-p,mf,w-ren-Lu-b,ml,w-ren-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Lu-p,mf,w-ren-Lu-b,mf,w-ren-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Lu-p,mf,w-ren-Lu-b,ml,w-ren-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 102:u2/20 103:u3/20 104:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Dv-p,mf,w-ren-Dv-b,mf,w-ren-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Dv-p,mf,w-ren-Dv-b,ml,w-ren-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Dv-p,mf,w-ren-Dv-b,mf,w-ren-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Dv-p,mf,w-ren-Dv-b,ml,w-ren-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 102:v2/10 103:v3/10 104:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Du-p,mf,w-ren-Du-b,mf,w-ren-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-ren-Du-p,mf,w-ren-Du-b,ml,w-ren-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Du-p,mf,w-ren-Du-b,mf,w-ren-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Du-p,mf,w-ren-Du-b,ml,w-ren-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-u2>102;ren-u-p:id=102 name=u2;ren-u3>103;ren-u-b:id=103 name=u3;ren-u4>104;ren-u-a:id=104 name=u4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 102:u2/20 103:u3/20 104:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Lv-p,mf,w-mall-Lv-b,mf,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Lv-p,mf,w-mall-Lv-b,ml,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Lv-p,mf,w-mall-Lv-b,mf,w-mall-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Lv-p,mf,w-mall-Lv-b,ml,w-mall-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:map/5 3:mab/5 4:maa/5 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Lu-p,mf,w-mall-Lu-b,mf,w-mall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Lu-p,mf,w-mall-Lu-b,ml,w-mall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Lu-p,mf,w-mall-Lu-b,mf,w-mall-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Lu-p,mf,w-mall-Lu-b,ml,w-mall-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:map/5 3:mab/5 4:maa/5 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Dv-p,mf,w-mall-Dv-b,mf,w-mall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Dv-p,mf,w-mall-Dv-b,ml,w-mall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Dv-p,mf,w-mall-Dv-b,mf,w-mall-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Dv-p,mf,w-mall-Dv-b,ml,w-mall-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:map/5 3:mab/5 4:maa/5 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Du-p,mf,w-mall-Du-b,mf,w-mall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mall-Du-p,mf,w-mall-Du-b,ml,w-mall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Du-p,mf,w-mall-Du-b,mf,w-mall-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Du-p,mf,w-mall-Du-b,ml,w-mall-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-u-p:name=map amount=5;mall-u-b:name=mab amount=5;mall-u-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:map/5 3:mab/5 4:maa/5 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Lv-p,mf,w-mallt-Lv-b,mf,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Lv-p,mf,w-mallt-Lv-b,ml,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,mf,w-mallt-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,ml,w-mallt-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:mtp/6 3:mtb/6 4:mta/6 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Lu-p,mf,w-mallt-Lu-b,mf,w-mallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Lu-p,mf,w-mallt-Lu-b,ml,w-mallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Lu-p,mf,w-mallt-Lu-b,mf,w-mallt-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Lu-p,mf,w-mallt-Lu-b,ml,w-mallt-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:mtp/6 3:mtb/6 4:mta/6 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Dv-p,mf,w-mallt-Dv-b,mf,w-mallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Dv-p,mf,w-mallt-Dv-b,ml,w-mallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Dv-p,mf,w-mallt-Dv-b,mf,w-mallt-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Dv-p,mf,w-mallt-Dv-b,ml,w-mallt-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:mtp/6 3:mtb/6 4:mta/6 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Du-p,mf,w-mallt-Du-b,mf,w-mallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-mallt-Du-p,mf,w-mallt-Du-b,ml,w-mallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Du-p,mf,w-mallt-Du-b,mf,w-mallt-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Du-p,mf,w-mallt-Du-b,ml,w-mallt-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-u2;mod-u2;mallt-u-p:name=mtp amount=6;mod-u3;mod-u3;mallt-u-b:name=mtb amount=6;mod-u4;mod-u4;mallt-u-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:mtp/6 3:mtb/6 4:mta/6 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Lv-p,mf,w-dall-Lv-b,mf,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Lv-p,mf,w-dall-Lv-b,ml,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Lv-p,mf,w-dall-Lv-b,mf,w-dall-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Lv-p,mf,w-dall-Lv-b,ml,w-dall-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Lu-p,mf,w-dall-Lu-b,mf,w-dall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Lu-p,mf,w-dall-Lu-b,ml,w-dall-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Lu-p,mf,w-dall-Lu-b,mf,w-dall-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Lu-p,mf,w-dall-Lu-b,ml,w-dall-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Dv-p,mf,w-dall-Dv-b,mf,w-dall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Dv-p,mf,w-dall-Dv-b,ml,w-dall-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Dv-p,mf,w-dall-Dv-b,mf,w-dall-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Dv-p,mf,w-dall-Dv-b,ml,w-dall-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Du-p,mf,w-dall-Du-b,mf,w-dall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dall-Du-p,mf,w-dall-Du-b,ml,w-dall-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Du-p,mf,w-dall-Du-b,mf,w-dall-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Du-p,mf,w-dall-Du-b,ml,w-dall-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-u-p:count=0;dall-u-b:count=0;dall-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Lv-p,mf,w-dallt-Lv-b,mf,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Lv-p,mf,w-dallt-Lv-b,ml,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,mf,w-dallt-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,ml,w-dallt-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Lu-p,mf,w-dallt-Lu-b,mf,w-dallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Lu-p,mf,w-dallt-Lu-b,ml,w-dallt-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Lu-p,mf,w-dallt-Lu-b,mf,w-dallt-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Lu-p,mf,w-dallt-Lu-b,ml,w-dallt-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Dv-p,mf,w-dallt-Dv-b,mf,w-dallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Dv-p,mf,w-dallt-Dv-b,ml,w-dallt-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Dv-p,mf,w-dallt-Dv-b,mf,w-dallt-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Dv-p,mf,w-dallt-Dv-b,ml,w-dallt-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Du-p,mf,w-dallt-Du-b,mf,w-dallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-dallt-Du-p,mf,w-dallt-Du-b,ml,w-dallt-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Du-p,mf,w-dallt-Du-b,mf,w-dallt-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Du-p,mf,w-dallt-Du-b,ml,w-dallt-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-u2;dallt-u-p:count=0;del-u3;dallt-u-b:count=0;del-u4;dallt-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Lv-b,mf,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Lv-b,ml,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Lv-b,mf,w-mallu-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Lv-b,ml,w-mallu-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/11 2:v2/11 3:v3/11 4:v4/11 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Lu-b,mf,w-mallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Lu-b,ml,w-mallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Lu-b,mf,w-mallu-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Lu-b,ml,w-mallu-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/11 2:u2/11 3:u3/11 4:u4/11 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Dv-b,mf,w-mallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Dv-b,ml,w-mallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Dv-b,mf,w-mallu-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Dv-b,ml,w-mallu-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/11 2:v2/11 3:v3/11 4:v4/11 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Du-b,mf,w-mallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-mallu-Du-b,ml,w-mallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Du-b,mf,w-mallu-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Du-b,ml,w-mallu-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-u-b:first=1/10 count=4;mallu-u-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/11 2:u2/11 3:u3/11 4:u4/11 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Lv-b,mf,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Lv-b,ml,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Lv-b,mf,w-dallu-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Lv-b,ml,w-dallu-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Lu-b,mf,w-dallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Lu-b,ml,w-dallu-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Lu-b,mf,w-dallu-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Lu-b,ml,w-dallu-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Dv-b,mf,w-dallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Dv-b,ml,w-dallu-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Dv-b,mf,w-dallu-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Dv-b,ml,w-dallu-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Du-b,mf,w-dallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,mf,w-dallu-Du-b,ml,w-dallu-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Du-b,mf,w-dallu-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Du-b,ml,w-dallu-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-u-b:count=0;dallu-u-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Lv-p,mf,w-tmp-Lv-b,mf,w-tmp-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Lv-p,mf,w-tmp-Lv-b,ml,w-tmp-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Lv-p,mf,w-tmp-Lv-b,mf,w-tmp-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Lv-p,mf,w-tmp-Lv-b,ml,w-tmp-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Hv-p,mf,w-tmp-Hv-b,mf,w-tmp-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Hv-p,mf,w-tmp-Hv-b,ml,w-tmp-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Hv-p,mf,w-tmp-Hv-b,mf,w-tmp-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Hv-p,mf,w-tmp-Hv-b,ml,w-tmp-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-imd-Dv-p,mf,w-imd-Dv-b,mf,w-imd-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-imd-Dv-p,mf,w-imd-Dv-b,ml,w-imd-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-imd-Dv-p,mf,w-imd-Dv-b,mf,w-imd-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-imd-Dv-p,mf,w-imd-Dv-b,ml,w-imd-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2000:imp/99 3000:imb/99 4000:ima/99 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Lu-p,mf,w-tmp-Lu-b,mf,w-tmp-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Lu-p,mf,w-tmp-Lu-b,ml,w-tmp-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Lu-p,mf,w-tmp-Lu-b,mf,w-tmp-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Lu-p,mf,w-tmp-Lu-b,ml,w-tmp-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Hu-p,mf,w-tmp-Hu-b,mf,w-tmp-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-tmp-Hu-p,mf,w-tmp-Hu-b,ml,w-tmp-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Hu-p,mf,w-tmp-Hu-b,mf,w-tmp-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_tmp_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-tmp-Hu-p,mf,w-tmp-Hu-b,ml,w-tmp-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-imd-Du-p,mf,w-imd-Du-b,mf,w-imd-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-imd-Du-p,mf,w-imd-Du-b,ml,w-imd-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-imd-Du-p,mf,w-imd-Du-b,mf,w-imd-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_imd_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-imd-Du-p,mf,w-imd-Du-b,ml,w-imd-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2000:imp/99 3000:imb/99 4000:ima/99 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_iso_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-iso-Lx-p,mf,w-iso-Lx-b,mf,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_iso_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-iso-Lx-p,mf,w-iso-Lx-b,ml,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_iso_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-iso-Lx-p,mf,w-iso-Lx-b,mf,w-iso-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_iso_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-iso-Lx-p,mf,w-iso-Lx-b,ml,w-iso-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.YesNo.val-b.YesNo.val-a. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_isoc_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-isoc-Lx-p,mf,w-isoc-Lx-b,mf,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_isoc_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-isoc-Lx-p,mf,w-isoc-Lx-b,ml,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_isoc_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,mf,w-isoc-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_isoc_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,ml,w-isoc-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoYes.val-b.NoYes.val-a. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seq_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-seq-Lx-p,mf,w-seq-Lx-b,mf,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seq_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-seq-Lx-p,mf,w-seq-Lx-b,ml,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seq_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seq-Lx-p,mf,w-seq-Lx-b,mf,w-seq-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seq_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seq-Lx-p,mf,w-seq-Lx-b,ml,w-seq-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=Yes/cur=100');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seqdel_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-seqdel-Lx-p,mf,w-seqdel-Lx-b,mf,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seqdel_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'startx,w-seqdel-Lx-p,mf,w-seqdel-Lx-b,ml,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seqdel_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,mf,w-seqdel-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seqdel_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,ml,w-seqdel-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Lv-p,mf,w-tmp-Lv-b,mf,w-tmp-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Lv-p,mf,w-tmp-Lv-b,ml,w-tmp-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Lv-p,mf,w-tmp-Lv-b,mf,w-tmp-Lv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Lv-p,mf,w-tmp-Lv-b,ml,w-tmp-Lv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Hv-p,mf,w-tmp-Hv-b,mf,w-tmp-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Hv-p,mf,w-tmp-Hv-b,ml,w-tmp-Hv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Hv-p,mf,w-tmp-Hv-b,mf,w-tmp-Hv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Hv-p,mf,w-tmp-Hv-b,ml,w-tmp-Hv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v20;ins-v21;ins-v22;ren-v20>25;mod-v21;del-v22;tmp-v-p:count=2 21:tm 25:t1;ins-v30;ins-v31;ins-v32;ren-v30>35;mod-v31;del-v32;tmp-v-b:count=2 31:tm 35:t1;ins-v40;ins-v41;ins-v42;ren-v40>45;mod-v41;del-v42;tmp-v-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DV_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-imd-Dv-p,mf,w-imd-Dv-b,mf,w-imd-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DV_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-imd-Dv-p,mf,w-imd-Dv-b,ml,w-imd-Dv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DV_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-imd-Dv-p,mf,w-imd-Dv-b,mf,w-imd-Dv-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DV_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-imd-Dv-p,mf,w-imd-Dv-b,ml,w-imd-Dv-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-v2000;mod-v2000;del-v2;imd-v-p:count=4;ins-v3000;mod-v3000;del-v3;imd-v-b:count=4;ins-v4000;mod-v4000;del-v4;imd-v-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2000:imp/99 3000:imb/99 4000:ima/99 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Lu-p,mf,w-tmp-Lu-b,mf,w-tmp-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Lu-p,mf,w-tmp-Lu-b,ml,w-tmp-Lu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Lu-p,mf,w-tmp-Lu-b,mf,w-tmp-Lu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_LU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Lu-p,mf,w-tmp-Lu-b,ml,w-tmp-Lu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Hu-p,mf,w-tmp-Hu-b,mf,w-tmp-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-tmp-Hu-p,mf,w-tmp-Hu-b,ml,w-tmp-Hu-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Hu-p,mf,w-tmp-Hu-b,mf,w-tmp-Hu-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_tmp_HU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-tmp-Hu-p,mf,w-tmp-Hu-b,ml,w-tmp-Hu-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u20;ins-u21;ins-u22;ren-u20>25;mod-u21;del-u22;tmp-u-p:count=2 21:tm 25:t1;ins-u30;ins-u31;ins-u32;ren-u30>35;mod-u31;del-u32;tmp-u-b:count=2 31:tm 35:t1;ins-u40;ins-u41;ins-u42;ren-u40>45;mod-u41;del-u42;tmp-u-a:count=2 41:tm 45:t1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DU_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-imd-Du-p,mf,w-imd-Du-b,mf,w-imd-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DU_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-imd-Du-p,mf,w-imd-Du-b,ml,w-imd-Du-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DU_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-imd-Du-p,mf,w-imd-Du-b,mf,w-imd-Du-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_imd_DU_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-imd-Du-p,mf,w-imd-Du-b,ml,w-imd-Du-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ins-u2000;mod-u2000;del-u2;imd-u-p:count=4;ins-u3000;mod-u3000;del-u3;imd-u-b:count=4;ins-u4000;mod-u4000;del-u4;imd-u-a:count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2000:imp/99 3000:imb/99 4000:ima/99 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_iso_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-iso-Lx-p,mf,w-iso-Lx-b,mf,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_iso_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-iso-Lx-p,mf,w-iso-Lx-b,ml,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_iso_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-iso-Lx-p,mf,w-iso-Lx-b,mf,w-iso-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_iso_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-iso-Lx-p,mf,w-iso-Lx-b,ml,w-iso-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.YesNo.val-b.YesNo.val-a. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_isoc_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-isoc-Lx-p,mf,w-isoc-Lx-b,mf,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_isoc_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-isoc-Lx-p,mf,w-isoc-Lx-b,ml,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_isoc_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,mf,w-isoc-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_isoc_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,ml,w-isoc-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoYes.val-b.NoYes.val-a. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seq_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-seq-Lx-p,mf,w-seq-Lx-b,mf,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=Yes/cur=100');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seq_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-seq-Lx-p,mf,w-seq-Lx-b,ml,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=Yes/cur=100');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seq_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seq-Lx-p,mf,w-seq-Lx-b,mf,w-seq-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seq_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seq-Lx-p,mf,w-seq-Lx-b,ml,w-seq-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=Yes/cur=100');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seqdel_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-seqdel-Lx-p,mf,w-seqdel-Lx-b,mf,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seqdel_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'commit,w-seqdel-Lx-p,mf,w-seqdel-Lx-b,ml,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seqdel_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,mf,w-seqdel-Lx-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWM V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seqdel_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,ml,w-seqdel-Lx-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_None_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,mf,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_iso_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-iso-Lx-p,mf,w-iso-Lx-b,mf,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_isoc_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,mf,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seq_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seq-Lx-p,mf,w-seq-Lx-b,mf,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seqdel_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,mf,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Lv-p,mf,w-ren-Lv-b,mf,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Lv-p,mf,w-mall-Lv-b,mf,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,mf,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Lv-p,mf,w-dall-Lv-b,mf,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,mf,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Lv-b,mf,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Lv-b,mf,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_None_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,ml,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_iso_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-iso-Lx-p,mf,w-iso-Lx-b,ml,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_isoc_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,ml,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seq_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seq-Lx-p,mf,w-seq-Lx-b,ml,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_seqdel_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,ml,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_ren_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-ren-Lv-p,mf,w-ren-Lv-b,ml,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mall_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mall-Lv-p,mf,w-mall-Lv-b,ml,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallt_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,ml,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dall_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dall-Lv-p,mf,w-dall-Lv-b,ml,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallt_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,ml,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_mallu_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-mallu-Lv-b,ml,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Preview_dallu_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'mf,w-dallu-Lv-b,ml,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_None_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,mf,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_iso_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-iso-Lx-p,mf,w-iso-Lx-b,mf,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_isoc_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,mf,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seq_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seq-Lx-p,mf,w-seq-Lx-b,mf,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seqdel_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,mf,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Lv-p,mf,w-ren-Lv-b,mf,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Lv-p,mf,w-mall-Lv-b,mf,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,mf,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Lv-p,mf,w-dall-Lv-b,mf,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,mf,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Lv-b,mf,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LV_HeldErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Lv-b,mf,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_None_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,ml,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_iso_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-iso-Lx-p,mf,w-iso-Lx-b,ml,w-iso-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'iso-x-p:set-p has=YesNoNo;iso-x-b:set-b del-p=Yes has=NoYesNo;iso-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_isoc_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-isoc-Lx-p,mf,w-isoc-Lx-b,ml,w-isoc-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'isoc-x-p:set-p has=YesNoNo;isoc-x-b:set-b del-p=Yes has=NoYesNo;isoc-x-a:set-a get-b=val-b has=NoYesYes;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seq_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seq-Lx-p,mf,w-seq-Lx-b,ml,w-seq-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seq-x-p:inserted;seq-x-b:n1=10 n2=15;seq-x-a:cur=15 next=100;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_seqdel_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-seqdel-Lx-p,mf,w-seqdel-Lx-b,ml,w-seqdel-Lx-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'seqdel-x-p:next=10;seqdel-x-b:deleted;seqdel-x-a:exists=No;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_ren_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-ren-Lv-p,mf,w-ren-Lv-b,ml,w-ren-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'ren-v2>102;ren-v-p:id=102 name=v2;ren-v3>103;ren-v-b:id=103 name=v3;ren-v4>104;ren-v-a:id=104 name=v4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mall_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mall-Lv-p,mf,w-mall-Lv-b,ml,w-mall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mall-v-p:name=map amount=5;mall-v-b:name=mab amount=5;mall-v-a:name=maa amount=5;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallt_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-mallt-Lv-p,mf,w-mallt-Lv-b,ml,w-mallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mod-v2;mod-v2;mallt-v-p:name=mtp amount=6;mod-v3;mod-v3;mallt-v-b:name=mtb amount=6;mod-v4;mod-v4;mallt-v-a:name=mta amount=6;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dall_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dall-Lv-p,mf,w-dall-Lv-b,ml,w-dall-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dall-v-p:count=0;dall-v-b:count=0;dall-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallt_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'w-dallt-Lv-p,mf,w-dallt-Lv-b,ml,w-dallt-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'del-v2;dallt-v-p:count=0;del-v3;dallt-v-b:count=0;del-v4;dallt-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_mallu_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-mallu-Lv-b,ml,w-mallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'mallu-v-b:first=1/10 count=4;mallu-v-a:first=1/11 count=4;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;

    [Test]
    procedure WM_Post_dallu_LV_LiftedErrBare()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'mf,w-dallu-Lv-b,ml,w-dallu-Lv-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'dallu-v-b:count=0;dallu-v-a:count=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable', 'x=0 d=3 v=[1:v1/10 2:v2/10 3:v3/10 4:v4/10 ] u=[1:u1/20 2:u2/20 3:u3/20 4:u4/20 ] iso=NoNo.NoNo.NoNo. seq=No');
        Observer.Verify();
    end;
}
